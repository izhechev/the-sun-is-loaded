extends "res://creature.gd"
# It hangs in the air on slow wings, screams, and dives at the place where you will be if you keep walking.
# It comes in low, so you can turn around, stand still or jump. Then it flies back over your head.
const SCREAM := .86
const FOLLOW := .46    # so long the lane still moves with you
const DIVE := .42      # until it is at the marked place
const PASS := .36      # past you and up
const BACK := 1.10     # over your head and home
const PAUSE := 1.15
const REACH := .64
const CLEAR := .55     # jump higher than this and it passes under you
const LOW := .60       # how high it flies when it is at you
const WALL := 1.25     # it never aims deep into the wall, where you would turn around
const Footwork := preload("res://footwork.gd")
enum Act { HOVER, SCREAM, DIVE, PASS, BACK }
var model: Node3D = preload("res://art/night_bat.glb").instantiate()
var line := preload("res://charge_lane.gd").new()
var wings: Array[Node3D] = []
var hands: Array[Node3D] = []
var ears: Array[Node3D] = []
var legs: Array[Node3D] = []
var drops: Array[MeshInstance3D] = []
var hides := {}
var act := Act.HOVER
var prey := Vector3(0,2.,5.75)
var pace := Vector3.ZERO     # how fast you are walking, and where to
var target := Vector3.ZERO
var from := Vector3.ZERO
var way := Vector3.BACK
var delay := 2.
var heading := 0.
var beat := 0.
var roam := 0.
var bank := 0.
var done := false            # this dive has hit you or missed you

func _init(copy := 0) -> void:
	number = copy
	nerves = Nerves.new(17+copy*20)
	cues = ["bat_scream","bat_dive"]

func _ready() -> void:
	add_child(body)
	body.add_child(model)
	for side in ["L","R"]:
		wings.append(model.find_child("Wing"+side,true,false))
		hands.append(model.find_child("Hand"+side,true,false))
		ears.append(model.find_child("Ear"+side,true,false))
		legs.append(model.find_child("Leg"+side,true,false))
		var socket: Node3D = model.find_child("Eye"+side,true,false)
		face.add_ball(socket,Vector3.ZERO,Vector3(.166,.172,.146))
		face.add_eye(socket,Vector3.ZERO,Vector3(.169,.175,.149),Color(.78,1.,.04),face.eyelid(),Color("6f9cff"),Color("141c86"),Color(1.,.14,.02))
	hides = {"Skin":Decor.skin("bat",{"rim_tone":Vector3(.70,.85,1.)}),"Wing":Decor.skin("bat",{"rim_tone":Vector3(1.,.75,.95),"rim":.50,"inner":.24})}
	Decor.dress(model,hides)
	face.add_mouth(model.find_child("BatBody",true,false),preload("res://art/jaws_bat.glb"),Vector2(0,-.105),.245,Vector3(.56,.52,.47),Vector3(0,0,.04),
		{"stand":.008,"gape":.60,"curve":.34,"rest":.80,"skin":Vector3(.030,.070,.62),"inner":Vector3(.09,.006,.10)})
	add_child(face)
	add_child(line)
	drops = Shapes.make_glints(self,16)
	hide()

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	# Its wings need room.
	if size == 1.:
		home.x *= 1.18
	home.y += .06
	body.position = home
	body.rotation = Vector3.ZERO
	body.scale = Vector3.ONE*.01
	heading = 0.
	bank = 0.
	beat = number*2.1
	roam = number*1.7
	delay = 1.8
	pace = Vector3.ZERO
	for item in drops:
		item.hide()

func cancel() -> void:
	if act in [Act.DIVE,Act.PASS,Act.BACK]:
		body.position = home
	act = Act.HOVER
	clock = 0.
	line.hide()

func busy() -> bool:
	return act in [Act.SCREAM,Act.DIVE] or act == Act.PASS and not done

func eager() -> bool:
	return alive and act == Act.HOVER and delay <= 0.

