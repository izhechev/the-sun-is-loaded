extends "res://creature.gd"
# Babuger, the third boss: a giant in the shaggy costume of a kuker. He was meant to scare the winter away, and scares the spring instead.
#   dance    he hops closer, always in the same rhythm, and from every landing a ring of snow runs over the square. Jump.
#   toll     he swings his great bell. Ring it with the sun and it knocks him silly, or he brings it down with all his weight.
#   horns    he lowers his head and runs past you, turns around behind your back and comes again. Step out of the lane.
#   snow     he rolls snowballs, each as big as you. Step aside, or melt them with the sun.
# He loses a horn at two thirds and at one third of his health, and gets faster each time. With every heart the snow melts a little.
signal woke
signal broke                    # an attack is over before it was finished: its sounds stop
signal shed(at: Vector3)

enum Act { REST, DANCE, TOLL, SLAM, DIZZY, HORNS, SNOW, ROAR }
const Square := preload("res://midwinter_square.gd")
const Lane := preload("res://charge_lane.gd")
const TITLE := "Babuger"
const CRY := "Ding dong!"        # when his bell is hit
const WAVE := "Ring"
const PARRY := "Melted!"         # when you hit one of his snowballs
const SIZE := .80
const GROUND := 1.73*SIZE        # his middle, when he stands
const HOME := Vector3(0.,GROUND,-1.95)
const BEHIND := 11.1             # so far he runs past you
const ARRIVAL := 3.0
const PAUSE := [1.05,.85,.65]
const BEAT := [1.30,1.16,1.04]   # from one landing to the next
const CROUCH := .40              # this part of it he stays on the ground
const HOP := 1.15
const RING_SPEED := 5.4
const CLEAR := .34
const BREATH := [2.4,2.1,1.8]    # how long he swings the bell
const FEAST := 3                 # what one sun on his bell costs him
const LEAP := .42
const SECOND := .98              # after so long the bell bounces once more
const DIZZY_FOR := 2.4
const AIM := [1.30,1.12,.96]
const STILL := .42               # so long the lane no longer moves
const RUN := 15.
const HALF := .80                # half as wide as the lane
const ROLL_AIM := [.80,.70,.60]
const ROLL_GAP := [.95,.86,.80]
const ROLL_SPEED := [6.0,6.6,7.2]
const BALL := .62                # how big a snowball is when it gets to you
const NEAR := .06                # and so close to one you still get hit
const POOL := 5

var act := Act.REST
var pause := ARRIVAL
var stage := 0
var most := 30
var hearts := 30
var bag: Array[int] = []
var volley := 1
var launched := 0
var running := false
var passed := false
var side := 1.
var mercy := 0.
var locked := Vector3.ZERO
var from := HOME
var to := HOME
var prey := Vector3(0,2.,5.75)
var pace := Vector3.ZERO         # how fast you are walking, and where to
var square: Square
var lane := Lane.new()
var rings: Array[Dictionary] = []
var balls: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()

var model: Node3D = preload("res://art/babuger.glb").instantiate()
var trunk: Node3D
var head: Node3D
var jaw: Node3D
var cap: Node3D
var tuft: Node3D
var great: Node3D
var clapper: Node3D
var bloom: Node3D                # what grows where he falls
var core: Node3D
var belt: Node3D
var coats: Array[Node3D] = []
var horns: Array[Node3D] = []
var strings: Array[Node3D] = []
var arms: Array[Node3D] = []
var paws: Array[Node3D] = []
var feet: Array[Node3D] = []
var bells: Array[Dictionary] = []
var rests := {}                  # where the joints are when nobody moves them
var hides := {}
var seat := HOME                 # where he is
var facing := 0.                 # and which way he looks: 0 is toward you when you came in
var speed := Vector3.ZERO
var push := Vector3.ZERO
var stride := 0.
var toll := 0.                   # how far the great bell swings
var struck := 9.                 # seconds since it was hit
var fluff: Array[Dictionary] = []    # snow that flies when he lands
var stars: Array[MeshInstance3D] = []
var glints: Array[MeshInstance3D] = []
var burst := 9.
var burst_at := Vector3.ZERO
var debris: Array[Dictionary] = []   # a horn that fell off
var warmth := 0.

func _init() -> void:
	nerves = Nerves.new(63)
	rng.randomize()
	cues = ["bab_toll","bab_scrape","bab_run"]

func _ready() -> void:
	add_child(body)
	body.add_child(model)
	model.scale = Vector3.ONE*SIZE
	hides = {"Hair":Decor.skin("babuger",{"rim_tone":Vector3(.95,.80,.80),"rough":.40}),
		"Skin":Decor.skin("babuger",{"rim_tone":Vector3(1.,.80,.60)}),
		"Metal":Decor.skin("babuger",{"rim_tone":Vector3(1.,.85,.50),"rough":.18,"glow":.10,"cool":Vector3(1.,.50,.05)})}
	Decor.dress(model,hides)
	trunk = joint("Body")
	head = joint("Head")
	jaw = joint("Jaw")
	cap = joint("Cap")
	tuft = joint("Tuft")
	belt = joint("Belt")
	great = joint("Great")
	clapper = joint("Clapper")
	bloom = joint("Bloom")
	core = joint("Body_Hair")
	for i in 3:
		coats.append(joint("Coat%d" % i))
	for i in 5:
		var bell := joint("Bell%d" % i)
		var out := Vector3(bell.position.x,0.,bell.position.z).normalized()
		bells.append({"node":bell,"out":out,"swing":0.,"speed":0.,"lift":0.,"rise":0.})
	for name in ["L","R"]:
		horns.append(joint("Horn"+name))
		strings.append(joint("String"+name))
		arms.append(joint("Arm"+name))
		paws.append(joint("Paw"+name))
		feet.append(joint("Foot"+name))
		var socket := joint("Eye"+name)
		face.add_ball(socket,Vector3.ZERO,Vector3(.215,.205,.170))
		face.add_eye(socket,Vector3.ZERO,Vector3(.218,.208,.173),Color("ffc408"),face.eyelid(),Color("3a1a78"),Color("16062c"),Color("ff1a03"))
	great.hide()
	bloom.hide()
	add_child(face)
	add_child(lane)
	for i in 4:
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://snow_ring.gdshader")
		var strip := MeshInstance3D.new()
		strip.mesh = Face.ribbon(150,12)
		strip.material_override = paint
		strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		strip.custom_aabb = AABB(Vector3(-14,-1,-14),Vector3(28,3,28))
		add_child(strip)
		strip.hide()
		rings.append({"node":strip,"paint":paint,"age":-1.,"spent":true,"life":0.})
	var snow := Decor.finish("Snow",{"glow":.22})
	var heap: Node3D = preload("res://art/snowball.glb").instantiate()
	for i in POOL:
		var ball: Node3D = heap.duplicate()
		Decor.furnish(ball,{"Snow":snow})
		add_child(ball)
		ball.hide()
		var line := Lane.new()
		add_child(line)
		balls.append({"node":ball,"lane":line,"state":0,"clock":0.,"x":0.,"z":0.,"turn":0.,"spent":true})
	heap.free()
	for i in 22:
		var puff := Shapes.ball(self,Vector3.ZERO,.13+.05*(i%4),"ffffff")
		puff.material_override = snow
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		puff.hide()
		fluff.append({"node":puff,"at":Vector3.ZERO,"way":Vector3.ZERO,"life":0.})
	stars = Shapes.make_glints(self,5)
	glints = Shapes.make_glints(self,30)
	hide()

