extends "res://creature.gd"
# Umbra, the boss: a dead moon that swallows suns. It holds on to the edge of the hall and has three attacks.
#   slam     a ring of black fire runs over the floor. Jump.
#   comets   it marks where you stand and throws. Sidestep.
#   gulp     it opens its mouth, breathes in and bites. Throw the sun inside, or get out of its way.
# Three suns burn in its crown. It loses one at two thirds and one at one third of its health, and gets faster each time.
signal woke
signal slammed
signal breathed
signal choked
signal shed(at: Vector3)

enum Act { REST, SLAM, COMETS, GULP, BITE, CHOKE, ROAR }
const TITLE := "Umbra"
const CRY := "Swallowed!"
const WAVE := "Wave"
const HOME := Vector3(0,2.46,-1.85)
const SKULL := Vector3(1.60,1.66,1.40)
const ARRIVAL := 2.7
const SLAM_UP := 1.15
const SLAM_GAP := 1.26
const RING_SPEED := 5.2
const COMET_UP := .98
const COMET_GAP := .68
const FLIGHT := .80
const BREATH := [1.9,1.65,1.4]
const BITE_TIME := .32
const HALF_WIDTH := .92
const REST := [1.05,.80,.60]
const GULLET := Vector3(.95,.74,.55)
const HINGE := Vector3(0,-.55,-.60)   # the jaw turns here; both numbers come from Sculpt/umbra.py
const WIDE := .86
const THROAT := Vector3(0,-.70,-.75)  # where the fire in it burns
const FEAST := 3      # what one sun in the open mouth costs it

var act := Act.REST
var pause := ARRIVAL
var stage := 0
var most := 30        # how many hearts it came with
var hearts := 30
var bag: Array[int] = []
var launched := 0
var volley := 1
var sideshow := false
var mercy := 0.
var locked := Vector3.ZERO
var lane := preload("res://charge_lane.gd").new()
var sweeps: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var prey := Vector3(0,2.,5.75)
var inside := false   # your sun is in there right now
var rng := RandomNumberGenerator.new()

var model: Node3D
var skull := Node3D.new()
var jaw: Node3D
var crown: Node3D
var suns: Array[Node3D] = []
var hands: Array[Node3D] = []
var fingers := [[],[]]
var eyes: Array[Dictionary] = []   # two from the start, two more when it has lost a sun, and two more for the last third
var cracks: ShaderMaterial
var hides := {}                    # one material each for crust, flesh, teeth and strings
var corona := ShaderMaterial.new()
var wind := ShaderMaterial.new()
var gale: MultiMeshInstance3D
var maw := OmniLight3D.new()
var beams: Array[MeshInstance3D] = []
var glints: Array[MeshInstance3D] = []
var burst := 9.
var burst_at := Vector3.ZERO
var sway := 0.
var lit := 0.
var blood := 0.

func _init() -> void:
	nerves = Nerves.new(21)
	rng.randomize()

