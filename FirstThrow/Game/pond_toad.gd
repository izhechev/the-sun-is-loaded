extends "res://creature.gd"
# Fat and in no hurry. It fills its throat, jumps out of sight and comes down where you are going to be.
# A curtain shows the place: first it follows you, then it stands still, and then you had better not be in it.
const FILL := .92      # the throat gets fat
const RISE := .40      # up and out of sight
const FOLLOW := .52    # the curtain goes with you
const LOCK := .86      # it stands still
const SIT := 1.30      # the toad backs off a step and stares at you: that is your moment
const BACK := .80      # and hops home
const PAUSE := 1.25
const REACH := .80
const AHEAD := .98     # so many seconds ahead of you: that is when it lands
const WALL := 1.25     # but never deep in the wall, where you would turn around
const FACE := 2.9      # after landing it hops back until it is this far in front of you
const BULK := 1.24     # it is a big one
const SEAT := .66*BULK # how high its middle is when it sits
enum Act { SIT_TIGHT, FILL, RISE, FALL, STARE, HOME }
var model: Node3D = preload("res://art/pond_toad.glb").instantiate()
var zone := preload("res://drop_zone.gd").new(REACH)
var sac: Node3D
var arms: Array[Node3D] = []
var thighs: Array[Node3D] = []
var drops: Array[MeshInstance3D] = []
var hides := {}
var act := Act.SIT_TIGHT
var prey := Vector3(0,2.,5.75)
var pace := Vector3.ZERO     # how fast you are walking, and where to
var target := Vector3.ZERO
var from := Vector3.ZERO
var delay := 2.
var heading := 0.
var perch := 0.      # it shifts from one side of its place to the other in small hops
var hop := 9.
var next_hop := 1.6

func _init(copy := 0) -> void:
	number = copy
	nerves = Nerves.new(14+copy*20)
	cues = ["toad_fill","toad_fall"]

func _ready() -> void:
	add_child(body)
	body.add_child(model)
	sac = model.find_child("Sac",true,false)
	for side in ["L","R"]:
		arms.append(model.find_child("Arm"+side,true,false))
		thighs.append(model.find_child("Thigh"+side,true,false))
		var socket: Node3D = model.find_child("Eye"+side,true,false)
		face.add_ball(socket,Vector3.ZERO,Vector3(.200,.204,.170))
		face.add_eye(socket,Vector3.ZERO,Vector3(.203,.207,.173),Color(1.,.62,.02),face.eyelid(),Color("a855f0"),Color("360b72"),Color(1.,.12,.02))
	hides = {"Skin":Decor.skin("toad",{"rim_tone":Vector3(.95,.70,1.)}),"Sac":Decor.skin("toad",{"rim_tone":Vector3(1.,.80,.70),"inner":.26,"rough":.16})}
	Decor.dress(model,hides)
	face.add_mouth(model.find_child("ToadBody",true,false),preload("res://art/jaws_toad.glb"),Vector2(0,-.105),.430,Vector3(.80,.53,.70),Vector3(0,-.075,.02),
		{"stand":.010,"gape":.62,"curve":.30,"rest":.78,"skin":Vector3(.20,.030,.52),"inner":Vector3(.07,.008,.18)})
	add_child(face)
	add_child(zone)
	drops = Shapes.make_glints(self,16)
	hide()

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	home.y = 0.
	body.position = Vector3(at.x,SEAT*size,at.z)
	body.rotation = Vector3.ZERO
	heading = 0.
	perch = 0.
	hop = 9.
	next_hop = 1.4+.7*number
	delay = 1.7
	pace = Vector3.ZERO
	for item in drops:
		item.hide()

func cancel() -> void:
	if act == Act.FALL:
		# It was up there when its fight ended.
		body.position = Vector3(home.x,SEAT*size,home.z)
	act = Act.SIT_TIGHT
	clock = 0.
	zone.hide()

func busy() -> bool:
	return act in [Act.FILL,Act.RISE,Act.FALL]

func eager() -> bool:
	return alive and act == Act.SIT_TIGHT and delay <= 0. and hop > 1.

