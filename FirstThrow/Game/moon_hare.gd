extends "res://creature.gd"
# The hare that pounds rice up on the moon. It throws its hammer at you, and the hammer comes back beside the way it went:
# two lanes light up, first the one you stand in, then the one next to it. Step to the other side. Or hit the hammer, and the hare gets it back.
const WIND := 1.25
const STILL := .52
const SPEED := 9.5
const HALF := .50
const ASIDE := 1.02      # the way back is this far from the way there
const FAR := 11.0
const BEND := .20        # seconds it needs to turn around
const PAUSE := 1.30
const BULK := 1.02
const SEAT := .72*BULK
const HIGH := 1.22       # so high it flies
enum Act { SIT, WIND, FLY, CATCH }
var model: Node3D = preload("res://art/moon_hare.glb").instantiate()
var lanes := [preload("res://charge_lane.gd").new(),preload("res://charge_lane.gd").new()]
var head: Node3D
var jaw: Node3D
var arms: Array[Node3D] = []
var feet: Array[Node3D] = []
var hammer: Node3D
var hide_: ShaderMaterial
var drops: Array[MeshInstance3D] = []
var act := Act.SIT
var prey := Vector3(0,2.,5.75)
var pace := Vector3.ZERO
var there := 0.          # the lane it flies out in, and the one it comes back in
var home_lane := 0.
var side := 1.
var delay := 2.
var spin := 0.
var struck := false
var passes := 0
var parried := false
var heading := 0.
var hop := 9.
var next_hop := 1.4
var perch := 0.
var from := Vector3.ZERO

func _init(copy := 0) -> void:
	number = copy
	nerves = Nerves.new(37+copy*20)
	cues = ["hare_wind","hare_fly"]

func _ready() -> void:
	add_child(body)
	body.add_child(model)
	head = model.find_child("Head",true,false)
	jaw = model.find_child("Jaw",true,false)
	hammer = model.find_child("Hammer",true,false)
	hide_ = Decor.skin("hare",{"rim_tone":Vector3(.80,.80,1.)})
	Decor.dress(model,{"Skin":hide_})
	for name in ["L","R"]:
		arms.append(model.find_child("Arm"+name,true,false))
		feet.append(model.find_child("Foot"+name,true,false))
		var socket: Node3D = model.find_child("Eye"+name,true,false)
		face.add_ball(socket,Vector3.ZERO,Vector3(.128,.122,.108))
		face.add_eye(socket,Vector3.ZERO,Vector3(.130,.124,.110),Color("ff3a4a"),face.eyelid(),Color("6a4ac8"),Color("1c0a4a"),Color("ff1a03"))
	hammer.reparent(self,false)
	add_child(face)
	for lane in lanes:
		add_child(lane)
	drops = Shapes.make_glints(self,16)
	hide()

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	home.y = 0.
	delay = 1.7
	pace = Vector3.ZERO
	heading = 0.
	perch = 0.
	hop = 9.
	next_hop = 1.2+.6*number
	body.position = Vector3(at.x,SEAT*size,at.z)
	body.rotation = Vector3.ZERO
	hammer.visible = living
	for item in drops:
		item.hide()

func cancel() -> void:
	act = Act.SIT
	clock = 0.
	parried = false
	for lane in lanes:
		lane.hide()

func leave() -> void:
	super()
	hammer.hide()

func busy() -> bool:
	return act in [Act.WIND,Act.FLY]

func eager() -> bool:
	return alive and act == Act.SIT and delay <= 0. and hop > 1.

func center() -> Vector3:
	return body.position+Vector3(0.,.14,.02)*size*BULK

func radii() -> Vector3:
	return Vector3(.50,.88,.48)*size*BULK

func crest() -> Vector3:
	return center()+Vector3.UP*1.25*size*BULK

func warning() -> float:
	return clock/WIND if act == Act.WIND else -1.

# The hammer can be hit back.
func loose() -> int:
	return 1

func loose_at(_k: int) -> Vector3:
	return hammer.position

func loose_size(_k: int) -> Vector3:
	return Vector3.ONE*.52 if act == Act.FLY and not parried and clock > .12 else Vector3.ZERO

func knock(_k: int) -> void:
	parried = true
	clock = 0.
	from = hammer.position
	for lane in lanes:
		lane.hide()

func instruction(viewer: Vector3) -> String:
	match act:
		Act.WIND,Act.FLY:
			if parried:
				return ""
			if passes == 0 and absf(viewer.x-there) < HALF:
				return "!Step aside, to the empty side!"
			if passes < 2 and absf(viewer.x-home_lane) < HALF:
				return "!It comes back here!"
			return "Stay here   ·   It comes back"
	return "Aim for the hare"

func ahead(viewer: Vector3, seconds: float) -> float:
	return clampf(viewer.x+pace.x*(seconds+.05),-1.55,1.55)

