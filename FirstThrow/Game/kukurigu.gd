extends "res://creature.gd"
# Kukurigu, the second boss: a weathercock that woke up and doesn't want to let the morning come. He has four attacks.
#   peck      a lane shows where he will jump, ahead of you if you walk. After the last peck his beak is stuck in the roof.
#   crow      he breathes in and his throat fills. Burst it with the sun, or he crows: walls of noise, each with one hole in it.
#   plumes    feathers hang in the air, take aim one after another and shoot.
#   vane      the arrow he sits on grows and swings over the roof. Jump.
# He loses two tail feathers at two thirds and at one third of his health, and gets faster each time. With every heart it gets lighter.
signal woke
signal broke                    # an attack is over before it was finished: its sounds stop
signal shed(at: Vector3)

enum Act { REST, PECK, STUCK, CROW, WAVES, PLUMES, VANE, CHOKE, ROAR }
const Beam := preload("res://aim_beam.gd")
const Roof := preload("res://daybreak_roof.gd")
const TITLE := "Kukurigu"
const CRY := "Burst!"
const WAVE := "Arrow"
const SIZE := .80
const POLE := Vector3(0.,.86,-1.95)                  # the arrow turns around this
const PERCH := Vector3(0.,.93+1.52*SIZE,-1.95)       # and this is his middle when he sits on it
const ARRIVAL := 2.9
const PAUSE := [1.05,.85,.65]
const WALL := 1.25           # he never aims deep into the wall, where you would turn around
const AIM := [.98,.68]       # before the first peck, and before the next ones
const STILL := .42           # so long the lane no longer moves
const LEAP := .36
const HALF := .78            # half as wide as the lane
const STUCK_FOR := [2.3,2.0,1.7]
const BREATH := [2.0,1.75,1.5]
const FEAST := 3             # what one sun in his throat costs him
const SYLLABLE := [1.02,.96,.90]
const SPEED := 6.2           # of a wall
const MOUTH := -.6           # where the walls start
const ROOM := .45            # so far from the middle of the hole you are still inside
const FLOAT_UP := .62
const PLUME_GAP := [.72,.65,.58]
const DART_AIM := .72
const DART_STILL := .36          # enough to get out of the beam, even from the wall
const DART_FLIGHT := .24
const TOUCH := .36
const GROW := 1.20
const HALF_TURN := [1.60,1.32,1.16]
const CLEAR := .60           # jump higher than this and the arrow passes under you
const LOW := .55             # how high it swings
const ALWAYS_BENT := .10

var act := Act.REST
var pause := ARRIVAL
var stage := 0
var most := 30
var hearts := 30
var bag: Array[int] = []
var volley := 1
var launched := 0
var leaping := false
var locked := Vector3.ZERO       # where the next peck goes
var from := Vector3.ZERO
var from_tilt := 0.
var side := 1.
var crossed := 0
var mercy := 0.
var prey := Vector3(0,2.,5.75)
var pace := Vector3.ZERO         # how fast you are walking, and where to
var roof: Roof                   # his arrow is a part of it
var lane := preload("res://charge_lane.gd").new()
var walls: Array[Dictionary] = []
var darts: Array[Dictionary] = []
var chips: Array[Dictionary] = []    # tiles that fly
var last_hole := 0.
var rng := RandomNumberGenerator.new()

var model: Node3D = preload("res://art/kukurigu.glb").instantiate()
var head: Node3D
var jaw: Node3D
var comb: Node3D
var sack: Node3D
var wattles: Array[Node3D] = []
var wings: Array[Node3D] = []
var hands: Array[Node3D] = []
var legs: Array[Node3D] = []
var tail: Node3D
var plumes := [[],[]]
var hides := {}
var glints: Array[MeshInstance3D] = []
var burst := 9.
var burst_at := Vector3.ZERO
var seat := PERCH                # where his middle is
var tilt := 0.                   # how far he leans over
var beat := 0.
var morning := 0.

func _init() -> void:
	nerves = Nerves.new(41)
	rng.randomize()
	cues = ["kuku_breath","kuku_vane","kuku_stuck"]

