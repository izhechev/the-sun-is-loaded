extends "res://creature.gd"
# Lamya, the fourth boss: a dragon with three heads at the bottom of a well. She drinks the water so that nobody else gets any.
#   bite    red lanes light up one after another, and her heads bite in the same order. The lane that was bitten first is safe first.
#   drink   one head breathes in and pulls you toward it. Walk against it, or throw the sun into its mouth.
#   spit    green fire that follows you. Hit it back, or let it pass at the last moment.
#   tail    it comes out of the pit and sweeps over the floor, there and back. Jump.
# At two thirds and at one third of her health the head you hit last bursts, and one of the stone frogs gives water again.
# Fewer heads bite fewer lanes, but they get faster.
signal woke
signal broke                    # an attack is over before it was finished: its sounds stop
signal shed(at: Vector3)

enum Act { REST, BITE, DRINK, SPIT, TAIL, CHOKE, ROAR }
const Well := preload("res://thirsty_well.gd")
const Lane := preload("res://charge_lane.gd")
const TITLE := "Lamya"
const CRY := "Swallowed!"
const WAVE := "Tail"
const PARRY := "Hit back!"       # when you hit her green fire
const SIZE := .74
const PIT := Vector3(0.,0.,-2.5)
const BASE := [Vector3(0.,-1.5,-2.75),Vector3(-.85,-1.5,-2.35),Vector3(.85,-1.5,-2.35)]
const HOME := [Vector3(0.,3.02,-1.95),Vector3(-2.02,2.16,-1.25),Vector3(2.02,2.16,-1.25)]
const LINKS := 16
const KIN := [Basis.IDENTITY,Basis(Vector3(1.,0.,0.),Vector3(.16,.34,.92),Vector3(.10,.10,.66)),Basis(Vector3(1.,.05,0.),Vector3(.42,.92,.02),Vector3(.02,.04,.28))]
const ARRIVAL := 3.0
const PAUSE := [1.10,.90,.70]
const COLUMN := [-1.05,0.,1.05]
const HALF := .525
const NEAR := .05
const SHOW := [.42,.36,.0]       # between two lanes that light up
const WAIT := [1.62,1.12,.74]    # from the first light to the first bite
const GAP := [.70,.62,.84]       # from bite to bite
const ROUND := 2.10
const DART := .16
const BREATH := [2.7,2.4,2.15]
const PULL := [1.20,1.38,1.52]   # how fast she draws you in. You walk at 2
const SAFE := 5.45               # further away than this she can't reach you when her breath is over
const FEAST := 3
const SPITS := [3,4,4]
const SPIT_GAP := [.95,.85,.78]
const SPEED := [3.6,4.0,4.4]
const TOUCH := .50
const POOL := 5
const GROW := 1.05
const SWING := [1.80,1.60,1.42]
const PASSES := [2,2,3]
const WIDE := .62                # how far to both sides the tail reaches, in radians
const CLEAR := .52
const TAIL_LINKS := 22
const GULLET := Vector3(.60,.54,.56)

var act := Act.REST
var pause := ARRIVAL
var stage := 0
var most := 30
var hearts := 30
var bag: Array[int] = []
var heads: Array[Dictionary] = []
var touched := 0                 # the head you hit last
var drinker := 0
var plan: Array[Dictionary] = [] # which lane is bitten when, and by whom
var launched := 0
var volley := 0
var crossed := 0
var side := 1.
var mercy := 0.
var prey := Vector3(0,2.,5.75)
var pace := Vector3.ZERO
var well: Well
var lanes: Array[Lane] = []
var spits: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()

var paws: Array[Node3D] = []
var tail: MultiMeshInstance3D
var fluke: Node3D
var swept := 0.                  # where the tail lies, in radians, and how long it is
var long := 0.
var gale: MultiMeshInstance3D
var wind := ShaderMaterial.new()
var glints: Array[MeshInstance3D] = []
var spray: Array[Dictionary] = []
var burst := 9.
var burst_at := Vector3.ZERO
var risen := 0.

func _init() -> void:
	nerves = Nerves.new(74)
	rng.randomize()
	cues = ["lam_drink","lam_tail"]

