extends "res://creature.gd"
# A kettle that nobody took off the fire. Its lid rattles, it whistles, and then it lets off steam. The jet starts beside you and comes after you:
# walk away from it, in the direction with more room. It runs out before you do.
const BOIL := 1.20
const SPRAY := 1.50
const ASIDE := 1.30      # this far beside you the jet begins
const CHASE := 1.50      # and so fast it comes. You walk at 2
const TOUCH := .36
const COOL := 1.0
const PAUSE := 1.30
const BULK := 1.05
const SEAT := .72*BULK
const BALLS := 54
enum Act { SIMMER, BOIL, SPRAY, COOL }
const Beam := preload("res://aim_beam.gd")
var model: Node3D = preload("res://art/kettle.glb").instantiate()
var pot: Node3D
var lid: Node3D
var spout: Node3D
var legs: Array[Node3D] = []
var sockets: Array[Node3D] = []
var hide_: ShaderMaterial
var beam := Beam.new()
var jet := MultiMeshInstance3D.new()
var steam := ShaderMaterial.new()
var puffs: Array[MeshInstance3D] = []
var drops: Array[MeshInstance3D] = []
var act := Act.SIMMER
var prey := Vector3(0,2.,5.75)
var spot := Vector3(0,1.4,5.75)    # where the jet goes
var side := 1.
var delay := 2.
var struck := false
var heading := 0.
var perch := 0.
var stride := 0.
var to_perch := .3

func _init(copy := 0) -> void:
	number = copy
	nerves = Nerves.new(43+copy*20)
	cues = ["kettle_whistle","kettle_steam"]

func _ready() -> void:
	add_child(body)
	body.add_child(model)
	pot = model.find_child("Pot",true,false)
	lid = model.find_child("Lid",true,false)
	spout = model.find_child("Mouth",true,false)
	hide_ = Decor.skin("kettle",{"rim_tone":Vector3(1.,.70,.50),"glow":.8,"cool":Vector3(1.4,.36,.03),"hot":Vector3(2.4,1.2,.2)})
	Decor.dress(model,{"Skin":hide_})
	for i in 4:
		legs.append(model.find_child("Leg%d" % i,true,false))
	for name in ["L","R"]:
		var socket: Node3D = model.find_child("Eye"+name,true,false)
		sockets.append(socket)
		face.add_ball(socket,Vector3.ZERO,Vector3(.148,.142,.128))
		face.add_eye(socket,Vector3.ZERO,Vector3(.150,.144,.130),Color("ffb020"),face.eyelid(),Color("4a52b0"),Color("0e0a30"),Color("ff2a06"))
	add_child(face)
	add_child(beam)
	var ball := SphereMesh.new()
	ball.radius = 1.
	ball.height = 2.
	ball.radial_segments = 22
	ball.rings = 11
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = ball
	many.instance_count = BALLS
	for i in BALLS:
		many.set_instance_transform(i,Transform3D.IDENTITY)
	jet.multimesh = many
	steam.shader = preload("res://steam.gdshader")
	steam.set_shader_parameter("many",float(BALLS))
	jet.material_override = steam
	jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	jet.custom_aabb = AABB(Vector3(-9,-2,-9),Vector3(18,9,24))
	jet.hide()
	add_child(jet)
	var card := QuadMesh.new()
	card.size = Vector2.ONE
	for i in 9:
		var puff := MeshInstance3D.new()
		puff.mesh = card
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://smoke.gdshader")
		paint.set_shader_parameter("seed",i*1.7)
		puff.material_override = paint
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(puff)
		puffs.append(puff)
	drops = Shapes.make_glints(self,16)
	hide()

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	home.y = 0.
	delay = 1.8
	heading = 0.
	perch = 0.
	body.position = Vector3(at.x,SEAT*size,at.z)
	body.rotation = Vector3.ZERO
	for item in drops:
		item.hide()

func cancel() -> void:
	act = Act.SIMMER
	clock = 0.
	beam.hide()
	jet.hide()

func busy() -> bool:
	return act in [Act.BOIL,Act.SPRAY]

func eager() -> bool:
	return alive and act == Act.SIMMER and delay <= 0.

func center() -> Vector3:
	return body.position+Vector3(0.,.08,0.)*size*BULK

func radii() -> Vector3:
	return Vector3(.74,.66,.66)*size*BULK

func crest() -> Vector3:
	return center()+Vector3.UP*1.12*size*BULK

func warning() -> float:
	return clock/BOIL if act == Act.BOIL else -1.

func instruction(_viewer: Vector3) -> String:
	match act:
		Act.BOIL:
			return "!It is going to blow   ·   Get away from the beam!"
		Act.SPRAY:
			return "!Keep walking!" if absf(prey.x-spot.x) < 1.6 else "Out of its reach"
	return "Aim for the kettle"

