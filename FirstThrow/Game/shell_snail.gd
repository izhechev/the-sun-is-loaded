extends "res://creature.gd"
# A snail with a bad temper. It pulls everything into its shell, winds itself up and rolls at you, and from behind it comes again.
# Hit the wheel while it rolls, and it falls over.
const WIND := 1.10
const AGAIN := .92       # behind you it winds itself up once more
const STILL := .42       # so long the lane no longer moves
const SPEED := 9.5
const HALF := .56
const FAR := 9.95
const PAUSE := 1.35
const FLAT := 1.9        # it lies on its side
const HOPS := .95        # and bounces home
const BULK := 1.24
const SEAT := .62*BULK   # how high its middle is when it sits
const WHEEL := .80*BULK  # and when it rolls
const HUB := Vector3(0.,.16,-.26)
enum Act { CREEP, WIND, ROLL, AGAIN, BACK, FLIP, HOME }
var model: Node3D = preload("res://art/shell_snail.glb").instantiate()
var lane := preload("res://charge_lane.gd").new()
var shell: Node3D
var foot: Node3D
var head: Node3D
var jaw: Node3D
var hide_: ShaderMaterial
var drops: Array[MeshInstance3D] = []
var act := Act.CREEP
var prey := Vector3(0,2.,5.75)
var pace := Vector3.ZERO
var locked := Vector3.ZERO
var from := Vector3.ZERO
var delay := 2.
var spin := 0.
var speed := 0.
var struck := false
var passed := false
var heading := 0.
var perch := 0.
var to_perch := .3
var burst := 9.

func _init(copy := 0) -> void:
	number = copy
	nerves = Nerves.new(33+copy*20)
	cues = ["snail_wind","snail_roll"]

func _ready() -> void:
	add_child(body)
	body.add_child(model)
	shell = model.find_child("Shell",true,false)
	foot = model.find_child("Foot",true,false)
	head = model.find_child("Head",true,false)
	jaw = model.find_child("Jaw",true,false)
	hide_ = Decor.skin("snail",{"rim_tone":Vector3(1.,.90,.80)})
	Decor.dress(model,{"Skin":hide_})
	for side in ["L","R"]:
		var socket: Node3D = model.find_child("Eye"+side,true,false)
		face.add_ball(socket,Vector3.ZERO,Vector3(.126,.122,.112))
		face.add_eye(socket,Vector3.ZERO,Vector3(.128,.124,.114),Color("ffd21a"),face.eyelid(),Color("2f8a3a"),Color("0f3a1a"),Color("ff2a06"))
	add_child(face)
	add_child(lane)
	drops = Shapes.make_glints(self,16)
	hide()

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	home.y = 0.
	delay = 1.8
	pace = Vector3.ZERO
	heading = 0.
	perch = 0.
	spin = 0.
	speed = 0.
	burst = 9.
	body.position = Vector3(at.x,SEAT*size,at.z)
	body.rotation = Vector3.ZERO
	for item in drops:
		item.hide()

func cancel() -> void:
	if act != Act.CREEP:
		body.position = Vector3(home.x,SEAT*size,home.z)
	act = Act.CREEP
	clock = 0.
	lane.hide()

func strike() -> void:
	super()
	# The wheel falls over.
	if act in [Act.ROLL,Act.BACK,Act.AGAIN]:
		go(Act.FLIP)
		lane.hide()
		burst = 0.
		from = body.position
		made.emit("snail_flip")
		if not struck:
			resolved.emit(false)

func busy() -> bool:
	return act in [Act.WIND,Act.ROLL,Act.AGAIN,Act.BACK]

func eager() -> bool:
	return alive and act == Act.CREEP and delay <= 0.

func rolled_up() -> float:
	match act:
		Act.WIND:
			return smoothstep(.05,.42,clock)
		Act.ROLL,Act.AGAIN,Act.BACK:
			return 1.
		Act.FLIP:
			return 1.-.65*smoothstep(.25,.6,clock)*(1.-smoothstep(FLAT-.3,FLAT,clock))
		Act.HOME:
			return 1.-smoothstep(HOPS*.85,HOPS,clock)
	return 0.

func center() -> Vector3:
	return body.position+Vector3(0.,.02,0.)*size*BULK

func radii() -> Vector3:
	return Vector3(.56,.78,.80).lerp(Vector3(.60,.80,.80),rolled_up())*size*BULK

func crest() -> Vector3:
	return center()+Vector3.UP*1.12*size*BULK

func warning() -> float:
	return clock/WIND if act == Act.WIND else (clock/AGAIN if act == Act.AGAIN else -1.)