func radii() -> Vector3:
	# Out of sight there is nothing to hit.
	return Vector3(.76,.58,.60)*size*BULK if body.position.y < 3.4 else Vector3.ZERO

func center() -> Vector3:
	return body.position+Vector3(0,.04,0)*size*BULK

func crest() -> Vector3:
	return center()+Vector3.UP*1.02*size*BULK

func warning() -> float:
	return clock/FILL if act == Act.FILL else -1.

func instruction(_viewer: Vector3) -> String:
	match act:
		Act.FILL:
			return "It is about to jump"
		Act.RISE:
			return "Here it comes"
		Act.FALL:
			return "!Out of the curtain!" if clock >= FOLLOW else "It is coming down on you"
	return "Aim for the toad"

func perish(t: float) -> void:
	zone.hide()
	body.position.y = lerpf(body.position.y,.5*size,.1)
	body.rotation.z = t*2.1
	body.scale = Vector3(1.+.3*sin(PI*minf(1.,t*3.)),1.,1.)*maxf(.001,1.-smoothstep(.0,.62,t))*size*BULK
	for j in drops.size():
		var glint := drops[j]
		glint.visible = t < 1.
		glint.position = body.position+Vector3(cos(j*2.4),sin(j*2.4),sin(j*1.8))*t*1.7-Vector3.UP*t*t
		glint.scale = Vector3.ONE*maxf(.001,.12*sin(t*PI))

func linger(dt: float, viewer: Vector3) -> void:
	if act != Act.SIT_TIGHT:
		cancel()
	prey = viewer
	pose(dt)

func ease_in(t: float) -> float:
	return t*t*(3.-2.*t)

func go(next: Act) -> void:
	act = next
	clock = 0.

func advance(dt: float, viewer: Vector3, _height: float, turn: bool) -> void:
	# Your speed over the last quarter of a second tells it where you will be.
	var step := (viewer-prey)*rush/maxf(dt,.0001)
	step.y = 0.
	pace = pace.lerp(step.limit_length(4.),1.-exp(-dt*7.))
	prey = viewer
	clock += dt
	var ground := SEAT*size
	match act:
		Act.SIT_TIGHT:
			delay = maxf(0.,delay-dt)
			hop += dt/.46
			next_hop -= dt
			if next_hop <= 0. and hop > 1. and age > 1.2:
				from = body.position
				perch = (.42 if alone else .20)*(1. if perch <= 0. else -1.)
				hop = 0.
				next_hop = nerves.rng.randf_range(1.5,2.6)
				made.emit("toad_hop")
			if hop <= 1.:
				var t := ease_in(hop)
				body.position = from.lerp(Vector3(home.x+perch,ground,home.z),t)+Vector3.UP*.30*size*4.*hop*(1.-hop)
			elif delay <= 0. and turn:
				go(Act.FILL)
				marked.emit()
				made.emit("toad_fill")
		Act.FILL:
			if clock >= FILL:
				go(Act.RISE)
				from = body.position
				fired.emit()
				made.emit("toad_leap")
		Act.RISE:
			var t := minf(1.,clock/RISE)
			body.position = from+Vector3(0,7.5*t*t+1.2*t,1.6*t)
			if clock >= RISE:
				go(Act.FALL)
				target = Vector3(viewer.x,0.,viewer.z)
				zone.show()
		Act.FALL:
			if clock < FOLLOW:
				var goal := viewer+pace*AHEAD
				goal = Vector3(clampf(goal.x,-WALL,WALL),0.,clampf(goal.z,home.z+3.6,home.z+8.7))
				target = target.lerp(goal,1.-exp(-dt*9.))
			elif clock-dt < FOLLOW:
				made.emit("toad_fall")
			var left := FOLLOW+LOCK-clock
			zone.position = target
			zone.timing(clamp(clock/(FOLLOW+LOCK),0.,1.),clock >= FOLLOW,smoothstep(0.,.16,clock))
			# The last moment it is a purple blur from above.
			body.position = target+Vector3(0,ground+maxf(0.,left)*26.,0)
			if left <= 0.:
				body.position.y = ground
				zone.hide()
				made.emit("toad_land")
				var gap := Vector2(viewer.x-target.x,viewer.z-target.z).length()
				shoves = gap < REACH
				go(Act.STARE)
				resolved.emit(gap < REACH)
		Act.STARE:
			# From where it came down it hops back until it can look you in the eye.
			if clock-dt < .16:
				from = body.position
			var t := clampf((clock-.16)/.42,0.,1.)
			if clock >= .16 and t < 1.:
				var place := Vector3(target.x,ground,maxf(home.z+1.2,minf(target.z,viewer.z-FACE)))
				body.position = from.lerp(place,ease_in(t))+Vector3.UP*.55*4.*t*(1.-t)
			if clock >= SIT:
				go(Act.HOME)
				from = body.position
				made.emit("toad_hop")
		Act.HOME:
			var t := minf(1.,clock/BACK)
			body.position = from.lerp(Vector3(home.x+perch,ground,home.z),ease_in(t))+Vector3.UP*4.*1.25*t*(1.-t)
			if t >= 1.:
				go(Act.SIT_TIGHT)
				delay = PAUSE
				made.emit("toad_hop")
	pose(dt)