func _ready() -> void:
	add_child(body)
	body.add_child(model)
	model.scale = Vector3.ONE*SIZE
	hides = {"Skin":Decor.skin("kukurigu",{"rim_tone":Vector3(1.,.80,.60)}),
		"Comb":Decor.skin("kukurigu",{"rim_tone":Vector3(1.,.70,.40),"cool":Vector3(1.0,.10,.02),"hot":Vector3(1.8,.50,.06),"glow":.5,"sway":.05}),
		"Sack":Decor.skin("kukurigu",{"rim_tone":Vector3(1.,.75,.70),"inner":.30,"rough":.12,"glow":.3,"cool":Vector3(1.,.12,.08)})}
	Decor.dress(model,hides)
	head = model.find_child("Head",true,false)
	jaw = model.find_child("Jaw",true,false)
	comb = model.find_child("Comb",true,false)
	sack = model.find_child("Sack",true,false)
	tail = model.find_child("Tail",true,false)
	for i in 2:
		var name: String = ["L","R"][i]
		wattles.append(model.find_child("Wattle"+name,true,false))
		wings.append(model.find_child("Wing"+name,true,false))
		hands.append(model.find_child("Hand"+name,true,false))
		legs.append(model.find_child("Leg"+name,true,false))
		for k in 3:
			plumes[i].append(model.find_child("Tail%s%d" % [name,k],true,false))
		var socket: Node3D = model.find_child("Eye"+name,true,false)
		face.add_ball(socket,Vector3.ZERO,Vector3(.236,.236,.196))
		face.add_eye(socket,Vector3.ZERO,Vector3(.239,.239,.199),Color(1.,.74,.03),face.eyelid(),Color("f3203c"),Color("5a0420"),Color(1.,.10,.01))
	add_child(face)
	add_child(lane)
	var loose: Node3D = model.find_child("Dart",true,false)
	loose.hide()
	var sheet := QuadMesh.new()
	sheet.size = Vector2(7.2,4.2)
	for i in 4:
		var wall := MeshInstance3D.new()
		wall.mesh = sheet
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://sound_wall.gdshader")
		wall.material_override = paint
		wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wall.custom_aabb = AABB(Vector3(-4,-3,-1),Vector3(8,6,2))
		add_child(wall)
		wall.hide()
		walls.append({"node":wall,"paint":paint,"live":false,"z":0.,"hole":0.,"from":0.,"life":0.,"spent":true})
	for i in 5:
		var dart: Node3D = loose.duplicate()
		for part: MeshInstance3D in dart.find_children("*","MeshInstance3D",true,false):
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(dart)
		dart.hide()
		var beam := Beam.new()
		add_child(beam)
		darts.append({"node":dart,"beam":beam,"at":Vector3.ZERO,"to":Vector3.ZERO,"state":0,"root":Vector3.ZERO})
	glints = Shapes.make_glints(self,34)
	hide()

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	home = PERCH
	act = Act.REST
	pause = ARRIVAL
	mercy = 0.
	bag.clear()
	pace = Vector3.ZERO
	seat = PERCH
	tilt = 0.
	burst = 9.
	for chip in chips:
		chip.life = 0.
		chip.node.hide()
	morning = dawn_for(hearts)
	for item in glints:
		item.hide()
	gild(-99.)
	face.show()
	model.scale = Vector3.ONE*SIZE
	trim_tail()
	if living:
		pose(0.)

func settle_in(place: Node3D) -> void:
	roof = place

func trim_tail() -> void:
	for i in 2:
		for k in 3:
			plumes[i][k].visible = k >= stage

# How much health he has left. Called whenever that changes, and when a saved fight is resumed.
func feel(left: int) -> void:
	hearts = left
	var now := 0 if left*3 > most*2 else (1 if left*3 > most else 2)
	if left == 0 or not alive or age == 0.:
		stage = now
		morning = dawn_for(left)
		trim_tail()
		return
	while stage < now:
		burst_at = plumes[0][stage].global_position+Vector3(0,.9,.4)
		stage += 1
		trim_tail()
		burst = 0.
		cancel()
		act = Act.ROAR
		clock = 0.
		made.emit("kuku_roar")
		shed.emit(burst_at)

func cancel() -> void:
	broke.emit()
	lane.hide()
	act = Act.REST
	pause = maxf(pause,.9)
	leaping = false
	for wall in walls:
		wall.live = false
		wall.spent = true
		wall.node.hide()
	for dart in darts:
		dart.state = 0
		dart.node.hide()
		dart.beam.hide()
	if roof:
		roof.hold(0.,Roof.REST,POLE.y)

# How light it is: he holds on to the last part of the night until the end.
func dawn_for(left: int) -> float:
	return .74*(1.-left/float(maxi(1,most)))

func daylight() -> float:
	return morning if alive else lerpf(morning,1.,smoothstep(.04,.50,fallen))

func center() -> Vector3:
	return body.to_global(Vector3(0,.46,.12)*SIZE)

func radii() -> Vector3:
	if age < 1.9:
		return Vector3.ZERO
	var lean := clampf(tilt/1.05,0.,1.)
	# While he breathes in, his throat is in front, and the sun should find it first.
	return Vector3(.92,1.20,.62 if gaping() else .84).lerp(Vector3(.98,.92,1.25),lean)

