extends "res://guest.gd"
# A little planet. It lets go of its ring, and the ring slides over the floor and around you: jump in, and jump out again.
# Then it comes back from behind, and you do it once more.
const PACE := 2.95
const WIDE := 1.30           # from its middle to the middle of its band, once it is big
const BAND := .27            # and half as wide as the band
const LOW := .36
const WAIT := .50            # how long it stops behind you
const PAST := 2.0            # and how far behind you
var ring: Node3D
var middle := Vector3.ZERO
var course := Vector3(0,0,1)
var turning := 0.            # since it stopped behind you, or below zero before
var coming := false
var long := 0.               # how far it has to go home
var whirl := 0.

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(125+copy*20)
	cues = ["ringo_spin","ringo_slide"]
	bulk = 1.0
	seat = .98
	girth = Vector3(.66,.62,.62)
	rise = .0
	tall = 1.08
	wind = 1.05
	cooling = 1.1

func _ready() -> void:
	build("sky/ringo","ringo",["Body","Jaw"],[["EyeL",.150,"8af0ff","ffb8a0","5a0a4a"],["EyeR",.150,"8af0ff","ffb8a0","5a0a4a"]],{"rim_tone":Vector3(1.,.85,.90)})
	ring = model.find_child("Ring",true,false)
	ring.reparent(self,false)

func title() -> String:
	return "Ringo"

func common() -> bool:
	return false

func runner() -> String:
	return "Ring"

func clear() -> void:
	turning = -1.
	coming = false

func settle() -> void:
	clear()
	whirl = 0.
	if ring:
		ring.visible = true

func leave() -> void:
	super()
	ring.hide()

func begin(_viewer: Vector3) -> void:
	made.emit("ringo_spin")

func strike_at(viewer: Vector3) -> void:
	middle = Vector3(home.x,0.,home.z)
	var goal := Vector3(ahead(viewer,.6)*.8,0.,viewer.z)
	course = (goal-middle).normalized()
	turning = -1.
	coming = false
	made.emit("ringo_slide")

func attack(dt: float, viewer: Vector3, height: float) -> void:
	if turning < 0. or coming:
		middle += course*PACE*dt*smoothstep(0.,.35,clock if not coming else turning)
	if not coming:
		if turning < 0. and middle.z > viewer.z+PAST:
			turning = 0.
		if turning >= 0.:
			turning += dt
			if turning >= WAIT:
				coming = true
				turning = 0.
				var back := Vector3(home.x,0.,home.z)-middle
				long = back.length()
				course = back/long
				made.emit("ringo_slide")
	else:
		turning += dt
	if absf(off(viewer)) < BAND and height < LOW and not struck and clock > .25:
		if not hit():
			return
	if coming and middle.z <= home.z+.25 or clock > 9.:
		hushed.emit()
		finish()

# How far you are from the middle of its band. Below zero you are inside.
func off(viewer: Vector3) -> float:
	return Vector2(viewer.x-middle.x,viewer.z-middle.z).length()-wide()

func wide() -> float:
	return lerpf(.98*size*bulk,WIDE,smoothstep(0.,.55,clock))

# When its band is where you stand the next time.
func wave_eta(viewer: Vector3) -> float:
	if act != Act.STRIKE:
		return -1.
	var here := Vector2(middle.x,middle.z)
	var you := Vector2(viewer.x,viewer.z)
	if turning < 0. or coming:
		var eta := meets(you-here,Vector2(course.x,course.z)*PACE)
		if eta >= 0.:
			return eta
		if coming:
			return -1.
	# It has to stop and turn around first.
	var stop := maxf(0.,(viewer.z+PAST-middle.z)/PACE) if turning < 0. else 0.
	var there := here+Vector2(course.x,course.z)*PACE*stop
	var back := (Vector2(home.x,home.z)-there).normalized()*PACE
	var then := meets(you-there,back)
	return -1. if then < 0. else then+stop+WAIT-maxf(0.,turning)+.12

# When a ring that goes this way touches a point that is so far from its middle. Below zero: never again.
func meets(to: Vector2, speed: Vector2) -> float:
	var a := speed.length_squared()
	var b := -2.*to.dot(speed)
	var c := to.length_squared()-WIDE*WIDE
	var d := b*b-4.*a*c
	if d < 0.:
		return -1.
	var root := sqrt(d)
	for t in [(-b-root)/(2.*a),(-b+root)/(2.*a)]:
		if t > -.04:
			return maxf(0.,t)
	return -1.

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "Jump into the ring, and out of it again"
	var eta := wave_eta(viewer)
	if eta < 0.:
		return ""
	if eta < .42:
		return "!Jump now!"
	return "It comes back from behind" if not coming and off(viewer) > 0. and middle.z > viewer.z else "Get ready to jump"

func bite() -> float:
	return .8 if act == Act.STRIKE and clock < .5 else 0.

func gesture(dt: float, hot: float) -> void:
	var bob := sin(age*1.3+number)
	var lean := smoothstep(0.,1.,hot) if act == Act.WARN else 0.
	var push := (1.-smoothstep(0.,.35,clock)) if act == Act.STRIKE else 0.
	whirl += dt*(.7+7.*lean+(6. if act == Act.STRIKE else 0.))
	body.position = Vector3(home.x,(seat*bulk+.05*bob+.12*lean-.10*push)*size,home.z)
	body.scale = Vector3(1.+.03*bob+.10*push,1.-.03*bob-.10*push,1.+.03*bob)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(-.18*lean+.28*push-.16*flinch,heading*.85,.06*bob+nerves.cock*.6)
	parts.Jaw.rotation.x = .04+.62*nerves.jaw+.03*sin(age*1.5)
	# Its ring hangs around it, tilted, until it lets go.
	var calm := Basis.from_euler(Vector3(.17+.05*sin(age*.8),0.,.20+.06*sin(age*.6)))*Basis(Vector3.UP,whirl)
	if act == Act.STRIKE:
		var low := smoothstep(0.,.35,clock)
		var big := wide()/1.
		ring.position = Vector3(middle.x,lerpf(body.position.y,.17,low),middle.z)
		ring.basis = calm.slerp(Basis(Vector3.UP,whirl),low).scaled(Vector3.ONE*big)
	else:
		var back := 1.-smoothstep(0.,.45,clock) if act == Act.COOL else 0.
		ring.position = body.position-Vector3.UP*(body.position.y-.17)*back
		ring.basis = calm.scaled(Vector3.ONE*maxf(.001,born)*size*bulk*(1.+.25*back))
	ring.visible = visible and fallen == 0.

func fade(t: float) -> void:
	ring.position = body.position
	ring.scale = Vector3.ONE*maxf(.001,(1.+1.6*t)*(1.-smoothstep(.25,.8,t)))*size*bulk
	ring.visible = t < .8
