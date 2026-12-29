extends "res://guest.gd"
# The smallest black hole there is. It breathes in, and everything slides toward it, you as well: walk backward. On top of that, what others have lost
# comes flying from behind on its way into the mouth: a boot, a clock and a crate, each on a lane of its own.
const LONG := 4.7
const PULL := 1.10           # so many meters a second it pulls. You walk two
const LINE := 4.67           # whoever is closer than this is gone
const LOCK := .62
const FLY := .95             # how long a thing flies through the room
const HALF := .46
const WHEN := [1.15,2.35,3.55]
var lane := Lane.new()
var junk: Array[Node3D] = []
var disc: Node3D
var spot := 0.
var deep := 5.75
var gone := 0                # how many have flown by
var called := 0
var courses := [0.,0.,0.]    # the slope of each one's way
var whirl := 0.
var breath := MultiMeshInstance3D.new()
var wind_ := ShaderMaterial.new()

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(128+copy*20)
	cues = ["nothing_inhale"]
	bulk = 1.06
	seat = 1.10
	girth = Vector3(.66,.64,.62)
	rise = .0
	tall = 1.12
	wind = 1.05
	cooling = 1.2

func _ready() -> void:
	build("sky/nothing","nothing",["Body","Jaw"],[["EyeL",.145,"ff8af0","4a24a8","d88aff"],["EyeR",.145,"ff8af0","4a24a8","d88aff"]],{"rim_tone":Vector3(.95,.60,1.),"rough":.26})
	disc = model.find_child("Disc",true,false)
	disc.reparent(self,false)
	for i in 3:
		var it: Node3D = model.find_child("Junk%d" % i,true,false)
		it.reparent(self,false)
		it.hide()
		junk.append(it)
	add_child(lane)
	# What it breathes in.
	var streak := QuadMesh.new()
	streak.size = Vector2(.030,.42)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = streak
	many.instance_count = 90
	for i in many.instance_count:
		many.set_instance_transform(i,Transform3D.IDENTITY)
	breath.multimesh = many
	wind_.shader = preload("res://inhale.gdshader")
	Decor.tune(wind_,{"spread":2.9,"thin":Vector3(.75,.10,1.3),"core":Vector3(2.0,1.1,2.3)})
	breath.material_override = wind_
	breath.custom_aabb = AABB(Vector3(-4,-3,-1),Vector3(8,6,8))
	breath.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(breath)
	breath.hide()

func title() -> String:
	return "Nothing"

func common() -> bool:
	return false

func clear() -> void:
	lane.hide()
	breath.hide()
	for it in junk:
		it.hide()

func leave() -> void:
	super()
	disc.hide()

func begin(_viewer: Vector3) -> void:
	made.emit("nothing_inhale")

func strike_at(_viewer: Vector3) -> void:
	gone = 0
	called = 0

# How hard it pulls right now.
func power() -> float:
	return smoothstep(0.,.8,clock)*(1.-smoothstep(LONG-.35,LONG,clock)) if act == Act.STRIKE and not struck else 0.

func tug() -> Vector2:
	return Vector2(clampf((home.x-prey.x)*.18,-.3,.3),-PULL)*power()

func across(i: int, z: float) -> float:
	return home.x+courses[i]*(z-home.z)

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	if viewer.z < LINE and power() > .3:
		made.emit("nothing_gulp")
		if not hit():
			return
	if gone < WHEN.size():
		var left: float = WHEN[gone]-clock
		if left < 1.05:
			if left > LOCK:
				courses[gone] = (ahead(viewer,left*.6)-home.x)/(viewer.z-home.z)
			lane.aim_at(Vector3(across(gone,9.6),0.,9.6),Vector3(across(gone,2.3),0.,2.3),HALF-.02)
			lane.timing(clampf(1.-left/1.05,0.,1.))
			if called <= gone and left < .42:
				called = gone+1
				made.emit("nothing_junk")
		if left <= 0.:
			gone += 1
			lane.hide()
			if absf(viewer.x-across(gone-1,viewer.z)) < HALF and height < 1.25 and not hit():
				return
	if clock >= LONG or struck and clock > 1.2:
		hushed.emit()
		finish()

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "It is going to breathe in   ·   Walk back"
	if gone < WHEN.size() and WHEN[gone]-clock < 1.05 and absf(viewer.x-across(gone,viewer.z)) < HALF:
		return "!Something comes from behind! Off the strip!"
	return "!Walk back!" if viewer.z < LINE+1.3 else "Walk back   ·   Watch the strips"

func bite() -> float:
	return 1. if act == Act.STRIKE else 0.

func gesture(dt: float, hot: float) -> void:
	var pull := power()
	var bob := sin(age*1.2+number)
	var draw := smoothstep(.2,1.,hot) if act == Act.WARN else pull
	body.position = Vector3(home.x,(seat*bulk+.05*bob+.10*draw)*size,home.z)
	body.scale = Vector3.ONE*(1.+.02*bob+.10*draw+.02*pull*sin(age*21.))*maxf(.001,born)*size*bulk
	body.rotation = Vector3(-.12*draw-.16*flinch,heading*.85,.06*bob+nerves.cock*.7*(1.-draw))
	parts.Jaw.rotation.x = .04+.70*nerves.jaw+.03*sin(age*1.5)
	whirl += dt*(.9+8.*draw)
	disc.visible = visible and fallen == 0.
	disc.position = body.position
	disc.basis = (Basis.from_euler(Vector3(.40-.10*draw+.05*sin(age*.7),0.,.16+.05*sin(age*.5)))*Basis(Vector3.UP,-whirl)).scaled(Vector3.ONE*(1.-.06*draw)*maxf(.001,born)*size*bulk)
	breath.visible = visible and draw > .02 and fallen == 0.
	if breath.visible:
		breath.position = body.position+Vector3(0.,-.08,.50)*size
		breath.rotation.y = atan2(prey.x-body.position.x,prey.z-body.position.z)
		wind_.set_shader_parameter("pull",draw)
	for i in 3:
		var it := junk[i]
		var u: float = (clock-WHEN[i])/FLY+.45
		it.visible = visible and act == Act.STRIKE and u > 0. and u < 1. and fallen == 0.
		if it.visible:
			var z := lerpf(13.,home.z+.5,u)
			it.position = Vector3(across(i,z),lerpf(1.25,seat*bulk*size,smoothstep(.5,1.,u))+.10*sin(age*5.+i),z)
			it.rotation = Vector3(age*5.1+i,age*3.7,age*2.3)
			it.scale = Vector3.ONE*1.75*(1.-.85*smoothstep(.72,1.,u))

func fade(t: float) -> void:
	clear()
	# It swallows itself.
	disc.visible = t < .7
	disc.position = body.position
	disc.scale = Vector3.ONE*maxf(.001,1.-smoothstep(0.,.65,t))*size*bulk
	disc.rotation.y -= .4