func _ready() -> void:
	add_child(body)
	var model: Node3D = preload("res://art/lamya.glb").instantiate()
	var mould: Node3D = model.find_child("Head",true,false)
	var link: Mesh = model.find_child("Bead",true,false).find_children("*","MeshInstance3D",true,false)[0].mesh
	var fin := Decor.skin("lamya",{"rim_tone":Vector3(1.,.80,.60)})
	for i in 3:
		var hide_ := Decor.skin("lamya",{"rim_tone":Vector3(.70,1.,.90),"kin":KIN[i]})
		var node: Node3D = mould.duplicate()
		add_child(node)
		node.scale = Vector3.ONE*SIZE
		Decor.dress(node,{"Skin":hide_,"Fin":fin})
		for k in 3:
			node.find_child("Crown%d" % k,true,false).visible = k == i
		var mask := Face.new()
		add_child(mask)
		for name in ["EyeL","EyeR"]:
			var socket: Node3D = node.find_child(name,true,false)
			mask.add_ball(socket,Vector3.ZERO,Vector3(.190,.178,.165))
			mask.add_eye(socket,Vector3.ZERO,Vector3(.193,.181,.168),Color("ffd21a"),Face.eyelid(),[Color("0b5f7a"),Color("28309a"),Color("2a7a2a")][i],Color("0a2050"),Color("ff2a06"))
		var string := MultiMesh.new()
		string.transform_format = MultiMesh.TRANSFORM_3D
		string.mesh = link
		string.instance_count = LINKS
		var neck := MultiMeshInstance3D.new()
		neck.multimesh = string
		neck.material_override = hide_
		neck.custom_aabb = AABB(Vector3(-6,-4,-6),Vector3(12,10,20))
		add_child(neck)
		heads.append({"node":node,"jaw":node.find_child("Jaw",true,false),"skin":hide_,"face":mask,"nerves":Nerves.new(75+i),"neck":neck,"alive":true,
			"at":HOME[i],"aim":Vector3.ZERO,"gone":0.,"hurt":0.,"dart":9.,"spot":HOME[i],"nod":0.})
	for name in ["PawL","PawR"]:
		var paw: Node3D = model.find_child(name,true,false).duplicate()
		add_child(paw)
		paw.scale = Vector3.ONE*.86
		Decor.dress(paw,{"Skin":heads[0].skin})
		paws.append(paw)
	fluke = model.find_child("Fluke",true,false).duplicate()
	add_child(fluke)
	Decor.dress(fluke,{"Fin":fin})
	var rope := MultiMesh.new()
	rope.transform_format = MultiMesh.TRANSFORM_3D
	rope.mesh = link
	rope.instance_count = TAIL_LINKS
	tail = MultiMeshInstance3D.new()
	tail.multimesh = rope
	tail.material_override = heads[0].skin
	tail.custom_aabb = AABB(Vector3(-10,-2,-6),Vector3(20,6,24))
	add_child(tail)
	model.free()
	for i in 3:
		var lane := Lane.new()
		add_child(lane)
		lanes.append(lane)
	var fire := Decor.finish("Glow",{"power":1.2,"flicker":.2,"tint":Vector3(.035,.80,.070)})
	var core := Decor.finish("Glow",{"power":1.7,"tint":Vector3(.42,1.,.10)})
	for i in POOL:
		var node := Node3D.new()
		add_child(node)
		for k in 6:
			var bead := Shapes.ball(node,Vector3.ZERO,[.27,.17,.21,.16,.12,.08][k],"80ff60")
			bead.material_override = core if k == 1 else fire
			bead.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# The flame stands on it like hair.
		var flame := Decor.flame(node,Vector3(0,-.34,-.05),Vector2(.95,1.25),Vector3(1.5,2.3,.35),Vector3(.05,1.05,.12))
		flame.material_override.set_shader_parameter("seed",i*2.7)
		node.hide()
		spits.append({"node":node,"state":0,"at":Vector3.ZERO,"way":Vector3.ZERO,"clock":0.,"from":0,"past":false})
	var streak := QuadMesh.new()
	streak.size = Vector2(.030,.42)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = streak
	many.instance_count = 130
	for i in many.instance_count:
		many.set_instance_transform(i,Transform3D.IDENTITY)
	gale = MultiMeshInstance3D.new()
	gale.multimesh = many
	wind.shader = preload("res://inhale.gdshader")
	Decor.tune(wind,{"spread":2.6,"thin":Vector3(.10,.55,1.5),"core":Vector3(.75,1.7,2.2)})
	gale.material_override = wind
	gale.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gale.custom_aabb = AABB(Vector3(-4,-3,-1),Vector3(8,6,8))
	add_child(gale)
	var water := Decor.finish("Glow",{"power":.9,"tint":Vector3(.60,.95,1.)})
	for i in 26:
		var drop := Shapes.ball(self,Vector3.ZERO,.09+.03*(i%3),"c0f4ff")
		drop.material_override = water
		drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		drop.hide()
		spray.append({"node":drop,"at":Vector3.ZERO,"way":Vector3.ZERO,"life":0.})
	glints = Shapes.make_glints(self,30)
	hide()

func settle_in(place: Node3D) -> void:
	well = place

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	home = PIT
	act = Act.REST
	pause = ARRIVAL
	mercy = 0.
	bag.clear()
	pace = Vector3.ZERO
	burst = 9.
	swept = 0.
	long = 0.
	touched = 0
	risen = risen_for(hearts)
	for drop in spray:
		drop.life = 0.
		drop.node.hide()
	for item in glints:
		item.hide()
	line_up()
	for i in 3:
		var one := heads[i]
		one.nerves.reset()
		one.at = BASE[i]
		one.gone = 0. if one.alive else 1.
		one.hurt = 0.
		one.dart = 9.
		one.node.scale = Vector3.ONE*SIZE
	if living:
		pose(0.)