func go(next: Act) -> void:
	act = next
	clock = 0.

func advance(dt: float, viewer: Vector3, height: float, turn: bool) -> void:
	var step := (viewer-prey)*rush/maxf(dt,.0001)
	step.y = 0.
	pace = pace.lerp(step.limit_length(4.),1.-exp(-dt*8.))
	prey = viewer
	clock += dt
	var ground := SEAT*size
	match act:
		Act.SIT:
			delay = maxf(0.,delay-dt)
			hop += dt/.42
			next_hop -= dt
			if next_hop <= 0. and hop > 1. and age > 1.2:
				from = body.position
				perch = (.45 if alone else .20)*(1. if perch <= 0. else -1.)
				hop = 0.
				next_hop = nerves.rng.randf_range(1.1,2.2)
				made.emit("hare_hop")
			if hop <= 1.:
				# There is less that holds it down than there is here.
				body.position = from.lerp(Vector3(home.x+perch,ground,home.z),hop)+Vector3.UP*.55*size*4.*hop*(1.-hop)
			elif delay <= 0. and turn:
				go(Act.WIND)
				there = viewer.x
				# The way back lies on the side with less room, so the other side stays free.
				side = signf(viewer.x) if absf(viewer.x) > .45 else (1. if nerves.rng.randf() < .5 else -1.)
				struck = false
				parried = false
				passes = 0
				marked.emit()
				made.emit("hare_wind")
		Act.WIND:
			if clock < WIND-STILL:
				there = lerpf(there,ahead(viewer,WIND-clock+(viewer.z-home.z)/SPEED),1.-exp(-dt*11.))
				if absf(there) > .70:
					side = signf(there)
			home_lane = there+side*ASIDE
			body.position = Vector3(home.x+perch,ground,home.z)
			show_lanes(clock/(WIND+.5),clock/(WIND+1.75))
			if clock >= WIND:
				go(Act.FLY)
				fired.emit()
				made.emit("hare_fly")
		Act.FLY:
			fly(dt,viewer,height)
		Act.CATCH:
			if clock >= .45:
				go(Act.SIT)
				delay = PAUSE
	pose(dt)

func show_lanes(first: float, second: float) -> void:
	lanes[0].aim_at(Vector3(there,0.,home.z+.6),Vector3(there,0.,8.4),HALF-.02)
	lanes[0].timing(minf(1.,first))
	lanes[1].aim_at(Vector3(home_lane,0.,home.z+.6),Vector3(home_lane,0.,8.4),HALF-.02)
	lanes[1].timing(minf(1.,second))

# Where the hammer is, so many seconds after it left the hand.
func path(t: float) -> Vector3:
	var start := hand()
	var leg := (FAR-start.z)/SPEED
	if t < leg:
		var u := t/leg
		return Vector3(lerpf(start.x,there,smoothstep(0.,.22,u)),lerpf(start.y,HIGH,smoothstep(0.,.22,u)),lerpf(start.z,FAR,u))
	if t < leg+BEND:
		var u := (t-leg)/BEND
		return Vector3(lerpf(there,home_lane,smoothstep(0.,1.,u)),HIGH,FAR+.5*sin(PI*u))
	var u := minf(1.,(t-leg-BEND)/leg)
	return Vector3(lerpf(home_lane,start.x,smoothstep(.80,1.,u)),lerpf(HIGH,start.y,smoothstep(.80,1.,u)),lerpf(FAR,start.z,u))

func hand() -> Vector3:
	return body.position+Vector3(.62,.32,.45)*size*BULK

func fly(dt: float, viewer: Vector3, height: float) -> void:
	if parried:
		# Straight back into its face.
		var goal := center()
		var t := minf(1.,clock*13./maxf(.1,from.distance_to(goal)))
		hammer.position = from.lerp(goal,t)
		if t >= 1.:
			go(Act.CATCH)
			parried = false
			if not struck:
				resolved.emit(false)
			backfired.emit()
		return
	var before := hammer.position
	hammer.position = path(clock)
	for lane in lanes:
		lane.timing(1.)
	if passes < 2 and clock > .1 and (before.z-viewer.z)*(hammer.position.z-viewer.z) <= 0. and before.z != hammer.position.z:
		var x := there if passes == 0 else home_lane
		lanes[passes].hide()
		passes += 1
		if absf(viewer.x-x) < HALF and height < 1.05 and not struck:
			struck = true
			shoves = false
			resolved.emit(true)
			if not alive or act != Act.FLY:
				return
	if clock >= 2.*(FAR-hand().z)/SPEED+BEND:
		for lane in lanes:
			lane.hide()
		go(Act.CATCH)
		made.emit("hare_catch")
		if not struck:
			resolved.emit(false)

func linger(dt: float, viewer: Vector3) -> void:
	if act != Act.SIT:
		cancel()
	prey = viewer
	pose(dt)