func crest() -> Vector3:
	return head.global_position+Vector3(1.15,.55,.3)

# The full throat is a target of its own.
func gaping() -> bool:
	return alive and act == Act.CROW and clock > .34

func mouth() -> Vector3:
	return sack.to_global(Vector3(0,-.33,.24))

const GULLET := Vector3(.56,.50,.50)

func swallow() -> bool:
	if not gaping():
		return false
	broke.emit()
	act = Act.CHOKE
	clock = 0.
	burst = 0.
	burst_at = mouth()
	made.emit("kuku_pop")
	return true

func breath_drawn() -> float:
	return clampf(clock/BREATH[stage],0.,1.) if act == Act.CROW else 1.

func busy() -> bool:
	return act in [Act.PECK,Act.CROW,Act.WAVES,Act.PLUMES,Act.VANE]

func warning() -> float:
	match act:
		Act.PECK:
			return -1. if leaping else clock/AIM[mini(1,launched)]
		Act.CROW:
			return breath_drawn()
	return -1.

# Every attack comes up once before any of them comes up again. In the last third he pecks twice as often.
func pick() -> int:
	if bag.is_empty():
		bag = [Act.PECK,Act.CROW,Act.PLUMES,Act.VANE]
		if stage == 2:
			bag.append(Act.PECK)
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
	marked.emit()
	match act:
		Act.PECK:
			volley = stage+1
			leaping = false
			locked = ahead(viewer,AIM[0]+LEAP)
			made.emit("kuku_cluck")
		Act.CROW:
			made.emit("kuku_breath")
		Act.PLUMES:
			volley = 3+stage
			for i in darts.size():
				# Left and right of him in turn, so that you never lose sight of his face.
				darts[i].root = PERCH+[Vector3(-2.35,.80,1.),Vector3(2.35,.80,1.),Vector3(-3.10,.0,1.1),Vector3(3.10,.0,1.1),Vector3(-3.75,.85,1.2)][i]
				darts[i].at = darts[i].root
				darts[i].to = Vector3(viewer.x,1.40,viewer.z)
				darts[i].state = 1 if i < volley else 0
			made.emit("kuku_pluck")
		Act.VANE:
			volley = stage+1
			crossed = 0
			side = 1. if rng.randf() < .5 else -1.
			made.emit("kuku_vane")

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
		mercy = 1.3          # so that no attack takes more than two
	resolved.emit(hit)

# Where you will be in a while, as long as you go on like this.
func ahead(viewer: Vector3, seconds: float) -> Vector3:
	var spot := viewer+pace*(seconds+.05)
	return Vector3(clampf(spot.x,-WALL,WALL),0.,clampf(spot.z,4.4,9.4))

func advance(dt: float, viewer: Vector3, height: float, _turn: bool) -> void:
	# Your speed over the last quarter of a second tells him where you will be.
	var step := (viewer-prey)/maxf(dt,.0001)
	step.y = 0.
	pace = pace.lerp(step.limit_length(4.),1.-exp(-dt*8.))
	prey = viewer
	mercy = maxf(0.,mercy-dt)
	clock += dt
	match act:
		Act.REST:
			pause -= dt
			if pause <= 0.:
				begin(pick(),viewer)
		Act.PECK:
			peck(dt,viewer)
		Act.STUCK:
			if clock >= STUCK_FOR[stage]:
				made.emit("kuku_free")
				rest()
		Act.CROW:
			if clock >= BREATH[stage]:
				act = Act.WAVES
				clock = 0.
				launched = 0
				volley = stage+2
				last_hole = viewer.x
				fired.emit()
		Act.WAVES:
			if launched < volley and clock >= launched*SYLLABLE[stage]:
				send(viewer)
			elif launched == volley and not walls.any(func(wall: Dictionary) -> bool: return not wall.spent):
				rest()
		Act.PLUMES:
			shoot(dt,viewer)
		Act.VANE:
			swing(viewer,height)
		Act.CHOKE:
			if clock >= 2.1:
				rest()
		Act.ROAR:
			if clock >= 1.5:
				rest()
	for wall in walls:
		if wall.live:
			roll(wall,dt,viewer)
	pose(dt)

# --- Peck ---

# Where his middle is when the beak goes into the roof. It lands in front of you, and the tiles it breaks fly down the lane.
func blow(at: Vector3) -> Vector3:
	return Vector3(at.x,.90,at.z-3.65)