func _ready() -> void:
	add_child(body)
	body.add_child(skull)
	var paints := {}
	model = Decor.place(body,preload("res://art/umbra.glb"),paints,{"Glow":{"power":1.4}})
	# His gold is worn, unlike everything else in the game.
	var gold: ShaderMaterial = paints["Gilt"]
	gold.shader = preload("res://carved.gdshader")
	Decor.tune(gold,{"metal":.94,"rough":.32,"shine":.5,"grain":.20,"glow":.06})
	cracks = paints["Glow"]
	for entry in [["Crust",{"rough":.80,"shine":.28,"rim":.55,"least":.04}],["Flesh",{"rough":.30,"shine":.55,"soak":.55,"least":.10}],["Teeth",{"rough":.26,"shine":.55,"soak":.30,"under":Vector3(1.,.62,.36),"least":.16}],["Claw",{"rough":.70,"shine":.36,"rim":.40,"least":.08}],["Cords",{"rough":.28,"shine":.55,"soak":.6,"least":.12,"strung":true}]]:
		hides[entry[0]] = Decor.hide("umbra",entry[1].merged({"hinge":HINGE,"made":WIDE,"gullet":THROAT}))
	Decor.dress(model,hides)
	var root: Node3D = model.find_child("Umbra",true,false) if model.name != "Umbra" else model
	jaw = root.find_child("Jaw",true,false)
	# The throat fire is measured from the skull, so what hangs on the jaw needs its own copy.
	hides["Floor"] = hides["Flesh"].duplicate()
	hides["Floor"].set_shader_parameter("gullet",THROAT-HINGE)
	for part in jaw.get_children():
		if part.material_override == hides["Flesh"]:
			part.material_override = hides["Floor"]
	for side in ["L","R"]:
		var hand: Node3D = root.find_child("Hand"+side,true,false)
		hand.reparent(self,false)
		hands.append(hand)
		for i in ["0","1","2","3","T"]:
			fingers[hands.size()-1].append([hand.find_child("F%s%sA" % [side,i],true,false),hand.find_child("F%s%sB" % [side,i],true,false)])
	model.reparent(skull,false)
	crown = root.find_child("Crown",true,false)
	for i in 3:
		suns.append(root.find_child("Sun%d" % i,true,false))
	# Which eye, from which stage on, half its width and height, and how far the crack leans.
	for entry in [["EyeL",0,Vector2(.47,.185),-.50],["EyeR",0,Vector2(.47,.185),.50],["EyeA",1,Vector2(.20,.085),-.75],["EyeB",1,Vector2(.17,.075),.70],["EyeC",2,Vector2(.27,.115),1.50],["EyeD",2,Vector2(.15,.065),-.95]]:
		var socket: Node3D = root.find_child(entry[0],true,false)
		var fire := ShaderMaterial.new()
		fire.shader = preload("res://ember_eye.gdshader")
		var spread: Vector2 = entry[2]*Vector2(1.22,1.45)
		fire.set_shader_parameter("size",spread)
		fire.set_shader_parameter("tilt",entry[3])
		fire.set_shader_parameter("seed",eyes.size()*3.7)
		# A shallow bowl of light that fills the crack from behind.
		var ball := flat(Face.cap(.85),fire,socket)
		var out := (socket.position/(SKULL*SKULL)).normalized()
		ball.basis = Basis(Vector3.UP,atan2(out.x,out.z))*Basis(Vector3.RIGHT,-asin(out.y))*Basis(Vector3.BACK,entry[3])*Basis.from_scale(Vector3(spread.x,spread.y,.05)/sin(.85))
		eyes.append({"stage":entry[1],"fire":fire,"open":0.,"ball":ball})
	skull.add_child(face)
	var card := QuadMesh.new()
	card.size = Vector2.ONE*14.
	corona.shader = preload("res://totality.gdshader")
	flat(card,corona,skull).position.z = -.62
	var streak := QuadMesh.new()
	streak.size = Vector2(.030,.42)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = streak
	many.instance_count = 150
	for i in many.instance_count:
		many.set_instance_transform(i,Transform3D.IDENTITY)
	gale = MultiMeshInstance3D.new()
	gale.multimesh = many
	wind.shader = preload("res://inhale.gdshader")
	gale.material_override = wind
	gale.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gale.custom_aabb = AABB(Vector3(-4,-3,-1),Vector3(8,6,6))
	skull.add_child(gale)
	gale.position = Vector3(0,-1.10,.95)
	maw.light_color = Color("ff5a22")
	maw.omni_range = 4.2
	maw.position = Vector3(0,-1.05,.80)
	skull.add_child(maw)
	add_child(lane)
	for i in 3:
		make_ring()
		make_comet()
	for i in 9:
		var a := TAU*i/9.+.3
		var tip := Vector3(cos(a)*5.2,sin(a)*4.4,3.2+1.5*sin(i*2.3))
		var beam := Decor.beam(skull,Vector3(cos(a)*.5,sin(a)*.5,.6),tip,.05,.62,Vector3(1.,.72,.28),0.)
		beam.hide()
		beams.append(beam)
	glints = Shapes.make_glints(self,30)
	hide()

func dress(key: String, value: Variant) -> void:
	for paint in hides.values():
		paint.set_shader_parameter(key,value)

func flat(shape: Mesh, paint: Material, parent: Node3D) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = shape
	part.material_override = paint
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part

func make_ring() -> void:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://shockwave.gdshader")
	var strip := flat(Face.ribbon(160,14),paint,self)
	strip.custom_aabb = AABB(Vector3(-14,-1,-14),Vector3(28,3,28))
	strip.hide()
	sweeps.append({"node":strip,"paint":paint,"age":-1.,"spent":true})