func instruction(viewer: Vector3) -> String:
	var out := absf(viewer.x-locked.x) > HALF
	match act:
		Act.WIND:
			return "!Out of the lane!" if not out or clock < WIND-STILL else "Stay here"
		Act.ROLL,Act.BACK:
			return "Stay here" if out else "!Out of the lane!"
		Act.AGAIN:
			return "!It comes back from behind!"
		Act.FLIP:
			return "It fell over   ·   Keep throwing"
	return "Aim for the snail"

func go(next: Act) -> void:
	act = next
	clock = 0.

func ahead(viewer: Vector3, seconds: float) -> float:
	return clampf(viewer.x+pace.x*(seconds+.05),-1.55,1.55)

func advance(dt: float, viewer: Vector3, _height: float, turn: bool) -> void:
	var step := (viewer-prey)*rush/maxf(dt,.0001)
	step.y = 0.
	pace = pace.lerp(step.limit_length(4.),1.-exp(-dt*8.))
	prey = viewer
	clock += dt
	var ground := SEAT*size
	match act:
		Act.CREEP:
			delay = maxf(0.,delay-dt)
			# Slowly from one side of its place to the other.
			var reach := .34 if alone else .16
			perch = move_toward(perch,to_perch*reach/.3,dt*.16)
			if absf(perch-to_perch*reach/.3) < .01:
				to_perch = -to_perch
			body.position = Vector3(home.x+perch,ground,home.z)
			if delay <= 0. and turn and age > 1.2:
				go(Act.WIND)
				locked = viewer
				struck = false
				marked.emit()
				made.emit("snail_wind")
		Act.WIND:
			aim(dt,viewer,WIND,home.z,FAR)
			speed = 22.*smoothstep(.30,1.,clock/WIND)
			body.position = Vector3(move_toward(body.position.x,locked.x,dt*2.6*smoothstep(.3,.5,clock)),lerpf(ground,WHEEL*size,rolled_up()),home.z)
			if clock >= WIND:
				run(Act.ROLL)
		Act.ROLL:
			roll(dt,viewer,home.z,FAR)
		Act.AGAIN:
			aim(dt,viewer,AGAIN,FAR,home.z)
			speed = move_toward(speed,-20.*smoothstep(.3,1.,clock/AGAIN),dt*90.)
			body.position.x = move_toward(body.position.x,locked.x,dt*3.2)
			body.position.y = WHEEL*size
			if clock >= AGAIN:
				run(Act.BACK)
		Act.BACK:
			roll(dt,viewer,FAR,home.z)
		Act.FLIP:
			speed = move_toward(speed,0.,dt*40.)
			var t := minf(1.,clock/.34)
			body.position = Vector3(from.x,lerpf(from.y,.50*BULK*size,t)+.7*4.*t*(1.-t),from.z)
			if clock >= FLAT:
				go(Act.HOME)
				from = body.position
				made.emit("snail_hop")
		Act.HOME:
			var t := minf(1.,clock/HOPS)
			body.position = from.lerp(Vector3(home.x+perch,ground,home.z),t)+Vector3.UP*4.*(2.3 if from.z > 3. else .8)*t*(1.-t)
			speed = -9.*(1.-t)
			if t >= 1.:
				go(Act.CREEP)
				delay = PAUSE
				made.emit("snail_land")
	pose(dt)

func aim(dt: float, viewer: Vector3, wait: float, start: float, end: float) -> void:
	if clock < wait-STILL:
		locked.x = lerpf(locked.x,ahead(viewer,wait-clock+absf(viewer.z-start)/SPEED),1.-exp(-dt*11.))
	lane.aim_at(Vector3(locked.x,0.,start),Vector3(locked.x,0.,end-2.1*signf(end-start)),HALF)
	lane.timing(clock/wait)

func run(next: Act) -> void:
	go(next)
	passed = false
	fired.emit()
	made.emit("snail_roll")

func roll(dt: float, viewer: Vector3, start: float, end: float) -> void:
	var before := body.position.z
	var length := absf(end-start)
	var gone := minf(length,SPEED*clock*(.6+.4*smoothstep(0.,.2,clock)))
	var way := signf(end-start)
	body.position = Vector3(locked.x,WHEEL*size+.07*absf(sin(clock*15.)),start+way*gone)
	speed = way*SPEED/(WHEEL*size)
	lane.timing(1.)
	if not passed and (before-viewer.z)*(body.position.z-viewer.z) <= 0.:
		passed = true
		if absf(viewer.x-locked.x) < HALF and not struck:
			struck = true
			shoves = true
			resolved.emit(true)
			if not alive or act not in [Act.ROLL,Act.BACK]:
				return
	if gone < length:
		return
	if act == Act.ROLL:
		go(Act.AGAIN)
		if struck:
			# One hit is enough. It bounces home.
			lane.hide()
			go(Act.HOME)
			from = body.position
			made.emit("snail_hop")
			return
		marked.emit()
		made.emit("snail_wind")
		return
	lane.hide()
	go(Act.HOME)
	clock = HOPS*.55
	from = Vector3(locked.x,WHEEL*size,home.z)
	if not struck:
		resolved.emit(false)