func peck(dt: float, viewer: Vector3) -> void:
	if not leaping:
		var wait: float = AIM[mini(1,launched)]
		if clock < wait-STILL:
			locked = locked.lerp(ahead(viewer,wait-clock+LEAP),1.-exp(-dt*12.))
		lane.aim_at(Vector3(seat.x*.5,0.,minf(seat.z,locked.z-3.8)),locked,HALF)
		lane.timing(clock/(wait+LEAP))
		if clock >= wait:
			leaping = true
			clock = 0.
			from = seat
			from_tilt = tilt
			fired.emit()
			made.emit("kuku_leap")
		return
	var t := minf(1.,clock/LEAP)
	var goal := blow(locked)
	seat = from.lerp(goal,t)+Vector3.UP*.55*4.*t*(1.-t)*(1.-.5*t)
	tilt = lerpf(from_tilt,1.05,smoothstep(.25,1.,t))
	lane.timing(1.)
	if t < 1.:
		return
	lane.hide()
	leaping = false
	clock = 0.
	launched += 1
	burst = 0.
	burst_at = Vector3(locked.x,.12,locked.z-2.80)
	scatter()
	made.emit("kuku_peck")
	land(absf(viewer.x-locked.x) < HALF and viewer.z <= locked.z+.7 and viewer.z > locked.z-3.2,true)
	# A cactus can hurt him so much that he has other things on his mind now.
	if act != Act.PECK or not alive:
		return
	if launched == volley:
		act = Act.STUCK
		made.emit("kuku_stuck")
	else:
		locked = ahead(viewer,AIM[1]+LEAP)
		marked.emit()

func scatter() -> void:
	if not roof:
		return
	while chips.size() < 13:
		var node: MeshInstance3D = roof.tile.duplicate()
		add_child(node)
		chips.append({"node":node,"at":Vector3.ZERO,"way":Vector3.ZERO,"turn":Vector3.ZERO,"life":0.})
	for chip in chips:
		chip.life = rng.randf_range(.9,1.3)
		chip.at = burst_at+Vector3(rng.randf_range(-.34,.34),.05,rng.randf_range(-.2,.3))
		chip.way = Vector3(rng.randf_range(-1.1,1.1),rng.randf_range(2.4,5.4),rng.randf_range(4.2,9.))
		chip.turn = Vector3(rng.randf_range(-9.,9.),rng.randf_range(-7.,7.),rng.randf_range(-9.,9.))
		chip.node.rotation = Vector3(rng.randf()*TAU,rng.randf()*TAU,0.)

func tumble(dt: float) -> void:
	for chip in chips:
		if chip.life <= 0.:
			continue
		chip.life -= dt
		chip.way.y -= 13.*dt
		chip.at += chip.way*dt
		if chip.at.y < .10 and chip.way.y < 0.:
			chip.at.y = .10
			chip.way *= Vector3(.55,-.32,.50)
			chip.turn *= .5
		var node: MeshInstance3D = chip.node
		node.visible = chip.life > 0.
		node.position = chip.at
		node.rotation += chip.turn*dt
		node.scale = Vector3.ONE*clampf(chip.life*4.,.01,1.)

# --- Crow ---

# One syllable. The hole is never where you already stand, and always near enough.
func send(viewer: Vector3) -> void:
	var near := viewer.x if launched == 0 else last_hole
	var way := 1. if rng.randf() < .5 else -1.
	if absf(near+way*.8) > 1.15:
		way = -way
	var hole := clampf(near+way*rng.randf_range(.80,1.25),-1.15,1.15)
	last_hole = hole
	for wall in walls:
		if not wall.live:
			wall.live = true
			wall.spent = false
			wall.life = 1.
			wall.z = MOUTH
			wall.hole = hole
			wall.from = seat.x
			wall.node.show()
			break
	launched += 1
	made.emit("kuku_gu" if launched == volley else ("kuku_ri" if launched == 3 else "kuku_ku"))

func roll(wall: Dictionary, dt: float, viewer: Vector3) -> void:
	wall.z += SPEED*dt
	var grown := smoothstep(MOUTH-.6,2.6,wall.z)
	var node: MeshInstance3D = wall.node
	# It opens out of his beak, and the hole moves to its place.
	node.scale = Vector3(lerpf(.10,1.,grown),lerpf(.12,1.,grown),1.)
	node.position = Vector3(wall.from*(1.-grown),lerpf(seat.y+.75,2.1,grown),wall.z)
	wall.paint.set_shader_parameter("hole",Vector2(wall.hole*grown,1.35))
	if not wall.spent and wall.z >= viewer.z-.10:
		wall.spent = true
		land(absf(viewer.x-wall.hole) > ROOM)
	if wall.spent:
		wall.life -= dt*3.2
		if wall.life <= 0.:
			wall.live = false
			node.hide()
	wall.paint.set_shader_parameter("life",clampf(wall.life,0.,1.)*smoothstep(0.,.12,grown))

