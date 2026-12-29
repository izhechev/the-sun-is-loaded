extends "res://guest.gd"
# A star. It lies down on its back, light shoots out of its five points and across the floor, and then it begins to turn: jump over every ray.
# After three of them it changes its mind and turns the other way.
const RAYS := 5
const TURN := 1.04           # how fast it turns, in radians per second: that is a ray every 1.2 seconds
const START := .5            # how long it takes until it is that fast
const CHANGE := 3.62         # when it changes its mind
const BACK := .8             # and how long that takes
const LONG := 6.35
const LOW := .36
const HALF := .19            # half as wide as a ray
const REACH := 12.
var rays: Array[MeshInstance3D] = []
var glows: Array[MeshInstance3D] = []
var beams := StandardMaterial3D.new()
var haze := StandardMaterial3D.new()
var first := 0.              # where the first ray points when it begins, seen from above: 0 is toward you
var side := 1.
var lie := 0.
var sparks: Array[MeshInstance3D] = []

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(127+copy*20)
	cues = ["star_spin"]
	bulk = .98
	seat = 1.04
	girth = Vector3(.78,.78,.42)
	rise = .02
	tall = 1.32
	wind = 1.25
	cooling = 1.1

func _ready() -> void:
	build("sky/star","star",["Body","Jaw"],[["EyeL",.145,"5ae8ff","ffd23e","6a1a0a"],["EyeR",.145,"5ae8ff","ffd23e","6a1a0a"]],{"rim_tone":Vector3(1.,.92,.70),"rough":.34})
	var bar := CapsuleMesh.new()
	bar.radius = .050
	bar.height = 1.
	bar.radial_segments = 12
	bar.rings = 3
	beams.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beams.albedo_color = Color(1.7,1.45,.75)
	var fat: CapsuleMesh = bar.duplicate()
	fat.radius = .115
	haze.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	haze.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	haze.albedo_color = Color(1.25,.48,.05,.55)
	beams.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i in RAYS:
		var it := MeshInstance3D.new()
		it.mesh = bar
		it.material_override = beams
		it.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(it)
		rays.append(it)
		var glow := MeshInstance3D.new()
		glow.mesh = fat
		glow.material_override = haze
		glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(glow)
		glows.append(glow)
	for i in RAYS:
		sparks.append(dot(.16,Decor.finish("Glow",{"power":2.0,"tint":Vector3(1.3,1.05,.40)})))
	clear()

func title() -> String:
	return "Star"

func runner() -> String:
	return "Ray"

func clear() -> void:
	for it in rays+glows+sparks:
		it.hide()

func settle() -> void:
	lie = 0.

func begin(viewer: Vector3) -> void:
	side = 1. if nerves.rng.randf() < .5 else -1.
	aim(viewer)
	made.emit("star_lie")

# You stand in the middle between two rays.
func aim(viewer: Vector3) -> void:
	first = seen(viewer)+TAU/RAYS*.5

func seen(viewer: Vector3) -> float:
	return atan2(viewer.x-home.x,viewer.z-home.z)

func warn(_dt: float, viewer: Vector3, _height: float) -> void:
	if clock < wind-.35:
		aim(viewer)

func strike_at(_viewer: Vector3) -> void:
	made.emit("star_spin")

# How far it has turned after so long.
func turned(t: float) -> float:
	if t < 0.:
		return 0.
	var a := t*t/(2.*START) if t < START else START*.5+minf(t,CHANGE)-START
	if t > CHANGE:
		var s := minf(t-CHANGE,BACK)
		a += s-s*s/BACK
	if t > CHANGE+BACK:
		a -= t-CHANGE-BACK
	return a*TURN*side

func ray(i: int, t: float) -> float:
	return first+turned(t)+TAU*i/RAYS

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	if height < LOW and not struck and clock > .12:
		var far := Vector2(viewer.x-home.x,viewer.z-home.z).length()
		var here := seen(viewer)
		for i in RAYS:
			if absf(wrapf(ray(i,clock)-here,-PI,PI))*far < HALF:
				made.emit("star_burn")
				if not hit():
					return
				break
	if clock >= LONG:
		hushed.emit()
		finish()

# When the next ray is where you stand.
func wave_eta(viewer: Vector3) -> float:
	if act != Act.STRIKE:
		return -1.
	var here := seen(viewer)
	var before := wrapf((turned(clock)+first-here)*RAYS,-PI,PI)
	var t := 0.
	while t < 1.7 and clock+t < LONG:
		t += .05
		var now := wrapf((turned(clock+t)+first-here)*RAYS,-PI,PI)
		if signf(now) != signf(before) and absf(now-before) < 2.:
			return t-.05+.05*absf(before)/maxf(.0001,absf(now-before))
		before = now
	return -1.

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "Jump over every ray"
	if clock > CHANGE-.1 and clock < CHANGE+BACK*.8:
		return "!Now the other way around!"
	var eta := wave_eta(viewer)
	return "" if eta < 0. else ("!Jump now!" if eta < .42 else "Get ready to jump")

func bite() -> float:
	return 1. if act == Act.STRIKE and clock < .6 else 0.

func gesture(dt: float, hot: float) -> void:
	lie = nerves.ease_to("lie",1. if act == Act.STRIKE or act == Act.WARN and clock > .30 else 0.,.16,dt)
	var bob := sin(age*1.5+number)
	var whirl := first+turned(clock)-PI if act in [Act.WARN,Act.STRIKE] else 0.
	body.position = Vector3(home.x,lerpf((seat*bulk+.05*bob)*size,(.46+.03*sin(age*7.))*size,lie),home.z)
	body.scale = Vector3.ONE*(1.+.02*bob+.05*lie*sin(age*9.)*float(act == Act.STRIKE))*maxf(.001,born)*size*bulk
	# Its face looks up at you while it lies there.
	var stand := Basis.from_euler(Vector3(-.16*flinch,heading*.85,.10*sin(age*.8+number)+nerves.cock*.8))
	var flat := Basis(Vector3.RIGHT,-1.18)*Basis(Vector3.BACK,-whirl)
	body.basis = stand.slerp(flat.orthonormalized(),clampf(lie,0.,1.)).scaled(body.scale)
	parts.Jaw.rotation.x = .03+.55*nerves.jaw+.03*sin(age*1.5)
	var t := clock if act == Act.STRIKE else 0.
	var on := smoothstep(.55,1.,hot) if act == Act.WARN else (1.-smoothstep(LONG-.25,LONG,clock) if act == Act.STRIKE else 0.)
	for i in RAYS:
		var it := rays[i]
		it.visible = visible and on > .02 and fallen == 0.
		sparks[i].visible = it.visible
		glows[i].visible = it.visible
		if it.visible:
			var a := ray(i,t)
			var way := Vector3(sin(a),0.,cos(a))
			var long := REACH*(.12+.88*on if act == Act.STRIKE else .10+.35*on)
			var thick := (1. if act == Act.STRIKE else .45)*(1.+.12*sin(age*31.+i))
			it.transform = Transform3D(Basis(Quaternion(Vector3.UP,way)).scaled_local(Vector3(thick,long,thick)),Vector3(home.x,.17,home.z)+way*(.75*size+long*.5))
			glows[i].transform = it.transform
			sparks[i].position = Vector3(home.x,.17,home.z)+way*(.72*size+fposmod(age*7.+i*1.7,long))
			sparks[i].scale = Vector3.ONE*thick
	beams.albedo_color.a = .95 if act == Act.STRIKE else .5*on
	haze.albedo_color.a = .58 if act == Act.STRIKE else .3*on

func fade(_t: float) -> void:
	clear()