func settle_in(place: Node3D) -> void:
	square = place

func joint(name: String) -> Node3D:
	var node: Node3D = model.find_child(name,true,false)
	rests[node] = node.position
	return node

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	home = HOME
	act = Act.REST
	pause = ARRIVAL
	mercy = 0.
	bag.clear()
	pace = Vector3.ZERO
	seat = HOME
	facing = 0.
	speed = Vector3.ZERO
	push = Vector3.ZERO
	burst = 9.
	struck = 9.
	great.hide()
	bloom.hide()
	for bell in bells:
		bell.swing = 0.
		bell.speed = 0.
		bell.lift = 0.
		bell.rise = 0.
	for puff in fluff:
		puff.life = 0.
		puff.node.hide()
	for piece in debris:
		piece.node.queue_free()
	debris.clear()
	for item in glints+stars:
		item.hide()
	if square:
		square.clean()
	warmth = warmth_for(hearts)
	face.show()
	model.scale = Vector3.ONE*SIZE
	for name in ["EyeL","EyeR"]:
		model.find_child(name,true,false).show()
	saw_off()
	for node in rests:
		node.position = rests[node]
		node.rotation = Vector3.ZERO
		node.scale = Vector3.ONE
	if living:
		pose(0.)

# The horns he has lost.
func saw_off() -> void:
	horns[0].visible = stage < 1
	horns[1].visible = stage < 2

# How much health he has left. Called whenever that changes, and when a saved fight is resumed.
func feel(left: int) -> void:
	hearts = left
	var now := 0 if left*3 > most*2 else (1 if left*3 > most else 2)
	if left == 0 or not alive or age == 0.:
		stage = now
		warmth = warmth_for(left)
		saw_off()
		return
	while stage < now:
		var horn := horns[stage]
		burst_at = horn.global_position+Vector3(-.5 if stage == 0 else .5,.3,.3)
		drop_horn(horn,-1. if stage == 0 else 1.)
		stage += 1
		saw_off()
		burst = 0.
		cancel()
		act = Act.ROAR
		clock = 0.
		made.emit("bab_roar")
		shed.emit(burst_at)

# It falls into the snow and stays there.
func drop_horn(horn: Node3D, way: float) -> void:
	var piece: Node3D = horn.duplicate()
	add_child(piece)
	piece.global_transform = horn.global_transform
	piece.show()
	debris.append({"node":piece,"way":Vector3(way*2.2,3.6,1.6),"turn":Vector3(2.6,-way*3.,way*4.),"still":false})

func cancel() -> void:
	broke.emit()
	lane.hide()
	act = Act.REST
	pause = maxf(pause,.9)
	running = false
	for ring in rings:
		ring.spent = true
		ring.age = -1.
		ring.node.hide()
	for ball in balls:
		ball.state = 0
		ball.node.hide()
		ball.lane.hide()

# How much of the winter is gone. He holds on to the rest until the end.
func warmth_for(left: int) -> float:
	return .62*(1.-left/float(maxi(1,most)))

func daylight() -> float:
	return warmth if alive else lerpf(warmth,1.,smoothstep(.42,.95,fallen))

func center() -> Vector3:
	return body.to_global(Vector3(0.,.62,.10)*SIZE)

func radii() -> Vector3:
	if age < 1.9:
		return Vector3.ZERO
	return Vector3(1.02,1.62,.86)

func crest() -> Vector3:
	for ball in balls:
		if ball.state == 1:
			return Vector3(ball.x,2.1,ball.z)
	return head.global_position+body.basis*Vector3(1.30,1.15,.3)

# The great bell is a target of its own, while he swings it.
func gaping() -> bool:
	return alive and act == Act.TOLL and clock > .42

func mouth() -> Vector3:
	return great.to_global(Vector3(0.,-.72,0.))

const GULLET := Vector3(.74,.74,.66)

func swallow() -> bool:
	if not gaping():
		return false
	broke.emit()
	act = Act.DIZZY
	clock = 0.
	struck = 0.
	burst = 0.
	burst_at = mouth()+Vector3(0,0,.4)
	made.emit("bab_dong")
	return true

func breath_drawn() -> float:
	return clampf(clock/BREATH[stage],0.,1.) if act == Act.TOLL else 1.

# His snowballs can be hit too.
func loose() -> int:
	return POOL

func loose_at(k: int) -> Vector3:
	return balls[k].node.position

func loose_size(k: int) -> Vector3:
	return Vector3.ONE*BALL*.95 if balls[k].state == 2 and not balls[k].spent else Vector3.ZERO

func knock(k: int) -> void:
	var ball := balls[k]
	ball.state = 0
	ball.node.hide()
	ball.lane.hide()
	scatter(ball.node.position,1.)
	made.emit("bab_melt")

func rolling() -> bool:
	return balls.any(func(ball: Dictionary) -> bool: return ball.state > 0 and not ball.spent)

func ringing() -> bool:
	return rings.any(func(ring: Dictionary) -> bool: return not ring.spent)