# --- Plumes ---

func shoot(dt: float, viewer: Vector3) -> void:
	var left := false
	for i in volley:
		var dart := darts[i]
		if dart.state == 0:
			continue
		left = true
		var t: float = clock-FLOAT_UP-i*PLUME_GAP[stage]
		var node: Node3D = dart.node
		var chest := Vector3(viewer.x,viewer.y-.60,viewer.z)
		node.show()
		if t < DART_AIM:
			# It floats out of his wing to its place, and turns toward you.
			var out := smoothstep(0.,FLOAT_UP,clock)
			dart.at = (seat+Vector3(0,.3,.2)).lerp(dart.root,out)+Vector3(0,.07*sin(age*2.1+i*1.7),0.)
			node.position = dart.at
			node.scale = Vector3.ONE*maxf(.01,1.45*out)
			if t > -.30 and t < DART_AIM-DART_STILL:
				var goal := ahead(viewer,DART_AIM-t+DART_FLIGHT)
				dart.to = dart.to.lerp(Vector3(goal.x,1.40,goal.z),1.-exp(-dt*13.))
			# It hangs upright, and tips over when it is its turn.
			look(node,Vector3(sin(age*1.3+i)*.12,-1.,.10).lerp((dart.to-dart.at).normalized(),smoothstep(-.42,.04,t)),0.)
			if t > 0.:
				dart.beam.point(dart.at,dart.to,t/.25,off(chest,dart) < TOUCH)
			if t >= 0. and t-dt < 0.:
				marked.emit()
			continue
		if dart.state == 1:
			dart.state = 2
			fired.emit()
			made.emit("kuku_dart")
			dart.beam.hide()
		var u := (t-DART_AIM)/DART_FLIGHT
		var before := node.position
		node.position = dart.at.lerp(dart.to,u)
		look(node,dart.to-dart.at,u*9.)
		var near := Geometry3D.get_closest_point_to_segment(chest,before,node.position)
		var hit := near.distance_to(chest) < TOUCH
		if hit or u >= 1.35:
			dart.state = 0
			node.hide()
			land(hit)
	if not left:
		rest()

# How far away from you a feather would pass.
func off(chest: Vector3, dart: Dictionary) -> float:
	return Geometry3D.get_closest_point_to_segment(chest,dart.at,dart.to+(dart.to-dart.at).normalized()*1.4).distance_to(chest)

func look(node: Node3D, way: Vector3, spin: float) -> void:
	var size_now := node.scale
	node.basis = Basis.looking_at(-way.normalized(),Vector3.UP if absf(way.normalized().y) < .9 else Vector3.BACK)*Basis(Vector3.BACK,spin)
	node.scale = size_now

# --- Vane ---

# The arrow lies across the roof, grows, and turns around its pole: one half turn for every third of his health he has lost, and one more.
func swing(viewer: Vector3, height: float) -> void:
	var speed: float = PI/HALF_TURN[stage]
	var u := clock-GROW
	var spread := reach(viewer)
	if u < 0.:
		var t := smoothstep(.20,1.,clock/GROW)
		if roof:
			roof.hold(0.,lerpf(Roof.REST,3.1,t),lerpf(POLE.y,LOW,smoothstep(.10,.55,clock/GROW)),lerpf(1.,1.9,t))
		return
	var turned := side*speed*u
	var total := PI*volley
	if absf(turned) < total:
		if crossed < volley and u >= crossing(viewer,crossed):
			crossed += 1
			land(height < CLEAR,true)
		if floorf(u/HALF_TURN[stage]) > floorf((u-1./60.)/HALF_TURN[stage]) or u < 1./60.:
			made.emit("kuku_swing")
		# It is long only while it points at the terrace. Otherwise it would hit the chimneys.
		var off_you := absf(wrapf(PI*.5+turned-heading_of(viewer),-PI*.5,PI*.5))
		if roof:
			roof.hold(turned,lerpf(3.1,spread,smoothstep(1.32,.70,off_you)),LOW,1.9)
		return
	var home_again := (absf(turned)-total)/speed
	if roof:
		var t := smoothstep(0.,.45,home_again)
		roof.hold(0.,lerpf(3.1,Roof.REST,t),lerpf(LOW,POLE.y,t),lerpf(1.9,1.,t))
	if home_again >= .55:
		rest()

# Which way you are, seen from the pole. 0 is straight ahead.
func heading_of(viewer: Vector3) -> float:
	return atan2(viewer.x-POLE.x,viewer.z-POLE.z)

