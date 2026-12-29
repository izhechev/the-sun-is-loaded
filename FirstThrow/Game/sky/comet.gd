extends "res://guest.gd"
# A comet. It leaves the room at the side and comes back in straight across, at the depth where you stand: one step forward or back.
# Then it comes from the other side, and then from the first one again.
const PASSES := 3
const LEAD := 1.12           # from the moment it is gone until it crosses for the first time
const GAP := 1.24            # and from one time to the next
const LOCK := .56            # so long before it comes the way stands still
const FLY := .92             # from one side to the other
const FAR := 6.6
const HALF := .52
const WALL := .74             # so far from its middle the walls stand, or you would look right through them
var lane := Lane.new()
var walls: Array[MeshInstance3D] = []
var veil := ShaderMaterial.new()
var deep := 5.75
var side := 1.               # where it comes from: 1 is right
var passed_ := 0
var called := 0

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(124+copy*20)
	cues = ["comet_off","comet_pass"]
	bulk = 1.10
	seat = 1.02
	girth = Vector3(.66,.62,.62)
	rise = .0
	tall = 1.05
	wind = .92
	cooling = 1.2

func _ready() -> void:
	build("sky/comet","comet",["Body","Jaw","Tail"],[["EyeL",.148,"fff06a","7ac8ff","123a9a"],["EyeR",.148,"fff06a","7ac8ff","123a9a"]],{"rim_tone":Vector3(.80,.95,1.)})
	add_child(lane)
	veil.shader = preload("res://corridor.gdshader")
	for i in 2:
		var wall := MeshInstance3D.new()
		var sheet := QuadMesh.new()
		sheet.size = Vector2(9.,2.9)
		wall.mesh = sheet
		wall.material_override = veil
		wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(wall)
		walls.append(wall)
	clear()

func title() -> String:
	return "Comet"

func clear() -> void:
	lane.hide()
	for wall in walls:
		wall.hide()

func begin(_viewer: Vector3) -> void:
	# It leaves on the side where it is, or on any if it stands in the middle.
	side = signf(home.x) if absf(home.x) > .3 else (1. if nerves.rng.randf() < .5 else -1.)
	made.emit("comet_off")

func strike_at(viewer: Vector3) -> void:
	passed_ = 0
	called = 0
	deep = viewer.z

# When it crosses, and from which side it comes then.
func due(i: int) -> float:
	return LEAD+i*GAP

func from(i: int) -> float:
	return side if i%2 == 0 else -side

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	if passed_ < PASSES:
		var left := due(passed_)-clock
		if left > LOCK:
			deep = clampf(viewer.z+pace.z*.25,4.6,9.3)
		if called <= passed_ and left < .34:
			called = passed_+1
			made.emit("comet_pass")
		lane.aim_at(Vector3(from(passed_)*4.5,0.,deep),Vector3(-from(passed_)*2.4,0.,deep),HALF-.02)
		var heat := clampf(1.-left/(LEAD if passed_ == 0 else GAP),0.,1.)
		lane.timing(heat)
		for i in 2:
			walls[i].position = Vector3(0.,1.50,deep+(WALL if i else -WALL))
			walls[i].show()
		veil.set_shader_parameter("locked",1. if left <= LOCK else 0.)
		veil.set_shader_parameter("progress",heat)
		veil.set_shader_parameter("way",-from(passed_))
		veil.set_shader_parameter("shown",smoothstep(LEAD if passed_ == 0 else GAP,(LEAD if passed_ == 0 else GAP)-.20,left))
		if left <= 0.:
			passed_ += 1
			if passed_ == PASSES:
				clear()
			if absf(viewer.z-deep) < HALF and height < 1.25 and not hit(true):
				return
	if clock >= due(PASSES-1)+FLY*.6 or struck and clock >= due(passed_-1)+FLY*.5:
		finish()

func warning() -> float:
	if act == Act.STRIKE and passed_ < PASSES:
		return clampf(1.-(due(passed_)-clock)/GAP,0.,1.)
	return super()

func crest() -> Vector3:
	return Vector3(from(passed_)*1.9,1.7,deep-2.2) if act == Act.STRIKE and passed_ < PASSES else super()

func radii() -> Vector3:
	return super() if absf(body.position.x) < 4.2 else Vector3.ZERO

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "It comes back in from the %s" % ("right" if side > 0. else "left")
	if passed_ >= PASSES:
		return ""
	var where := "right" if from(passed_) > 0. else "left"
	if absf(viewer.z-deep) < HALF+.04:
		return "!From the %s! %s!" % [where,"Step back" if viewer.z-4.55 < HALF+.35 or viewer.z > deep and viewer.z < 8.4 else "Step forward"]
	return "It comes from the %s   ·   Stay here" % where

func bite() -> float:
	return 1. if act == Act.STRIKE else 0.

func gesture(dt: float, hot: float) -> void:
	var bob := sin(age*1.4+number)
	var rest := Vector3(home.x,(seat*bulk+.06*bob)*size,home.z)
	var look := heading
	var trail := .8
	var at := rest
	if act == Act.WARN:
		# It turns to the side and is off.
		var u := smoothstep(.30,1.,hot)
		at = rest.lerp(Vector3(side*FAR,1.6,home.z+.6),u*u)
		look = lerp_angle(heading,side*PI*.5,smoothstep(.05,.45,hot))
		trail = .8+.6*u
	elif act == Act.STRIKE:
		var i := mini(passed_,PASSES-1)
		if passed_ > 0 and clock < due(passed_-1)+FLY*.5:
			i = passed_-1
		var u := (clock-due(i))/FLY+.5
		at = Vector3(lerpf(from(i)*FAR,-from(i)*FAR,clampf(u,0.,1.)),1.18+.16*cos((u-.5)*PI),deep)
		look = -from(i)*PI*.5
		trail = 1.45
	elif act == Act.COOL:
		var last := -from(PASSES-1)
		var u := smoothstep(0.,.85,clock)
		at = Vector3(last*FAR,1.7,home.z).lerp(rest,u)
		look = lerp_angle(-last*PI*.5,heading,smoothstep(.45,1.,u))
		trail = 1.3-.5*u
	body.position = at
	body.rotation = Vector3(-.16*flinch,look,.06*bob+nerves.cock*.6)
	body.scale = Vector3.ONE*maxf(.001,born)*size*bulk
	parts.Jaw.rotation.x = .04+.62*nerves.jaw+.03*sin(age*1.5)
	parts.Tail.rotation = Vector3(.05*sin(age*2.1),.10*sin(age*1.6),.12*sin(age*1.1))
	parts.Tail.scale = Vector3(1.,1.,trail+.05*sin(age*9.))

func fade(_t: float) -> void:
	clear()
