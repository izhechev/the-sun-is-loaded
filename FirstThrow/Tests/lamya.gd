# The fourth boss, at the bottom of her well: her four attacks played by somebody who stands still, somebody who only walks from
# wall to wall and somebody who reads them, her open mouth, her fire, which head falls, the water, saving, winning and losing.
extends SceneTree

const DT := 1./60.
const WALK := 2.
const SIDE := 1.55
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Snake := preload("res://lamya.gd")
const RUNS := 40
var failed := 0
var passed := 0
var hits: Array = []
var game
var h
var l

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	for act in [Snake.Act.BITE,Snake.Act.DRINK,Snake.Act.SPIT,Snake.Act.TAIL]:
		duels(act)
	for part in [arrival,throat,fire,heads,order,saving,winning,losing]:
		part.call()
	game.free()
	Health.rigged = {}
	await create_timer(.48).timeout
	print("Lamya — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == 82 else 1)

# --- Duels ---

# One attack in one of his three stages, against somebody who starts at x. `wish` says where they go, `leap` when they jump.
func duel(it: Snake, act: int, x: float, way: float, wish: Callable, leap: Callable) -> int:
	var viewer := Vector3(x,2.,5.75)
	var height := 0.
	var air := -1.
	var left: int = [it.most,it.most/2,it.most/5][it.stage]
	it.hearts = left
	it.act = Snake.Act.REST
	it.mercy = 0.
	it.prey = viewer
	it.pause = 99.
	for i in 24:
		way = wish.call(it,viewer.x,way)
		viewer.x = clampf(viewer.x+way*WALK*DT,-SIDE,SIDE)
		it.advance(DT,viewer,0.,true)
	hits.clear()
	it.begin(act,viewer)
	for i in 900:
		way = wish.call(it,viewer.x,way)
		viewer.x = clampf(viewer.x+way*WALK*DT,-SIDE,SIDE)
		if air < 0. and leap.call(it,viewer):
			air = 0.
		if air >= 0.:
			air += DT
			height = maxf(0.,4.*1.12*(air/.96)*(1.-air/.96))
			if air >= .96:
				air = -1.
				height = 0.
		viewer.y = 2.+height
		# She pulls, and only the clever one walks against it.
		viewer.z = clampf(viewer.z+(it.tug().y+(WALK if wish == clever and it.act == Snake.Act.DRINK else 0.))*DT,4.555,9.4)
		it.advance(DT,viewer,height,true)
		if it.act == Snake.Act.REST and not it.busy():
			break
	return hits.count(true)

func pace(_it: Node3D, x: float, way: float) -> float:
	return -way if absf(x) >= SIDE-.001 and signf(x) == way else way

func stand(_it: Node3D, _x: float, _way: float) -> float:
	return 0.

func stay(_it: Node3D, _viewer: Vector3) -> bool:
	return false

func hop(it: Node3D, viewer: Vector3) -> bool:
	var eta: float = it.wave_eta(viewer)
	return eta >= 0. and eta < .42

func away(x: float, spot: float, far: float) -> float:
	if absf(x-spot) > far:
		return 0.
	if x >= spot:
		return 1. if spot+far < SIDE else -1.
	return -1. if spot-far > -SIDE else 1.

# Somebody who has understood it. In front of the biting heads they work out a way from one safe spot to the next.
var goal := 0.
var known := -1

func clever(it: Snake, x: float, way: float) -> float:
	match it.act:
		Snake.Act.BITE:
			var state := 0
			for bite in it.plan:
				state = state*4+int(bite.done)+2*int(it.clock >= bite.show and bite.lane >= 0)
			if state != known:
				known = state
				goal = route(it,x)
			return 0. if absf(goal-x) < .035 else signf(goal-x)
		Snake.Act.SPIT,Snake.Act.REST:
			for spit in it.spits:
				if spit.state == 1 and not spit.past and spit.at.z < 5.75 and spit.at.distance_to(Vector3(x,1.38,5.75)) < 2.35:
					var there: float = spit.at.x+spit.way.x*(5.75-spit.at.z)/maxf(.1,spit.way.z)
					var go := away(x,there,Snake.TOUCH+.14)
					return go if go != 0. else 0.
	return 0.

# The nearest spot that is out of the way of the next bite, and from which there is a way to a spot for the one after it.
func route(it: Snake, x: float) -> float:
	var due: Array = it.plan.filter(func(bite: Dictionary) -> bool: return not bite.done and it.clock >= bite.show and bite.lane >= 0)
	var spots := range(32).map(func(k: int) -> float: return -1.55+.1*k)
	var fine := spots.map(func(_spot: float) -> bool: return true)
	for k in range(due.size()-1,-1,-1):
		var span: float = WALK*(due[k+1].at-due[k].at)-.12 if k+1 < due.size() else 9.
		var next := []
		for spot in spots:
			var open := absf(spot-Snake.COLUMN[due[k].lane]) > Snake.HALF+Snake.NEAR+.04
			next.append(open and range(32).any(func(q: int) -> bool: return fine[q] and absf(spots[q]-spot) <= span))
		fine = next
	var best := x
	var near := 99.
	for k in 32:
		if due and fine[k] and absf(spots[k]-x) < near:
			near = absf(spots[k]-x)
			best = spots[k]
	return best

func share(act: int, stage: int, wish: Callable, leap: Callable) -> Array:
	var it: Snake = Snake.new()
	root.add_child(it)
	it.resolved.connect(func(hit: bool) -> void: hits.append(hit))
	it.enter(Vector3.ZERO,true,true)
	it.age = 3.
	it.stage = stage
	var struck := 0
	var most := 0
	for i in RUNS:
		var way := 1. if i%2 else -1.
		var n := duel(it,act,lerpf(-SIDE,SIDE,(i*.618)-floorf(i*.618)),way,wish,leap)
		struck += int(n > 0)
		most = maxi(most,n)
	it.free()
	return [struck/float(RUNS),most]

func duels(act: int) -> void:
	var name: String = Snake.Act.keys()[act].to_lower()
	for stage in 3:
		var idle := share(act,stage,stand,stay)
		var lazy := share(act,stage,pace,stay)
		var good := share(act,stage,clever,hop if act == Snake.Act.TAIL else stay)
		print("%s, stage %d: standing %.2f (at most %d hits), pacing %.2f (%d), clever %.2f" % [name,stage+1,idle[0],idle[1],lazy[0],lazy[1],good[0]])
		check(idle[0] == 1.,"%s misses somebody who stands still in stage %d: %.2f" % [name,stage+1,idle[0]])
		check(lazy[0] > .5,"Walking up and down beats the %s in stage %d: %.2f" % [name,stage+1,lazy[0]])
		check(good[0] == 0.,"There is no way out of the %s in stage %d: %.2f" % [name,stage+1,good[0]])
		check(idle[1] <= 2,"One %s takes at most two hearts in stage %d, not %d" % [name,stage+1,idle[1]])

# --- In the real game ---

func start() -> void:
	if is_instance_valid(game):
		game.free()
	Health.rigged = Health.CLASSIC.duplicate(true)
	Health.rigged.looks[Health.ECLIPSE] = Health.BOSSES.find(Health.LAMYA)
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	l = game.member(Health.LAMYA)

func shoot(at: Vector3) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.camera.unproject_position(at)
	game._unhandled_input(event)

# Straight to the bottom, with her in place and quiet.
func bottom(left := 30) -> void:
	start()
	for i in 7:
		h._rooms[i].fill(0)
	h._rooms[7] = [left]
	h._arrive(8,false)
	l.pause = 99.
	game.advance(3.3)
	l.pause = 99.

func attack(act: int) -> void:
	l.cancel()
	l.pause = 99.
	l.begin(act,game.camera.position)

func arrival() -> void:
	start()
	for i in 7:
		h._rooms[i].fill(0)
	h._arrive(8,false)
	game.advance(.1)
	check(h.jelly == 30 and game.chief() == l and game.bar.title == "Lamya" and game.lair(Health.LAMYA).visible,"She waits in the well")
	check(preload("res://places.gd").ALL[h.place()].name == "The Thirsty Well","The place has a name of its own")
	check(l.radii() == Vector3.ZERO and l.heads[0].at.y < 0.,"She is still in the pit")
	game.advance(2.7)
	check([0,1,2].all(func(i): return l.bulk(i) != Vector3.ZERO and l.heads[i].at.y > 1.5) and l.daylight() == 0.,"Three heads look at you, and there is no water")
	check(game.seats() == 4+l.POOL and l.skull(1).x < -1.4 and l.skull(2).x > 1.4,"Each of them can be hit")

func throat() -> void:
	bottom()
	attack(l.Act.DRINK)
	var before: float = game.camera.position.z
	game.advance(1.2)
	check(game.camera.position.z < before-.5,"She pulls you toward her: %.2f" % (before-game.camera.position.z))
	check(l.gaping() and game.sight.bait_at.x > 0.,"Her open mouth is marked")
	shoot(l.mouth())
	game.advance(.75)
	check(h.jelly == 25 and l.act == l.Act.CHOKE and game.feedback == "Swallowed!","A sun in her mouth costs her five hearts")
	check(not game.foley.playing("lam_drink") and l.tug() == Vector2.ZERO,"And the pull is over")
	game.advance(3.)
	check(h.player == 3,"She does not bite")
	bottom()
	attack(l.Act.DRINK)
	Input.action_press("walk_back")
	game.advance(l.BREATH[0]+.3)
	Input.action_release("walk_back")
	check(h.player == 3 and game.camera.position.z > l.SAFE,"Whoever walks back stays out of her reach")

func fire() -> void:
	bottom()
	attack(l.Act.SPIT)
	game.advance(1.25)
	var spit: Dictionary = l.spits[0]
	check(spit.state == 1 and game.girth_of(4) != Vector3.ZERO,"Green fire, and it is something to aim at")
	shoot(spit.node.position)
	for i in 60:
		game.advance(DT)
		if spit.state == 2:
			break
	check(spit.state == 2 and game.feedback == "Hit back!","The sun sends it back")
	var before: int = h.jelly
	for i in 60:
		game.advance(DT)
		if spit.state == 0:
			break
	check(h.jelly <= before-2,"And she burns herself with it")

# The head you hit last is the one she loses.
func heads() -> void:
	bottom(21)
	h.player = 2
	shoot(l.skull(1))
	for i in 60:
		game.advance(DT)
		if l.stage == 1:
			break
	check(l.stage == 1 and not l.heads[1].alive and l.heads[0].alive and l.heads[2].alive and l.act == l.Act.ROAR,"The one you hit bursts")
	check(game.loot.size() == 1 and game.loot[0].kind == Items.HEART,"A heart falls down if you need one")
	game.advance(3.)
	check(l.bulk(1) == Vector3.ZERO and not l.heads[1].node.visible and game.lair(Health.LAMYA).running == 1,"Its neck is gone, and a frog gives water")
	check(l.daylight() > .12 and game.lair(Health.LAMYA).flood == l.daylight(),"It comes back between the plates: %.2f" % l.daylight())
	h.wound(10,0)
	check(l.stage == 2 and l.living().size() == 1,"One left at one third")
	game.advance(3.)
	# Whatever she has begun by now, she waits with it.
	l.cancel()
	l.pause = 99.
	game.advance(.6)
	var last: int = l.living()[0]
	var left: int = h.jelly
	shoot(l.skull(last))
	game.advance(.8)
	check(h.jelly == left-1,"And that one can still be hit")

func order() -> void:
	bottom()
	attack(l.Act.BITE)
	var lanes: Array = l.plan.map(func(bite): return bite.lane)
	lanes.sort()
	var by: Array = l.plan.map(func(bite): return bite.head)
	by.sort()
	check(lanes == [0,1,2] and by == [0,1,2],"Three heads, three lanes")
	check(l.plan.all(func(bite): return [1,0,2][bite.lane] == bite.head),"Each head bites on its own side")
	game.advance(1.)
	check(l.lanes.all(func(lane): return lane.visible) and game.hint.message in ["Out of this lane!","Remember the order   ·   Stay here"],"All of them are lit")
	h.bag = {h.Items.FREEZE:1}
	h.used = {}
	game.use_power(h.Items.FREEZE)
	var age: float = l.age
	game.advance(2.5)
	check(l.age == age,"Solar Eclipse holds her")

func saving() -> void:
	bottom(17)
	h.day = 3
	h.fill()
	h._rooms[7] = [17]
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("lamya-%d.json" % OS.get_process_id())
	check(slot.save(game),"Save in the middle of the fight")
	Health.rigged = {}
	game.free()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	game.checkpoint.path = slot.path
	check(game.checkpoint.resume(game) and h.level == 8 and h.jelly == 17 and h.day == 3 and game.lair(Health.LAMYA).visible,"Resume in the same well with the same health")
	l = game.chief()
	check(l.TITLE == "Lamya" and l.alive and l.stage == 1 and l.living().size() == 2 and l.daylight() > .15,"With two heads, and as much of the water")
	DirAccess.remove_absolute(slot.path)

func winning() -> void:
	bottom(2)
	h.player = 2
	h.coins = 4
	h.hit_foe()
	Health.rigged = {}
	# A seed that begins with her.
	h.seed_text = "CAVE2345"
	h._tomorrow = {}
	h.hit_foe()
	check(h.depleted() and not l.alive and h.xp == 50 and game.death_length > 3.,"Her last heart")
	check(game.loot.size() == 7 and game.loot.any(func(pick): return pick.kind == h.gifts[4]),"A hoard and a treasure")
	game.advance(1.8)
	check(l.living().is_empty(),"The last head bursts")
	game.advance(3.)
	check(h.portal_open and game.portal.visible and game.lair(Health.LAMYA).flood > .95 and game.lair(Health.LAMYA).lilies[0].visible,"The well is full, with lilies on it, and there is a way on")
	Input.action_press("walk_forward")
	game.advance(2.8)
	Input.action_release("walk_forward")
	check(Health.boss_of("CAVE2345",1) == 3 and h.day == 2 and h.looks[Health.ECLIPSE] == 0,"The next morning it starts again with Umbra")

func losing() -> void:
	bottom(12)
	h.day = 2
	h.player = 1
	attack(l.Act.TAIL)
	game.advance(2.6)
	check(h.player == 0,"Her tail can be your last")
	game.advance(3.)
	check(h.day == 1 and h.level == h.order[0] and h.player == 3 and not game.lair(Health.LAMYA).visible,"A new run")