func busy() -> bool:
	return act in [Act.DANCE,Act.TOLL,Act.SLAM,Act.HORNS,Act.SNOW] or ringing() or rolling()

func warning() -> float:
	match act:
		Act.TOLL:
			return breath_drawn()
		Act.HORNS:
			return -1. if running else clock/AIM[stage]
	for ball in balls:
		if ball.state == 1:
			return ball.clock/ROLL_AIM[stage]
	return -1.

# Every attack comes up once before any of them comes up again. In the last third he runs twice as often.
func pick() -> int:
	if bag.is_empty():
		bag = [Act.DANCE,Act.TOLL,Act.HORNS,Act.SNOW]
		if stage == 2:
			bag.append(Act.HORNS)
		for i in range(bag.size()-1,0,-1):
			var j := rng.randi_range(0,i)
			var held := bag[i]
			bag[i] = bag[j]
			bag[j] = held
	return bag.pop_back()

func begin(next: int, viewer: Vector3) -> void:
	act = next as Act
	clock = 0.
	launched = 0
	running = false
	marked.emit()
	match act:
		Act.DANCE:
			volley = 3+stage
			side = 1. if rng.randf() < .5 else -1.
			from = seat
			to = landing(0)
			made.emit("bab_hup")
		Act.TOLL:
			struck = 9.
			made.emit("bab_toll")
		Act.HORNS:
			volley = 2
			locked = viewer
			made.emit("bab_scrape")
		Act.SNOW:
			volley = [3,4,4][stage]
			made.emit("bab_scoop")

func rest() -> void:
	act = Act.REST
	clock = 0.
	pause = PAUSE[stage]

func land(hit: bool, body_blow := false) -> void:
	shoves = body_blow
	# One mistake costs one heart.
	if hit and mercy > 0.:
		return
	if hit:
		mercy = 2.3 if act in [Act.DANCE,Act.SNOW] else 1.3      # so that no attack takes more than two
	resolved.emit(hit)

# Where you will be in a while, as long as you go on like this.
func ahead(viewer: Vector3, seconds: float) -> Vector3:
	var spot := viewer+pace*(seconds+.05)
	return Vector3(clampf(spot.x,-1.55,1.55),0.,clampf(spot.z,4.4,9.4))

func advance(dt: float, viewer: Vector3, height: float, _turn: bool) -> void:
	var step := (viewer-prey)/maxf(dt,.0001)
	step.y = 0.
	pace = pace.lerp(step.limit_length(4.),1.-exp(-dt*8.))
	prey = viewer
	mercy = maxf(0.,mercy-dt)
	clock += dt
	match act:
		Act.REST:
			go_home(dt)
			if not ringing() and not rolling():
				pause -= dt
			if pause <= 0. and seat.distance_to(HOME) < .5:
				begin(pick(),viewer)
		Act.DANCE:
			dance()
		Act.TOLL:
			go_home(dt)
			if clock >= BREATH[stage]:
				act = Act.SLAM
				clock = 0.
				launched = 0
				volley = 1 if stage == 0 else 2
				from = seat
				to = Vector3(seat.x,GROUND,seat.z+.55)
				fired.emit()
				made.emit("bab_leap")
		Act.SLAM:
			slam()
		Act.DIZZY:
			if clock >= DIZZY_FOR:
				rest()
		Act.HORNS:
			charge(dt,viewer)
		Act.SNOW:
			go_home(dt)
			if launched < volley and clock >= .55+launched*ROLL_GAP[stage]:
				pack(viewer)
			elif launched == volley and not rolling():
				rest()
		Act.ROAR:
			if clock >= 1.6:
				rest()
	for ring in rings:
		if ring.age >= 0.:
			spread(ring,dt,viewer,height)
	for i in balls.size():
		if balls[i].state > 0:
			roll(balls[i],dt,viewer,height)
	pose(dt)

# Heavy steps, back to where he belongs.
func go_home(dt: float) -> void:
	seat = seat.move_toward(HOME,dt*2.6)

# --- Dance ---

# He comes closer with every hop, now left, now right.
func landing(k: int) -> Vector3:
	return Vector3(side*(1. if k%2 == 0 else -1.)*(1.05-.16*k),GROUND,HOME.z+.42*(k+1))

func dance() -> void:
	var beat: float = BEAT[stage]
	var t := (clock-launched*beat)/beat
	if t >= 1.:
		seat = to
		launched += 1
		touch_down(1.)
		if launched == volley:
			rest()
			return
		from = seat
		to = landing(launched)
		t -= 1.
	var u := clampf((t-CROUCH)/(1.-CROUCH),0.,1.)
	seat = from.lerp(to,u)+Vector3.UP*HOP*4.*u*(1.-u)

# All his weight comes down, and a ring of snow runs away from it.
func touch_down(much: float, sound := "bab_stomp") -> void:
	for ring in rings:
		if ring.age < 0.:
			ring.age = 0.
			ring.life = 1.
			ring.spent = false
			ring.node.position = Vector3(seat.x,0.,seat.z)
			ring.node.show()
			break
	scatter(Vector3(seat.x,.15,seat.z+.5),much)
	for bell in bells:
		bell.speed += rng.randf_range(2.2,3.4)*(1. if rng.randf() < .5 else -1.)
		bell.rise += rng.randf_range(2.4,3.6)
	if square:
		square.stamp(Vector3(seat.x,0.,seat.z+.15),.95*much)
	made.emit(sound)

func gap_to(at: Vector3, viewer: Vector3) -> float:
	return Vector2(viewer.x-at.x,viewer.z-at.z).length()-.16

func spread(ring: Dictionary, dt: float, viewer: Vector3, height: float) -> void:
	ring.age += dt
	var reach: float = .8+ring.age*RING_SPEED
	if not ring.spent and reach >= gap_to(ring.node.position,viewer):
		ring.spent = true
		land(height < CLEAR)
	if ring.spent:
		ring.life -= dt*2.2
		if ring.life <= 0. or not alive:
			ring.age = -1.
			ring.node.hide()
			return
	ring.paint.set_shader_parameter("radius",reach)
	ring.paint.set_shader_parameter("life",clampf(ring.life,0.,1.)*smoothstep(0.,.10,ring.age))

