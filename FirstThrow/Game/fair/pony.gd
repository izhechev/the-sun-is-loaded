extends "res://guest.gd"
# A horse that has left the carousel and still runs its rounds. Either it goes down one side and comes back on the other, and then through the middle,
# or the other way around. The floor shows where it is going to run: stand where it doesn't.
const SPEED := 9.5
const FAR := 10.4
const BEND := .16
const REST := .34        # before it runs a third time
const SIDEWAYS := 1.10
const INNER := .58       # the middle is this wide to both sides
const LEAP := .62
var lanes: Array[Lane] = [Lane.new(),Lane.new(),Lane.new()]   # left, middle, right
var route: Array = []    # three runs: which lane, in this order. Every second one comes back toward it
var run := 0
var side := 1.
var stride := 0.
var up := 0.
var from := Vector3.ZERO
var yaw := .95

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(85+copy*20)
	cues = ["pony_gallop","pony_neigh"]
	bulk = .98
	seat = .84
	girth = Vector3(.50,.62,.60)
	rise = .32
	tall = 1.62
	wind = 1.20
	cooling = .8

func _ready() -> void:
	build("fair/pony","pony",["Body","Head","Jaw","FrontL","FrontR","BackL","BackR","Pole"],[["EyeL",.092,"ff4a6a","e8c89a","6a3a2a"],["EyeR",.092,"ff4a6a","e8c89a","6a3a2a"]],{"rim_tone":Vector3(1.,.90,.70)})
	for lane in lanes:
		add_child(lane)

func title() -> String:
	return "Horse"

func clear() -> void:
	for lane in lanes:
		lane.hide()

func settle() -> void:
	side = 1. if number%2 == 0 else -1.
	yaw = .95*side
	run = 0

func begin(viewer: Vector3) -> void:
	made.emit("pony_neigh")
	# It begins where you are.
	side = 1. if nerves.rng.randf() < .5 else -1.
	var one := int(side)+1
	route = [one,2-one,1] if absf(viewer.x) > INNER else [1,one,2-one]
	run = 0

func outside_first() -> bool:
	return route[2] == 1

func warn(_dt: float, _viewer: Vector3, _height: float) -> void:
	for k in 2 if outside_first() else 1:
		light(route[k],clock/wind)

func light(k: int, much: float) -> void:
	var x := (k-1)*SIDEWAYS
	lanes[k].aim_at(Vector3(x,0.,home.z+.4),Vector3(x,0.,8.4),INNER if k == 1 else .52)
	lanes[k].timing(minf(1.,much))

# When its run number `n` begins, counted from the start of the attack.
func leg() -> float:
	return (FAR-home.z)/SPEED

func starts(n: int) -> float:
	return [0.,leg()+BEND,2.*leg()+BEND+REST][n]

func strike_at(_viewer: Vector3) -> void:
	made.emit("pony_gallop")
	stride = 0.

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	for n in 3:
		var t := clock-starts(n)
		var gap := viewer.z-home.z if n != 1 else FAR-viewer.z
		var pass_ := starts(n)+gap/SPEED
		if run == n and clock >= pass_:
			run += 1
			lanes[route[n]].hide()
			if n == 2:
				pass
			elif n == (1 if outside_first() else 0):
				# Now the rest of the floor lights up.
				for k in range(n+1,3):
					light(route[k],0.)
			var caught: bool = absf(viewer.x) < INNER if route[n] == 1 else viewer.x*(route[n]-1) >= INNER
			if caught and height < 1.3 and not hit(true):
				return
		if n == 2 and t >= 0. and t-_dt < 0.:
			made.emit("pony_gallop")
	if run > (1 if outside_first() else 0):
		for k in range(run,3):
			var since := clock-starts(1 if outside_first() else 0)-.5
			light(route[k],since/maxf(.1,starts(k)-starts(1 if outside_first() else 0)))
	if clock >= starts(2)+leg()+LEAP:
		finish()

