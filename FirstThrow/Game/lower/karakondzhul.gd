extends "res://guest.gd"
# A karakondzhul. He leaps over your head, lands behind you and wants to jump on your back. Turn around and hit him, and he falls over.
# Or step off the red strip: it runs right through you.
const CROUCH := .50
const LEAP := .62
const STILL := .56
const POUNCE := .36
const HALF := .52
var lane := Lane.new()
var spot := 0.
var there := Vector3.ZERO    # where he lands
var from := Vector3.ZERO
var landed := false
var down := 0.               # how much he has fallen over
var turn_ := 0.

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(104+copy*20)
	cues = ["kara_growl"]
	bulk = 1.0
	seat = .97
	girth = Vector3(.68,.78,.52)
	rise = .02
	tall = 1.12
	wind = CROUCH+LEAP+1.35
	cooling = 1.1

func _ready() -> void:
	build("lower/karakondzhul","karakondzhul",["Body","Jaw","ArmL","ArmR","LegL","LegR","Tail"],[["Eye",.192,"ffb02a","6a34d8","14062e"]],{"rim_tone":Vector3(.85,.70,1.),"rough":.55})
	add_child(lane)

func title() -> String:
	return "Karakondzhul"

func clear() -> void:
	lane.hide()

func settle() -> void:
	landed = false
	down = 0.
	turn_ = 0.

func behind() -> bool:
	return act == Act.WARN and clock > CROUCH+LEAP*.6

func begin(_viewer: Vector3) -> void:
	landed = false
	cooling = 1.1
	made.emit("kara_growl")

# You turned around and hit him.
func strike() -> void:
	super()
	if behind() and landed:
		hushed.emit()
		made.emit("kara_yelp")
		down = 1.
		cooling = 2.1
		finish()

func warn(dt: float, viewer: Vector3, _height: float) -> void:
	if clock < CROUCH:
		from = body.position
		there = Vector3(viewer.x,seat*bulk*size,minf(viewer.z+2.25,9.95))
		return
	if clock-dt < CROUCH:
		made.emit("kara_leap")
	if clock >= CROUCH+LEAP and not landed:
		landed = true
		made.emit("kara_land")
	if clock < wind-STILL:
		spot = lerpf(spot,ahead(viewer,wind-clock+POUNCE*.35),1.-exp(-dt*10.)) if landed else viewer.x
	if landed:
		# From behind you to the far end of the room.
		lane.aim_at(Vector3(there.x,0.,there.z),Vector3(spot+(spot-there.x)*.8,0.,.6+2.1),HALF-.02)
		lane.timing(clampf((clock-CROUCH-LEAP)/(wind-CROUCH-LEAP),0.,1.))

func strike_at(_viewer: Vector3) -> void:
	from = body.position
	made.emit("kara_pounce")

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	if lane.visible and clock >= POUNCE*.42:
		lane.hide()
		if absf(viewer.x-spot) < HALF and height < 1.25 and not hit(true):
			return
	if clock >= POUNCE+.30:
		finish()

func advice(viewer: Vector3) -> String:
	if act != Act.WARN:
		return ""
	if not landed:
		return "Watch out, he jumps"
	return "!Turn around and hit him, or off the strip!" if absf(viewer.x-spot) < HALF else "He is behind you   ·   Stay here"

func crest() -> Vector3:
	return Vector3(spot,1.5,2.6) if behind() else super()

func bite() -> float:
	return 1. if act == Act.STRIKE else 0.

func gesture(dt: float, hot: float) -> void:
	var breath := sin(age*1.5+number)
	var rest := Vector3(home.x,(seat*bulk+.025*breath)*size,home.z)
	var squash := 0.
	var tuck := 0.
	down = maxf(0.,down-dt*.55)
	var fell := smoothstep(0.,.35,down)
	var look := heading
	var up := 0.        # he stands right behind you and looks up at you
	if act == Act.WARN and clock < CROUCH:
		squash = smoothstep(0.,CROUCH*.8,clock)
		body.position = rest-Vector3(0,.16*squash*size,0)
	elif act == Act.WARN and clock < CROUCH+LEAP:
		var u := (clock-CROUCH)/LEAP
		body.position = from.lerp(there,u)+Vector3.UP*2.9*4.*u*(1.-u)
		tuck = sin(PI*u)
		look = turn_
		turn_ = PI*smoothstep(.2,.9,u)
	elif act == Act.WARN:
		var u := clock-CROUCH-LEAP
		squash = .55*exp(-u*5.)+.5*smoothstep(wind-CROUCH-LEAP-.5,wind-CROUCH-LEAP,u)
		body.position = Vector3(lerpf(body.position.x,spot,1.-exp(-dt*2.)),there.y-.12*squash*size,there.z+.10*smoothstep(.6,1.3,u))
		look = PI-atan2(prey.x-body.position.x,maxf(.3,body.position.z-prey.z))
		turn_ = PI
		up = smoothstep(0.,.25,u)
	elif act == Act.STRIKE:
		var u := clampf(clock/POUNCE,0.,1.)
		var v := clampf((clock-POUNCE)/.30,0.,1.)
		var beyond := Vector3(spot,there.y,2.0)
		body.position = from.lerp(beyond,u).lerp(rest,smoothstep(0.,1.,v))+Vector3.UP*(.55*sin(PI*u)+.35*sin(PI*v))
		look = PI*(1.-smoothstep(.1,.9,v))
		tuck = .5
	elif act == Act.COOL and down > 0.:
		# On his back, with his legs in the air, and then he runs home.
		var home_ := smoothstep(cooling-.7,cooling,clock)
		body.position = body.position.lerp(rest,home_*.25)
		body.position.y = lerpf(there.y-.25*fell*size,rest.y,home_)+.5*sin(PI*home_)
		look = lerp_angle(PI,heading,home_)
	else:
		body.position = Vector3(nerves.ease_to("px",rest.x,.12,dt),rest.y,nerves.ease_to("pz",rest.z,.12,dt))
	if act in [Act.WARN,Act.STRIKE] or down > 0.:
		nerves.tracks.erase("px")
		nerves.tracks.erase("pz")
	body.scale = Vector3(1.+.10*squash,1.-.18*squash+.012*breath,1.+.10*squash)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(.10*squash-.16*flinch-1.35*fell-.35*tuck-.42*up,look,.04*sin(age*.9)+nerves.cock*.4)
	parts.Jaw.rotation.x = .05+.65*nerves.jaw+.20*float(behind())+.03*sin(age*1.7)
	for i in 2:
		var s := -1. if i == 0 else 1.
		# He holds his claws up in front of him, like somebody who creeps up on you.
		(parts.ArmL if i == 0 else parts.ArmR).rotation = Vector3(-1.25-.7*tuck-.9*hot*float(landed)+.16*sin(age*1.9+i*1.6)-1.0*fell,0.,s*(.12+.35*tuck+.5*fell))
		(parts.LegL if i == 0 else parts.LegR).rotation.x = -.9*tuck-1.2*fell+.10*sin(age*1.5+i*PI)+.4*fell*sin(age*15.+i*PI)
	parts.Tail.rotation = Vector3(.2*sin(age*1.3),.7*sin(age*1.8+number),0.)