func make_comet() -> void:
	var node := Node3D.new()
	add_child(node)
	var core := Shapes.ball(node,Vector3.ZERO,.20,"07050c")
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	core.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://comet.gdshader")
	var card := QuadMesh.new()
	card.size = Vector2.ONE*1.16
	flat(card,glow,node)
	for i in 4:
		var bead := Shapes.ball(node,Vector3.ZERO,.13-.024*i,"ff3a3a")
		bead.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bead.material_override.albedo_color = Color(1.9-.4*i,.22-.04*i,.20)
		bead.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.hide()
	var line := preload("res://charge_lane.gd").new()
	add_child(line)
	shots.append({"node":node,"line":line,"clock":-1.,"side":1,"from":Vector3.ZERO,"to":Vector3.ZERO})

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	home = HOME
	act = Act.REST
	pause = ARRIVAL
	mercy = 0.
	bag.clear()
	inside = false
	lit = 0.
	burst = 9.
	for beam in beams:
		beam.hide()
	for item in glints:
		item.hide()
	skull.scale = Vector3.ONE
	for i in 3:
		suns[i].visible = i >= stage
	if living:
		pose(0.)

func settle_in(_place: Node3D) -> void:
	pass

# How much health it has left. Called whenever that changes, and when a saved fight is resumed.
func feel(left: int) -> void:
	hearts = left
	var now := 0 if left*3 > most*2 else (1 if left*3 > most else 2)
	if left == 0 or not alive or age == 0.:
		stage = now
		for i in 3:
			suns[i].visible = i >= stage
		return
	while stage < now:
		burst_at = suns[stage].global_position
		suns[stage].hide()
		stage += 1
		burst = 0.
		cancel()
		act = Act.ROAR
		clock = 0.
		shed.emit(burst_at)

func cancel() -> void:
	lane.hide()
	act = Act.REST
	pause = maxf(pause,.9)
	for ring in sweeps:
		ring.spent = true
		ring.node.hide()
	for shot in shots:
		shot.clock = -1.
		shot.node.hide()
		shot.line.hide()

# 1 in daylight, 0 when it covers the sun.
func daylight() -> float:
	if not alive:
		return smoothstep(.58,.98,fallen)
	return 1.-smoothstep(.85,1.75,age)

func glare() -> float:
	return corona.get_shader_parameter("power") if visible else 0.

func center() -> Vector3:
	return skull.global_position

func radii() -> Vector3:
	return Vector3(1.38,1.44,1.10) if age > 1.8 else Vector3.ZERO

# Over the hand that is about to throw, or beside the head.
func crest() -> Vector3:
	for shot in shots:
		if shot.clock >= 0. and shot.clock < COMET_UP:
			return hands[0 if shot.side < 0 else 1].global_position+Vector3(0,1.35,.3)
	return skull.global_position+Vector3(1.75,.75,.8)

# The open mouth is a target of its own.
func gaping() -> bool:
	return alive and (act == Act.GULP and clock > .30 or act == Act.BITE and clock < BITE_TIME)

func mouth() -> Vector3:
	return skull.to_global(Vector3(0,-1.28,.92))

func swallow() -> bool:
	if not gaping():
		return false
	act = Act.CHOKE
	clock = 0.
	lane.hide()
	choked.emit()
	return true

func busy() -> bool:
	return act in [Act.SLAM,Act.COMETS,Act.GULP,Act.BITE] or flying()

func flying() -> bool:
	for ring in sweeps:
		if not ring.spent:
			return true
	for shot in shots:
		if shot.clock >= 0.:
			return true
	return false

func breath_drawn() -> float:
	return clampf(clock/BREATH[stage],0.,1.) if act == Act.GULP else 1.

func warning() -> float:
	if act == Act.GULP:
		return breath_drawn()
	for shot in shots:
		if shot.clock >= 0. and shot.clock < COMET_UP:
			return shot.clock/COMET_UP
	return -1.

