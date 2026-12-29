# The third boss, in the snow: when he comes, his four attacks played by somebody who stands still, somebody who only walks from
# wall to wall and somebody who reads them, his bell, his snowballs, his horns, the thaw, saving, winning and losing.
extends SceneTree

const DT := 1./60.
const WALK := 2.
const SIDE := 1.55
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Kuker := preload("res://babuger.gd")
const RUNS := 40
var failed := 0
var passed := 0
var hits: Array = []
var game
var h
var b

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	turns()
	for act in [Kuker.Act.DANCE,Kuker.Act.TOLL,Kuker.Act.HORNS,Kuker.Act.SNOW]:
		duels(act)
	for part in [arrival,bell,snowballs,behind,stages,saving,winning,losing]:
		part.call()
	game.free()
	Health.rigged = {}
	await create_timer(.48).timeout
	print("Babuger — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == 88 else 1)

# Every day another boss, and each of them in his own dimension. In the last one somebody comes back, and at the very end stands the Black Sun.
func turns() -> void:
	var seen := []
	var plan := {}
	var home := true
	for day in range(1,2*Health.WORLDS.size()+1):
		plan = Health.lay_out("SUNSHINE",day,plan)
		var who: int = plan.looks[Health.ECLIPSE]
		home = home and (who in Health.WORLDS[plan.world].bosses or day == 8)
		if day < 7:
			home = home and who not in seen
		elif day == 7:
			home = home and who < 8 and who != seen.back()
		else:
			home = home and Health.BOSSES[who] == Health.BLACK_SUN
		seen.append(who)
	check(home,"A run through all dimensions shows another boss every day, then a shadow, then the last one: %s" % [seen])

# --- Duels ---

# One attack in one of his three stages, against somebody who starts at x. `wish` says where they go, `leap` when they jump.
func duel(it: Kuker, act: int, x: float, way: float, wish: Callable, leap: Callable) -> int:
	var viewer := Vector3(x,2.,5.75)
	var height := 0.
	var air := -1.
	var left: int = [it.most,it.most/2,it.most/5][it.stage]
	it.hearts = left
	it.act = Kuker.Act.REST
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
		it.advance(DT,viewer,height,true)
		if it.act == Kuker.Act.REST and not it.busy():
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

# Somebody who has understood it.
func clever(it: Kuker, x: float, _way: float) -> float:
	match it.act:
		Kuker.Act.HORNS:
			var wait: float = Kuker.AIM[it.stage]
			if it.running and it.passed or not it.running and it.clock < wait-Kuker.STILL+.12:
				return 0.
			return away(x,it.locked.x,Kuker.HALF+.05)
		Kuker.Act.SNOW:
			# Out of the way of the first one, and out of the way of the next one as soon as that does not lead back in front of the first.
			var lanes: Array = it.balls.filter(func(ball: Dictionary) -> bool: return ball.state > 0 and not ball.spent)
			lanes.sort_custom(func(one: Dictionary, two: Dictionary) -> bool: return due(it,one) < due(it,two))
			var wide := Kuker.BALL+Kuker.NEAR+.04
			for k in lanes.size():
				if absf(x-lanes[k].x) > wide:
					continue
				var best := 0.
				var near := 99.
				for way in [1.,-1.]:
					var spot: float = lanes[k].x+way*(wide+.02)
					if absf(spot) > SIDE:
						continue
					var cost := absf(spot-x)
					for other in lanes.slice(0,k):
						# Through the lane of one that comes sooner only if there is time.
						if absf(spot-other.x) < wide or (minf(x,spot) < other.x and maxf(x,spot) > other.x and cost/WALK > due(it,other)-.15):
							cost += 50.
					if cost < near:
						near = cost
						best = way
				return best if near < 50. else 0.
	return 0.

# How long until a snowball is here.
func due(it: Kuker, ball: Dictionary) -> float:
	var left: float = (5.45-ball.z)/Kuker.ROLL_SPEED[it.stage]
	return left+(Kuker.ROLL_AIM[it.stage]-ball.clock+.1 if ball.state == 1 else 0.)

func share(act: int, stage: int, wish: Callable, leap: Callable) -> Array:
	var it: Kuker = Kuker.new()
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
	var name: String = Kuker.Act.keys()[act].to_lower()
	for stage in 3:
		var idle := share(act,stage,stand,stay)
		var lazy := share(act,stage,pace,stay)
		var good := share(act,stage,clever,hop if act in [Kuker.Act.DANCE,Kuker.Act.TOLL] else stay)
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
	Health.rigged.looks[Health.ECLIPSE] = Health.BOSSES.find(Health.BABUGER)
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	b = game.member(Health.BABUGER)

func shoot(at: Vector3) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.camera.unproject_position(at)
	game._unhandled_input(event)

# Straight into the square, with him in place and quiet.
func square(left := 30) -> void:
	start()
	for i in 7:
		h._rooms[i].fill(0)
	h._rooms[7] = [left]
	h._arrive(8,false)
	b.pause = 99.
	game.advance(3.3)
	b.pause = 99.

func attack(act: int) -> void:
	b.cancel()
	b.pause = 99.
	b.begin(act,game.camera.position)

func arrival() -> void:
	start()
	for i in 7:
		h._rooms[i].fill(0)
	h._arrive(8,false)
	game.advance(.1)
	check(h.jelly == 30 and game.chief() == b and game.bar.title == "Babuger" and game.lair(Health.BABUGER).visible,"He waits in the village")
	check(preload("res://places.gd").ALL[h.place()].name == "Midwinter Square","The place has a name of its own")
	check(b.radii() == Vector3.ZERO and b.body.position.y > 6.,"He is still in the sky")
	game.advance(1.1)
	check(absf(b.seat.y-b.GROUND) < .01 and game.lair(Health.BABUGER).stamps[0].z > 0.,"He lands, and it leaves a mark in the snow")
	game.advance(1.6)
	check(b.radii() != Vector3.ZERO and b.daylight() == 0. and game.lair(Health.BABUGER).spring == 0.,"Then he looks at you, and it is deep winter")

func bell() -> void:
	square()
	attack(b.Act.TOLL)
	game.advance(.6)
	check(b.gaping() and b.great.visible and game.hint.message == "Ring his bell with the sun!" and game.sight.bait_at.x > 0.,"The great bell is marked")
	shoot(b.mouth())
	game.advance(.8)
	check(h.jelly == 25 and b.act == b.Act.DIZZY and game.feedback == "Ding dong!","A sun on his bell costs him five hearts")
	check(not game.foley.playing("bab_toll") and b.stars[0].visible,"He sees stars")
	game.advance(3.)
	check(h.player == 3 and b.launched == 0,"And the ground does not shake")
	square()
	attack(b.Act.TOLL)
	game.advance(b.BREATH[0]+1.9)
	check(h.player == 2,"Left alone he brings it down, and the ring costs you a heart")

func snowballs() -> void:
	square()
	attack(b.Act.SNOW)
	game.advance(1.55)
	var ball: Dictionary = b.balls[0]
	check(ball.state == 2 and game.seats() == 2+b.POOL and game.girth_of(2) != Vector3.ZERO,"A snowball rolls, and it is something to aim at")
	shoot(ball.node.position)
	for i in 40:
		game.advance(DT)
		if ball.state == 0:
			break
	check(ball.state == 0 and h.player == 3 and game.feedback == "Melted!","The sun melts it")
	var before: int = h.jelly
	game.advance(.6)
	check(h.jelly < before or not game.sun.back_hits.is_empty() or game.sun.active,"And flies on toward him")
	game.advance(4.)
	check(h.player < 3,"The others reach whoever stands still")

func behind() -> void:
	square()
	attack(b.Act.HORNS)
	game.camera.position.x = -1.2
	for i in 400:
		game.camera.position.x = -1.2 if b.locked.x > .2 or b.clock < .2 else game.camera.position.x
		game.advance(DT)
		if b.launched == 1 and b.clock > .7:
			break
	check(b.seat.z > 10. and absf(absf(wrapf(b.body.rotation.y,-PI,PI))-PI) < .2,"He is behind you, and looks at your back")
	check(game.hint.message == "He's behind you!" and game.hint.warning,"The game tells you")
	game.yaw = PI
	game.update_view()
	check(not game.camera.is_position_behind(b.center()),"Turn around")
	var before: int = h.jelly
	shoot(b.center())
	game.advance(.75)
	check(h.jelly == before-1,"And throw: the sun flies where you look")

func stages() -> void:
	square()
	h.player = 2
	for i in 9:
		h.hit_foe()
	check(b.stage == 0 and b.horns[0].visible and game.loot.is_empty(),"Both horns above two thirds")
	attack(b.Act.SNOW)
	game.advance(1.3)
	h.hit_foe()
	check(b.stage == 1 and not b.horns[0].visible and b.horns[1].visible and b.act == b.Act.ROAR and b.debris.size() == 1,"One falls into the snow at two thirds")
	check(b.balls.all(func(ball): return ball.state == 0 and not ball.node.visible and not ball.lane.visible),"And the attack is over")
	check(game.loot.size() == 1 and game.loot[0].kind == Items.HEART,"A heart falls down if you need one")
	game.advance(2.6)
	var early: float = b.daylight()
	check(early > .15 and early < .28 and game.lair(Health.BABUGER).spring == early,"The thaw begins: %.2f" % early)
	h.player = 3
	for i in 10:
		h.hit_foe()
	check(b.stage == 2 and not b.horns[1].visible and game.loot[1].kind == Items.COIN,"The other one at one third")
	game.advance(3.)
	check(b.daylight() > early+.12 and b.daylight() < .62 and game.lair(Health.BABUGER).growing[0].visible,"Snowdrops come up, but he holds on to the rest: %.2f" % b.daylight())
	attack(b.Act.DANCE)
	check(b.volley == 5,"Now he hops five times")
	h.player = 3
	for i in 480:
		var eta: float = b.wave_eta(game.camera.position)
		if eta >= 0. and eta < .42:
			game.footwork.request_jump()
		if b.act == b.Act.REST:
			b.pause = 99.
		game.advance(DT)
	check(h.player == 3 and b.launched == 5 and b.seat.distance_to(b.HOME) < .1,"There is time to jump over every ring, and he goes back to his place")
	h.bag = {h.Items.FREEZE:1}
	h.used = {}
	attack(b.Act.HORNS)
	game.advance(.8)
	game.use_power(h.Items.FREEZE)
	var age: float = b.age
	game.advance(2.5)
	check(b.age == age,"Solar Eclipse holds him")

func saving() -> void:
	square(17)
	h.day = 3
	h.fill()
	h._rooms[7] = [17]
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("babuger-%d.json" % OS.get_process_id())
	check(slot.save(game),"Save in the middle of the fight")
	Health.rigged = {}
	game.free()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	game.checkpoint.path = slot.path
	check(game.checkpoint.resume(game) and h.level == 8 and h.jelly == 17 and h.day == 3 and game.lair(Health.BABUGER).visible,"Resume in the same square with the same health")
	b = game.chief()
	check(b.TITLE == "Babuger" and b.alive and b.stage == 1 and not b.horns[0].visible and b.horns[1].visible and b.daylight() > .15,"With one horn, and as much of the spring")
	DirAccess.remove_absolute(slot.path)

func winning() -> void:
	square(2)
	h.player = 2
	h.coins = 4
	h.hit_foe()
	Health.rigged = {}
	# A seed that begins with him.
	h.seed_text = "BABUGER2"
	h._tomorrow = {}
	h.hit_foe()
	check(h.depleted() and not b.alive and h.xp == 50 and game.death_length > 3.,"His last heart")
	check(game.loot.size() == 7 and game.loot.any(func(pick): return pick.kind == h.gifts[4]),"A hoard and a treasure")
	game.advance(1.6)
	check(not b.face.eyes[0].pivot.visible and b.head.position.y < .3,"The costume falls in on itself, and nobody is in it")
	game.advance(1.6)
	check(b.bloom.visible and game.lair(Health.BABUGER).cheer > .9 and not game.portal.visible,"Something grows there, and the village dances")
	game.advance(1.6)
	check(h.portal_open and game.portal.visible and game.lair(Health.BABUGER).spring > .95,"Spring, and a way on")
	var next: int = Health.boss_of("BABUGER2",2)
	Input.action_press("walk_forward")
	game.advance(2.8)
	Input.action_release("walk_forward")
	check(Health.boss_of("BABUGER2",1) == 2 and next == 3 and h.day == 2 and h.looks[Health.ECLIPSE] == next,"The next morning somebody else waits at the end")

func losing() -> void:
	square(12)
	h.day = 2
	h.player = 1
	attack(b.Act.DANCE)
	game.advance(2.4)
	check(h.player == 0,"His rings can be your last")
	game.advance(3.)
	check(h.day == 1 and h.level == h.order[0] and h.player == 3 and not game.lair(Health.BABUGER).visible,"A new run")