func wave_eta(viewer: Vector3) -> float:
	var soonest := 99.
	for ring in rings:
		if not ring.spent:
			soonest = minf(soonest,(gap_to(ring.node.position,viewer)-.8)/RING_SPEED-ring.age)
	if soonest > 90.:
		if act == Act.DANCE:
			soonest = (launched+1)*BEAT[stage]-clock+(gap_to(to,viewer)-.8)/RING_SPEED
		elif act == Act.SLAM and launched < volley:
			soonest = (LEAP if launched == 0 else LEAP+SECOND)-clock+(gap_to(to,viewer)-.8)/RING_SPEED
	return maxf(0.,soonest) if soonest < 90. else -1.

# --- Toll ---

# Up with it, and down with everything he has. From the second third on the bell bounces once more.
func slam() -> void:
	var u := clampf(clock/LEAP,0.,1.)
	seat = from.lerp(to,u)+Vector3.UP*1.25*4.*u*(1.-u)*(1.1-.4*u)
	if launched == 0 and clock >= LEAP or launched == 1 and volley == 2 and clock >= LEAP+SECOND:
		launched += 1
		touch_down(1.25 if launched == 1 else 1.,"bab_slam" if launched == 1 else "bab_bounce")
	if launched == volley and clock >= LEAP+(volley-1)*SECOND+.70:
		rest()

# --- Horns ---

func charge(dt: float, viewer: Vector3) -> void:
	var wait: float = AIM[stage]
	var back := launched%2 == 1
	if not running:
		if clock < wait-STILL:
			locked = locked.lerp(ahead(viewer,wait-clock+(.45 if not back else .36)),1.-exp(-dt*11.))
		# He walks to the side until you are right in front of him.
		seat.x = move_toward(seat.x,locked.x,dt*3.4)
		var start := Vector3(locked.x,0.,HOME.z if not back else BEHIND)
		lane.aim_at(start,Vector3(locked.x,0.,BEHIND-2.1 if not back else HOME.z+2.1),HALF)
		lane.timing(clock/wait)
		if clock >= wait:
			running = true
			passed = false
			clock = 0.
			from = seat
			to = Vector3(locked.x,GROUND,BEHIND if not back else HOME.z)
			fired.emit()
			made.emit("bab_run")
		return
	var length := absf(to.z-from.z)
	var gone := minf(length,RUN*clock*(.55+.45*smoothstep(0.,.25,clock)))
	var before := seat.z
	seat = Vector3(lerpf(from.x,to.x,minf(1.,gone/1.5)),GROUND+.10*absf(sin(clock*19.)),from.z+gone*signf(to.z-from.z))
	lane.timing(1.)
	if not passed and (before-viewer.z)*(seat.z-viewer.z) <= 0.:
		passed = true
		land(absf(viewer.x-locked.x) < HALF,true)
		if act != Act.HORNS or not alive:
			return
	if gone < length:
		return
	seat = to
	running = false
	clock = 0.
	launched += 1
	scatter(Vector3(seat.x,.2,seat.z),1.)
	made.emit("bab_brake")
	if square:
		square.stamp(Vector3(seat.x,0.,seat.z),.8)
	if launched == volley:
		lane.hide()
		rest()
	else:
		marked.emit()
		made.emit("bab_scrape")

# --- Snow ---

# The first one goes where you stand. Later ones go where you are walking to.
func pack(viewer: Vector3) -> void:
	launched += 1
	for ball in balls:
		if ball.state == 0:
			var travel: float = (viewer.z-HOME.z-1.5)/ROLL_SPEED[stage]
			ball.state = 1
			ball.clock = 0.
			ball.spent = false
			ball.x = ahead(viewer,0. if launched == 1 else travel*.35).x
			ball.z = HOME.z+1.35
			ball.turn = 0.
			ball.node.position = Vector3(seat.x,.5,ball.z)
			ball.node.scale = Vector3.ONE*.01
			ball.node.show()
			ball.lane.aim_at(Vector3(ball.x,0.,ball.z),Vector3(ball.x,0.,viewer.z),BALL)
			ball.lane.timing(0.)
			marked.emit()
			return

func roll(ball: Dictionary, dt: float, viewer: Vector3, height: float) -> void:
	ball.clock += dt
	var node: Node3D = ball.node
	if ball.state == 1:
		var t: float = ball.clock/ROLL_AIM[stage]
		var fat := BALL*(.25+.55*smoothstep(0.,1.,t))
		node.scale = Vector3.ONE*fat
		node.position = Vector3(lerpf(seat.x,ball.x,smoothstep(.1,.9,t)),fat,ball.z)
		node.rotation.x = -2.2*(1.-t)
		ball.lane.timing(t)
		if t >= 1.:
			ball.state = 2
			ball.clock = 0.
			fired.emit()
			made.emit("bab_roll")
		return
	var speed_now: float = ROLL_SPEED[stage]*smoothstep(-.12,.30,ball.clock)
	var before: float = ball.z
	ball.z += speed_now*dt
	# It picks up snow and grows on its way.
	var fat := BALL*lerpf(.80,1.,smoothstep(0.,.7,ball.clock))
	ball.turn += speed_now*dt/fat
	node.position = Vector3(ball.x,fat+.05*absf(sin(ball.clock*9.)),ball.z)
	node.rotation = Vector3(ball.turn,0.,.12*sin(ball.turn*.5))
	node.scale = Vector3.ONE*fat
	ball.lane.timing(1.)
	if not ball.spent and before < viewer.z-.30 and ball.z >= viewer.z-.30:
		ball.spent = true
		ball.lane.hide()
		var hit := absf(viewer.x-ball.x) < BALL+NEAR and height < BALL*2.-.1
		land(hit)
		if hit or not alive:
			# It bursts on you.
			ball.state = 0
			node.hide()
			scatter(node.position,1.)
			made.emit("bab_puff")
			return
	if ball.z > 10.6:
		ball.state = 0
		node.hide()
		scatter(node.position,.7)