# Every attack comes up once before any of them comes up again.
func pick() -> int:
	if bag.is_empty():
		bag = [Act.SLAM,Act.COMETS,Act.GULP]
		if stage == 2:
			bag.append(Act.SLAM)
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
		Act.SLAM:
			# In the last third it throws a comet right behind a single slam.
			sideshow = stage == 2 and rng.randf() < .5
			volley = 1 if stage == 0 or sideshow else 2
		Act.COMETS:
			volley = stage+1
		Act.GULP:
			locked = Vector3(viewer.x,1.29,viewer.z)
			lane.aim_at(Vector3(skull.global_position.x*.5,0,-.2),locked,HALF_WIDTH)
			breathed.emit()

func rest() -> void:
	act = Act.REST
	clock = 0.
	pause = REST[stage]

func aim_comet(viewer: Vector3, side: int) -> void:
	for shot in shots:
		if shot.clock < 0.:
			shot.clock = 0.
			shot.side = side
			shot.to = Vector3(viewer.x,1.29,viewer.z)
			shot.from = Vector3(side*2.0,2.55,.45)
			shot.line.aim_at(shot.from,shot.to,.58)
			shot.node.show()
			return

func land(hit: bool, body_blow := false) -> void:
	shoves = body_blow
	# One mistake costs one heart, even when two attacks meet.
	if hit and mercy > 0.:
		return
	if hit:
		mercy = 1.
	resolved.emit(hit)

func advance(dt: float, viewer: Vector3, height: float, _turn: bool) -> void:
	prey = viewer
	mercy = maxf(0.,mercy-dt)
	clock += dt
	match act:
		Act.REST:
			if not flying():
				pause -= dt
			if pause <= 0.:
				begin(pick(),viewer)
		Act.SLAM:
			if launched < volley and clock >= SLAM_UP+launched*SLAM_GAP:
				launched += 1
				for ring in sweeps:
					if ring.spent:
						ring.spent = false
						ring.age = 0.
						ring.node.position = Vector3(0,0,.1)
						ring.node.show()
						break
				slammed.emit()
				if sideshow:
					aim_comet(viewer,1 if viewer.x > 0. else -1)
					marked.emit()
			elif launched == volley and clock >= SLAM_UP+(volley-1)*SLAM_GAP+.45:
				rest()
		Act.COMETS:
			if launched < volley and clock >= launched*COMET_GAP:
				aim_comet(viewer,1 if launched%2 == 0 else -1)
				if launched > 0:
					marked.emit()
				launched += 1
			elif launched == volley and clock >= (volley-1)*COMET_GAP+COMET_UP+.3:
				rest()
		Act.GULP:
			lane.timing(clock/BREATH[stage])
			if clock >= BREATH[stage]:
				act = Act.BITE
				clock = 0.
				fired.emit()
		Act.BITE:
			if clock >= BITE_TIME*.86 and clock-dt < BITE_TIME*.86:
				made.emit("bite")
			if clock >= BITE_TIME:
				lane.hide()
				rest()
				land(absf(viewer.x-locked.x) < HALF_WIDTH and viewer.z <= locked.z+.7,true)
		Act.CHOKE:
			if clock >= 2.0:
				rest()
		Act.ROAR:
			if clock >= 1.45:
				rest()
	for ring in sweeps:
		if ring.spent:
			if ring.age >= 0.:
				# It fades once it has passed you.
				ring.age += dt
				ring.life -= dt*2.4
				ring.paint.set_shader_parameter("life",maxf(0.,ring.life))
				ring.paint.set_shader_parameter("radius",.5+ring.age*RING_SPEED)
				if ring.life <= 0.:
					ring.age = -1.
					ring.node.hide()
			continue
		ring.age += dt
		ring.life = 1.
		var reach: float = .5+ring.age*RING_SPEED
		ring.paint.set_shader_parameter("radius",reach)
		ring.paint.set_shader_parameter("life",smoothstep(0.,.12,ring.age))
		if reach >= gap_to(ring.node.position,viewer):
			ring.spent = true
			land(height < .34)
	for shot in shots:
		if shot.clock >= 0.:
			fly(shot,dt,viewer)
	pose(dt)

func gap_to(at: Vector3, viewer: Vector3) -> float:
	return Vector2(viewer.x-at.x,viewer.z-at.z).length()-.16