# A saved fight only knows how many heads are gone, not which.
func line_up() -> void:
	for i in 3:
		heads[i].alive = i >= stage if stage < 2 else i == 2
		heads[i].gone = 0. if heads[i].alive else 1.

func living() -> Array:
	return [0,1,2].filter(func(i: int) -> bool: return heads[i].alive)

# How much health she has left. Called whenever that changes, and when a saved fight is resumed.
func feel(left: int) -> void:
	hearts = left
	var now := 0 if left*3 > most*2 else (1 if left*3 > most else 2)
	if left == 0 or not alive or age == 0.:
		if left > 0 or age == 0.:
			stage = now
			line_up()
		risen = risen_for(left)
		return
	while stage < now:
		var lost: int = touched if heads[touched].alive else living().pick_random()
		stage += 1
		cancel()
		pop(lost)
		act = Act.ROAR
		clock = 0.
		made.emit("lam_roar")
		shed.emit(burst_at)

# It bursts like a balloon that was full of water.
func pop(i: int) -> void:
	var one := heads[i]
	one.alive = false
	one.gone = .001
	burst = 0.
	burst_at = one.node.global_position+Vector3(0,.2,.4)
	for drop in spray:
		drop.life = rng.randf_range(.7,1.2)
		drop.at = burst_at+Vector3(rng.randf_range(-.3,.3),rng.randf_range(-.2,.3),rng.randf_range(-.2,.3))
		drop.way = Vector3(rng.randf_range(-3.4,3.4),rng.randf_range(1.6,6.0),rng.randf_range(-1.,3.6))
	made.emit("lam_pop")

func cancel() -> void:
	broke.emit()
	act = Act.REST
	pause = maxf(pause,.9)
	plan.clear()
	for lane in lanes:
		lane.hide()
	for spit in spits:
		spit.state = 0
		spit.node.hide()
	for one in heads:
		one.dart = 9.

# How much of the water is back.
func risen_for(left: int) -> float:
	return .58*(1.-left/float(maxi(1,most)))

func daylight() -> float:
	return risen if alive else lerpf(risen,1.,smoothstep(.30,.92,fallen))

func skull(i: int) -> Vector3:
	var node: Node3D = heads[i].node
	return node.global_position+node.global_basis.orthonormalized()*Vector3(0,.10,.42)*SIZE

# Seat 0 is the head in the middle, as long as she has it.
func center() -> Vector3:
	return skull(0) if heads[0].alive or living().is_empty() else skull(living()[0])

func radii() -> Vector3:
	return bulk(0)

func bulk(i: int) -> Vector3:
	return Vector3(.62,.58,.70) if heads[i].alive and age > 1.9 and alive else Vector3.ZERO

func crest() -> Vector3:
	var who: int = drinker if act in [Act.DRINK,Act.CHOKE] and heads[drinker].alive else (living()[0] if living() else 0)
	return heads[who].node.global_position+Vector3(1.05,.95,.3)

# The other two heads come after the open mouth, and after them what she spits.
func loose() -> int:
	return 2+POOL

func part(k: int) -> bool:
	return k < 2

func hit_on(seat: int) -> void:
	touched = seat
	heads[seat].hurt = SORE
	heads[seat].nerves.wound()

func loose_at(k: int) -> Vector3:
	return skull(k+1) if k < 2 else spits[k-2].node.position

func loose_size(k: int) -> Vector3:
	if k < 2:
		return bulk(k+1)
	return Vector3.ONE*.46 if spits[k-2].state == 1 and spits[k-2].clock > .15 else Vector3.ZERO

# Back to where it came from.
func knock(k: int) -> void:
	var spit := spits[k-2]
	spit.state = 2
	spit.clock = 0.
	if not heads[spit.from].alive:
		spit.from = living()[0]

func gaping() -> bool:
	return alive and act == Act.DRINK and clock > .40

func mouth() -> Vector3:
	var node: Node3D = heads[drinker].node
	return node.to_global(Vector3(0,-.16,.95))

func swallow() -> bool:
	if not gaping():
		return false
	broke.emit()
	act = Act.CHOKE
	clock = 0.
	hit_on(drinker)
	made.emit("lam_choke")
	return true

func breath_drawn() -> float:
	return clampf(clock/BREATH[stage],0.,1.) if act == Act.DRINK else 1.

# What pulls at you while she drinks, in meters per second.
func tug() -> Vector2:
	if act != Act.DRINK or not alive:
		return Vector2.ZERO
	var far := maxf(0.,prey.z-5.75)*.22
	return Vector2(0.,-(PULL[stage]+far)*smoothstep(.15,.60,clock))

func flying() -> bool:
	return spits.any(func(spit: Dictionary) -> bool: return spit.state == 1 and not spit.past)

