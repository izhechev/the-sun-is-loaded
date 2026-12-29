extends "res://creature.gd"
# What the monsters of the Night Fair and the Lower World share: a body from Blender with eyes in it, a life of its own while it waits,
# and one attack that warns you, strikes and is over. What makes each of them different is in its own script.
enum Act { REST, WARN, STRIKE, COOL }
const Lane := preload("res://charge_lane.gd")
const SIDE := 1.55              # so far to the side you can go
var model: Node3D
var hide_: ShaderMaterial
var parts := {}                 # the pieces of the body that move, by name
var bulk := 1.                  # how big it is
var seat := .7                  # how high its middle is over the floor
var girth := Vector3(.6,.6,.5)  # where the sun hits it, around `rise` over its middle
var rise := 0.
var tall := 1.1                 # how high over its middle the warning sign hangs
var wind := 1.1                 # how long it warns, how long it takes to get over its attack, and how long it then waits
var cooling := .9
var pause := 1.3
var glance := .8                # how far it turns after you
var gait := 4.                  # and how quickly
var act := Act.REST
var delay := 2.
var prey := Vector3(0,2.,5.75)
var pace := Vector3.ZERO        # how fast you walk
var struck := false
var heading := 0.
var flinch := 0.
var born := 0.
var drops: Array[MeshInstance3D] = []

func _init(copy := 0) -> void:
	number = copy

# Bring in the model, dress it and give it eyes: [node, radius, iris, lids, edge of the lids].
func build(file: String, skin: String, moving: Array, eyes: Array, looks := {}, shader: Shader = preload("res://bubble.gdshader")) -> void:
	add_child(body)
	model = (load("res://art/%s.glb" % file) as PackedScene).instantiate()
	body.add_child(model)
	hide_ = Decor.skin(file.get_base_dir()+"/"+skin,looks,shader)
	Decor.dress(model,{"Skin":hide_})
	for name in moving:
		parts[name] = model.find_child(name,true,false)
	add_child(face)
	for eye in eyes:
		var socket: Node3D = model.find_child(eye[0],true,false)
		var r: float = eye[1]
		face.add_ball(socket,Vector3.ZERO,Vector3(1.,.96,.88)*r)
		face.add_eye(socket,Vector3.ZERO,Vector3(1.015,.975,.895)*r,Color(eye[2]),face.eyelid(),Color(eye[3]),Color(eye[4]),Color("ff2a06"))
	drops = Shapes.make_glints(self,16)
	hide()

# A ball of something it throws, or a bead of its body.
func dot(r: float, paint: Material, parent: Node3D = self) -> MeshInstance3D:
	var it := Shapes.ball(parent,Vector3.ZERO,r,"ffffff")
	it.material_override = paint
	it.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return it

# Many copies of one piece of the model, to be laid out along a line.
func string(piece: String, count: int) -> MultiMesh:
	var mould: Node3D = model.find_child(piece,true,false)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = mould.find_children("*","MeshInstance3D",true,false)[0].mesh
	many.instance_count = count
	for i in count:
		many.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))
	var row := MultiMeshInstance3D.new()
	row.multimesh = many
	row.material_override = hide_
	row.custom_aabb = AABB(Vector3(-7,-1,-5),Vector3(14,8,20))
	add_child(row)
	mould.hide()
	return many

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	home.y = 0.
	delay = 1.6+.3*number
	pace = Vector3.ZERO
	heading = 0.
	flinch = 0.
	body.position = Vector3(at.x,seat*bulk*size,at.z)
	body.rotation = Vector3.ZERO
	for item in drops:
		item.hide()
	settle()

func cancel() -> void:
	act = Act.REST
	clock = 0.
	clear()

func busy() -> bool:
	return act in [Act.WARN,Act.STRIKE]

func eager() -> bool:
	return alive and act == Act.REST and delay <= 0. and ready_()

func center() -> Vector3:
	return body.position+Vector3(0.,rise,0.)*size*bulk

func radii() -> Vector3:
	return girth*size*bulk

func crest() -> Vector3:
	return body.position+Vector3.UP*tall*size*bulk

func warning() -> float:
	return minf(1.,clock/wind) if act == Act.WARN else -1.

