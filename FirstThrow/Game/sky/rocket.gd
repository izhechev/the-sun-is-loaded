extends "res://guest.gd"
# A rocket. Three, two, one, and it shoots down its lane, right through you. Then it turns around somewhere behind you and comes back on another one.
const COUNT := .47           # from one number to the next
const FLY := .42             # so long it takes from one end of the room to the other
const AWAY := 1.28           # and so long it is gone
const LOCK := .50            # so long before it comes the lane stands still
const HALF := .52
const BEYOND := 12.5         # where it turns around
var lane := Lane.new()
var spot := 0.               # where the lane crosses the depth you stand at
var deep := 5.75
var said := 0
var passed_ := 0             # how often it has flown past you
var called := false
var aim := 0.                # 0 upright, 1 flat, with its nose first

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(123+copy*20)
	cues = ["rocket_go","rocket_back"]
	bulk = .92
	seat = 1.10
	girth = Vector3(.50,.98,.46)
	rise = .10
	tall = 1.45
	wind = COUNT*3.+.12
	cooling = 1.25

func _ready() -> void:
	build("sky/rocket","rocket",["Body","Jaw","Flame"],[["EyeL",.130,"ffd23a","a8b8f4","2a2a6a"],["EyeR",.130,"ffd23a","a8b8f4","2a2a6a"]],{"rim_tone":Vector3(1.,.90,.85)})
	add_child(lane)

func title() -> String:
	return "Rocket"

func clear() -> void:
	lane.hide()

func settle() -> void:
	aim = 0.
	passed_ = 0

func begin(_viewer: Vector3) -> void:
	said = 0
	passed_ = 0
	called = false

# Where its lane is at this depth.
func across(z: float) -> float:
	return home.x+(spot-home.x)*(z-home.z)/(deep-home.z)

func mark(viewer: Vector3, left: float, whole: float) -> void:
	if left > LOCK:
		deep = viewer.z
		spot = ahead(viewer,left*.75)
	if passed_ == 0:
		lane.aim_at(Vector3(home.x,0.,home.z+.3),Vector3(spot,0.,deep),HALF-.02)
	else:
		# From behind you to where it belongs.
		lane.aim_at(Vector3(across(9.6),0.,9.6),Vector3(across(2.4),0.,2.4),HALF-.02)
	lane.timing(clampf(1.-left/whole,0.,1.))

func warn(_dt: float, viewer: Vector3, _height: float) -> void:
	if said < 3 and clock >= said*COUNT:
		said += 1
		made.emit("rocket_count_%d" % (4-said))
	mark(viewer,wind-clock+FLY*.4,wind)

func strike_at(_viewer: Vector3) -> void:
	made.emit("rocket_go")

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	var due := FLY*.42 if passed_ == 0 else FLY+AWAY+FLY*.58
	if passed_ == 1 and clock > FLY and clock < due:
		if not called:
			called = true
			made.emit("rocket_back")
		mark(viewer,due-clock,AWAY)
	if passed_ < 2 and clock >= due:
		passed_ += 1
		lane.hide()
		if absf(viewer.x-across(viewer.z)) < HALF and height < 1.25 and not hit(true):
			return
	if clock >= FLY*2.+AWAY:
		finish()

func warning() -> float:
	if act == Act.STRIKE and passed_ == 1 and clock > FLY:
		return clampf((clock-FLY)/AWAY,0.,1.)
	return super()

func crest() -> Vector3:
	return Vector3(across(3.),1.5,3.) if act == Act.STRIKE and passed_ == 1 else super()

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "%s   ·   %s" % [["Three","Three","Two","One"][said],"Off its lane!" if absf(viewer.x-across(viewer.z)) < HALF else "Stay off its lane"]
	if passed_ == 1 and clock > FLY*.8:
		return "!It is coming back! Off the strip!" if absf(viewer.x-across(viewer.z)) < HALF else "It is coming back, from behind"
	return ""

func bite() -> float:
	return 1. if act == Act.STRIKE else 0.

# The middle of it, so far on its way: 0 at home, 1 behind you.
func way(u: float) -> Vector3:
	var z := lerpf(home.z,BEYOND,u)
	return Vector3(across(z),lerpf(seat*bulk*size,1.32,smoothstep(0.,.25,u)),z)

func gesture(dt: float, hot: float) -> void:
	var bob := sin(age*1.8+number)
	var rest := Vector3(home.x,(seat*bulk+.05*bob)*size,home.z)
	var fire := .55+.10*sin(age*17.)
	var course := Vector3(across(home.z+1.)-home.x,0.,1.).normalized()
	aim = nerves.ease_to("aim",1. if act == Act.STRIKE and clock < FLY*2.+AWAY-.05 else .34*smoothstep(.2,1.,hot),.10,dt)
	body.position = rest
	if act == Act.WARN:
		body.position += Vector3(.012*sin(age*47.),0.,-.22*hot)*size
		fire = .6+1.0*hot
	elif act == Act.STRIKE:
		fire = 1.9+.2*sin(age*31.)
		if clock < FLY:
			body.position = way(pow(clock/FLY,1.6))
		elif clock < FLY+AWAY:
			body.position = Vector3(0.,-9.,30.)
		else:
			body.position = way(1.-smoothstep(0.,1.,(clock-FLY-AWAY)/FLY))
			course = -course
	# Its nose goes first, and it stands up again at home.
	var tilt := Quaternion(Vector3.UP,Vector3.UP.slerp(course,clampf(aim,0.,.995)))
	body.basis = Basis(tilt)*Basis.from_euler(Vector3(-.16*flinch,heading*.8*(1.-aim),.05*bob*(1.-aim)+nerves.cock*.5))
	body.scale = Vector3.ONE*maxf(.001,born)*size*bulk
	parts.Jaw.rotation.x = .03+.60*nerves.jaw+.03*sin(age*1.6)
	parts.Flame.scale = Vector3(.85+.15*fire,fire,.85+.15*fire)

func fade(_t: float) -> void:
	clear()