func busy() -> bool:
	return act in [Act.BITE,Act.DRINK,Act.SPIT,Act.TAIL] or flying()

func warning() -> float:
	match act:
		Act.DRINK:
			return breath_drawn()
		Act.BITE:
			for bite in plan:
				if not bite.done:
					return clampf((clock-bite.show)/maxf(.01,bite.at-bite.show),0.,1.)
	return -1.

# Every attack comes up once before any of them comes up again. The last head bites twice as often.
func pick() -> int:
	if bag.is_empty():
		bag = [Act.BITE,Act.DRINK,Act.SPIT,Act.TAIL]
		if stage == 2:
			bag.append(Act.BITE)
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
		Act.BITE:
			lay_plan(viewer)
			made.emit("lam_hiss")
		Act.DRINK:
			var here := living()
			drinker = here[rng.randi_range(0,here.size()-1)]
			made.emit("lam_drink")
		Act.SPIT:
			volley = SPITS[stage]
			made.emit("lam_gurgle")
		Act.TAIL:
			volley = PASSES[stage]
			crossed = 0
			side = 1. if rng.randf() < .5 else -1.
			made.emit("lam_tail")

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
		mercy = 1.9 if act != Act.DRINK else 1.3      # so that no attack takes more than two
	resolved.emit(hit)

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
			if not flying():
				pause -= dt
			if pause <= 0.:
				begin(pick(),viewer)
		Act.BITE:
			bite_on(viewer)
		Act.DRINK:
			if clock >= BREATH[stage]:
				var hit := viewer.z < SAFE
				if hit:
					dart_at(drinker,Vector3(viewer.x,1.30,viewer.z-1.5))
				made.emit("lam_snap")
				rest()
				land(hit,true)
		Act.SPIT:
			if launched < volley and clock >= .55+launched*SPIT_GAP[stage]:
				spit_out()
			elif launched == volley and not flying():
				rest()
		Act.TAIL:
			sweep(viewer,height)
		Act.CHOKE:
			if clock >= 2.2:
				rest()
		Act.ROAR:
			if clock >= 1.7:
				rest()
	for spit in spits:
		if spit.state > 0:
			fly(spit,dt,viewer)
	pose(dt)

# --- Bite ---

# Three heads bite each lane once. Two heads leave one lane out, twice. The last one follows you.
func lay_plan(viewer: Vector3) -> void:
	plan.clear()
	var here := living()
	if here.size() == 1:
		for i in 5:
			plan.append({"lane":-1,"head":here[0],"show":WAIT[2]-.70+i*GAP[2],"at":WAIT[2]+i*GAP[2],"done":false})
		return
	for round_ in 2 if here.size() == 2 else 1:
		var order := [0,1,2]
		for i in range(2,0,-1):
			var j := rng.randi_range(0,i)
			var held: int = order[i]
			order[i] = order[j]
			order[j] = held
		if here.size() == 2:
			# You always stand in one of the two.
			var mine := column_of(viewer.x)
			if round_ == 0 and mine not in order.slice(0,2):
				order[rng.randi_range(0,1)] = mine
			order = order.slice(0,2)
		var by := here.duplicate()
		by.sort_custom(func(a: int, b: int) -> bool: return HOME[a].x < HOME[b].x)
		var lanes_ := order.duplicate()
		lanes_.sort()
		for i in order.size():
			plan.append({"lane":order[i],"head":by[lanes_.find(order[i])],"show":round_*ROUND+i*SHOW[stage],"at":round_*ROUND+WAIT[stage]+i*GAP[stage],"done":false})

func column_of(x: float) -> int:
	return 0 if x < -HALF else (2 if x > HALF else 1)

func bite_on(viewer: Vector3) -> void:
	for lane in lanes:
		lane.hide()
	for bite in plan:
		if bite.done or clock < bite.show:
			continue
		if bite.lane < 0:
			bite.lane = column_of(ahead(viewer,.35).x)
		if not bite.has("lit"):
			bite.lit = true
			heads[bite.head].nod = 1.
			made.emit("lam_tick")
		var x: float = COLUMN[bite.lane]
		if clock >= bite.at-DART and not bite.has("sent"):
			bite.sent = true
			dart_at(bite.head,Vector3(x,1.25,viewer.z-1.55))
			fired.emit()
		if clock >= bite.at:
			bite.done = true
			made.emit("lam_snap")
			land(absf(viewer.x-x) < HALF+NEAR,true)
			if act != Act.BITE or not alive:
				return
			continue
		var lane := lanes[bite.lane]
		lane.aim_at(Vector3(x,0.,.35),Vector3(x,0.,viewer.z),HALF-.02)
		lane.timing((clock-bite.show)/maxf(.01,bite.at-bite.show))
	if plan.all(func(bite: Dictionary) -> bool: return bite.done) and clock > plan[-1].at+.35:
		rest()

func dart_at(i: int, spot: Vector3) -> void:
	heads[i].dart = 0.
	heads[i].spot = spot