func advance(dt: float, viewer: Vector3, _height: float, turn: bool) -> void:
	prey = viewer
	clock += dt
	match act:
		Act.SIMMER:
			delay = maxf(0.,delay-dt)
			var reach := .34 if alone else .16
			var goal := to_perch*reach/.3
			perch = move_toward(perch,goal,dt*.42)
			stride += dt*9.*float(perch != goal)
			if perch == goal and fposmod(age,2.6) < dt:
				to_perch = -to_perch
			if delay <= 0. and turn and age > 1.2:
				act = Act.BOIL
				clock = 0.
				struck = false
				# On the side with less room, so that you can walk away to the other one.
				side = signf(viewer.x) if absf(viewer.x) > .12 else (1. if nerves.rng.randf() < .5 else -1.)
				spot = Vector3(viewer.x+side*ASIDE,1.42,viewer.z)
				marked.emit()
				made.emit("kettle_whistle")
		Act.BOIL:
			# The beam says where the jet will start. It stays there, so you can already leave.
			spot.z = viewer.z
			if clock > .25:
				beam.point(muzzle(),spot,(clock-.25)/.35,true)
			if clock >= BOIL:
				act = Act.SPRAY
				clock = 0.
				beam.hide()
				jet.show()
				fired.emit()
				made.emit("kettle_steam")
		Act.SPRAY:
			spot.x = move_toward(spot.x,viewer.x,CHASE*dt)
			spot.z = viewer.z
			if not struck and absf(viewer.x-spot.x) < TOUCH and clock > .10:
				struck = true
				resolved.emit(true)
				if not alive or act != Act.SPRAY:
					return
			if clock >= SPRAY:
				act = Act.COOL
				clock = 0.
				made.emit("kettle_lid")
				if not struck:
					resolved.emit(false)
		Act.COOL:
			jet.visible = clock < .24
			if clock >= COOL:
				act = Act.SIMMER
				clock = 0.
				delay = PAUSE
	pose(dt)

func muzzle() -> Vector3:
	return spout.global_position

func linger(dt: float, viewer: Vector3) -> void:
	if act != Act.SIMMER:
		cancel()
	prey = viewer
	pose(dt)

func pose(dt: float) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	var hot := clampf(clock/BOIL,0.,1.) if act == Act.BOIL else (1. if act == Act.SPRAY else 0.)
	nerves.advance(dt,hot,0.)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.10,hurt),.10 if hurt > 0. else .32,dt)
	# Its spout is on its side, so it turns until that points at you.
	var to := (spot if busy() else prey)-body.position
	var face_you := atan2(to.x,maxf(.25,to.z))
	heading = lerp_angle(heading,clampf(face_you,-.8,.8)-.55*hot,1.-exp(-dt*(9. if act == Act.SPRAY else 4.)))
	var born := smoothstep(0.,.5,age)
	var walk := sin(stride)*float(act == Act.SIMMER)
	var swell := nerves.ease_to("swell",hot,.16,dt)
	body.position = Vector3(home.x+perch,SEAT*size+.03*absf(walk)*size,home.z)
	body.scale = Vector3(1.+.07*swell,1.+.04*swell,1.+.07*swell)*maxf(.001,born)*size*BULK
	body.rotation = Vector3(-.10*swell-.16*flinch,heading,nerves.cock*.4+.05*walk)
	# The lid claps, faster and faster. While it sprays it is pressed open.
	var clap := .5+.5*sin(age*lerpf(4.,24.,hot))
	var open := .10+.10*sin(age*1.7+number)*(1.-hot)+(.10+.26*clap*hot if act == Act.BOIL else 0.)+(.40+.05*sin(age*30.) if act == Act.SPRAY else 0.)+.25*flinch
	lid.rotation.x = -nerves.ease_to("lid",maxf(0.,open),.045 if hot > 0. else .14,dt)
	# Its eyes sit on the lid, but they stay on you.
	for socket in sockets:
		socket.rotation.x = -lid.rotation.x*.85
	for i in 4:
		legs[i].rotation = Vector3(.35*sin(stride+PI*(i%2)+PI*float(i > 1))*float(act == Act.SIMMER and perch != to_perch*(.34 if alone else .16)/.3),0.,0.)
	hide_.set_shader_parameter("glow",.8+1.1*swell)
	hide_.set_shader_parameter("hit",flare())
	face.express(nerves,prey,flare()*.45)
	blow(hot)

# The jet, and the small clouds that come out of the spout before and after it.
func blow(hot: float) -> void:
	var from := muzzle()
	if jet.visible:
		steam.set_shader_parameter("muzzle",from)
		steam.set_shader_parameter("goal",spot+(spot-from).normalized()*2.6)
		steam.set_shader_parameter("age",age)
		steam.set_shader_parameter("grown",clock/.24 if act == Act.SPRAY else 1.)
		steam.set_shader_parameter("drained",clock/.24 if act == Act.COOL else 0.)
	for i in puffs.size():
		var t := fposmod(age*(.5+.9*hot)+i/9.,1.)
		var puff := puffs[i]
		puff.visible = alive and age > .6
		var out := Vector3(sin(i*2.1)*.12,0.,cos(i*2.1)*.12)
		puff.position = from+Vector3(0,.10+t*(.55+.5*hot),0)+out*t*2.
		puff.scale = Vector3.ONE*lerpf(.10,.42+.30*hot,t)*size
		puff.material_override.set_shader_parameter("fade",(.10+.34*hot)*(1.-t))

func perish(t: float) -> void:
	beam.hide()
	jet.hide()
	for puff in puffs:
		puff.hide()
	lid.rotation.x = -1.3*smoothstep(0.,.25,t)
	body.position.y = lerpf(body.position.y,.5*size,.1)
	body.rotation.z = t*1.9
	body.scale = Vector3(1.+.3*sin(PI*minf(1.,t*3.)),1.,1.)*maxf(.001,1.-smoothstep(.0,.62,t))*size*BULK
	for j in drops.size():
		var glint := drops[j]
		glint.visible = t < 1.
		glint.position = body.position+Vector3(cos(j*2.4),sin(j*2.4),sin(j*1.8))*t*1.7-Vector3.UP*t*t
		glint.scale = Vector3.ONE*maxf(.001,.12*sin(t*PI))
