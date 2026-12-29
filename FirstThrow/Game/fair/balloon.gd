extends "res://guest.gd"
# A dog twisted out of a balloon. It lets go of its knot, whizzes around the room and stops somewhere at your side. From there it bites:
# find it, and step out of the line it draws through you.
const FILL := .55
const WHIZ := 1.15
const AIM := .72
const BITE := .26
const HALF := .52
const AFAR := 5.4
var lane := Lane.new()
var side := 1.
var turns := 1.
var post := Vector3.ZERO     # where it stops, and the line from there
var line := Vector3.BACK
var at := Vector3.ZERO
var back_from := Vector3.ZERO
var air := 1.                # how full it is
var aloft := false
var facing_ := 0.

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(86+copy*20)
	cues = ["balloon_whiz"]
	bulk = 1.02
	seat = .92
	girth = Vector3(.50,.70,.50)
	rise = .22
	tall = 1.50
	wind = FILL+WHIZ+AIM
	cooling = 1.9
	pause = .9

func _ready() -> void:
	build("fair/balloon","balloon",["Body","Head","Jaw","LegFR","LegFL","LegBR","LegBL","Tail"],[["EyeL",.120,"ffe03a","7a2ad8","30086a"],["EyeR",.120,"ffe03a","7a2ad8","30086a"]],{"rim_tone":Vector3(1.,.70,1.),"rough":.14})
	add_child(lane)

func title() -> String:
	return "Balloon"

func enter(place: Vector3, living: bool, single := true) -> void:
	super(place,living,single)
	# Behind the others it floats.
	aloft = place.y > 2.2
	if aloft:
		home.y = place.y-seat*size
	at = rest_at()
	body.position = at

func rest_at() -> Vector3:
	return Vector3(home.x,home.y+(seat*bulk+(.05 if not aloft else .10)*sin(age*1.2+number))*size,home.z)

func clear() -> void:
	lane.hide()

func settle() -> void:
	air = 1.
	side = 1. if number%2 == 0 else -1.

func begin(viewer: Vector3) -> void:
	made.emit("balloon_fill")
	side = 1. if nerves.rng.randf() < .5 else -1.
	turns = 1.5 if nerves.rng.randf() < .5 else 2.5
	find_post(viewer)

# At your side and a little in front of you, so you can see it when you look around.
func find_post(viewer: Vector3) -> void:
	post = Vector3(side*1.75,1.15,maxf(viewer.z-3.5,home.z+.7))
	line = Vector3(viewer.x-post.x,0.,viewer.z-post.z).normalized()

func warn(dt: float, viewer: Vector3, _height: float) -> void:
	var t := clock-FILL
	if t < 0.:
		return
	if t < WHIZ:
		if t-dt < 0.:
			made.emit("balloon_whiz")
		find_post(viewer)
		return
	if t-dt < WHIZ:
		hushed.emit()
		made.emit("balloon_squeak")
	if t < WHIZ+AIM*.35:
		line = Vector3(viewer.x-post.x,0.,viewer.z-post.z).normalized()
	lane.aim_at(Vector3(post.x,0.,post.z),Vector3(post.x,0.,post.z)+line*(AFAR-2.1),HALF-.02)
	lane.timing((t-WHIZ)/AIM)

# It only tells you when it has stopped.
func warning() -> float:
	return clampf((clock-FILL-WHIZ)/AIM,.02,1.) if act == Act.WARN and clock > FILL+WHIZ else -1.

func strike_at(_viewer: Vector3) -> void:
	made.emit("balloon_zoom")

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	var gap := Vector3(viewer.x-post.x,0.,viewer.z-post.z)
	var along := gap.dot(line)
	if lane.visible and clock >= BITE*along/AFAR:
		lane.hide()
		if (gap-line*along).length() < HALF and height < 1.15 and not hit(true):
			return
	if clock >= BITE:
		back_from = body.position
		finish()