# --- Spit ---

func spit_out() -> void:
	var here := living()
	var from: int = here[launched%here.size()]
	launched += 1
	for spit in spits:
		if spit.state == 0:
			var node: Node3D = heads[from].node
			spit.state = 1
			spit.clock = 0.
			spit.past = false
			spit.from = from
			spit.at = node.to_global(Vector3(0,-.10,1.15))
			spit.way = (node.global_basis.orthonormalized()*Vector3(0,.10,1.)+Vector3(signf(HOME[from].x)*.7,.5,0.)).normalized()*SPEED[stage]
			spit.node.show()
			heads[from].nod = 1.3
			fired.emit()
			made.emit("lam_spit")
			return

func fly(spit: Dictionary, dt: float, viewer: Vector3) -> void:
	spit.clock += dt
	var node: Node3D = spit.node
	var before: Vector3 = spit.at
	if spit.state == 2:
		# Hit back. She burns herself with it.
		var goal := skull(spit.from)
		spit.at = spit.at.move_toward(goal,dt*13.)
		spit.way = (goal-before).normalized()*6.
		if spit.at.distance_to(goal) < .4:
			spit.state = 0
			node.hide()
			hit_on(spit.from)
			burst = 0.
			burst_at = goal
			backfired.emit()
			return
	else:
		var chest := viewer-Vector3.UP*.62
		var gap: Vector3 = chest-spit.at
		if gap.length() > 2.2 and not spit.past:
			spit.way = spit.way.lerp(gap.normalized()*SPEED[stage],1.-exp(-dt*2.1))
		spit.at += spit.way*dt
		var close := Geometry3D.get_closest_point_to_segment(chest,before,spit.at).distance_to(chest)
		if not spit.past and close < TOUCH:
			spit.state = 0
			node.hide()
			made.emit("lam_scorch")
			land(true)
			return
		if not spit.past and spit.at.z > viewer.z+.08:
			spit.past = true
			land(false)
		if spit.at.z > viewer.z+3. or spit.at.y < .15 or spit.clock > 5.:
			spit.state = 0
			node.hide()
			if not spit.past:
				land(false)
			return
	node.position = spit.at
	var back: Vector3 = -(spit.way as Vector3).normalized()
	for k in 6:
		var bead: Node3D = node.get_child(k)
		bead.position = Vector3.ZERO if k == 0 else to_eye(spit.at)*.13 if k == 1 else back*(.22*(k-1))+Vector3(sin(age*9.+k*2.),cos(age*8.+k*2.),0.)*.045*k
	node.scale = Vector3.ONE*smoothstep(0.,.20,spit.clock+(.2 if spit.state == 2 else 0.))

# From here toward your eyes: the hot middle of a ball of fire always shows.
func to_eye(at: Vector3) -> Vector3:
	return (prey-at).normalized()

# --- Tail ---

func heading_of(viewer: Vector3) -> float:
	return atan2(viewer.x-PIT.x,viewer.z-PIT.z)

# When it passes you for the nth time, counted from the moment it starts to swing.
func crossing(viewer: Vector3, n: int) -> float:
	var part_ := acos(clampf(side*heading_of(viewer)/WIDE,-1.,1.))/PI
	return (n+(part_ if n%2 == 0 else 1.-part_))*SWING[stage]

func sweep(viewer: Vector3, height: float) -> void:
	var u := clock-GROW
	var reach := Vector2(viewer.x-PIT.x,viewer.z-PIT.z).length()+1.5
	long = lerpf(1.6,reach,smoothstep(.30,1.,clock/GROW)) if u < 0. else reach
	swept = side*WIDE*cos(PI*maxf(0.,u)/SWING[stage])
	if u >= 0. and crossed < volley and u >= crossing(viewer,crossed):
		crossed += 1
		land(height < CLEAR,true)
		if act != Act.TAIL or not alive:
			return
	if u >= 0. and floorf(u/SWING[stage]) > floorf((u-1./60.)/SWING[stage]) and u < SWING[stage]*volley-.1 or u >= 0. and u < 1./60.:
		made.emit("lam_sweep")
	if u >= SWING[stage]*volley+.35:
		rest()

func wave_eta(viewer: Vector3) -> float:
	if act != Act.TAIL or crossed >= volley:
		return -1.
	return maxf(0.,crossing(viewer,crossed)-(clock-GROW))