func fly(shot: Dictionary, dt: float, viewer: Vector3) -> void:
	var node: Node3D = shot.node
	var before: float = shot.clock
	shot.clock += dt
	if shot.clock < COMET_UP:
		shot.line.timing(shot.clock/COMET_UP)
		shot.from = hands[0 if shot.side < 0 else 1].global_position+Vector3(0,.38,.52)
		node.position = shot.from
		node.scale = Vector3.ONE*maxf(.01,smoothstep(0.,1.,shot.clock/COMET_UP))
		trail(node,Vector3.UP*.0)
		return
	if before < COMET_UP:
		shot.line.hide()
		fired.emit()
	var start := node.position
	node.scale = Vector3.ONE
	node.position = shot.from.lerp(shot.to,minf(1.,(shot.clock-COMET_UP)/FLIGHT))
	trail(node,(shot.from-shot.to).normalized()*.24)
	var chest := viewer-Vector3.UP*.71
	var hit := Geometry3D.get_closest_point_to_segment(chest,start,node.position).distance_to(chest) < .58
	if hit or shot.clock >= COMET_UP+FLIGHT:
		shot.clock = -1.
		node.hide()
		made.emit("comet" if hit else "impact")
		land(hit)

func trail(node: Node3D, back: Vector3) -> void:
	for i in 4:
		var bead: Node3D = node.get_child(2+i)
		bead.position = back*(i+1.)
		bead.visible = back != Vector3.ZERO

func wave_eta(viewer: Vector3) -> float:
	var soonest := 99.
	for ring in sweeps:
		if not ring.spent:
			soonest = minf(soonest,(gap_to(ring.node.position,viewer)-.5)/RING_SPEED-ring.age)
	if soonest > 90. and act == Act.SLAM and launched < volley:
		soonest = SLAM_UP+launched*SLAM_GAP-clock+(gap_to(Vector3(0,0,.1),viewer)-.5)/RING_SPEED
	return maxf(0.,soonest) if soonest < 90. else -1.

func instruction(viewer: Vector3) -> String:
	if act == Act.CHOKE:
		return "It's choking   ·   Keep throwing"
	if gaping():
		return "Throw the sun into its mouth!"
	var eta := wave_eta(viewer)
	if eta >= 0. and eta < .52:
		return "Shockwave   ·   Jump now!"
	for shot in shots:
		if shot.clock >= 0.:
			return "Comet   ·   Sidestep now"
	if eta >= 0.:
		return "Shockwave coming   ·   Get ready"
	return "Aim for Umbra" if age > ARRIVAL-.4 else ""

func linger(dt: float, _viewer: Vector3) -> void:
	if act != Act.REST or flying():
		cancel()
	pose(dt)

func follow(name: String, goal: Vector3, time: float, dt: float) -> Vector3:
	return Vector3(nerves.ease_to(name+"x",goal.x,time,dt),nerves.ease_to(name+"y",goal.y,time,dt),nerves.ease_to(name+"z",goal.z,time,dt))