func reach(viewer: Vector3) -> float:
	return Vector2(viewer.x-POLE.x,viewer.z-POLE.z).length()+.9

# When the arrow passes you for the nth time, counted from the moment it starts to turn.
func crossing(viewer: Vector3, n: int) -> float:
	return (PI*.5+side*heading_of(viewer)+PI*n)*HALF_TURN[stage]/PI

func wave_eta(viewer: Vector3) -> float:
	if act != Act.VANE or crossed >= volley:
		return -1.
	return maxf(0.,crossing(viewer,crossed)-(clock-GROW))

func instruction(viewer: Vector3) -> String:
	match act:
		Act.CHOKE:
			return "He can't breathe   ·   Keep throwing"
		Act.STUCK:
			return "His beak is stuck   ·   Keep throwing"
		Act.CROW:
			return "Burst his throat with the sun!"
		Act.PECK:
			var out := absf(viewer.x-locked.x) > HALF
			return "Stay here" if out and (leaping or clock > AIM[mini(1,launched)]-STILL) else "!Out of the lane!"
		Act.WAVES:
			for wall in walls:
				if wall.live and not wall.spent:
					return "Stay here" if absf(viewer.x-wall.hole) < ROOM else "!Stand in the hole!"
		Act.PLUMES:
			var chest := Vector3(viewer.x,viewer.y-.60,viewer.z)
			for dart in darts:
				if dart.beam.visible and off(chest,dart) < TOUCH:
					return "!Out of the red beam!"
			return "They aim ahead of you   ·   Turn around"
		Act.VANE:
			return "The arrow comes around   ·   Jump over it"
	return "Aim for Kukurigu" if age > ARRIVAL-.4 else ""

func linger(dt: float, _viewer: Vector3) -> void:
	if act != Act.REST:
		cancel()
	pose(dt)

# --- What you see. The attacks above never wait for it, apart from where he is when he jumps ---

func follow(name: String, goal: Vector3, time: float, dt: float) -> Vector3:
	return Vector3(nerves.ease_to(name+"x",goal.x,time,dt),nerves.ease_to(name+"y",goal.y,time,dt),nerves.ease_to(name+"z",goal.z,time,dt))

func pin(name: String, at: Vector3) -> void:
	for pair in [["x",at.x],["y",at.y],["z",at.z]]:
		nerves.ease_to(name+pair[0],pair[1],.1,0.)
		nerves.tracks[name+pair[0]].put(pair[1])