func instruction(viewer: Vector3) -> String:
	match act:
		Act.CHOKE:
			return "She's choking   ·   Keep throwing"
		Act.DRINK:
			return "Throw the sun into her mouth!" if viewer.z >= SAFE+.35 else "!Walk back or feed her the sun!"
		Act.BITE:
			var mine := column_of(viewer.x)
			for bite in plan:
				if not bite.done and clock >= bite.show and bite.lane >= 0:
					if absf(viewer.x-COLUMN[bite.lane]) < HALF+NEAR:
						return "!Out of this lane!"
					return "Remember the order   ·   Stay here" if plan.any(func(other: Dictionary) -> bool: return not other.done and other.lane == mine) else "Stay here"
			return "Watch which lane is next"
		Act.TAIL:
			var eta := wave_eta(viewer)
			if eta >= 0. and eta < .52:
				return "!Jump now!"
			return "Her tail comes around   ·   Jump over it"
	if act == Act.SPIT or flying():
		return "Green fire   ·   Hit it back"
	return "Aim for any of her heads" if age > ARRIVAL-.4 else ""

func linger(dt: float, _viewer: Vector3) -> void:
	if act != Act.REST or flying():
		cancel()
	pose(dt)

# --- What you see. The attacks above never wait for it ---

func pose(dt: float) -> void:
	if age < 1.75 and age+dt >= 1.75:
		woke.emit()
		made.emit("lam_wake")
	if age == 0. and dt == 0. and alive:
		made.emit("lam_rise")
	age += dt
	hurt = maxf(0.,hurt-dt)
	burst += dt
	risen = nerves.ease_to("risen",risen_for(hearts),1.4,dt)
	nerves.advance(dt,1. if busy() else 0.,0.)
	for i in 3:
		hold_head(i,dt)
	for i in 2:
		var s := -1. if i == 0 else 1.
		var up := smoothstep(.35+.12*i,.85+.12*i,age)
		var beat := fposmod(age*.5+i*.45,1.)
		var tap := .10*smoothstep(0.,.10,beat)*(1.-smoothstep(.14,.26,beat))
		paws[i].position = Vector3(s*1.62,lerpf(-1.4,.46,up)+tap*up,-1.18-.30*(1.-up))
		paws[i].rotation = Vector3(.18-1.2*(1.-up)-tap*2.,s*.30,0.)
	lay_tail(dt)
	var pull := nerves.ease_to("pull",1. if gaping() else 0.,.22,dt)
	wind.set_shader_parameter("pull",pull)
	gale.visible = pull > .01
	if gale.visible:
		gale.global_transform = Transform3D(heads[drinker].node.global_basis.orthonormalized(),mouth())
	if well:
		well.shade(Vector3(0.,0.,-1.6),2.6,.55)
	sparkle(dt)