func instruction(viewer: Vector3) -> String:
	match act:
		Act.DIZZY:
			return "He's dizzy   ·   Keep throwing"
		Act.TOLL:
			return "Ring his bell with the sun!"
		Act.HORNS:
			var out := absf(viewer.x-locked.x) > HALF
			if launched%2 == 1 and not running and clock < AIM[stage]-STILL:
				return "!He's behind you!"
			return "Stay here" if out and (running or clock > AIM[stage]-STILL) else "!Out of the lane!"
	var eta := wave_eta(viewer)
	if eta >= 0.:
		if eta < .52:
			return "!Jump now!"
		return "He hops in rhythm   ·   Jump over the rings" if act == Act.DANCE else "The ground shakes   ·   Get ready"
	if act == Act.SNOW or rolling():
		for ball in balls:
			if ball.state > 0 and not ball.spent and absf(viewer.x-ball.x) < BALL+NEAR:
				return "!Step aside or melt it!"
		return "Snowballs   ·   The sun melts them"
	return "Aim for Babuger" if age > ARRIVAL-.4 else ""

func linger(dt: float, _viewer: Vector3) -> void:
	if act != Act.REST or ringing() or rolling():
		cancel()
	go_home(dt)
	pose(dt)

# --- What you see. The attacks above never wait for it, apart from where he is ---

func follow(name: String, goal: Vector3, time: float, dt: float) -> Vector3:
	return Vector3(nerves.ease_to(name+"x",goal.x,time,dt),nerves.ease_to(name+"y",goal.y,time,dt),nerves.ease_to(name+"z",goal.z,time,dt))

