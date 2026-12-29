extends "res://guest.gd"
# A mirror out of the hall of mirrors. As long as it shines at you, left is right and right is left. It shoots at you and at your reflection:
# keep a clear head and get out of both lanes.
const STILL := .55
const BURN := .42
const HALF := .46
const Beam := preload("res://decor.gd")
var lanes: Array[Lane] = [Lane.new(),Lane.new()]
var rays: Array[MeshInstance3D] = []
var ray := ShaderMaterial.new()
var glass := ShaderMaterial.new()
var spot := 0.
var twin := 0.
var lit := 0.

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(89+copy*20)
	cues = ["mirror_hum"]
	bulk = .96
	seat = .98
	girth = Vector3(.58,.82,.36)
	tall = 1.42
	wind = 2.0
	cooling = .9
	pause = 1.2
	glance = .6

func _ready() -> void:
	build("fair/mirror","mirror",["Frame"],[["EyeL",.112,"ff4aa0","c88a1a","6a3a0a"],["EyeR",.112,"ff4aa0","c88a1a","6a3a0a"]],{"rim_tone":Vector3(1.,.85,.50)})
	var pane := QuadMesh.new()
	pane.size = Vector2(1.02,1.42)
	var sheet := MeshInstance3D.new()
	sheet.mesh = pane
	glass.shader = preload("res://looking_glass.gdshader")
	sheet.material_override = glass
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(model.find_child("Glass",true,false) as Node3D).add_child(sheet)
	sheet.position.z = .022
	for lane in lanes:
		add_child(lane)
	var rod := CylinderMesh.new()
	rod.top_radius = 1.
	rod.bottom_radius = .55
	rod.height = 1.
	rod.radial_segments = 24
	rod.rings = 1
	ray.shader = preload("res://ray.gdshader")
	for i in 2:
		var beam := MeshInstance3D.new()
		beam.mesh = rod
		beam.material_override = ray
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beam.hide()
		add_child(beam)
		rays.append(beam)

func title() -> String:
	return "Mirror"

func twist() -> bool:
	return alive and act in [Act.WARN,Act.STRIKE]

func clear() -> void:
	for lane in lanes:
		lane.hide()

func settle() -> void:
	for beam in rays:
		beam.hide()
	lit = 0.

func leave() -> void:
	super()
	settle()

func begin(viewer: Vector3) -> void:
	made.emit("mirror_hum")
	spot = viewer.x

func warn(dt: float, viewer: Vector3, _height: float) -> void:
	if clock < wind-STILL:
		spot = lerpf(spot,ahead(viewer,.30),1.-exp(-dt*9.))
		# Your reflection stands on the other side. If you are in the middle, it steps beside you.
		var other := -spot if absf(spot) > .52 else spot+(1.05 if spot <= 0. else -1.05)
		twin = lerpf(twin,other,1.-exp(-dt*9.))
	for i in 2:
		var x := spot if i == 0 else twin
		lanes[i].aim_at(Vector3(home.x,0.,home.z+.5),Vector3(x,0.,viewer.z),HALF-.02)
		lanes[i].timing(clock/wind)

func strike_at(_viewer: Vector3) -> void:
	made.emit("mirror_beam")

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	if clock < BURN and (absf(viewer.x-spot) < HALF or absf(viewer.x-twin) < HALF) and height < 1.4 and not struck:
		if not hit():
			return
	if clock > .10:
		for lane in lanes:
			lane.hide()
	if clock >= BURN+.12:
		finish()

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "!Left is right! Out of both lanes!" if absf(viewer.x-spot) < HALF or absf(viewer.x-twin) < HALF else "Left is right   ·   Stay between the lanes"
	return ""

func gesture(dt: float, hot: float) -> void:
	var sway := sin(age*.95+number)
	lit = nerves.ease_to("lit",hot if act == Act.WARN else (1. if act == Act.STRIKE else 0.),.12,dt)
	body.position = Vector3(home.x,(seat*bulk+.02*absf(sin(age*1.9)))*size,home.z)
	body.scale = Vector3(1.+.03*lit*sin(age*24.),1.,1.)*maxf(.001,born)*size*bulk
	# It waddles from one paw to the other.
	body.rotation = Vector3(-.10*flinch-.05*lit,heading,.05*sway+nerves.cock*.6*(1.-lit))
	glass.set_shader_parameter("you",Vector2(-prey.x/SIDE,clampf((9.4-prey.z)/4.8,0.,1.)))
	glass.set_shader_parameter("charge",lit)
	glass.set_shader_parameter("hit",flare())
	for i in 2:
		var beam := rays[i]
		var t := clock/BURN
		beam.visible = act == Act.STRIKE and t < 1. and alive
		if beam.visible:
			var from := body.position+Vector3(0,-.05,.10)*size
			var to := Vector3(spot if i == 0 else twin,.95,prey.z+2.2)
			var way := to-from
			var fat := .40*(1.-smoothstep(.55,1.,t))*smoothstep(0.,.10,t)
			var up := way.normalized()
			var x := up.cross(Vector3.UP).normalized()
			beam.transform = Transform3D(Basis(x*fat,way,x.cross(up)*fat),(from+to)*.5)

func fade(_t: float) -> void:
	for beam in rays:
		beam.hide()
