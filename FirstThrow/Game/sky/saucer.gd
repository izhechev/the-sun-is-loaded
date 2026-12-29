extends "res://guest.gd"
# A flying saucer. It comes over to you, and the light under it looks for you on the floor. It is a little slower than you, but it never gets tired:
# keep walking, in a circle, until it has had enough. Whoever stays in the light is taken along.
const Zone := preload("res://drop_zone.gd")
const PACE := 1.55           # how fast the light is. You walk two meters a second
const REACH := .64
const CATCH := .40           # so long you can stay in it
const LONG := 4.4            # so long it looks for you
const HIGH := 3.05
var zone := Zone.new(REACH)
var spot := Vector3.ZERO
var drift := Vector3.ZERO
var caught := 0.
var out := 0.                # 0 on its place, 1 over the light
var shaft := MeshInstance3D.new()
var ray := ShaderMaterial.new()
var lamp := OmniLight3D.new()

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(121+copy*20)
	cues = ["saucer_lift","saucer_light"]
	bulk = .98
	seat = 1.16
	girth = Vector3(.88,.52,.80)
	rise = .20
	tall = 1.30
	wind = 1.0
	cooling = 1.2

func _ready() -> void:
	build("sky/saucer","saucer",["Upper","Lower"],[["EyeL",.138,"ffe03a","4ad87a","0a4a2a"],["EyeR",.138,"ffe03a","4ad87a","0a4a2a"]],{"rim_tone":Vector3(.85,1.,.95)})
	add_child(zone)
	var cone := CylinderMesh.new()
	cone.top_radius = .20
	cone.bottom_radius = REACH*.96
	cone.height = 1.
	cone.cap_top = false
	cone.cap_bottom = false
	cone.radial_segments = 40
	cone.rings = 1
	shaft.mesh = cone
	ray.shader = preload("res://beam.gdshader")
	ray.set_shader_parameter("tint",Vector3(.55,1.,.80))
	shaft.material_override = ray
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shaft)
	lamp.light_color = Color("a8ffe0")
	lamp.omni_range = 2.6
	add_child(lamp)
	clear()

func title() -> String:
	return "Saucer"

func clear() -> void:
	zone.hide()
	shaft.hide()
	lamp.hide()

func settle() -> void:
	out = 0.
	drift = Vector3.ZERO

func begin(_viewer: Vector3) -> void:
	made.emit("saucer_lift")

func strike_at(viewer: Vector3) -> void:
	caught = 0.
	drift = Vector3.ZERO
	spot = Vector3(lerpf(home.x,viewer.x,.6),0.,maxf(home.z+.9,viewer.z-2.4))
	zone.show()
	made.emit("saucer_light")

func attack(dt: float, viewer: Vector3, _height: float) -> void:
	var to := Vector3(viewer.x-spot.x,0.,viewer.z-spot.z)
	drift = drift.lerp(to.limit_length(.35)/.35*PACE,1.-exp(-dt*5.5))
	spot += drift*dt
	var inside := Vector2(viewer.x-spot.x,viewer.z-spot.z).length() < REACH
	caught = clampf(caught+(dt if inside else -dt*.7),0.,CATCH)
	zone.position = spot
	zone.timing(caught/CATCH,inside)
	if caught >= CATCH and not struck:
		made.emit("saucer_catch")
		if not hit():
			return
	if clock >= LONG or struck:
		hushed.emit()
		finish()

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "Its light will look for you   ·   Get going"
	return "!Out of the light!" if Vector2(viewer.x-spot.x,viewer.z-spot.z).length() < REACH else "Keep walking   ·   It is slower than you"

func bite() -> float:
	return .55 if act == Act.STRIKE else 0.

func gesture(dt: float, hot: float) -> void:
	out = nerves.ease_to("out",1. if act == Act.STRIKE else 0.,.40,dt)
	var bob := sin(age*1.7+number)
	var lift := .22*smoothstep(0.,.8,hot) if act == Act.WARN else 0.
	var rest := Vector3(home.x,(seat*bulk+.05*bob+lift)*size,home.z)
	body.position = rest.lerp(Vector3(spot.x,HIGH,spot.z-.30),out)
	# It leans into its way like a plate that somebody spins.
	var lean := drift*out*.11
	body.rotation = Vector3(lean.z-.18*flinch+.10*hot*(1.-out),heading*(1.-.5*out),-lean.x+.06*sin(age*1.1+number)+nerves.cock*.5)
	body.scale = Vector3(1.+.02*bob,1.-.03*bob,1.+.02*bob)*maxf(.001,born)*size*bulk
	parts.Upper.rotation = Vector3(-.05*nerves.jaw-.03*sin(age*1.3),0.,.04*sin(age*.9))
	parts.Lower.rotation = Vector3(.05+.42*nerves.jaw+.03*sin(age*1.4),0.,0.)
	shaft.visible = visible and act == Act.STRIKE and fallen == 0.
	lamp.visible = shaft.visible
	if shaft.visible:
		var a := body.position-Vector3(0.,.30,0.)*size
		var b := Vector3(spot.x,.04,spot.z)
		shaft.transform = Transform3D(Basis(Quaternion(Vector3.UP,(a-b).normalized()))*Basis.from_scale(Vector3(1.,a.distance_to(b),1.)),(a+b)*.5)
		ray.set_shader_parameter("power",smoothstep(0.,.25,clock)*(.85+.6*caught/CATCH))
		lamp.position = Vector3(spot.x,.9,spot.z)
		lamp.light_energy = 1.4*smoothstep(0.,.25,clock)

func fade(_t: float) -> void:
	clear()