# One head: where it is, where it looks, and the neck that follows it.
func hold_head(i: int, dt: float) -> void:
	var one := heads[i]
	var mind: Nerves = one.nerves
	mind.hunger = nerves.hunger
	mind.laugh = maxf(mind.laugh,nerves.laugh)
	mind.fury = maxf(mind.fury,nerves.fury)
	one.hurt = maxf(0.,one.hurt-dt)
	one.dart += dt
	one.nod = maxf(0.,one.nod-dt*2.6)
	var node: Node3D = one.node
	if not one.alive:
		if one.gone >= 1.:
			node.hide()
			one.neck.hide()
			return
		# The neck whips once, spouts, and slides back into the pit.
		one.gone = minf(1.,one.gone+dt/1.1)
		var t: float = one.gone
		node.hide()
		var tip: Vector3 = (one.at as Vector3)+Vector3(.35*sin(t*14.)*(1.-t),.25*sin(PI*minf(1.,t*3.)),0.)
		string(i,tip.lerp(BASE[i]+Vector3(0,-1.2,0),smoothstep(.30,1.,t)),Vector3.UP,1.-.55*smoothstep(.5,1.,t))
		return
	node.show()
	one.neck.show()
	var s := signf(HOME[i].x)
	var angry := 0.
	var bite := 0.
	var time := .42
	var goal: Vector3 = HOME[i]+Vector3(.30*sin(age*.62+i*2.1),.16*sin(age*.93+i*1.3),.14*sin(age*.51+i))
	if stage == 2:
		goal = Vector3(.55*sin(age*.62),2.60+.18*sin(age*.93),-1.45+.15*sin(age*.51))
	elif not heads[0].alive:
		goal.x *= .72
		goal.y += .35
	var look := prey-Vector3(0,.35,0)
	var roll := .10*sin(age*.7+i*1.7)
	match act:
		Act.BITE:
			angry = .9
			time = .30
			for deed in plan:
				if deed.head == i and not deed.done and clock >= deed.show and deed.lane >= 0:
					# It draws back and stares down its lane.
					goal = Vector3(lerpf(goal.x,COLUMN[deed.lane],.62),goal.y+.30,goal.z-.55)
					look = Vector3(COLUMN[deed.lane],.9,prey.z)
					bite = .30
					break
		Act.DRINK:
			if i == drinker:
				var full := smoothstep(0.,.45,clock)
				goal = Vector3(.0 if stage == 2 else HOME[i].x*.55,2.05,-1.05)
				bite = 1.2*full
				angry = 1.
				time = .36
			else:
				# The others look at each other and grin.
				goal += Vector3(s*.35,.25,-.35)
				angry = .3
		Act.SPIT:
			angry = .7
			bite = .25+.7*minf(1.,one.nod)
			goal.z += .35*minf(1.,one.nod)
		Act.TAIL:
			goal += Vector3(0,.35,-.35)
			look = Vector3(PIT.x+sin(swept)*6.,.4,PIT.z+cos(swept)*6.)
		Act.CHOKE:
			if i == drinker:
				goal = Vector3(HOME[i].x*.7,1.65+.16*sin(clock*7.5)*exp(-clock*.8),-.95)
				look = Vector3(goal.x,-.6,2.4)
				bite = .5+.45*maxf(0.,sin(clock*7.5))
				roll = .20*sin(clock*5.)*exp(-clock*.6)
				time = .22
				mind.pain = .1
			else:
				look = heads[drinker].at
		Act.ROAR:
			var up := smoothstep(0.,.25,clock)*(1.-smoothstep(1.3,1.65,clock))
			goal += Vector3(s*.25,.45*up,.15*up)
			look = prey+Vector3(0,2.6*up,0)
			bite = up
			angry = 1.
			time = .22
	if one.nod > 0. and act == Act.BITE:
		goal.y -= .28*one.nod
	mind.advance(dt,angry*.85,minf(1.,bite))
	var name := "head%d" % i
	if one.dart < .55:
		# Forward like a snake, and back.
		var out := smoothstep(0.,DART,one.dart)*(1.-smoothstep(DART+.06,.55,one.dart))
		var from := Vector3(nerves.ease_to(name+"x",goal.x,time,dt),nerves.ease_to(name+"y",goal.y,time,dt),nerves.ease_to(name+"z",goal.z,time,dt))
		one.at = from.lerp(one.spot,out)
		look = prey-Vector3(0,.7,0)
		mind.jaw = 1. if one.dart < DART*.85 else maxf(0.,mind.jaw-dt*9.)
	else:
		one.at = Vector3(nerves.ease_to(name+"x",goal.x,time,dt),nerves.ease_to(name+"y",goal.y,time,dt),nerves.ease_to(name+"z",goal.z,time,dt))
	# She rises out of the pit, one head after another.
	var up_ := smoothstep(.10+.28*i,1.10+.28*i,age)
	var flinch := nerves.ease_to(name+"flinch",smoothstep(0.,.12,one.hurt),.09 if one.hurt > 0. else .34,dt)
	var place := (BASE[i] as Vector3).lerp(one.at,up_)+Vector3(0,.06*flinch,-.30*flinch)
	one.at = place
	node.position = place
	var gaze := Vector3(nerves.ease_to(name+"lx",look.x,.22,dt),nerves.ease_to(name+"ly",look.y,.22,dt),nerves.ease_to(name+"lz",look.z,.22,dt))-place
	var tilt := nerves.ease_to(name+"roll",roll+mind.cock*.9*(1.-.8*mind.rage),.4,dt)
	# Her eyes sit on top of a long snout, so she holds it a little lower than she looks.
	var basis_ := Basis.looking_at(-gaze.normalized(),Vector3.UP)*Basis(Vector3.RIGHT,.20-.45*minf(1.,mind.jaw)*(1. if act != Act.DRINK else .5)-.25*flinch)*Basis(Vector3.BACK,tilt)
	node.basis = basis_.scaled(Vector3.ONE*SIZE)
	one.jaw.rotation.x = .04+.74*mind.jaw+.10*smoothstep(1.,1.2,bite)+.02*sin(age*1.3+i)
	string(i,place-basis_*Vector3(0,.02,.16)*SIZE,basis_*Vector3.BACK,1.)
	one.skin.set_shader_parameter("hit",pow(one.hurt/SORE,3.))
	one.face.express(mind,prey,pow(one.hurt/SORE,3.)*.45)

# The links of a neck, from the pit to the back of a head that looks along `way`.
func string(i: int, tip: Vector3, way: Vector3, fat: float) -> void:
	var from: Vector3 = BASE[i]
	var gap := tip-from
	var far := gap.length()
	var a := from+Vector3(signf(HOME[i].x)*.35,far*.42+.35,.10)
	var b := tip-way*minf(1.5,far*.38)+Vector3(0,.20,0)
	var links: MultiMesh = heads[i].neck.multimesh
	var last := from
	for k in LINKS:
		var t := (k+.5)/LINKS
		var u := 1.-t
		var at := from*u*u*u+a*3.*u*u*t+b*3.*u*t*t+tip*t*t*t
		var slope := ((a-from)*3.*u*u+(b-a)*6.*u*t+(tip-b)*3.*t*t).normalized()
		var up := Vector3.BACK if absf(slope.y) > .96 else Vector3.UP
		# Its belly shows toward you.
		var side_ := slope.cross(Vector3(0,.25,-1.)).normalized()
		if side_.length() < .5:
			side_ = up.cross(slope).normalized()
		var fold := side_.cross(slope).normalized()
		var size_ := lerpf(1.22,.86,smoothstep(0.,.85,t))*fat*SIZE*(1.+.03*sin(age*2.2-k*.55+i))
		var stretch := clampf(at.distance_to(last)/(.40*size_),1.,1.7) if k > 0 else 1.
		links.set_instance_transform(k,Transform3D(Basis(side_*size_*-1.,-fold*size_*-1.,slope*size_*stretch),at))
		last = at