func advice(_viewer: Vector3) -> String:
	if act == Act.WARN:
		if clock < FILL+WHIZ:
			return "Where is it going to stop?"
		return "!From the "+("right" if side > 0. else "left")+"! Out of its line!"
	return ""

func bite() -> float:
	return 1. if act == Act.STRIKE else 0.

# Round and round, and never twice the same way.
func whiz(t: float) -> Vector3:
	var a := t*TAU*turns*side
	var start := rest_at()
	var loop := Vector3(2.3*sin(a)+.5*sin(a*2.3),1.75+.75*sin(a*1.7+1.),3.2-2.3*cos(a)+.4*sin(a*3.1))
	return start.lerp(loop,smoothstep(0.,.18,t)).lerp(post,smoothstep(.78,1.,t))

func gesture(dt: float, hot: float) -> void:
	var goal := rest_at()
	var before := body.position
	var full := 1.
	var flat := 0.
	var face_ := heading
	var tilt := 0.
	match act:
		Act.WARN:
			var t := (clock-FILL)/WHIZ
			if t < 0.:
				full = 1.+.28*smoothstep(0.,1.,clock/FILL)
				goal.y += .10*clock/FILL
				body.position = goal
			elif t < 1.:
				full = 1.28-.14*t
				body.position = whiz(t)
				var way := body.position-before
				if way.length() > .001:
					face_ = atan2(way.x,way.z)
					tilt = age*9.
			else:
				full = 1.14
				body.position = post+Vector3(.02*sin(age*31.),.03*sin(age*3.),0.)-line*.25*smoothstep(0.,1.,(t-1.)*WHIZ/AIM)
				face_ = atan2(line.x,line.z)
		Act.STRIKE:
			full = 1.05
			body.position = post+line*AFAR*clampf(clock/BITE,0.,1.)
			face_ = atan2(line.x,line.z)
		Act.COOL:
			# Empty. It sails back like a leaf and has to be blown up again.
			var t := clampf(clock/.75,0.,1.)
			body.position = back_from.lerp(goal,smoothstep(0.,1.,t))+Vector3.UP*1.4*sin(PI*t)
			flat = smoothstep(0.,.25,clock)*(1.-smoothstep(1.35,1.9,clock))
			tilt = 2.2*sin(clock*5.)*(1.-t)
		_:
			body.position = goal
	air = nerves.ease_to("air",full,.10,dt)
	flat = nerves.ease_to("flat",flat,.12,dt)
	facing_ = lerp_angle(facing_,face_,1.-exp(-dt*14.)) if busy() else lerp_angle(facing_,heading,1.-exp(-dt*5.))
	body.scale = Vector3(air*(1.+.05*flat),air*(1.-.52*flat),air)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(-.15*flinch,facing_,tilt if act != Act.WARN or clock < FILL or clock > FILL+WHIZ else .5*sin(tilt))
	if act != Act.WARN and act != Act.STRIKE:
		body.position.y -= .20*flat*size
	parts.Head.rotation = Vector3(.06+.55*flat+.05*sin(age*1.2),.12*sin(age*.7)*float(not busy()),nerves.cock*.9)
	parts.Jaw.rotation.x = .04+.55*nerves.jaw+.03*sin(age*1.5)
	parts.Tail.rotation = Vector3(0.,0.,.5*sin(age*(2.2+7.*hot)))
	var trot := sin(age*1.4+number)*.10
	for name in ["LegFR","LegBL"]:
		parts[name].rotation = Vector3(trot+.9*flat-.6*float(busy() and clock > FILL),0.,.35*flat)
	for name in ["LegFL","LegBR"]:
		parts[name].rotation = Vector3(-trot+.9*flat-.6*float(busy() and clock > FILL),0.,-.35*flat)

# It does not turn over. It bursts.
func perish(t: float) -> void:
	clear()
	body.scale = Vector3.ONE*(size*bulk*(1.+.9*smoothstep(0.,.10,t)) if t < .12 else .001)
	scatter(t)