# Everything you see. The attacks above never wait for it.
func pose(dt: float) -> void:
	if age < 1.45 and age+dt >= 1.45:
		woke.emit()
	age += dt
	hurt = maxf(0.,hurt-dt)
	burst += dt
	var angry := 0.
	var bite := 0.
	var time := .34
	var at := Vector3.ZERO     # where the head goes, from home
	var turn := Vector3.ZERO
	var swing := 9.            # seconds since the current blow landed, negative on the way up
	var blow := -1             # which hand is striking, 2 for both
	match act:
		Act.SLAM:
			var k := launched if launched < volley and clock > SLAM_UP+launched*SLAM_GAP-.86 else maxi(0,launched-1)
			swing = clock-SLAM_UP-k*SLAM_GAP
			blow = 2 if volley == 1 else k%2
			angry = 1. if swing < 0. else 0.
			at = Vector3(0,.26,-.10) if swing < -.09 else Vector3(0,-.30,.22)
			turn = Vector3(-.17,0,0) if swing < -.09 else Vector3(.20,0,0)
			time = .30 if swing < -.09 else .10
		Act.COMETS:
			angry = .75
			turn.z = .05*(1. if launched%2 else -1.)
		Act.GULP:
			var full := smoothstep(0.,.45,clock)
			bite = full
			angry = 1.
			at = Vector3(0,.20,-.42)*full
			turn = Vector3(-.27*full,0,0)
			time = .40
		Act.BITE:
			bite = 1. if clock < BITE_TIME*.86 else 0.
			angry = 1.
			at = Vector3(locked.x,1.62,locked.z-2.55)-HOME
			turn = Vector3(.10,0,0)
			time = .20
		Act.CHOKE:
			bite = .55+.45*sin(clock*5.2)*exp(-clock*.8)
			at = Vector3(0,-.34,.06)
			turn = Vector3(.30,0,.10*sin(clock*2.6))
			time = .30
		Act.ROAR:
			bite = smoothstep(0.,.25,clock)*(1.-smoothstep(1.05,1.4,clock))
			angry = 1.
			at = Vector3(0,.30,.10)
			turn = Vector3(-.34,0,.05*sin(clock*3.))
			time = .24
	nerves.advance(dt,angry*.8,bite)
	if act == Act.CHOKE:
		nerves.pain = .1
	# It never quite closes its mouth.
	var yawn := nerves.ease_to("yawn",1. if act == Act.GULP or act == Act.ROAR else 0.,.26,dt)
	chew(maxf(nerves.jaw,.09+.03*nerves.heave),yawn)
	var calm := nerves.ease_to("calm",1. if act in [Act.REST,Act.COMETS] else .2,.6,dt)
	sway += dt*calm
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.12,hurt),.09 if hurt > 0. else .36,dt)
	var drift := Vector3(.46*sin(sway*.55),.10*sin(sway*.93),0.)
	var lean := follow("head",at+drift*(0. if act == Act.BITE else 1.),time,dt)
	var bow := follow("bow",turn,time,dt)
	# It slides in from the side, the way a moon covers a sun, and opens its eyes when the light is gone.
	var come := pow(1.-clampf(age/1.85,0.,1.),2.2)
	skull.position = HOME+lean+Vector3(7.8*come,.5*come,0.)+Vector3(0,.04*flinch,-.20*flinch)
	var to := prey-skull.position
	var heading := nerves.ease_to("heading",clampf(atan2(to.x,maxf(.5,to.z)),-.42,.42),.5,dt)
	skull.rotation = Vector3(.05+bow.x-.12*flinch,heading,bow.z+nerves.cock*.55)
	skull.scale = Vector3.ONE*(1.+.010*nerves.heave)
	crown.rotation.z -= dt*(.09+.07*stage+.5*nerves.rage)
	for i in 3:
		if suns[i].visible:
			suns[i].scale = Vector3.ONE*(1.+.08*sin(age*2.1+i*2.))
	glare_at(prey,dt)
	light_up(dt,flinch)
	for i in 2:
		move_hand(i,dt,swing,blow)
	sparkle()

# The jaw swings down and slides forward, like a snake's. The strings of flesh stretch with it.
func chew(open: float, yawn: float) -> void:
	var angle := .055+.50*open+.30*yawn
	var slide := Vector3(0,-.05,.12)*smoothstep(.1,WIDE,angle)
	jaw.position = HINGE+slide
	jaw.rotation.x = angle
	dress("turn",angle)
	dress("slide",slide)
	dress("gape",smoothstep(.10,WIDE,angle))

# The eyes light up one after another when the sun is gone, and more of them open as it gets hurt.
func glare_at(target: Vector3, dt: float) -> void:
	# A slow blink every few seconds, never in the middle of an attack.
	var beat := fposmod(nerves.age,6.1)
	var blink := smoothstep(0.,.16,beat)*(1.-smoothstep(.24,.52,beat))*(1.-nerves.rage)
	var narrow := .72+.16*nerves.rage-.16*smoothstep(0.,.3,nerves.laugh)-.30*smoothstep(0.,.12,hurt)
	if act == Act.CHOKE:
		narrow = .34
	for i in eyes.size():
		var eye := eyes[i]
		var awake: float = smoothstep(1.50+.05*i,1.95+.05*i,age) if stage >= eye.stage else 0.
		eye.open = nerves.ease_to("eye%d" % i,awake*narrow*(1.15 if i > 1 else 1.),.14 if awake > 0. else .4,dt)*(1.-blink)
		var to: Vector3 = eye.ball.get_parent().to_local(target)
		eye.fire.set_shader_parameter("look",Vector2(clampf(to.x/maxf(.5,to.z)*.30,-.15,.15),clampf(to.y/maxf(.5,to.z)*.12,-.03,.03)))
		eye.fire.set_shader_parameter("open",eye.open)
		eye.fire.set_shader_parameter("slit",nerves.slit)
		eye.fire.set_shader_parameter("heat",maxf(nerves.glow,.8*smoothstep(0.,.1,hurt)))