func pose(dt: float) -> void:
	if age < 1.05 and age+dt >= 1.05:
		# He falls out of the sky into the middle of the square.
		scatter(Vector3(HOME.x,.15,HOME.z+.5),1.4)
		if square:
			square.stamp(Vector3(HOME.x,0.,HOME.z+.15),1.15)
		for bell in bells:
			bell.speed += 3.*(1. if rng.randf() < .5 else -1.)
			bell.rise += 4.
		made.emit("bab_land")
	if age < 1.75 and age+dt >= 1.75:
		woke.emit()
		made.emit("bab_wake")
	age += dt
	hurt = maxf(0.,hurt-dt)
	burst += dt
	struck += dt
	warmth = nerves.ease_to("warmth",warmth_for(hearts),1.2,dt)
	var angry := 0.
	var bite := 0.
	var time := .30
	var crouch := 0.             # how deep he goes into his knees
	var lean := .03              # forward is positive
	var tip := 0.                # and to the side
	var twist := 0.
	var nod := 0.
	var cower := 0.              # head between his shoulders
	var spread_ := 0.            # the hair stands off
	var tuck := 0.               # feet up
	# Where his paws go, in his own space. At rest they hang down at his sides.
	var reach := [Vector3(-1.72,-.02,.46),Vector3(1.72,-.02,.46)]
	var pull := .24
	var high := seat.y-GROUND
	match act:
		Act.REST:
			var sway := sin(age*1.15)
			tip = .045*sway
			twist = .06*sin(age*.8)
			crouch = .10+.06*sin(age*2.3)
			reach[0] += Vector3(.0,.10*sin(age*1.15+.4),.12*sway)
			reach[1] += Vector3(.0,.10*sin(age*1.15+2.),-.12*sway)
		Act.DANCE:
			# Into his knees, up with one arm, and down with everything.
			var beat: float = BEAT[stage]
			var t := fposmod(clock,beat)/beat
			var up := smoothstep(CROUCH-.06,CROUCH+.14,t)
			var lead := side*(1. if launched%2 == 0 else -1.)
			angry = .85
			bite = .25+.5*up
			crouch = 1.*smoothstep(.02,.30,t)*(1.-up)+.55*(1.-smoothstep(0.,.22,t))
			tip = -lead*.16*up
			twist = lead*.30*up
			lean = .14*(1.-up)-.06*up
			nod = -.12*up
			tuck = up*(1.-smoothstep(.86,1.,t))
			spread_ = 1.*smoothstep(.72,.96,t)+.7*(1.-smoothstep(0.,.25,t))
			var first := 0 if lead < 0. else 1
			reach[first] = Vector3((-1.35 if first == 0 else 1.35),1.62*up-.5*(1.-up),.55)
			reach[1-first] = Vector3((1.75 if first == 0 else -1.75),.35*up-.35*(1.-up),.50)
			pull = .15
			time = .13
		Act.TOLL:
			var u := breath_drawn()
			angry = .7+.3*u
			bite = .20+.35*u
			var ready := smoothstep(0.,.40,clock)
			crouch = .20+.18*u*absf(sin(PI*toll_phase()))
			lean = -.16*ready
			tip = -.35*toll
			twist = -.5*toll
			nod = .12
			cower = -.8
			for i in 2:
				reach[i] = handle()+Vector3(-.40 if i == 0 else .40,.02,-.10)
			pull = .12
			time = .16
		Act.SLAM:
			var u := clampf(clock/LEAP,0.,1.)
			angry = 1.
			bite = 1.
			tuck = smoothstep(0.,.3,u)*(1.-smoothstep(.8,1.,u))
			lean = lerpf(-.28,.34,smoothstep(.45,1.,u))
			crouch = .9*smoothstep(.9,1.,u)*(1.-.45*smoothstep(.1,.5,clock-LEAP))
			spread_ = smoothstep(.5,1.,u)*(1.-smoothstep(.2,.7,clock-LEAP))
			nod = lerpf(-.25,.10,smoothstep(.45,1.,u))
			for i in 2:
				reach[i] = handle()+Vector3(-.26 if i == 0 else .26,.10,-.05)
			pull = .05
			time = .08
		Act.DIZZY:
			# He holds his head and goes around in circles.
			var much := smoothstep(0.,.25,clock)*(1.-smoothstep(DIZZY_FOR-.4,DIZZY_FOR,clock))
			lean = -.16*exp(-clock*3.)+.10*sin(clock*3.1)*much
			tip = .17*cos(clock*3.1)*much
			crouch = .30*much
			nod = .10+.12*sin(clock*3.1+1.)*much
			bite = .35
			reach = [Vector3(-1.08,1.28,.72),Vector3(1.08,1.28,.72)]
			pull = .16
			time = .16
		Act.HORNS:
			angry = 1.
			bite = .30
			lean = .52
			nod = .34
			crouch = .45
			cower = .5
			reach = [Vector3(-1.45,-.62,-.30),Vector3(1.45,-.62,-.30)]
			if running:
				bite = .7
				lean = .62
				spread_ = .5
				tip = .07*sin(clock*19.*.5)
				reach = [Vector3(-1.55,-.10,-.75),Vector3(1.55,-.10,-.75)]
				time = .12
			else:
				# He paws the ground like a bull.
				tip = .05*sin(clock*5.)
		Act.SNOW:
			angry = .8
			bite = .45
			# Down for the snow, and forward with it.
			var since: float = clock-.55-(launched-1)*ROLL_GAP[stage] if launched else clock-.55
			var shove := smoothstep(ROLL_AIM[stage]*.72,ROLL_AIM[stage],since)*(1.-smoothstep(ROLL_AIM[stage]+.12,ROLL_AIM[stage]+.36,since)) if launched else 0.
			crouch = .85-.35*shove
			lean = .34+.16*shove
			nod = -.22
			var wring := .22*sin(clock*8.5)*(1.-shove)
			reach = [Vector3(-.62,-1.00+.55*shove+wring,1.10+.55*shove),Vector3(.62,-1.00+.55*shove-wring,1.10+.55*shove)]
			pull = .12
			time = .16
		Act.ROAR:
			var up := smoothstep(0.,.24,clock)*(1.-smoothstep(1.2,1.55,clock))
			bite = up
			angry = 1.
			lean = -.24*up
			nod = -.30*up
			spread_ = .8*up
			twist = .10*sin(clock*5.)*up
			reach = [Vector3(-1.72,1.35,.45).lerp(reach[0],1.-up),Vector3(1.72,1.35,.45).lerp(reach[1],1.-up)]
			time = .16
			pull = .14
	if age < 1.9:
		# On his way down, and into his knees.
		var t := age/1.05
		var down := smoothstep(.98,1.02,t)
		seat = HOME+Vector3.UP*(9.*(1.-t*t) if t < 1. else 0.)
		high = seat.y-GROUND
		tuck = .6*(1.-down)
		spread_ = 1.2*(1.-smoothstep(1.05,1.45,age))
		crouch = 1.15*down*(1.-smoothstep(1.35,1.85,age))
		nod = .45*(1.-smoothstep(1.55,1.85,age))
		lean = .22*down*(1.-smoothstep(1.4,1.85,age))
		reach = [Vector3(-1.5,1.1-1.6*down,.4),Vector3(1.5,1.1-1.6*down,.4)]
		time = .08
		pull = .08
	nerves.advance(dt,angry*.85,bite)
	if act == Act.DIZZY:
		nerves.pain = .1
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.12,hurt),.09 if hurt > 0. else .34,dt)
	# Which way he looks: at you, and all the way around when he has run past you.
	var gaze := prey-seat
	var want := clampf(atan2(gaze.x,maxf(.6,absf(gaze.z))),-.40,.40)
	if act == Act.HORNS:
		var back := launched%2 == 1
		want = PI if back else 0.
	facing = nerves.ease_to("facing",want,.05 if running else .22,dt)
	# How fast he moves drives his bells and his coat.
	if dt > 0.:
		var now := (seat-last)/dt if last != Vector3.INF else Vector3.ZERO
		push = push.lerp((now-speed)/dt,1.-exp(-dt*24.)).limit_length(60.)
		speed = now
	last = seat
	var flat := Vector2(speed.x,speed.z).length()
	if high < .05 and flat > .3:
		stride += dt*minf(flat,9.)*3.2
	body.position = Vector3(seat.x,seat.y,seat.z)
	body.rotation = Vector3(0.,facing,0.)
	var knees := nerves.ease_to("crouch",crouch,time*.7,dt)
	var bow := nerves.ease_to("lean",lean,time,dt)
	var roll_ := nerves.ease_to("tip",tip,time,dt)
	var turn_ := nerves.ease_to("twist",twist,time,dt)
	var step := sin(stride)*clampf(flat*.4,0.,1.)
	trunk.position = Vector3(.07*step,-.36*knees+.05*absf(step)-.04*flinch,-.10*flinch)
	trunk.rotation = Vector3(bow-.10*flinch,turn_,roll_+.06*step+nerves.cock*.10)
	trunk.scale = Vector3(1.+.07*knees,1.-.12*knees+.010*nerves.heave,1.+.07*knees)
	var tucked := nerves.ease_to("tuck",tuck,.09,dt)
	for i in 2:
		var s := -1. if i == 0 else 1.
		var lift := maxf(0.,s*sin(stride))*clampf(flat*.3,0.,1.)
		if act == Act.HORNS and not running and i == 1:
			lift = maxf(lift,.55*maxf(0.,sin(clock*5.)))
		feet[i].position = rests[feet[i]]+Vector3(0.,.42*tucked+.30*lift,-.16*tucked+.20*lift*(1. if running else .3)-(.38*maxf(0.,sin(clock*5.-1.1)) if act == Act.HORNS and not running and i == 1 else 0.))
		feet[i].rotation = Vector3(.55*tucked+.40*lift,-s*.18,0.)
	head.position = rests[head]+Vector3(0.,-.22*nerves.ease_to("cower",cower,.2,dt),.06*nerves.rage)
	head.rotation = Vector3(nerves.ease_to("nod",nod,time,dt)-.14*flinch+.02*sin(age*1.05),nerves.ease_to("look",clampf(want-facing,-.4,.4)*.6,.3,dt),nerves.cock*1.1*(1.-.8*nerves.rage))
	jaw.rotation.x = .05+.66*nerves.jaw+.02*sin(age*1.3)
	cap.rotation = Vector3(.05*sin(age*1.3),0.,.05*sin(age*1.1))
	tuft.rotation = Vector3(-bow*.6,0.,-roll_*1.2+.08*sin(age*1.9))
	for i in 2:
		strings[i].rotation = Vector3(-(bow+head.rotation.x)*.8+.08*sin(age*1.7+i),0.,-(trunk.rotation.z+head.rotation.z)*.9+.06*sin(age*1.4+i*2.))
	hold_bell(dt,time)
	for i in 2:
		stretch(i,follow("paw%d" % i,reach[i],pull,dt),dt)
	fluff_up(dt,spread_,flat)
	ring_bells(dt)
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	hides["Metal"].set_shader_parameter("glow",.10+(1.3*(.5+.5*sin(clock*7.)) if gaping() else 0.)+1.6*exp(-struck*2.4))
	if square:
		square.shade(Vector3(seat.x,0.,seat.z+.1),1.55,high)
	face.express(nerves,prey,flare()*.45)
	sparkle(dt)