func radii() -> Vector3:
	# Behind you there is nothing to hit.
	return Vector3(.66,.66,.52)*size if body.position.z < prey.z-.35 else Vector3.ZERO

func crest() -> Vector3:
	return center()+Vector3.UP*1.34*size

func warning() -> float:
	return clock/SCREAM if act == Act.SCREAM else -1.

func instruction(_viewer: Vector3) -> String:
	match act:
		Act.SCREAM:
			return "!Not where you are going!" if clock > FOLLOW else "It aims ahead of you"
		Act.DIVE:
			return "!Turn back or jump!"
	return "Aim for the bat"

func perish(t: float) -> void:
	line.hide()
	body.rotation.z = t*3.2
	body.position.y -= .012*t
	body.scale = Vector3.ONE*maxf(.001,1.-smoothstep(.0,.62,t))*size
	for j in drops.size():
		var glint := drops[j]
		glint.visible = t < 1.
		glint.position = body.position+Vector3(cos(j*2.4),sin(j*2.4),sin(j*1.8))*t*1.7-Vector3.UP*t*t
		glint.scale = Vector3.ONE*maxf(.001,.12*sin(t*PI))

func linger(dt: float, viewer: Vector3) -> void:
	if act != Act.HOVER:
		cancel()
	prey = viewer
	drift(dt)
	pose(dt)

func go(next: Act) -> void:
	act = next
	clock = 0.

func ease_in(t: float) -> float:
	return t*t*(3.-2.*t)

# Where it hangs right now.
func perch() -> Vector3:
	return home+Vector3((.72 if alone else .28*size)*sin(roam*.95+.25*sin(roam*1.9)),.12*sin(roam*.8)-.05*sin(beat),0.)

func drift(dt: float) -> void:
	roam += dt*nerves.ease_to("roam",0. if act == Act.SCREAM else 1.,.35,dt)
	var old := body.position.x
	body.position = perch()+Vector3.UP*2.3*(1.-smoothstep(0.,1.1,age))
	bank = lerpf(bank,-.16*clampf((body.position.x-old)/maxf(dt,.0001)/1.2,-1.,1.),1.-exp(-dt*3.5))

func advance(dt: float, viewer: Vector3, height: float, turn: bool) -> void:
	# Your speed over the last quarter of a second tells it where you will be.
	var step := (viewer-prey)*rush/maxf(dt,.0001)
	step.y = 0.
	pace = pace.lerp(step.limit_length(4.),1.-exp(-dt*7.))
	prey = viewer
	clock += dt
	match act:
		Act.HOVER:
			delay = maxf(0.,delay-dt)
			drift(dt)
			if delay <= 0. and turn:
				go(Act.SCREAM)
				target = ahead(viewer)
				marked.emit()
				made.emit("bat_scream")
		Act.SCREAM:
			drift(dt)
			if clock < FOLLOW:
				target = target.lerp(ahead(viewer),1.-exp(-dt*11.))
			line.aim_at(body.position,target,REACH-.06)
			line.timing(clock/SCREAM)
			if clock >= SCREAM:
				go(Act.DIVE)
				from = body.position
				way = (target-from)*Vector3(1,0,1)
				done = false
				fired.emit()
				made.emit("bat_dive")
		Act.DIVE:
			var t := minf(1.,clock/DIVE)
			var s := pow(t,1.45)
			var before := body.position
			body.position = Vector3(lerpf(from.x,target.x,s),lerpf(from.y,LOW,smoothstep(0.,.70,s)),lerpf(from.z,target.z,s))
			touch(before,height)
			line.timing(1.)
			if t >= 1.:
				go(Act.PASS)
				line.hide()
		Act.PASS:
			var t := minf(1.,clock/PASS)
			var before := body.position
			body.position = Vector3(target.x,LOW+3.1*t*t,target.z)+way.normalized()*3.6*t
			if t < .40:
				touch(before,height)
			elif not done:
				done = true
				resolved.emit(false)
			if t >= 1.:
				go(Act.BACK)
				from = Vector3(viewer.x*.6+.5*signf(home.x-viewer.x),3.5,viewer.z+.9)
				made.emit("bat_flap")
		Act.BACK:
			var t := minf(1.,clock/BACK)
			body.position = from.lerp(perch(),ease_in(t))
			if t >= 1.:
				go(Act.HOVER)
				delay = PAUSE
	pose(dt)