func instruction(viewer: Vector3) -> String:
	return advice(viewer) if busy() else "Aim for "+("the "+title().to_lower() if common() else title())

# Whether its name is what it is, or what somebody has called it.
func common() -> bool:
	return true

# Where you will be in so many seconds, if you keep walking.
func ahead(viewer: Vector3, seconds: float) -> float:
	return clampf(viewer.x+pace.x*(seconds+.05),-SIDE,SIDE)

func go(next: Act) -> void:
	act = next
	clock = 0.

# It has got you. False if that was the end of it, or of its attack.
func hit(body_blow := false) -> bool:
	if not struck:
		struck = true
		shoves = body_blow
		resolved.emit(true)
	return alive and act == Act.STRIKE

func finish() -> void:
	go(Act.COOL)
	clear()
	if not struck:
		resolved.emit(false)

func advance(dt: float, viewer: Vector3, height: float, turn: bool) -> void:
	var step := (viewer-prey)*rush/maxf(dt,.0001)
	step.y = 0.
	pace = pace.lerp(step.limit_length(4.),1.-exp(-dt*8.))
	prey = viewer
	clock += dt
	match act:
		Act.REST:
			delay = maxf(0.,delay-dt)
			if delay <= 0. and turn and age > 1.2 and ready_():
				go(Act.WARN)
				struck = false
				marked.emit()
				begin(viewer)
		Act.WARN:
			warn(dt,viewer,height)
			if act == Act.WARN and clock >= wind:
				go(Act.STRIKE)
				fired.emit()
				strike_at(viewer)
		Act.STRIKE:
			attack(dt,viewer,height)
		Act.COOL:
			if clock >= cooling:
				go(Act.REST)
				delay = pause
	pose(dt)

func linger(dt: float, viewer: Vector3) -> void:
	if act != Act.REST:
		cancel()
	prey = viewer
	pose(dt)

func pose(dt: float) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	born = smoothstep(0.,.5,age)
	var hot := clampf(clock/wind,0.,1.) if act == Act.WARN else (1. if act == Act.STRIKE else 0.)
	nerves.advance(dt,hot,bite())
	flinch = nerves.ease_to("flinch",smoothstep(0.,.10,hurt),.10 if hurt > 0. else .32,dt)
	var to := prey-body.position
	heading = lerp_angle(heading,clampf(atan2(to.x,maxf(.25,to.z)),-glance,glance),1.-exp(-dt*gait))
	gesture(dt,hot)
	hide_.set_shader_parameter("hit",flare())
	face.express(nerves,prey,flare()*.45)

# It blows up a little, turns over and is gone in a cloud of stars.
func perish(t: float) -> void:
	clear()
	body.position.y = lerpf(body.position.y,.5*size,.08)
	body.rotation.z = t*2.0*(1. if number%2 == 0 else -1.)
	body.scale = Vector3(1.+.3*sin(PI*minf(1.,t*3.)),1.,1.)*maxf(.001,1.-smoothstep(.0,.62,t))*size*bulk
	scatter(t)
	fade(t)

func scatter(t: float) -> void:
	for j in drops.size():
		var glint := drops[j]
		glint.visible = t < 1.
		glint.position = body.position+Vector3(cos(j*2.4),sin(j*2.4),sin(j*1.8))*t*1.7-Vector3.UP*t*t
		glint.scale = Vector3.ONE*maxf(.001,.12*sin(t*PI))

# --- What each of them says for itself ---

func title() -> String:
	return "Monster"

func advice(_viewer: Vector3) -> String:
	return ""

# Everything back to its place when it steps on stage.
func settle() -> void:
	pass

# Put away what its attack has laid out.
func clear() -> void:
	pass

# Could it attack now, or is it still in the air?
func ready_() -> bool:
	return true

func begin(_viewer: Vector3) -> void:
	pass

func warn(_dt: float, _viewer: Vector3, _height: float) -> void:
	pass

func strike_at(_viewer: Vector3) -> void:
	pass

func attack(_dt: float, _viewer: Vector3, _height: float) -> void:
	finish()

# How far its mouth is open for the bite.
func bite() -> float:
	return 0.

func gesture(_dt: float, _hot: float) -> void:
	pass

func fade(_t: float) -> void:
	pass