func advice(viewer: Vector3) -> String:
	if run > 2:
		return "It leaps back"
	var danger := range(run,3).filter(func(n: int) -> bool: return lanes[route[n]].visible)
	for n in danger:
		if absf(viewer.x) < INNER if route[n] == 1 else viewer.x*(route[n]-1) >= INNER:
			return "!To the side!" if route[n] == 1 else "!Into the middle!"
	return "Stay here"

func bite() -> float:
	return .7 if act == Act.STRIKE else 0.

func gesture(dt: float, hot: float) -> void:
	var at := Vector3(home.x,0.,home.z)
	var goal := .95*side
	var tilt := 0.
	var ride := .10*sin(age*1.6+number)
	var going := act == Act.STRIKE
	if going:
		stride += dt*15.
		ride = .16*absf(sin(stride*.5))
		var l := leg()
		if clock < starts(2):
			var one: float = (route[0]-1)*SIDEWAYS
			var two: float = (route[1]-1)*SIDEWAYS
			if clock < l:
				at = Vector3(lerpf(home.x,one,smoothstep(0.,.35,clock)),0.,home.z+SPEED*clock)
				goal = .22*signf(one-home.x)*(1.-smoothstep(.1,.4,clock))
			elif clock < starts(1):
				var u := (clock-l)/BEND
				at = Vector3(lerpf(one,two,smoothstep(0.,1.,u)),0.,FAR+.5*sin(PI*u))
				goal = lerpf(0.,PI*(1. if two > one else -1.),u)
			else:
				var t := minf(1.,(clock-starts(1))/l)
				at = Vector3(lerpf(two,home.x,smoothstep(.70,1.,t)),0.,lerpf(FAR,home.z,t))
				goal = PI*(1. if two > one else -1.)*(1.-smoothstep(.90,1.,t))
		else:
			var x: float = (route[2]-1)*SIDEWAYS
			var t := clock-starts(2)
			if t < l:
				at = Vector3(lerpf(home.x,x,smoothstep(0.,.35,t)),0.,home.z+SPEED*t)
				goal = 0.
			else:
				# Over your head and back to its place.
				var u := clampf((t-l)/LEAP,0.,1.)
				at = Vector3(lerpf(x,home.x,u),0.,lerpf(FAR,home.z,u))
				ride = 3.3*4.*u*(1.-u)
				goal = PI*(1.-smoothstep(.55,1.,u))
				tilt = -.5*sin(TAU*u)
		yaw = goal
	else:
		if act == Act.WARN:
			# It scrapes the floor and lowers its head.
			goal = lerpf(.95*side,0.,smoothstep(.3,1.,hot))
			tilt = .10*hot
			stride += dt*7.*hot
		yaw = lerp_angle(yaw,goal,1.-exp(-dt*7.))
	up = ride if going else nerves.ease_to("ride",ride+.06*hot,.12,dt)
	body.position = Vector3(at.x,(seat*bulk+up)*size,at.z)
	body.scale = Vector3.ONE*maxf(.001,born)*size*bulk
	body.rotation = Vector3(tilt-.12*flinch+(.10*sin(stride*.5) if going else 0.),yaw,.03*sin(age*.8))
	var look := wrapf(atan2(prey.x-at.x,prey.z-at.z)-yaw,-PI,PI)
	parts.Head.scale = Vector3.ONE*1.22
	parts.Head.rotation = Vector3(.10+.30*hot*float(act == Act.WARN)-.20*flinch,clampf(look,-1.15,1.15),nerves.cock*.8)
	parts.Jaw.rotation.x = .05+.42*nerves.jaw+.04*sin(age*1.4)
	var swing := .75*sin(stride) if going else .10*sin(age*1.6+number)
	parts.FrontL.rotation.x = swing-.10
	parts.FrontR.rotation.x = (.75*sin(stride+.7) if going else -swing)-.10-(.55*maxf(0.,sin(stride)) if act == Act.WARN else 0.)
	parts.BackL.rotation.x = -swing*.9
	parts.BackR.rotation.x = -(.75*sin(stride+.7) if going else -swing)*.9
	# The pole stays with it, and always upright.
	parts.Pole.rotation.x = -body.rotation.x

func fade(_t: float) -> void:
	pass
