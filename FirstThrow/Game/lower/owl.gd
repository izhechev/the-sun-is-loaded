extends "res://guest.gd"
# An owl. While its head is turned away it throws a feather at the place where you stand, so move. Then it looks at you, and whoever moves is seen:
# stand still until it looks away again.
const Zone := preload("res://drop_zone.gd")
const LOOK := 1.20           # so long it looks
const GRACE := .42           # and so long you have to come to a stop
const ROUNDS := 3
const REACH := .56
var zone := Zone.new(REACH)
var feathers: Array[Node3D] = []
var waits: Array[float] = [1.,1.,1.]
var round_ := 0
var begun := 0.              # when this round began
var spot := Vector3.ZERO
var looking := false
var landed := false
var from := Vector3.ZERO
var cone := MeshInstance3D.new()
var ray := ShaderMaterial.new()
var turned_ := 0.

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(106+copy*20)
	bulk = .98
	seat = .70
	girth = Vector3(.68,.98,.52)
	rise = .24
	tall = 1.60
	wind = .95
	cooling = .9

func _ready() -> void:
	build("lower/owl","owl",["Body","Head","Jaw","WingL","WingR"],[["EyeL",.170,"ffb01e","c88a4a","4a2408"],["EyeR",.170,"ffb01e","c88a4a","4a2408"]],{"rim_tone":Vector3(1.,.85,.60)})
	var mould: Node3D = model.find_child("Feather",true,false)
	for i in ROUNDS:
		var it: Node3D = mould.duplicate()
		add_child(it)
		it.hide()
		feathers.append(it)
	mould.hide()
	add_child(zone)
	var beam := CylinderMesh.new()
	beam.top_radius = .10
	beam.bottom_radius = 1.5
	beam.height = 1.
	beam.cap_top = false
	beam.cap_bottom = false
	beam.radial_segments = 40
	beam.rings = 1
	cone.mesh = beam
	ray.shader = preload("res://beam.gdshader")
	ray.set_shader_parameter("tint",Vector3(1.,.74,.20))
	cone.material_override = ray
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cone.custom_aabb = AABB(Vector3(-3,-2,-3),Vector3(6,4,6))
	add_child(cone)
	cone.hide()

func title() -> String:
	return "Owl"

func clear() -> void:
	zone.hide()
	cone.hide()
	looking = false

func settle() -> void:
	for it in feathers:
		it.hide()

func leave() -> void:
	super()
	settle()

func begin(_viewer: Vector3) -> void:
	made.emit("owl_hoot")
	for i in ROUNDS:
		waits[i] = nerves.rng.randf_range(.95,1.55)

func strike_at(viewer: Vector3) -> void:
	round_ = 0
	throw_(viewer)

func throw_(viewer: Vector3) -> void:
	begun = clock
	looking = false
	landed = false
	spot = Vector3(viewer.x,0.,viewer.z)
	from = body.position+Vector3(.5 if round_%2 == 0 else -.5,.5,.3)*size
	zone.position = spot
	zone.show()
	made.emit("owl_feather")

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	var t := clock-begun
	var wait := waits[round_]
	if t < wait:
		zone.timing(t/wait,true)
		return
	if not landed:
		landed = true
		looking = true
		zone.hide()
		made.emit("owl_turn")
		if Vector2(viewer.x-spot.x,viewer.z-spot.z).length() < REACH and height < .9 and not hit():
			return
	if t > wait+GRACE and t < wait+LOOK and (pace.length() > .60 or height > .06) and not struck:
		made.emit("owl_seen")
		if not hit():
			return
	if t >= wait+LOOK:
		round_ += 1
		if round_ >= ROUNDS or struck:
			finish()
		else:
			throw_(viewer)

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "Move while it looks away"
	if looking:
		return "!Don't move!"
	return "!Away from here!" if Vector2(viewer.x-spot.x,viewer.z-spot.z).length() < REACH else "Get ready to stand still"

func warning() -> float:
	if act == Act.STRIKE and not looking:
		return clampf((clock-begun)/waits[round_],0.,1.)
	return super()

func bite() -> float:
	return .5 if looking else 0.

func gesture(dt: float, hot: float) -> void:
	var away := busy() and not looking
	# Its head turns all the way around, slowly when it looks away and at once when it comes back.
	turned_ = lerpf(turned_,PI if away else 0.,1.-exp(-dt*(6. if away else 26.)))
	var bob := sin(age*1.25+number)
	body.position = Vector3(home.x,(seat*bulk+.018*bob)*size,home.z)
	body.scale = Vector3(1.-.014*bob,1.+.014*bob,1.)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(.10*float(looking)-.14*flinch,heading*.55,.035*bob)
	parts.Head.rotation = Vector3(.04*sin(age*1.1)-.18*flinch,turned_+heading*.4*(1.-turned_/PI),(nerves.cock*2.2+.10*sin(age*.6))*(1.-turned_/PI))
	parts.Head.position.y = .48+.05*float(looking)+.01*bob
	parts.Jaw.rotation.x = .03+.60*nerves.jaw+.03*sin(age*1.6)
	var throw := (1.-smoothstep(0.,.35,clock-begun)) if act == Act.STRIKE and not looking else 0.
	var open := nerves.ease_to("open",1. if looking else .25*hot,.10,dt)
	for i in 2:
		var s := -1. if i == 0 else 1.
		var mine := throw if (round_%2 == 0) == (i == 1) else 0.
		(parts.WingL if i == 0 else parts.WingR).rotation = Vector3(-.10-1.5*mine,-s*.2*open,s*(.06+.05*bob+1.15*open+.9*mine))
	for i in ROUNDS:
		var it := feathers[i]
		var t := clock-begun
		it.visible = visible and act == Act.STRIKE and i == round_ and (not landed or t < waits[i]+.6)
		if it.visible:
			var u := clampf(t/waits[i],0.,1.)
			var goal := Vector3(spot.x,.24,spot.z-.35)
			it.position = from.lerp(goal,u)+Vector3.UP*2.3*4.*u*(1.-u)*.5+Vector3(.22*sin(t*6.)*(1.-u),0.,0.)
			it.rotation = Vector3(lerpf(-1.9,-.25,u),.5*sin(t*6.)*(1.-u),.5*sin(t*6.)*(1.-u))
			it.scale = Vector3.ONE*lerpf(1.2,3.0,u)
	cone.visible = looking and visible
	if cone.visible:
		var a: Vector3 = parts.Head.global_position+Vector3(0,.08,.3)
		var b := Vector3(prey.x,1.4,prey.z+.6)
		var axis := (a-b).normalized()
		cone.transform = Transform3D(Basis(Quaternion(Vector3.UP,axis))*Basis.from_scale(Vector3(1.,a.distance_to(b),1.)),(a+b)*.5)
		ray.set_shader_parameter("power",.50*smoothstep(0.,.12,clock-begun-waits[round_]))

func fade(_t: float) -> void:
	settle()