# Everything you see besides where it is.
func pose(dt: float) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	var to := prey-body.position
	var facing := clampf(atan2(to.x,maxf(.25,to.z)),-1.2,1.2)
	if act == Act.FALL:
		facing = 0.
	heading = lerp_angle(heading,facing,1.-exp(-dt*4.))
	var wind := clampf(clock/FILL,0.,1.) if act == Act.FILL else 0.
	var struck := 1. if act == Act.STARE and clock < .40 else 0.
	nerves.advance(dt,wind,struck)
	var full := nerves.ease_to("full",smoothstep(0.,.85,wind),.10 if act != Act.FILL else .16,dt)
	var air := act in [Act.RISE,Act.FALL,Act.HOME] or act == Act.SIT_TIGHT and hop < 1.
	var stretch := nerves.ease_to("stretch",1. if act == Act.RISE or act == Act.HOME and clock < BACK*.5 else (.5 if air else 0.),.09,dt)
	# Landing presses it flat, and it wobbles back once.
	var press := 0.
	if act == Act.STARE:
		press = exp(-6.*clock)*cos(clock*13.)
		if clock > .58:
			press += .5*exp(-8.*(clock-.58))*cos((clock-.58)*13.)
	elif act == Act.SIT_TIGHT and clock < .5 and age > 2.5:
		press = .5*exp(-7.*clock)*cos(clock*13.)
	if hop > 1. and hop < 1.8 and act == Act.SIT_TIGHT:
		press = .35*(1.8-hop)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.10,hurt),.10 if hurt > 0. else .32,dt)
	var born := smoothstep(.0,.85,age)
	var breathe := .5+.5*sin(age*1.9+number)
	body.rotation = Vector3(.05-.16*full-.20*flinch+.22*stretch*(1. if act == Act.HOME else -1.),heading,nerves.cock*.5)
	body.scale = Vector3(1.+.20*press+.05*full-.10*stretch,1.-.30*press-.06*full+.22*stretch,1.+.14*press-.06*stretch)*maxf(.001,smoothstep(0.,.14,age))*size*BULK
	if act in [Act.SIT_TIGHT,Act.FILL] and hop >= 1. or act == Act.STARE and (clock < .16 or clock > .58):
		# Its seat stays on the floor whatever shape it is in.
		body.position.y = SEAT*size*(1.-.24*press-.04*full)-1.25*(1.-born)*size
	# The throat: a small quick pulse when it rests, and a balloon before it jumps.
	var puff := .60+.10*breathe+.95*full+.10*struck
	sac.scale = Vector3(puff*(1.+.12*full),puff,puff)
	for i in 2:
		var side := 1. if i else -1.
		arms[i].rotation = Vector3(.55*stretch-.10*full,side*.12*full,side*(.05*breathe+.50*stretch-.30*press))
		thighs[i].rotation = Vector3(1.25*stretch-.12*press,side*.16*stretch,side*(.10*press))
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	face.express(nerves,prey,flare()*.45)