# The sun you threw shines out through the cracks while it is in there.
func light_up(dt: float, flinch: float) -> void:
	lit = nerves.ease_to("lit",1. if inside else 0.,.16,dt)
	var gulp := nerves.ease_to("gulp",1. if gaping() else 0.,.22,dt)
	cracks.set_shader_parameter("power",1.15+.85*blood+2.6*lit+2.0*flinch+.9*nerves.rage)
	cracks.set_shader_parameter("tint",Vector3(1.,1.+.5*lit,1.+.6*lit))
	dress("power",(.75+.10*sin(age*1.3)+.55*blood+1.9*lit+1.4*flinch+.6*nerves.rage))
	dress("tint",Vector3(1.,1.+.5*lit,1.+.8*lit))
	dress("heat",lit+.35*gulp)
	dress("hit",flare())
	dress("blaze",maxf(maxf(.95*gulp,1.2*lit),.55*nerves.rage*nerves.jaw))
	# The fire in its throat does not reach its hands.
	hides["Claw"].set_shader_parameter("blaze",0.)
	hides["Claw"].set_shader_parameter("heat",0.)
	maw.light_energy = (3.4*gulp+2.6*lit)*(.9+.1*sin(age*9.))
	maw.visible = maw.light_energy > .02
	wind.set_shader_parameter("pull",gulp)
	gale.visible = gulp > .01
	var born := smoothstep(1.35,2.1,age)
	corona.set_shader_parameter("power",born*(1.+.25*nerves.rage+.35*flinch))
	blood = clampf(nerves.ease_to("red",.42*stage,.45,dt)+.25*nerves.rage,0.,1.)
	corona.set_shader_parameter("blood",blood)
	corona.set_shader_parameter("swell",nerves.rage)

# Resting, its claws hold the edge and tap on the marble, one after another.
func move_hand(i: int, dt: float, swing: float, blow: int) -> void:
	var side := -1. if i == 0 else 1.
	var at := Vector3(side*2.02,.30,-.70)
	var turn := Vector3(.20,-side*.20,side*.04)
	var curl := .30
	var grip := .62
	var time := .38
	var tap := 1.
	var mine := blow == 2 or blow == i
	match act:
		Act.SLAM:
			if mine:
				tap = 0.
				if swing < -.09:
					at = Vector3(side*1.75,3.15,.25)
					turn = Vector3(-.85,-side*.10,side*.12)
					curl = -.12
					grip = .22
					time = .30
				elif swing < .42:
					at = Vector3(side*(.95 if blow == 2 else .62),.24,.42)
					turn = Vector3(.10,-side*.12,0.)
					curl = .10
					grip = .20
					time = .055
		Act.CHOKE:
			at = Vector3(side*.92,1.55+.10*sin(clock*3.+i),.05)
			turn = Vector3(-.75,-side*1.05,side*.10)
			curl = .55
			grip = .75
			tap = 0.
		Act.GULP:
			# It beckons.
			at = Vector3(side*2.75,1.75,.10)
			turn = Vector3(-1.05,-side*.55,side*.35)
			curl = .22+.30*sin(clock*4.2)
			grip = .40+.30*sin(clock*4.2-.7)
			tap = 0.
		Act.BITE:
			at = Vector3(side*1.75,.34,.75)
			tap = 0.
			time = .16
		Act.ROAR:
			at = Vector3(side*2.75,3.0,.15)
			turn = Vector3(-1.15,-side*.25,-side*.35)
			curl = -.16
			grip = .15
			tap = 0.
			time = .26
	for shot in shots:
		if shot.clock >= 0. and (shot.side < 0) == (i == 0):
			tap = 0.
			if shot.clock < COMET_UP:
				at = Vector3(side*2.10,2.20,.10)
				turn = Vector3(-1.05,-side*.22,side*.10)
				curl = .16
				grip = .55
				time = .24
			elif shot.clock < COMET_UP+.30:
				at = Vector3(side*1.75,1.75,.85)
				turn = Vector3(-.05,-side*.12,0.)
				curl = -.05
				grip = .10
				time = .08
	if not alive or age < 1.2:
		at.y -= 2.2
	var hand := hands[i]
	hand.position = follow("hand%d" % i,at,time,dt)
	hand.rotation = follow("wrist%d" % i,turn,time,dt)
	var a := nerves.ease_to("curl%d" % i,curl,time,dt)
	var b := nerves.ease_to("grip%d" % i,grip,time,dt)
	tap = nerves.ease_to("tap%d" % i,tap,.22,dt)
	for j in 5:
		# One finger lifts, waits and comes down again, then the next.
		var beat := fposmod(age*.62-j*.13-i*.5,1.)
		var lift := smoothstep(0.,.10,beat)*(1.-smoothstep(.16,.24,beat))*tap if j < 4 else 0.
		var spread := .10*(1.5-j)*side*(-1.) if j < 4 else 0.
		fingers[i][j][0].rotation = Vector3(a+.03*sin(age*.9+j)-.34*lift,spread*(1.-b),0.)
		fingers[i][j][1].rotation = Vector3(b-.10*lift,0.,0.)

