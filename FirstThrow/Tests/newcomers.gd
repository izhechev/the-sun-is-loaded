# The toad, the bat, the puffer and the cinder. Somebody who only walks from wall to wall gets hit by all of them,
# and somebody who reads the attack never does.
extends SceneTree

const DT := 1./60.
const WALK := 2.
const SIDE := 1.55
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Toad := preload("res://pond_toad.gd")
const Bat := preload("res://night_bat.gd")
const Puffer := preload("res://puffer.gd")
const Cinder := preload("res://cinder.gd")
const RUNS := 60
var failed := 0
var passed := 0
var hits: Array = []
var game
var h

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func beast(script: Script, single := true) -> Node3D:
	var it: Node3D = script.new()
	root.add_child(it)
	it.resolved.connect(func(hit: bool) -> void: hits.append(hit))
	it.enter(Vector3(0.,1.94,.89),true,single)
	return it

# One attack against somebody who starts at x and goes where `wish(beast, x, way)` says: -1, 0 or 1. How often were they hit?
func duel(it: Node3D, x: float, way: float, wish: Callable, jump := -1.) -> int:
	var viewer := Vector3(x,2.,5.75)
	var height := 0.
	var air := -1.
	it.enter(Vector3(0.,1.94,.89),true,true)
	it.age = 3.
	it.delay = 0.
	hits.clear()
	var before := false
	for i in 720:
		way = wish.call(it,viewer.x,way)
		viewer.x = clampf(viewer.x+way*WALK*DT,-SIDE,SIDE)
		if jump >= 0. and air < 0. and it.busy() and it.clock >= jump and it.act == 2:
			air = 0.
		if air >= 0.:
			air += DT
			height = maxf(0.,4.*1.12*(air/.96)*(1.-air/.96))
		viewer.y = 2.+height
		it.advance(DT,viewer,height,i > 20)
		if before and not it.busy():
			break
		before = it.busy()
	return hits.count(true)

# From wall to wall, whatever happens.
func pace(_it: Node3D, x: float, way: float) -> float:
	return -way if absf(x) >= SIDE-.001 and signf(x) == way else way

func stand(_it: Node3D, _x: float, _way: float) -> float:
	return 0.

func share(script: Script, wish: Callable, jump := -1.) -> float:
	var it := beast(script)
	var struck := 0
	for i in RUNS:
		var way := 1. if i%2 else -1.
		if duel(it,lerpf(-SIDE,SIDE,(i*.618)-floorf(i*.618)),way,wish,jump) > 0:
			struck += 1
	it.free()
	return struck/float(RUNS)