# The tail lies over the floor and gets longer than she is.
func lay_tail(dt: float) -> void:
	var out := nerves.ease_to("tail",1. if act == Act.TAIL and clock < GROW+SWING[stage]*volley else 0.,.20,dt)
	tail.visible = out > .02
	fluke.visible = tail.visible
	if not tail.visible:
		return
	var u := maxf(0.,clock-GROW)
	var speed := -side*sin(PI*u/SWING[stage]) if act == Act.TAIL else 0.
	var rope := tail.multimesh
	var tip := Vector3.ZERO
	var end := Vector3.BACK
	for k in TAIL_LINKS:
		var t := (k+.5)/TAIL_LINKS
		# The end comes a little later than the root.
		var a := swept-.30*speed*t*t*t
		var r := .9+(long-.9)*t
		var arch := 1.15*sin(PI*clampf(t*3.2,0.,1.))*(1.-smoothstep(.12,.34,t))
		var at := PIT+Vector3(sin(a)*r,.24+arch-1.4*(1.-out)-.5*(1.-smoothstep(0.,.06,t)),cos(a)*r)
		var way := Vector3(sin(a),0.,cos(a))
		var size_ := lerpf(1.05,.50,t)*.72
		var side_ := Vector3.UP.cross(way)
		rope.set_instance_transform(k,Transform3D(Basis(side_*size_,Vector3.UP*size_,way*size_*clampf(long/TAIL_LINKS/(.42*size_),1.,2.)),at))
		tip = at
		end = way
	fluke.transform = Transform3D(Basis(Vector3.UP.cross(end),Vector3.UP,end).scaled(Vector3.ONE*.62),tip+end*.10)

func sparkle(dt: float) -> void:
	for i in glints.size():
		var item := glints[i]
		var t := burst/.95
		item.visible = t < 1.
		if item.visible:
			var a := i*2.4
			item.position = burst_at+Vector3(cos(a),absf(sin(a))+.2,.5+.5*sin(3.*a))*sqrt(t)*(.9+.3*(i%4))-Vector3.UP*t*t*1.6
			item.scale = Vector3.ONE*maxf(.001,.15*sin(PI*t))
			item.rotation.z = a+t*4.
	for drop in spray:
		if drop.life <= 0.:
			continue
		drop.life -= dt
		drop.way.y -= 9.8*dt
		drop.at += drop.way*dt
		drop.node.visible = drop.life > 0. and drop.at.y > .04
		drop.node.position = drop.at
		drop.node.scale = Vector3.ONE*clampf(drop.life*2.5,.01,1.)

# The last head swells up, bursts, and all the water she has drunk comes back.
func perish(t: float) -> void:
	fallen = t
	var dt := 1./60.
	age += dt
	clock += dt
	burst += dt
	for lane in lanes:
		lane.hide()
	var left := living()
	for i in 3:
		if heads[i].alive and t < .34:
			var one := heads[i]
			var node: Node3D = one.node
			var swell := smoothstep(.04,.33,t)
			one.at = (one.at as Vector3).lerp(Vector3(0.,2.75+.1*sin(age*9.),-1.5),.08)
			node.position = one.at
			var up := Basis.looking_at(-(Vector3(.25*sin(age*7.),.45,1.)).normalized(),Vector3.UP)
			node.basis = up.scaled(Vector3.ONE*SIZE*(1.+.55*swell*swell+.03*sin(age*30.)*swell))
			one.jaw.rotation.x = lerpf(one.jaw.rotation.x,.15+.5*(1.-swell),.15)
			one.nerves.advance(dt,0.,0.)
			one.nerves.pain = .1
			one.face.express(one.nerves,prey,0.)
			one.skin.set_shader_parameter("hit",.35*swell*(.5+.5*sin(age*22.)))
			string(i,one.at-up*Vector3(0,.02,.16)*SIZE,up*Vector3.BACK,1.+.12*swell)
		elif heads[i].alive:
			pop(i)
		else:
			hold_head(i,dt)
	for i in 2:
		var s := -1. if i == 0 else 1.
		paws[i].position = paws[i].position.lerp(Vector3(s*1.62,-1.6,-1.6) if t > .38 else Vector3(s*1.7,.7+.1*sin(age*12.+i),-1.2),.05)
	tail.visible = false
	fluke.visible = false
	gale.visible = false
	if left.is_empty() and well:
		well.shade(Vector3(0.,0.,-1.6),2.6,.55*(1.-smoothstep(.4,.8,t)))
	sparkle(dt)