func pose(dt: float) -> void:
	if age < 1.55 and age+dt >= 1.55:
		woke.emit()
		made.emit("kuku_wake")
	if age == 0. and dt == 0. and alive:
		made.emit("kuku_creak")
	age += dt
	hurt = maxf(0.,hurt-dt)
	burst += dt
	morning = nerves.ease_to("morning",dawn_for(hearts),1.2,dt)
	var angry := 0.
	var bite := 0.
	var at := PERCH
	var lean := .04
	var time := .34
	var nod := ALWAYS_BENT       # his head: down is positive
	var open := 0.               # his wings: 0 folded, 1 spread
	var flap := 0.               # and how hard they beat
	var back := 0.               # swept back
	var full := .38              # his throat
	var fan := 1.                # his tail
	var claws := 0.
	match act:
		Act.PECK:
			angry = 1.
			back = 1.
			fan = .72
			if leaping:
				bite = .35
				nod = lerpf(-.30,.42,smoothstep(.3,1.,clock/LEAP))
				open = .75
				claws = 1.
			elif launched == 0:
				at = PERCH+Vector3(0,-.20,-.10)
				lean = -.16
				nod = -.30
				open = .30
			else:
				# He pulls out his beak and flutters up for the next one.
				at = Vector3(locked.x*.55,2.10,locked.z-5.0)
				lean = .06
				nod = -.24
				open = .80
				flap = .8
				claws = .7
				time = .20
		Act.STUCK:
			at = blow(locked)
			lean = 1.05
			nod = .42+.07*sin(clock*7.)*smoothstep(0.,.3,clock)
			open = .55
			flap = 1.25*smoothstep(.10,.35,clock)
			back = .7
			time = .10
			claws = .5+.4*sin(clock*9.)
		Act.CROW:
			var drawn := smoothstep(0.,.9,breath_drawn())
			angry = drawn
			at = PERCH+Vector3(0,.10*drawn,-.10*drawn)
			lean = -.20*drawn
			nod = lerpf(ALWAYS_BENT,-.46,drawn)
			open = .55*drawn
			full = lerpf(.38,1.28,smoothstep(.02,1.,breath_drawn()))
			bite = .22
		Act.WAVES:
			# He throws himself into every syllable.
			var since: float = clock-(launched-1)*SYLLABLE[stage]
			var shout := exp(-3.2*since)*smoothstep(0.,.07,since)
			angry = 1.
			bite = .35+.65*shout
			at = PERCH+Vector3(0,.12-.10*shout,.22*shout)
			lean = -.06+.24*shout
			nod = -.20+.34*shout
			open = .55+.55*shout
			full = lerpf(1.10,.50,launched/float(volley))+.18*shout
			fan = 1.+.16*shout
			time = .12
		Act.PLUMES:
			angry = .8
			open = .95*(1.-smoothstep(.35,.9,clock))+.20
			lean = .10*(1.-smoothstep(.2,.8,clock))
			nod = .16
		Act.VANE:
			# He lets go of the arrow and flutters over it.
			var up := smoothstep(.0,.55,clock/GROW)*(1.-smoothstep(0.,.35,clock-GROW-HALF_TURN[stage]*volley))
			at = PERCH+Vector3(0,.36*up,-.10)
			open = .62*up
			flap = 1.*up
			angry = .7
			nod = .20
			claws = .55*up
			time = .22
		Act.CHOKE:
			at = PERCH+Vector3(0,-.16,.12)
			lean = .34+.05*sin(clock*6.)*exp(-clock)
			nod = .36+.24*maxf(0.,sin(clock*7.4))*exp(-clock*.7)
			full = .10
			open = .16
			bite = .5+.4*maxf(0.,sin(clock*7.4))
			fan = .60
		Act.ROAR:
			var up := smoothstep(0.,.22,clock)*(1.-smoothstep(1.10,1.45,clock))
			at = PERCH+Vector3(0,.24*up,.05)
			lean = -.16*up
			nod = lerpf(ALWAYS_BENT,-.52,up)
			open = 1.1*up
			flap = .35*up
			bite = up
			angry = 1.
			fan = 1.+.30*up
			time = .22
	nerves.advance(dt,angry*.85,bite)
	if act == Act.CHOKE:
		nerves.pain = .1
	# Where he is. A jump is exact, everything else is soft.
	if leaping:
		pin("seat",seat)
		nerves.ease_to("lean",tilt,.1,0.)
		nerves.tracks["lean"].put(tilt)
	else:
		seat = follow("seat",at,time,dt)
		tilt = nerves.ease_to("lean",lean,time,dt)
	var calm := nerves.ease_to("calm",1. if act == Act.REST else .25,.5,dt)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.12,hurt),.09 if hurt > 0. else .34,dt)
	var to := prey-seat
	var heading := nerves.ease_to("heading",clampf(atan2(to.x,maxf(.6,to.z)),-.6,.6) if act not in [Act.STUCK] and not leaping else 0.,.32,dt)
	# He comes as what he was for a hundred years: a weathercock that turns in the wind. Then he opens his eyes.
	var turn_in := PI*(1.-smoothstep(.15,1.45,age))
	body.position = seat+Vector3(0,.035*sin(age*1.7)*calm+.03*flinch,-.12*flinch)
	body.rotation = Vector3(tilt-.10*flinch,heading*.45+turn_in,nerves.cock*.25*calm+.04*sin(age*1.1)*calm+(.10*sin(clock*8.5) if act == Act.STUCK else 0.))
	if roof and act != Act.VANE:
		roof.hold(turn_in,Roof.REST,POLE.y)
	var shake := nerves.ease_to("nod",nod,.07 if act in [Act.WAVES,Act.CHOKE,Act.PECK] else .20,dt)
	head.rotation = Vector3(shake-.16*flinch-.03*sin(age*1.3),heading*.55,nerves.cock*1.1*(1.-.8*nerves.rage))
	jaw.rotation.x = .03+.68*nerves.jaw+.02*sin(age*1.3)
	var throat := nerves.ease_to("throat",full,.10 if act in [Act.CHOKE,Act.WAVES] else .16,dt)
	sack.scale = Vector3.ONE*throat*(1.+.03*sin(age*9.)*smoothstep(.9,1.2,throat))
	for i in 2:
		var s := -1. if i == 0 else 1.
		wattles[i].rotation = Vector3(-shake*.8+.10*sin(age*1.6+i),0.,s*.06+.12*sin(age*1.25+i*.6)-body.rotation.z*2.)
	comb.rotation = Vector3(-.10*shake,0.,.03*sin(age*1.4))
	comb.scale = Vector3.ONE*(1.+.05*stage+.10*nerves.rage)
	var wide := nerves.ease_to("wide",open,.16,dt)
	var beats := nerves.ease_to("beats",flap,.14,dt)
	var swept := nerves.ease_to("swept",back,.16,dt)
	beat += dt*lerpf(3.,11.5,clampf(beats,0.,1.))
	for i in 2:
		var s := -1. if i == 0 else 1.
		var stroke := sin(beat)*.62*beats
		var late := sin(beat-1.)*.50*beats
		wings[i].rotation = Vector3(0.,s*lerpf(-.20,.62,swept*wide),s*(lerpf(-.74,.42,wide)+stroke+.03*sin(age*1.2+i)))
		hands[i].rotation = Vector3(0.,s*lerpf(-.20,.50,swept*wide),s*(lerpf(-.30,.16,wide)+late))
		legs[i].rotation = Vector3(nerves.ease_to("claws",claws,.12,dt)*(-.95+.25*sin(age*5.+i*2.)),0.,0.)
		for k in 3:
			var spread: float = [.98,.52,.10][k]*nerves.ease_to("fan",fan,.18,dt)
			plumes[i][k].rotation = Vector3(-.08*tilt+.05*sin(age*1.1+k),0.,-s*(spread+.045*sin(age*(.9+.13*k)+k*1.9+i*.5)))
	hides["Comb"].set_shader_parameter("glow",.42+.16*stage+.55*nerves.rage+.5*flinch)
	hides["Sack"].set_shader_parameter("glow",.25+.9*smoothstep(.5,1.25,throat)*(.75+.25*sin(age*12.)))
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	face.express(nerves,prey,flare()*.45)
	sparkle()
	tumble(dt)