# Away from a place, to the side with more room.
func away(x: float, spot: float, far: float) -> float:
	if absf(x-spot) > far:
		return 0.
	if x >= spot:
		return 1. if spot+far < SIDE else -1.
	return -1. if spot-far > -SIDE else 1.

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	toad()
	bat()
	puffer()
	cinder()
	together()
	saved()
	Health.rigged = {}
	await create_timer(.4).timeout
	print("Newcomers — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == 50 else 1)

func toad() -> void:
	var idle := share(Toad,stand)
	var lazy := share(Toad,pace)
	var clever := share(Toad,func(it: Node3D, x: float, way: float) -> float:
		return away(x,it.target.x,.92) if it.act == Toad.Act.FALL and it.clock > Toad.FOLLOW+.12 else pace(it,x,way) if it.act != Toad.Act.FALL else 0.)
	print("toad: standing %.2f, pacing %.2f, clever %.2f" % [idle,lazy,clever])
	check(idle == 1.,"The toad misses somebody who stands still")
	check(lazy > .3,"Walking up and down beats the toad: %.2f" % lazy)
	check(clever == 0.,"There is no way out of the curtain: %.2f" % clever)

func bat() -> void:
	var idle := share(Bat,stand)
	var lazy := share(Bat,pace)
	var clever := share(Bat,func(it: Node3D, x: float, way: float) -> float:
		return away(x,it.target.x,.86) if it.busy() and (it.act != Bat.Act.SCREAM or it.clock > Bat.FOLLOW+.12) else pace(it,x,way))
	var jumper := share(Bat,pace,.12)
	print("bat: standing %.2f, pacing %.2f, clever %.2f, jumping %.2f" % [idle,lazy,clever,jumper])
	check(idle == 1.,"The bat misses somebody who stands still")
	check(lazy > .5,"Walking up and down beats the bat: %.2f" % lazy)
	check(clever == 0.,"There is no way around the bat: %.2f" % clever)
	check(jumper == 0.,"You can't jump over the bat: %.2f" % jumper)

func puffer() -> void:
	var idle := share(Puffer,stand)
	var lazy := share(Puffer,pace)
	var clever := share(Puffer,func(it: Node3D, x: float, way: float) -> float:
		if not it.busy():
			return pace(it,x,way)
		if it.act == Puffer.Act.SWELL and it.clock < .35:
			return 0.
		var goal: float = it.ROWS[it.gaps[0]]
		for i in it.gaps:
			if absf(it.ROWS[i]-x) < absf(goal-x):
				goal = it.ROWS[i]
		return 0. if absf(goal-x) < .05 else signf(goal-x))
	print("puffer: standing %.2f, pacing %.2f, clever %.2f" % [idle,lazy,clever])
	check(idle == 1.,"The puffer leaves a gap where you already stand: %.2f" % idle)
	check(lazy > .4,"Walking up and down beats the puffer: %.2f" % lazy)
	check(clever == 0.,"There is no gap you can reach in time: %.2f" % clever)

func cinder() -> void:
	var idle := share(Cinder,stand)
	var lazy := share(Cinder,pace)
	var clever := share(Cinder,func(it: Node3D, x: float, way: float) -> float:
		# A fifth of a second to notice that it flares up, and then away from where it is going.
		var k: int = it.states.find(Cinder.Ember.LUNGE)
		if k < 0 or it.ages[k] < .20:
			return pace(it,x,way)
		var at: Vector3 = it.embers[k].position
		return away(x,at.x+it.speeds[k].x*(5.75-at.z)/it.speeds[k].z,.50))
	print("cinder: standing %.2f, pacing %.2f, clever %.2f" % [idle,lazy,clever])
	check(idle == 1.,"The embers miss somebody who stands still")
	check(lazy > .5,"Walking up and down beats the embers: %.2f" % lazy)
	check(clever == 0.,"You can't get away from an ember: %.2f" % clever)

# In a room of the real game.
func start(room: int, fight: int) -> void:
	if is_instance_valid(game):
		game.free()
	Health.rigged = Health.CLASSIC.duplicate(true)
	var hand := [1,2,3,4]
	hand[Health.ARENAS.find(room)] = fight
	Health.rigged.fights = hand
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	if room != 1:
		h._rooms[0].fill(0)
	h._arrive(room,false)
	h.player = h.most()
	game.calm = false
	game.display_health()
	game.advance(1.2)

func together() -> void:
	# Each of them alone in its home, until it has attacked once.
	for entry in [[1,11,"toad"],[2,12,"bat"],[7,13,"puffer"],[5,14,"cinder"]]:
		start(entry[0],entry[1])
		var it = game.foes[0]
		check(it == game.member(game.SCRIPTS.keys()[game.SCRIPTS.values().map(func(file): return file.contains(entry[2])).find(true)]) and it.visible and h.foes == [5],"The %s is not at home" % entry[2])
		var struck := false
		var marked := false
		for i in 900:
			game.advance(DT)
			marked = marked or it.warning() > 0.
			struck = struck or h.player < h.most()
			if struck and not it.busy():
				break
		check(marked and struck,"The %s never comes for you" % entry[2])
		check(game.sight != null and it.instruction(game.camera.position) != "","The %s says nothing" % entry[2])
		# It falls, and takes its things with it.
		h.player = h.most()
		for i in 900:
			game.advance(DT)
			if it.busy() and it.clock > .3:
				break
		h.wound(5,0)
		for i in 100:
			game.advance(DT)
		check(not it.alive and not it.visible and not it.busy() and h.empty(h.foes),"The %s does not fall" % entry[2])
	# What it throws can be hit, and comes back to it.
	start(5,14)
	var it = game.member(Health.CINDER)
	for i in 900:
		game.advance(DT)
		if it.states[0] == Cinder.Ember.HUNT and it.ages[0] > .5:
			break
	check(game.seats() == 4 and game.girth_of(1) != Vector3.ZERO and game.center_of(1) == it.embers[0].position,"The ember is no target")
	game.on_boop(false,1)
	check(it.states[0] == Cinder.Ember.BACK and h.foes == [5],"The ember does not turn around")
	for i in 30:
		game.advance(DT)
	check(h.foes == [3] and it.states[0] == Cinder.Ember.GONE,"Its own fire costs it two hearts: %s" % [h.foes])
	check(game.girth_of(1) == Vector3.ZERO,"A spent ember can still be hit")
	# A real throw at a real ember.
	h.player = h.most()
	for i in 1200:
		game.advance(DT)
		if it.states[1] == Cinder.Ember.HUNT and it.ages[1] > .30:
			break
	var before: int = h.foes[0]
	game.throw_at(it.embers[1].position) if game.has_method("throw_at") else click(it.embers[1].position)
	for i in 60:
		game.advance(DT)
	check(h.foes[0] < before or game.sun.out_hits.size()+game.sun.back_hits.size() > 0,"A throw goes through the ember")
	# Eight of them in one house, and nobody attacks while somebody else does.
	for fight in [35,37,39,42]:
		start({35:1,37:2,39:5,42:7}[fight],fight)
		var most := 0
		var attacks := 0
		var last := 0
		for i in 1500:
			h.player = h.most()
			game.advance(DT)
			var now: int = range(4).filter(func(k: int) -> bool: return game.striking(k)).size()
			most = maxi(most,now)
			attacks += int(now > last)
			last = now
		check(most == 1 and attacks >= 4,"Fight %d: %d at once, %d attacks" % [fight,most,attacks])
		check(game.foes.filter(func(foe): return foe != null).all(func(foe): return is_equal_approx(foe.size,.76)),"In a crowd of four they are small")
	# The toad is out of reach while it is up there, and a bat behind you as well.
	start(1,11)
	for i in 900:
		game.advance(DT)
		if game.member(Health.TOAD).act == Toad.Act.FALL:
			break
	check(game.girth_of(0) == Vector3.ZERO,"You can hit the toad above the roof")
	# Ice holds all four of them, wherever they are.
	for entry in [[1,11],[2,12],[7,13],[5,14]]:
		start(entry[0],entry[1])
		h.bag = {Items.ICE:1}
		for i in 900:
			game.advance(DT)
			if game.foes[0].busy() and game.foes[0].clock > .2:
				break
		game.on_boop(false,0)
		var clock: float = game.foes[0].clock
		for i in 60:
			game.advance(DT)
		check(game.foes[0].clock == clock and game.spark.blocks[0].visible,"Ice does not stop fight %d" % entry[1])
	game.free()

# A run from before they came: the big fights in it were numbered in another way.
func saved() -> void:
	start(2,12)
	var slot = game.checkpoint
	var old: Dictionary = slot.snapshot(game)
	old.version = 7
	old.fights = [4,12,17,15]
	old.level = 7
	old.rooms = [[5,0],[3,3,1],[],[],[2,2,0,1],[],[3,0,3],[30]]
	old.loot = []
	var fresh: Dictionary = slot.renew(old)
	check(slot.valid(fresh) and fresh.fights[0] == 4 and fresh.fights[1] in [26,27,28] and fresh.fights[2] in [39,40] and fresh.fights[3] in [32,33,34],"A run from version 7 no longer loads: %s" % [fresh.fights])
	check(fresh.rooms == old.rooms+[[]],"Its hearts have changed")
	old.fights = [4,12,17]
	check(not slot.valid(slot.renew(old)),"Half a floor loads")
	game.free()

func click(at: Vector3) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.camera.unproject_position(at)
	game._unhandled_input(event)