var last := Vector3.INF

# An arm points from its shoulder to where the paw should be, and gets a little longer if it has to.
func stretch(i: int, goal: Vector3, _dt: float) -> void:
	var arm := arms[i]
	var straight: Vector3 = rests[paws[i]]
	var way := goal-arm.position
	var long := clampf(way.length()/straight.length(),.82,1.42)
	arm.quaternion = Quaternion(straight.normalized(),way.normalized())
	arm.scale = Vector3.ONE*long
	paws[i].scale = Vector3.ONE/sqrt(long)
	paws[i].rotation = Vector3(-.35*nerves.rage,0.,0.)

# The coat stands off when he falls, and swings after him when he turns.
func fluff_up(dt: float, wide: float, flat: float) -> void:
	var stand := nerves.ease_to("stand",wide+.25*clampf(flat/8.,0.,1.),.11,dt)
	var drag := follow("drag",(body.basis.inverse()*push).limit_length(40.)*.006,.16,dt)
	for i in 3:
		var loose_: float = [1.25,.9,.6][i]
		var breath := .012*sin(age*1.05-i*.6)
		coats[i].scale = Vector3(1.+.13*stand*loose_+breath,1.-.14*stand*loose_,1.+.13*stand*loose_+breath)
		coats[i].rotation = Vector3(clampf(drag.z*loose_,-.22,.22),0.,clampf(-drag.x*loose_,-.22,.22)-.4*trunk.rotation.z*loose_+.022*sin(age*1.3+i*1.4))

# Every bell hangs on its own and swings after him.
func ring_bells(dt: float) -> void:
	var tug := body.basis.inverse()*push
	belt.rotation = Vector3(-.35*trunk.rotation.x,0.,-.25*trunk.rotation.z)
	for i in bells.size():
		var bell := bells[i]
		var out: Vector3 = bell.out
		var across := Vector3.UP.cross(out)
		var h := minf(dt,1./30.)
		bell.speed += (-46.*bell.swing-1.7*bell.speed-tug.dot(across)*.55)*h
		bell.swing = clampf(bell.swing+bell.speed*h,-.85,.85)
		bell.rise += (-40.*(bell.lift-.05)-2.6*bell.rise-tug.dot(out)*.50)*h
		bell.lift += bell.rise*h
		if bell.lift < 0.:
			bell.lift = 0.
			bell.rise = absf(bell.rise)*.25
		bell.lift = minf(bell.lift,1.1)
		bell.node.basis = Basis(out.cross(Vector3.UP),bell.lift)*Basis(out,bell.swing)

# --- The great bell ---

func toll_phase() -> float:
	return clock*(.95+.35*stage*.5)

# Where he holds it, in his own space. The bell swings from side to side, wider and wider.
func handle() -> Vector3:
	if act == Act.SLAM:
		var u := clampf(clock/LEAP,0.,1.)
		var up := Vector3(0.,.95,1.20)
		var down := Vector3(0.,-.34+(.40*maxf(0.,sin((clock-LEAP)/SECOND*PI)) if clock > LEAP and launched < volley else 0.),1.42)
		return up.lerp(down,smoothstep(.45,1.,u))
	return Vector3(.34*toll,-.62+.34*smoothstep(0.,.5,clock)+.12*absf(toll),1.44)

func hold_bell(dt: float, _time: float) -> void:
	var used := act in [Act.TOLL,Act.SLAM] or act == Act.DIZZY and clock < 1.1
	if not used:
		if great.visible:
			great.scale = great.scale.move_toward(Vector3.ONE*.01,dt*5.)
			great.visible = great.scale.x > .02
		toll = 0.
		return
	if not great.visible:
		great.show()
		great.scale = Vector3.ONE*.05
	var full := Vector3.ONE*.92
	if act == Act.DIZZY:
		# It flies back into his face, and drops.
		var back := smoothstep(0.,.10,clock)*(1.-smoothstep(.16,.45,clock))
		var fall := smoothstep(.30,.75,clock)
		great.position = Vector3(.10*fall,1.30-1.55*fall*fall,1.62+.28*fall)
		great.rotation = Vector3(1.05*back-.35*fall,0.,.35*fall)
		great.scale = great.scale.lerp(full*(1.-smoothstep(.85,1.1,clock)),.4)
		clapper.rotation.x = .5*sin(clock*22.)*exp(-clock*3.)
		return
	great.scale = great.scale.move_toward(full,dt*3.2)
	if act == Act.TOLL:
		var before := toll
		toll = sin(TAU*.5*toll_phase()*2.*.5*1.6)*smoothstep(.1,.9,breath_drawn())*(1.+.25*stage)
		# At the end of each swing the clapper hits.
		if dt > 0. and (toll-before)*swinging < 0. and clock > .45:
			made.emit("bab_ding")
		swinging = toll-before
	great.position = follow("handle",handle(),.10 if act == Act.TOLL else .03,dt)
	great.rotation = Vector3(-.10,0.,nerves.ease_to("swing",.62*toll if act == Act.TOLL else 0.,.06,dt))
	clapper.rotation = Vector3(0.,0.,-1.1*great.rotation.z)

var swinging := 0.

# --- Snow in the air, stars around his head, and gold dust ---

func scatter(at: Vector3, much: float) -> void:
	for i in fluff.size():
		var puff := fluff[i]
		var a := TAU*i/fluff.size()+rng.randf_range(-.2,.2)
		puff.life = rng.randf_range(.55,.95)
		puff.at = at+Vector3(cos(a),0.,sin(a)*.8)*rng.randf_range(.2,.7)*much
		puff.way = Vector3(cos(a)*rng.randf_range(1.2,3.0),rng.randf_range(2.2,4.6),sin(a)*rng.randf_range(1.,2.4)+.6)*much

