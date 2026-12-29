extends "res://creature.gd"
# What the bosses of the other dimensions have in common. They come in, take turns with their attacks, lose something at two thirds and at one third
# of their health, get faster each time, and one of their attacks begins with an open mouth: throw the sun in.
# What the attacks are and how the body moves is in the script of each boss.
signal woke
signal broke                    # an attack is over before it was finished: its sounds stop
signal shed(at: Vector3)

const Lane := preload("res://charge_lane.gd")
const Zone := preload("res://drop_zone.gd")
const REST := 0                 # the first three acts are the same for all of them
const CHOKE := 1
const ROAR := 2
const FEAST := 3                # what one sun in the open mouth costs
const SIDE := 1.55              # so far to the side you can go
const WALL := 1.25              # nobody aims deep into the wall, where you would turn around

var act := REST
var pause := 3.
var stage := 0
var most := 30
var hearts := 30
var bag: Array[int] = []
var mercy := 0.                 # one mistake costs one heart
var taken := 0                  # and no attack takes more than two
var prey := Vector3(0,2.,5.75)
var pace := Vector3.ZERO        # how fast you are walking, and where to
var rng := RandomNumberGenerator.new()
var model: Node3D
var hides := {}
var parts := {}
var place: Node3D               # the place it lives in
var glints: Array[MeshInstance3D] = []
var burst := 9.
var burst_at := Vector3.ZERO
var morning := 0.

# What each of them sets for itself.
var arrival := 3.               # so long it takes to come in
var pauses := [1.05,.85,.65]
var breaths := [2.,1.75,1.5]    # how long its mouth is open before it does something with it
var gulp := -1                  # the act in which that happens
var stunned := 2.1              # how long it chokes
var gloaming := .74             # how light it can get before it falls

func _init() -> void:
	rng.randomize()

# Bring in the model, dress it and give it eyes: [node, radius, iris, lids, edge of the lids].
func build(file: String, skin: String, moving: Array, eyes: Array, looks := {}) -> void:
	add_child(body)
	model = (load("res://art/%s.glb" % file) as PackedScene).instantiate()
	body.add_child(model)
	var hide_ := file.get_base_dir()+"/"+skin
	hides["Skin"] = Decor.skin(hide_,looks)
	hides["Matte"] = Decor.skin(hide_,looks.merged({"puff":.10,"rough":.80,"rim":.55},true))
	Decor.dress(model,hides)
	for name in moving:
		parts[name] = model.find_child(name,true,false)
	add_child(face)
	for eye in eyes:
		var socket: Node3D = model.find_child(eye[0],true,false)
		var r: float = eye[1]
		face.add_ball(socket,Vector3.ZERO,Vector3(1.,.96,.88)*r)
		face.add_eye(socket,Vector3.ZERO,Vector3(1.015,.975,.895)*r,Color(eye[2]),face.eyelid(),Color(eye[3]),Color(eye[4]),Color("ff2a06"))
	glints = Shapes.make_glints(self,34)
	hide()

# Many copies of one piece of the model.
func string(piece: String, count: int) -> MultiMesh:
	var mould: Node3D = model.find_child(piece,true,false)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = mould.find_children("*","MeshInstance3D",true,false)[0].mesh
	many.instance_count = count
	var row := MultiMeshInstance3D.new()
	row.multimesh = many
	row.material_override = hides["Skin"]
	row.custom_aabb = AABB(Vector3(-9,-2,-9),Vector3(18,14,26))
	add_child(row)
	mould.hide()
	for i in count:
		gone(many,i)
	return many

func gone(many: MultiMesh, i: int) -> void:
	many.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))

# Copies of a piece as things of their own, to throw or to drop. They are out of sight until somebody needs them.
func copies(piece: String, count: int) -> Array[Node3D]:
	var mould: Node3D = model.find_child(piece,true,false)
	var all: Array[Node3D] = []
	for i in count:
		var it: Node3D = mould.duplicate()
		add_child(it)
		it.hide()
		all.append(it)
	mould.hide()
	return all

# A piece of the body that leaves it and moves by itself.
func free_piece(piece: String) -> Node3D:
	var it: Node3D = model.find_child(piece,true,false)
	it.reparent(self,false)
	return it

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	act = REST
	pause = arrival
	mercy = 0.
	bag.clear()
	pace = Vector3.ZERO
	burst = 9.
	morning = dawn_for(hearts)
	for item in glints:
		item.hide()
	face.show()
	settle()
	if living:
		pose(0.)

func settle_in(home_: Node3D) -> void:
	place = home_

# How much health is left. Called whenever that changes, and when a saved fight is resumed.
func feel(left: int) -> void:
	hearts = left
	var now := 0 if left*3 > most*2 else (1 if left*3 > most else 2)
	if left == 0 or not alive or age == 0.:
		stage = now
		morning = dawn_for(left)
		trim()
		return
	while stage < now:
		burst_at = loses(stage)
		stage += 1
		trim()
		burst = 0.
		cancel()
		act = ROAR
		clock = 0.
		made.emit(voice("roar"))
		shed.emit(burst_at)

func cancel() -> void:
	broke.emit()
	act = REST
	pause = maxf(pause,.9)
	clear()

func leave() -> void:
	super()
	clear()

# How light it is around it.
func dawn_for(left: int) -> float:
	return gloaming*(1.-left/float(maxi(1,most)))

func daylight() -> float:
	return morning if alive else lerpf(morning,1.,smoothstep(.04,.50,fallen))