# Where you will be when it gets there, as long as you go on like this.
func ahead(viewer: Vector3) -> Vector3:
	var spot := viewer+pace*(SCREAM-minf(clock,FOLLOW)+DIVE+.05)
	return Vector3(clampf(spot.x,-WALL,WALL),0.,clampf(spot.z,home.z+3.4,home.z+8.6))

func touch(before: Vector3, height: float) -> void:
	if done:
		return
	var feet := Vector2(prey.x,prey.z)
	var near := Geometry2D.get_closest_point_to_segment(feet,Vector2(before.x,before.z),Vector2(body.position.x,body.position.z))
	if near.distance_to(feet) < REACH and height < CLEAR and body.position.y < 1.5:
		done = true
		shoves = true
		resolved.emit(true)

# Everything you see besides where it is.
func pose(dt: float) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	var to := prey-body.position
	var facing := clampf(atan2(to.x,maxf(.3,to.z)),-.8,.8)
	if act == Act.PASS or act == Act.BACK and clock < BACK*.62:
		facing = PI if act == Act.BACK else heading
	heading = lerp_angle(heading,facing,1.-exp(-dt*(3. if act != Act.BACK else 6.)))
	if act == Act.BACK and clock < .05:
		heading = PI
	var wind := clampf(clock/SCREAM,0.,1.) if act == Act.SCREAM else 0.
	nerves.advance(dt,wind,1. if act in [Act.DIVE,Act.PASS] or act == Act.SCREAM and clock > .14 and clock < .62 else 0.)
	var rear := nerves.ease_to("rear",1. if act == Act.SCREAM else 0.,.16 if act == Act.SCREAM else .12,dt)
	var dive := nerves.ease_to("dive",1. if act == Act.DIVE else (.35 if act == Act.PASS else 0.),.10,dt)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.10,hurt),.10 if hurt > 0. else .32,dt)
	beat += dt*lerpf(6.4 if act != Act.BACK else 10.5,1.0,maxf(rear,dive))
	var stroke := sin(beat+.35*sin(beat))
	var late := sin(beat-.95+.35*sin(beat-.95))
	body.rotation = Vector3(.10-.30*rear+.42*dive-.30*flinch,heading+.05*sin(age*.45),(bank+nerves.cock*.7)*(1.-dive)+flinch*.16)
	body.scale = Vector3(1.+.04*rear-.06*dive,1.+.03*rear-.05*dive,1.+.10*dive)*maxf(.001,smoothstep(0.,.10,age))*size
	for i in 2:
		var side := 1. if i else -1.
		# The shoulder leads, the wrist follows. To scream they open wide; for the dive they fold back.
		wings[i].rotation.z = side*lerpf(lerpf(.10+.44*stroke,.46,rear),.30,dive)
		wings[i].rotation.y = side*lerpf(lerpf(.10+.10*stroke,-.20,rear),.92,dive)
		hands[i].rotation.z = side*lerpf(lerpf(-.12+.34*late,.16,rear),-.20,dive)
		hands[i].rotation.y = side*lerpf(lerpf(.12-.22*late,-.24,rear),.95,dive)
		ears[i].rotation = Vector3(-.10+.05*sin(age*.7+i*1.3)+.30*rear-.75*dive,side*(.16*sin(age*.53+i*2.)),-side*(.10+.05*sin(age*.6+i)+.55*flinch-.12*rear))
		legs[i].rotation = Vector3(.20+.16*sin(age*.9-i*.8)-.45*rear-1.15*dive,0.,side*(.10+.06*sin(age*.6+i)))
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	face.express(nerves,prey,flare()*.45)