func sparkle() -> void:
	for i in glints.size():
		var item := glints[i]
		var t := burst/.95
		item.visible = t < 1.
		if item.visible:
			var a := i*2.4
			item.position = burst_at+Vector3(cos(a),absf(sin(a))+.2,.5+.5*sin(3.*a))*sqrt(t)*(.9+.3*(i%4))-Vector3.UP*t*t*1.6
			item.scale = Vector3.ONE*maxf(.001,.16*sin(PI*t))
			item.rotation.z = a+t*4.

# Gold up to this height.
func gild(high: float) -> void:
	for paint in hides.values():
		paint.set_shader_parameter("gild",high)

# The morning he held back comes all at once. It turns him into what he was: a golden weathercock.
func perish(t: float) -> void:
	fallen = t
	lane.hide()
	var dt := 1./60.
	age += dt
	burst += dt
	seat = seat.lerp(PERCH+Vector3(0,.10,0),.07)
	tilt = lerpf(tilt,-.10,.07)
	var rear := smoothstep(0.,.18,t)
	var still := 1.-smoothstep(.40,.60,t)      # the gold climbs, and he stops moving
	var small := lerpf(1.,.62,smoothstep(.72,.92,t))
	model.scale = Vector3.ONE*SIZE*small
	body.position = Vector3(seat.x,.93+(seat.y-.93)*small,seat.z)
	body.rotation = Vector3(tilt,lerp_angle(body.rotation.y,0.,.06),.05*sin(age*9.)*still)
	head.rotation = head.rotation.lerp(Vector3(-.42*rear,0.,0.),.10*still+.02)
	jaw.rotation.x = lerpf(jaw.rotation.x,.55,.12)
	sack.scale = sack.scale.lerp(Vector3.ONE*.38,.08)
	comb.rotation = Vector3.ZERO
	for i in 2:
		var s := -1. if i == 0 else 1.
		wings[i].rotation = wings[i].rotation.lerp(Vector3(0.,-s*.1,s*(.34*rear+.20*sin(age*13.)*still*rear)),.16*still+.03)
		hands[i].rotation = hands[i].rotation.lerp(Vector3(0.,-s*.1,s*.10),.12)
		legs[i].rotation = legs[i].rotation.lerp(Vector3.ZERO,.12)
	gild(lerpf(.6,5.2,smoothstep(.24,.62,t)) if t > .22 else -99.)
	nerves.advance(dt,0.,1.*still)
	nerves.pain = .1
	hides["Comb"].set_shader_parameter("glow",1.4*still)
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	face.express(nerves,prey,0.)
	# A statue has no eyes.
	for eye in face.eyes:
		eye.pivot.visible = t < .52
	for socket in ["EyeL","EyeR"]:
		model.find_child(socket,true,false).visible = t < .52
	if t > .52 and burst > 2.:
		burst = 0.
		burst_at = body.position+Vector3(0,.9,.6)
	if roof:
		roof.hold(0.,Roof.REST,POLE.y)
	sparkle()
	tumble(dt)