func pose(dt: float) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	var wind := clampf(clock/WIND,0.,1.) if act == Act.WIND else 0.
	var threw := 1. if act == Act.FLY and clock < .30 else 0.
	nerves.advance(dt,wind if act == Act.WIND else (.6 if act == Act.FLY else 0.),threw)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.10,hurt),.10 if hurt > 0. else .32,dt)
	var to := prey-body.position
	heading = lerp_angle(heading,clampf(atan2(to.x,maxf(.25,to.z)),-.8,.8),1.-exp(-dt*4.))
	var born := smoothstep(0.,.45,age)
	var air := hop < 1. and act == Act.SIT
	var stretch := nerves.ease_to("stretch",1. if air and hop < .5 else 0.,.08,dt)
	var twist := nerves.ease_to("twist",-.75*smoothstep(.15,.9,wind)+1.0*threw,.10 if threw > 0. else .16,dt)
	var crouch := nerves.ease_to("crouch",.6*smoothstep(.2,.9,wind)+(.5 if hop > 1. and hop < 1.5 and act == Act.SIT else 0.),.12,dt)
	body.scale = Vector3(1.+.06*crouch-.05*stretch,1.-.10*crouch+.10*stretch,1.+.06*crouch-.05*stretch)*maxf(.001,born)*size*BULK
	body.rotation = Vector3(.06*stretch-.16*flinch+.12*threw,heading+twist*.8,nerves.cock*.35)
	head.scale = Vector3.ONE*1.24
	head.rotation = Vector3(.04-.10*crouch-.18*flinch+.03*sin(age*1.2),-twist*.7,nerves.cock*.9)
	jaw.rotation.x = .16+.55*nerves.jaw+.03*sin(age*1.6)
	# It thumps with one foot while it waits.
	var beat := fposmod(age*.8+number*.3,2.4)
	var thump := smoothstep(0.,.12,beat)*(1.-smoothstep(.16,.24,beat)) if act == Act.SIT and not air else 0.
	feet[0].rotation = Vector3(.9*stretch,0.,0.)
	feet[1].rotation = Vector3(.9*stretch-.42*thump,0.,0.)
	# The arm with the hammer goes far back, and then around.
	var lift := nerves.ease_to("lift",-2.2*smoothstep(.1,.8,wind) if act == Act.WIND else (-1.1 if threw > 0. else (-1.4 if act == Act.CATCH else -.45)),.09 if threw > 0. else .15,dt)
	arms[1].rotation = Vector3(lift,0.,.12)
	arms[0].rotation = Vector3(-.25-.7*smoothstep(.1,.8,wind)*(1.-threw)+.05*sin(age*1.6),0.,-.10-.25*crouch)
	hide_.set_shader_parameter("hit",flare())
	face.express(nerves,prey,flare()*.45)
	carry(dt,born)
	for item in drops:
		item.hide()

# In its hand, over its shoulder, or spinning through the air like a wheel that lies flat.
func carry(dt: float, born: float) -> void:
	hammer.visible = alive
	hammer.scale = Vector3.ONE*maxf(.001,born)*size*BULK*1.05
	if act == Act.FLY:
		spin += dt*17.*(-1. if parried else 1.)
		hammer.basis = (Basis(Vector3.UP,spin)*Basis(Vector3.RIGHT,PI*.5)*Basis.from_euler(Vector3(0.,0.,0.))).scaled(hammer.scale)
		return
	spin = 0.
	var arm := arms[1]
	var grip := arm.to_global(Vector3(.12,-.40,.20))
	var swing := arm.rotation.x
	var tilt := Basis(Vector3.UP,body.rotation.y)*Basis(Vector3.RIGHT,swing*.55-.10)*Basis(Vector3.BACK,-.28)
	hammer.basis = tilt.scaled(hammer.scale)
	hammer.position = grip+tilt*Vector3(0,.28,0)*hammer.scale.x

func perish(t: float) -> void:
	for lane in lanes:
		lane.hide()
	hammer.visible = t < .55
	hammer.position = hammer.position.lerp(Vector3(body.position.x+.8,.30,body.position.z+.3),.08)
	hammer.rotation = hammer.rotation.lerp(Vector3(0.,.6,1.5),.10)
	body.position.y = lerpf(body.position.y,.5*size,.1)
	body.rotation.z = t*2.1
	body.scale = Vector3(1.+.3*sin(PI*minf(1.,t*3.)),1.,1.)*maxf(.001,1.-smoothstep(.0,.62,t))*size*BULK
	for j in drops.size():
		var glint := drops[j]
		glint.visible = t < 1.
		glint.position = body.position+Vector3(cos(j*2.4),sin(j*2.4),sin(j*1.8))*t*1.7-Vector3.UP*t*t
		glint.scale = Vector3.ONE*maxf(.001,.12*sin(t*PI))