func linger(dt: float, viewer: Vector3) -> void:
	if act != Act.CREEP:
		cancel()
	prey = viewer
	pose(dt)

# Everything you see besides where it is.
func pose(dt: float) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	burst += dt
	var up := rolled_up()
	var angry := clampf(clock/.4,0.,1.) if act == Act.WIND else 0.
	nerves.advance(dt,angry,.5 if act == Act.FLIP and clock < .8 else 0.)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.10,hurt),.10 if hurt > 0. else .32,dt)
	var to := prey-body.position
	heading = lerp_angle(heading,clampf(atan2(to.x,maxf(.25,to.z)),-.8,.8) if act == Act.CREEP else 0.,1.-exp(-dt*3.5))
	var born := smoothstep(0.,.5,age)
	if act in [Act.WIND,Act.ROLL,Act.AGAIN,Act.BACK,Act.HOME]:
		spin += speed*dt
	elif act == Act.FLIP:
		spin += speed*dt
	else:
		# It comes to rest the right way up.
		spin = lerp_angle(spin,0.,1.-exp(-dt*10.))
	var creep := sin(age*2.1+number)
	body.scale = Vector3.ONE*maxf(.001,born)*size*BULK
	var tip := smoothstep(0.,.3,clock)*(1.-smoothstep(FLAT-.15,FLAT,clock))*1.35 if act == Act.FLIP else 0.
	body.rotation = Vector3(-.16*flinch,heading,tip+nerves.cock*.25*(1.-up))
	# The model turns around the middle of its shell when it is a wheel.
	model.position = -HUB*up
	shell.rotation.x = spin
	shell.position = HUB+Vector3(0.,.012*creep*(1.-up),0.)
	shell.scale = Vector3.ONE*(1.+.05*up)*Vector3(1.+.03*sin(spin*2.)*up,1.,1.)
	var out := 1.-up
	foot.visible = out > .02
	head.visible = foot.visible
	foot.scale = Vector3(maxf(.01,out),maxf(.01,out),maxf(.01,out)*(1.+.05*creep))
	foot.position = Vector3(0.,-.10,-.20)*up
	head.scale = Vector3.ONE*maxf(.01,out)
	head.position = Vector3(0.,-.36+.025*sin(age*1.4),.34).lerp(HUB,up)+Vector3(0.,0.,.05*creep*out-.12*flinch)
	head.rotation = Vector3(.10+.05*sin(age*1.1)-.25*flinch+(.5*sin(clock*9.)*exp(-clock) if act == Act.FLIP else 0.),0.,nerves.cock*.8)
	jaw.rotation.x = .10+.55*nerves.jaw+.03*sin(age*1.7)
	hide_.set_shader_parameter("hit",flare())
	face.visible = out > .3
	face.express(nerves,prey,flare()*.45)
	for j in drops.size():
		var glint := drops[j]
		var t := burst/.8
		glint.visible = t < 1.
		if glint.visible:
			glint.position = body.position+Vector3(cos(j*2.4),absf(sin(j*2.4)),sin(j*1.8))*sqrt(t)*1.2
			glint.scale = Vector3.ONE*maxf(.001,.12*sin(PI*t))
			glint.rotation.z = j+t*4.

func perish(t: float) -> void:
	lane.hide()
	face.hide()
	body.position.y = lerpf(body.position.y,.62*size,.1)
	spin += .35*(1.-t)
	shell.rotation.x = spin
	body.rotation.z = t*1.4
	body.scale = Vector3(1.+.3*sin(PI*minf(1.,t*3.)),1.,1.)*maxf(.001,1.-smoothstep(.0,.62,t))*size*BULK
	for j in drops.size():
		var glint := drops[j]
		glint.visible = t < 1.
		glint.position = body.position+Vector3(cos(j*2.4),sin(j*2.4),sin(j*1.8))*t*1.7-Vector3.UP*t*t
		glint.scale = Vector3.ONE*maxf(.001,.12*sin(t*PI))