func sparkle(dt: float) -> void:
	for puff in fluff:
		if puff.life <= 0.:
			continue
		puff.life -= dt
		puff.way.y -= 11.*dt
		puff.at += puff.way*dt
		puff.at.y = maxf(.05,puff.at.y)
		puff.node.visible = puff.life > 0.
		puff.node.position = puff.at
		puff.node.scale = Vector3.ONE*clampf(puff.life*2.4,.01,1.)
	for i in glints.size():
		var item := glints[i]
		var t := burst/.95
		item.visible = t < 1.
		if item.visible:
			var a := i*2.4
			item.position = burst_at+Vector3(cos(a),absf(sin(a))+.2,.5+.5*sin(3.*a))*sqrt(t)*(.9+.3*(i%4))-Vector3.UP*t*t*1.6
			item.scale = Vector3.ONE*maxf(.001,.16*sin(PI*t))
			item.rotation.z = a+t*4.
	var silly := smoothstep(.15,.40,clock)*(1.-smoothstep(DIZZY_FOR-.4,DIZZY_FOR,clock)) if act == Act.DIZZY and alive else 0.
	for i in stars.size():
		var a := age*3.4+TAU*i/stars.size()
		stars[i].visible = silly > .01
		stars[i].position = head.global_position+Vector3(cos(a)*1.10,1.02+.10*sin(a*2.),sin(a)*.75+.1)
		stars[i].rotation.z = age*2.+i
		stars[i].scale = Vector3.ONE*(.20+.04*sin(age*6.+i))*maxf(.001,silly)
	for piece in debris:
		if piece.still:
			continue
		var node: Node3D = piece.node
		piece.way.y -= 11.*dt
		node.position += piece.way*dt
		node.rotation += piece.turn*dt
		if node.position.y < .32 and piece.way.y < 0.:
			node.position.y = .32
			if piece.way.y > -2.4:
				piece.still = true
			else:
				scatter(node.position,.5)
			piece.way *= Vector3(.45,-.30,.45)
			piece.turn *= .35

# There was never anybody inside. The costume falls in on itself, and where it lies something is growing.
func perish(t: float) -> void:
	fallen = t
	lane.hide()
	var dt := 1./60.
	age += dt
	clock += dt
	burst += dt
	struck += dt
	great.hide()
	var ready := smoothstep(0.,.10,t)
	var fall := smoothstep(.12,.40,t)
	var heap := smoothstep(.30,.48,t)
	seat = seat.lerp(Vector3(seat.x,GROUND,clampf(seat.z,-2.6,.6)),.12)
	facing = lerp_angle(facing,0.,.06)
	body.position = seat
	body.rotation = Vector3(0.,facing,0.)
	last = seat
	push = push.lerp(Vector3.ZERO,.1)
	nerves.advance(dt,0.,.9*(1.-fall))
	nerves.pain = .1
	# He stretches once more. Then the air goes out of him: each layer of his coat sinks onto the one below, and his mask lands on top.
	var up := ready*(1.-fall)
	trunk.position = Vector3(0.,.10*up,0.)
	trunk.rotation = Vector3(-.16*up,.10*sin(age*3.)*(1.-fall),.06*sin(age*4.)*(1.-fall))
	trunk.scale = Vector3.ONE
	core.scale = Vector3(1.,lerpf(1.,.12,fall),1.)
	core.position = Vector3(0.,-1.40*fall,0.)
	for i in 3:
		coats[i].position = (rests[coats[i]] as Vector3).lerp(Vector3(0.,-1.42+.20*i,.05*i),fall)
		coats[i].scale = coats[i].scale.lerp(Vector3(1.+.16*fall,lerpf(1.,.36,fall),1.+.16*fall),.16)
		coats[i].rotation = coats[i].rotation.lerp(Vector3(.05*fall,.3*i*fall,(.06-.05*i)*fall),.08)
	belt.position = (rests[belt] as Vector3).lerp(Vector3(0.,-1.32,0.),fall)
	head.position = (rests[head] as Vector3).lerp(Vector3(-.10,-.62,.62),heap)+Vector3(0.,.10*up,0.)
	head.scale = Vector3.ONE*lerpf(1.,.86,heap)
	head.rotation = head.rotation.lerp(Vector3(-.36*up-.52*heap,-.10*heap,.26*heap),.14)
	jaw.rotation.x = lerpf(jaw.rotation.x,lerpf(.75,.30,fall),.14)
	for i in 2:
		var s := -1. if i == 0 else 1.
		arms[i].position = (rests[arms[i]] as Vector3).lerp(Vector3(s*1.05,-1.22,.35),fall)
		var goal := Vector3(s*lerpf(1.55,1.95,fall),1.55*up-1.42*fall,.5+.55*fall)
		stretch(i,follow("paw%d" % i,goal,.16,dt),dt)
		feet[i].position = rests[feet[i]]+Vector3(s*.30*fall,0.,.55*fall)
		feet[i].rotation = Vector3(-.9*fall,s*.5*fall,0.)
	# And there is something green.
	var grown := smoothstep(.60,.92,t)
	bloom.visible = grown > .01
	bloom.position = Vector3(.78,-1.25,.75)
	bloom.rotation = Vector3(.05*sin(age*1.7),-.25,-.12+.05*sin(age*1.3))
	bloom.scale = Vector3.ONE*maxf(.001,1.5*grown)*Vector3(1.-.25*sin(PI*grown),1.,1.-.25*sin(PI*grown))
	ring_bells(dt)
	if t < .30 and fposmod(age,.16) < dt:
		for bell in bells:
			bell.speed += 2.2*(1. if rng.randf() < .5 else -1.)
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	face.express(nerves,prey,0.)
	# The eyes go out one after the other. There is only a dark mask left.
	for i in face.eyes.size():
		var out := t < .34+.07*i
		face.eyes[i].pivot.visible = out
		model.find_child("Eye"+["L","R"][i],true,false).visible = out
	if t > .30 and t-dt/3.6 <= .30:
		scatter(Vector3(seat.x,.3,seat.z+.4),1.3)
		if square:
			square.stamp(Vector3(seat.x,0.,seat.z),1.3)
	if square:
		square.shade(Vector3(seat.x,0.,seat.z+.1),1.7,0.)
		square.cheer = smoothstep(.55,.80,t)
	sparkle(dt)
