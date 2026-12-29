extends "res://guest.gd"
# A fly agaric. It stamps its foot, and small mushrooms shoot out of the floor, one behind the other, in a line that grows toward you.
# The line turns with you, but it turns slowly: lead it to one side, and step to the other side when it is close.
const PACE := 3.0          # how fast the line grows
const TURN := 1.0         # and how fast it can turn, in radians per second
const STEP := .27          # from one mushroom to the next
const REACH := .45
const SPROUTS := 26
const STANDS := 1.5        # so long a mushroom stays
var sprouts: Array[Node3D] = []
var born_: Array[float] = []
var big: Array[float] = []
var tip := Vector3.ZERO
var course := 0.
var since := 0.
var next := 0
var stamps := 0

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(101+copy*20)
	bulk = 1.0
	seat = .74
	girth = Vector3(.64,.82,.52)
	rise = .06
	tall = 1.25
	wind = 1.0
	cooling = 1.0

func _ready() -> void:
	build("lower/shroom","shroom",["Body","Jaw","Cap"],[["EyeL",.120,"c8ff3a","ffd8a0","a03a2a"],["EyeR",.120,"c8ff3a","ffd8a0","a03a2a"]],{"rim_tone":Vector3(1.,.80,.75)})
	var mould: Node3D = model.find_child("Sprout",true,false)
	for i in SPROUTS:
		var it: Node3D = mould.duplicate()
		add_child(it)
		it.hide()
		sprouts.append(it)
		born_.append(-9.)
		big.append(1.)
	mould.hide()

func title() -> String:
	return "Shroom"

func settle() -> void:
	for i in SPROUTS:
		born_[i] = -9.
		sprouts[i].hide()

func leave() -> void:
	super()
	settle()

func begin(_viewer: Vector3) -> void:
	stamps = 0

func warn(_dt: float, _viewer: Vector3, _height: float) -> void:
	if clock >= .18+stamps*.42 and stamps < 2:
		stamps += 1
		made.emit("shroom_stamp")

func strike_at(viewer: Vector3) -> void:
	tip = Vector3(home.x,0.,home.z+.55)
	course = atan2(viewer.x-tip.x,viewer.z-tip.z)
	since = STEP

func attack(dt: float, viewer: Vector3, height: float) -> void:
	var to := atan2(viewer.x-tip.x,maxf(.02,viewer.z-tip.z))
	course += clampf(to-course,-TURN*dt,TURN*dt)
	tip += Vector3(sin(course),0.,cos(course))*PACE*dt
	since += PACE*dt
	if since >= STEP:
		since -= STEP
		plant(viewer)
	if Vector2(viewer.x-tip.x,viewer.z-tip.z).length() < REACH and height < .75:
		made.emit("shroom_burst")
		if not hit():
			return
	if tip.z > viewer.z+.45 or absf(tip.x) > 3.2 or clock > 4.:
		finish()

# The closer they get, the bigger they are, so that you can still see them right in front of you.
func plant(viewer: Vector3) -> void:
	var i := next%SPROUTS
	next += 1
	born_[i] = age
	big[i] = lerpf(1.0,2.15,smoothstep(4.2,1.0,viewer.z-tip.z))*nerves.rng.randf_range(.88,1.12)
	sprouts[i].position = Vector3(tip.x,0.,tip.z)
	sprouts[i].rotation = Vector3(nerves.rng.randf_range(-.16,.16),nerves.rng.randf()*TAU,nerves.rng.randf_range(-.16,.16))
	if next%2 == 0:
		made.emit("shroom_pop")

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "They will grow toward you   ·   Lead them to one side"
	return "!Now to the other side!" if viewer.z-tip.z < 2.2 else "!Lead them to one side!"

func bite() -> float:
	return .7 if act == Act.STRIKE and clock < .5 else 0.

func gesture(dt: float, hot: float) -> void:
	# It stamps with its whole weight, and the cap comes after.
	var beat := fposmod(clock-.18,.42)/.42 if act == Act.WARN and clock > .18 and clock < 1.02 else 1.
	var press := nerves.ease_to("press",(1.-beat)*.9,.05,dt)
	var bob := sin(age*1.6+number)
	body.position = Vector3(home.x,(seat*bulk+.02*bob+.10*sin(PI*beat)*float(beat < 1.))*size,home.z)
	body.scale = Vector3(1.+.10*press,1.-.14*press+.012*bob,1.+.10*press)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(.10*hot-.16*flinch,heading*.8,.05*sin(age*.8+number)+nerves.cock*.4)
	parts.Cap.rotation = Vector3(.05*sin(age*1.1)-.22*press-.20*flinch,.3*sin(age*.5),.07*sin(age*.9+1.)+nerves.cock)
	parts.Cap.position.y = .42+.07*press-.03*bob
	parts.Jaw.rotation.x = .05+.60*nerves.jaw+.03*sin(age*1.4)
	for i in SPROUTS:
		var t := age-born_[i]
		var it := sprouts[i]
		it.visible = visible and t >= 0. and t < STANDS
		if it.visible:
			var up := smoothstep(0.,.10,t)*(1.+.35*exp(-t*7.)*sin(t*30.))*(1.-smoothstep(STANDS-.35,STANDS,t))
			it.scale = Vector3(1.,maxf(.02,up),1.)*big[i]*size*maxf(.05,up)

func fade(t: float) -> void:
	for it in sprouts:
		it.scale *= .93
		if t > .5:
			it.hide()