# The open mouth is a target of its own.
func gaping() -> bool:
	return alive and act == gulp and clock > .34

func mouth() -> Vector3:
	return center()

func breath_drawn() -> float:
	return clampf(clock/breaths[stage],0.,1.) if act == gulp else 1.

func swallow() -> bool:
	if not gaping():
		return false
	broke.emit()
	clear()
	act = CHOKE
	clock = 0.
	burst = 0.
	burst_at = mouth()
	made.emit(voice("choke"))
	return true

func busy() -> bool:
	return act > ROAR

# Every attack comes up once before any of them comes up again.
func pick() -> int:
	if bag.is_empty():
		for one in deck():
			bag.append(one)
		for i in range(bag.size()-1,0,-1):
			var j := rng.randi_range(0,i)
			var held := bag[i]
			bag[i] = bag[j]
			bag[j] = held
	return bag.pop_back()

func go(next: int) -> void:
	act = next
	clock = 0.

func start(next: int, viewer: Vector3) -> void:
	go(next)
	taken = 0
	marked.emit()
	begin(viewer)

func rest() -> void:
	go(REST)
	pause = pauses[stage]

func land(hit: bool, body_blow := false) -> void:
	shoves = body_blow
	if hit and (mercy > 0. or taken == 2):
		return
	if hit:
		mercy = 1.3
		taken += 1
	resolved.emit(hit)

# Where you will be in a while, as long as you go on like this.
func ahead(viewer: Vector3, seconds: float) -> Vector3:
	var spot := viewer+pace*(seconds+.05)
	return Vector3(clampf(spot.x,-WALL,WALL),0.,clampf(spot.z,4.4,9.4))

func advance(dt: float, viewer: Vector3, height: float, _turn: bool) -> void:
	# Your speed over the last quarter of a second tells it where you will be.
	var step := (viewer-prey)/maxf(dt,.0001)
	step.y = 0.
	pace = pace.lerp(step.limit_length(4.),1.-exp(-dt*8.))
	prey = viewer
	mercy = maxf(0.,mercy-dt)
	clock += dt
	match act:
		REST:
			pause -= dt
			if pause <= 0.:
				start(pick(),viewer)
		CHOKE:
			if clock >= stunned:
				rest()
		ROAR:
			if clock >= 1.5:
				rest()
		_:
			perform(dt,viewer,height)
	meanwhile(dt,viewer,height)
	pose(dt)

func linger(dt: float, viewer: Vector3) -> void:
	if act != REST:
		cancel()
	prey = viewer
	pose(dt)

func pose(dt: float) -> void:
	if age < arrival-1.4 and age+dt >= arrival-1.4:
		woke.emit()
		made.emit(voice("wake"))
	age += dt
	hurt = maxf(0.,hurt-dt)
	burst += dt
	morning = nerves.ease_to("morning",dawn_for(hearts),1.2,dt)
	figure(dt)
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	face.express(nerves,prey,flare()*.45)
	sparkle()

func sparkle() -> void:
	for i in glints.size():
		var item := glints[i]
		var t := burst/.95
		item.visible = t < 1.
		if item.visible:
			var a := i*2.4
			item.position = burst_at+Vector3(cos(a),absf(sin(a))+.2,.5+.5*sin(3.*a))*sqrt(t)*(.9+.3*(i%4))-Vector3.UP*t*t*1.6
			item.scale = Vector3.ONE*maxf(.001,.16*sin(PI*t))
			item.rotation.z = a+t*4.

# A point that follows its goal softly.
func follow(name: String, goal: Vector3, time: float, dt: float) -> Vector3:
	return Vector3(nerves.ease_to(name+"x",goal.x,time,dt),nerves.ease_to(name+"y",goal.y,time,dt),nerves.ease_to(name+"z",goal.z,time,dt))

# Beads on a line that hangs or is drawn through three points. `long` is the length of one of them.
func thread(many: MultiMesh, first: int, count: int, a: Vector3, b: Vector3, c: Vector3, fat: float, long: float) -> void:
	for k in count:
		var t := (k+.5)/count
		var at := a*(1.-t)*(1.-t)+b*2.*t*(1.-t)+c*t*t
		var way := (b-a)*2.*(1.-t)+(c-b)*2.*t
		many.set_instance_transform(first+k,Transform3D(along(way)*Basis.from_scale(Vector3(fat,fat,maxf(fat,way.length()/count/long))),at))

# Something long that points this way.
static func along(way: Vector3) -> Basis:
	var to := way.normalized() if way.length() > .0001 else Vector3.BACK
	return Basis.looking_at(-to,Vector3.UP if absf(to.y) < .95 else Vector3.RIGHT)

# --- What each of them says for itself ---

# The names of its sounds begin with this.
func voice(what: String) -> String:
	return "chief_"+what

func deck() -> Array:
	return []

# Everything back to its place.
func settle() -> void:
	pass

# Put away what an attack has laid out.
func clear() -> void:
	pass

# How it looks after it has lost something, and where the sparks fly when it does.
func trim() -> void:
	pass

func loses(_index: int) -> Vector3:
	return center()

func begin(_viewer: Vector3) -> void:
	pass

func perform(_dt: float, _viewer: Vector3, _height: float) -> void:
	rest()

# What goes on by itself, whatever it is doing.
func meanwhile(_dt: float, _viewer: Vector3, _height: float) -> void:
	pass

func figure(_dt: float) -> void:
	pass