func sparkle() -> void:
	for i in glints.size():
		var item := glints[i]
		var t := burst/1.1
		item.visible = t < 1.
		if item.visible:
			var a := i*2.4
			item.position = burst_at+Vector3(cos(a),sin(a),.5+.5*sin(3.*a))*sqrt(t)*(1.2+.3*(i%4))-Vector3.UP*t*t*1.8
			item.scale = Vector3.ONE*maxf(.001,.17*sin(PI*t))
			item.rotation.z = a+t*4.

# The suns inside it burn their way out.
func perish(t: float) -> void:
	fallen = t
	lane.hide()
	var swell := smoothstep(0.,.52,t)
	var fold := smoothstep(.56,.70,t)
	nerves.jaw = maxf(nerves.jaw,smoothstep(0.,.10,t))
	chew(nerves.jaw,swell)
	for eye in eyes:
		eye.open = lerpf(eye.open,1.35,.05)
		eye.fire.set_shader_parameter("open",eye.open)
		eye.fire.set_shader_parameter("slit",0.)
		eye.fire.set_shader_parameter("heat",1.+2.*swell)
	skull.position = skull.position.lerp(HOME+Vector3(0,.25,0),.04)
	skull.rotation = skull.rotation.lerp(Vector3(-.30*swell,0.,0.),.05)
	skull.scale = Vector3.ONE*(1.+.13*swell)*maxf(.001,1.-fold)
	crown.rotation.z -= .004+.05*swell
	dress("heat",.8+1.8*swell)
	dress("hit",0.)
	dress("power",1.6+5.*swell)
	dress("tint",Vector3(1.,1.6,2.1))
	dress("blaze",.8+1.5*swell)
	hides["Claw"].set_shader_parameter("blaze",0.)
	cracks.set_shader_parameter("power",2.+9.*swell)
	cracks.set_shader_parameter("tint",Vector3(1.,1.7,1.9))
	maw.visible = t < .72
	maw.light_color = Color("ffb040")
	maw.light_energy = 1.5+2.2*swell
	corona.set_shader_parameter("power",(1.+1.2*swell)*(1.-fold))
	blood = clampf(1.-2.*swell,0.,1.)
	corona.set_shader_parameter("blood",blood)
	gale.hide()
	for i in beams.size():
		var beam := beams[i]
		var on := smoothstep(.05+.045*i,.16+.045*i,t)*(1.-fold)
		beam.visible = on > .01
		beam.material_override.set_shader_parameter("power",.55*on)
	for i in 2:
		var hand := hands[i]
		hand.position.y -= .012+.10*smoothstep(.15,.9,t)
		hand.rotation.x = lerpf(hand.rotation.x,-.5,.04)
		for j in 5:
			fingers[i][j][0].rotation.x = lerpf(fingers[i][j][0].rotation.x,.05,.05)
			fingers[i][j][1].rotation.x = lerpf(fingers[i][j][1].rotation.x,.12,.05)
	if fold > 0. and burst > 2.:
		burst = 0.
		burst_at = skull.position
	burst += 1./60.
	sparkle()
