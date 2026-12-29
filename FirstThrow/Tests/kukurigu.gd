# The second boss, on his roof: which day he comes, his four attacks played by somebody who stands still, somebody who only
# walks from wall to wall and somebody who reads them, his throat, his three stages, the morning, saving, winning and losing.
extends SceneTree

const DT := 1./60.
const WALK := 2.
const SIDE := 1.55
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Cock := preload("res://kukurigu.gd")
const RUNS := 40
var failed := 0
var passed := 0
var hits: Array = []
var game
var h
var k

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
	for act in [Cock.Act.PECK,Cock.Act.CROW,Cock.Act.PLUMES,Cock.Act.VANE]:
		duels(act)
	for part in [way_in,arrival,throat,stages,extras,saving,winning,losing]:
		part.call()
	game.free()
	Health.rigged = {}
	await create_timer(.48).timeout
	print("Kukurigu — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == 95 else 1)

# --- Which boss, on which day ---

func turns() -> void:
	Health.rigged = {}
	# The four bosses at home.
	var here: int = Health.WORLDS[0].bosses.size()
	var count := range(here).map(func(_who: int) -> int: return 0)
	var same := true
	var swaps := true
	for i in 400:
		var text := ""
		for j in 8:
			text += preload("res://seed.gd").LETTERS[(i*7+j*13+i/32)%32]
		var first: Dictionary = Health.lay_out(text,1)
		var again: Dictionary = Health.lay_out(text,1)
		var next: Dictionary = Health.lay_out(text,2,first)
		count[first.looks[Health.ECLIPSE]] += 1
		same = same and first.looks == again.looks
		swaps = swaps and next.looks[Health.ECLIPSE] == (first.looks[Health.ECLIPSE]+1)%here
	check(count.min()*here > 280 and count.max()*here < 520,"All bosses come about equally often on the first day: %s of 400" % [count])
	check(same,"The same seed brings the same boss")
	check(swaps,"The next morning it is the other one's turn")

# --- Duels ---

# One attack in one of his three stages, against somebody who starts at x. `wish` says where they go, `leap` when they jump.
func duel(it: Cock, act: int, x: float, way: float, wish: Callable, leap: Callable) -> int:
	var viewer := Vector3(x,2.,5.75)
	var height := 0.
	var air := -1.
	var left: int = [it.most,it.most/2,it.most/5][it.stage]
	it.hearts = left
	it.act = Cock.Act.REST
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
		if it.act == Cock.Act.REST:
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
func clever(it: Cock, x: float, way: float) -> float:
	match it.act:
		Cock.Act.PECK:
			var wait: float = Cock.AIM[mini(1,it.launched)]
			return 0. if not it.leaping and it.clock < wait-Cock.STILL+.12 else away(x,it.locked.x,Cock.HALF+.05)
		Cock.Act.STUCK:
			return 0.
		Cock.Act.WAVES:
			for wall in it.walls:
				if wall.live and not wall.spent:
					return 0. if absf(x-wall.hole) < .10 else signf(wall.hole-x)
			return 0.
		Cock.Act.PLUMES:
			# Out of the beam once it has stopped moving, on the side with more room, until the feather is past.
			for i in it.volley:
				var dart: Dictionary = it.darts[i]
				if dart.state == 0 or it.clock-Cock.FLOAT_UP-i*Cock.PLUME_GAP[it.stage] < Cock.DART_AIM-Cock.DART_STILL+.05:
					continue
				var go := away(x,dart.to.x,Cock.TOUCH+.14)
				if go != 0.:
					return go
			return 0.
	return 0.

func share(act: int, stage: int, wish: Callable, leap: Callable) -> Array:
	var it: Cock = Cock.new()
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
	var name: String = Cock.Act.keys()[act].to_lower()
	for stage in 3:
		var idle := share(act,stage,stand,stay)
		var lazy := share(act,stage,pace,stay)
		var good := share(act,stage,clever,hop if act == Cock.Act.VANE else stay)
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
	Health.rigged.looks[Health.ECLIPSE] = 1
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	k = game.member(Health.KUKURIGU)

func walk(keys: Array, seconds: float) -> void:
	for key in keys:
		Input.action_press(key)
	game.advance(seconds)
	for key in keys:
		Input.action_release(key)
	game.advance(.033)

func shoot(at: Vector3) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.camera.unproject_position(at)
	game._unhandled_input(event)

# Straight onto the roof, with him in place and quiet.
func top(left := 30) -> void:
	start()
	for i in 7:
		h._rooms[i].fill(0)
	h._rooms[7] = [left]
	h._arrive(8,false)
	k.pause = 99.
	game.advance(3.2)
	k.pause = 99.

func attack(act: int) -> void:
	k.cancel()
	k.pause = 99.
	k.begin(act,game.camera.position)

func way_in() -> void:
	start()
	for i in 6:
		h._rooms[i].fill(0)
	h._rooms[6].fill(0)
	h._arrive(7,false)
	game.advance(2.2)
	check(game.portal.visible and game.portal.destination == 8 and game.portal.horns.visible,"A horned portal to the boss")
	h.enter_portal(8)
	game.advance(.1)
	check(h.level == 8 and h.jelly == h.full(h.KUKURIGU) and k.alive and game.lair(Health.KUKURIGU).visible and not game.lair(Health.UMBRA).visible and not game.member(Health.UMBRA).visible,"It leads to the roof")
	check(game.bar.visible and not game.first_health.visible and game.chief() == k,"With his own health bar")
	check(preload("res://places.gd").ALL[h.place()].name == "Daybreak Roof","The place has a name of its own")
	h.enter_portal(7)
	h.enter_portal(1)
	check(h.level == 8 and not game.back_gate.visible,"No way out during the fight")

func arrival() -> void:
	start()
	for i in 7:
		h._rooms[i].fill(0)
	h._arrive(8,false)
	game.advance(.1)
	check(k.radii() == Vector3.ZERO and absf(wrapf(k.body.rotation.y,-PI,PI)) > 2.8,"At first he is a weathercock that shows you his back")
	shoot(k.center())
	game.advance(1.1)
	check(h.jelly == 30,"No hits while he turns around")
	game.advance(1.6)
	check(absf(k.body.rotation.y) < .1 and k.radii() != Vector3.ZERO and k.daylight() == 0.,"Then he looks at you, and it is still night")
	check(k.center().distance_to(Vector3(0,2.4,-1.9)) < .5,"In place")

func throat() -> void:
	top()
	attack(k.Act.CROW)
	game.advance(.6)
	check(k.gaping() and game.hint.message == "Burst his throat with the sun!" and game.sight.bait_at.x > 0.,"The full throat is marked")
	shoot(k.mouth())
	game.advance(.75)
	check(h.jelly == 25 and k.act == k.Act.CHOKE and game.feedback == "Burst!","A sun in his throat costs him five hearts")
	check(not game.foley.playing("kuku_breath"),"And his breath is cut off")
	game.advance(3.)
	check(h.player == 3 and k.launched == 0,"No crow comes out")
	top()
	attack(k.Act.CROW)
	game.advance(.6)
	shoot(k.center()+Vector3(.35,-.55,0))
	game.advance(.75)
	check(h.jelly == 29 and k.act == k.Act.CROW,"A sun in the belly does not stop him")
	game.advance(3.6)
	check(h.player == 2,"The walls cost one heart, not one each")

func stages() -> void:
	top()
	h.player = 2
	for i in 9:
		h.hit_foe()
	check(k.stage == 0 and k.plumes[0][0].visible and game.loot.is_empty(),"All his feathers above two thirds")
	attack(k.Act.PLUMES)
	game.advance(.9)
	h.hit_foe()
	check(k.stage == 1 and not k.plumes[0][0].visible and not k.plumes[1][0].visible and k.plumes[0][1].visible and k.act == k.Act.ROAR,"Two go at two thirds")
	check(k.darts.all(func(dart): return dart.state == 0 and not dart.node.visible and not dart.beam.visible),"And the attack is over")
	check(game.loot.size() == 1 and game.loot[0].kind == Items.HEART,"A heart falls down if you need one")
	game.advance(2.4)
	var early: float = k.daylight()
	check(early > .18 and early < .32 and game.lair(Health.KUKURIGU).dawn == early,"It gets lighter: %.2f" % early)
	h.player = 3
	for i in 10:
		h.hit_foe()
	check(k.stage == 2 and not k.plumes[0][1].visible and k.plumes[0][2].visible and game.loot[1].kind == Items.COIN,"Two more at one third")
	game.advance(3.)
	check(k.daylight() > early+.15 and k.daylight() < .75,"And lighter still, but he holds on to the rest: %.2f" % k.daylight())
	h.player = 3
	attack(k.Act.VANE)
	check(k.volley == 3,"The arrow comes around three times now")
	var least := 9.
	for i in 420:
		var eta: float = k.wave_eta(game.camera.position)
		if eta >= 0. and eta < .42:
			game.footwork.request_jump()
		if eta >= 0. and i > 80:
			least = minf(least,eta)
		if k.act == k.Act.REST:
			k.pause = 99.
		game.advance(DT)
	check(h.player == 3 and least < .05,"And there is time to jump over it every time")
	check(k.act == k.Act.REST and absf(game.lair(Health.KUKURIGU).vane.rotation.y) < .01 and absf(game.lair(Health.KUKURIGU).shaft.scale.x-1.55) < .01,"Then it is a small arrow again")

func extras() -> void:
	top()
	attack(k.Act.PECK)
	game.advance(1.9)
	check(h.player == 2 and k.act == k.Act.STUCK and k.instruction(game.camera.position).begins_with("His beak is stuck"),"After a peck he is stuck")
	check(k.chips.size() == 13 and k.chips.any(func(chip): return chip.node.visible),"And tiles fly")
	var before: int = h.jelly
	shoot(k.center())
	game.advance(.8)
	check(h.jelly < before,"You can hit him there")
	h.bag = {h.Items.FREEZE:1}
	h.used = {}
	attack(k.Act.PLUMES)
	game.advance(.8)
	game.use_power(h.Items.FREEZE)
	var age: float = k.age
	var left: int = h.player
	game.advance(2.5)
	check(k.age == age and h.player == left,"Solar Eclipse holds him")
	top()
	h.bag = {h.Items.SHIELD:1}
	attack(k.Act.VANE)
	game.advance(2.4)
	check(h.player == 3 and h.bag.is_empty(),"A shield takes the arrow")
	top(21)
	h.bag = {h.Items.CACTUS:1}
	attack(k.Act.PECK)
	for i in 100:
		game.advance(DT)
		if h.player < 3:
			break
	check(h.jelly == 19 and k.stage == 1 and k.act == k.Act.ROAR,"A cactus in his beak can cost him two feathers, and he is not stuck then")
	top(2)
	h.bag = {h.Items.CACTUS:1}
	attack(k.Act.PECK)
	game.advance(2.2)
	check(h.depleted() and h.player == 3 and not k.alive,"Or his last hearts, before he can take one of yours")

func saving() -> void:
	top(17)
	h.day = 3
	h.fill()
	h._rooms[7] = [17]
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("kukurigu-%d.json" % OS.get_process_id())
	check(slot.save(game),"Save in the middle of the fight")
	Health.rigged = {}
	game.free()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	k = game.member(Health.KUKURIGU)
	check(slot.path != "" and game.checkpoint.path != slot.path,"A new game")
	game.checkpoint.path = slot.path
	check(game.checkpoint.resume(game) and h.level == 8 and h.jelly == 17 and h.day == 3 and game.chief() == k and game.lair(Health.KUKURIGU).visible,"Resume on the same roof with the same health")
	check(k.alive and k.stage == 1 and not k.plumes[0][0].visible and k.plumes[0][1].visible and k.daylight() > .2,"And as much of the morning")
	DirAccess.remove_absolute(slot.path)

func winning() -> void:
	top(2)
	h.player = 2
	h.coins = 4
	h.hit_foe()
	Health.rigged = {}
	# A seed that begins with him.
	h.seed_text = "AMBER234"
	h._tomorrow = {}
	h.hit_foe()
	check(h.depleted() and h.xp == 50 and game.loot.size() == 7,"Fifty XP and a hoard")
	check(game.boss_death_sounds[Health.KUKURIGU].playing or DisplayServer.get_name() == "headless","One last crow")
	game.advance(1.)
	check(k.visible and not game.portal.visible,"He takes his time")
	game.advance(3.)
	check(h.portal_open and game.portal.visible and game.portal.destination == h.tomorrow().order[0] and game.lair(Health.KUKURIGU).dawn > .95,"Morning, and a way on")
	check(k.hides["Skin"].get_shader_parameter("gild") > 4. and not k.face.eyes[0].pivot.visible,"He is made of gold again, and a statue has no eyes")
	Input.action_press("walk_forward")
	game.advance(2.6)
	Input.action_release("walk_forward")
	check(h.level == h.order[0] and h.day == 2 and Health.boss_of("AMBER234",1) == 1 and h.looks.get(Health.ECLIPSE,-1) == 2,"The next morning, and the next boss waits at its end")

func losing() -> void:
	top(12)
	h.day = 2
	for i in 3:
		h.hit_player()
	game.advance(.6)
	check(k.visible and k.nerves.laugh > 0.,"He laughs when you fall")
	game.advance(1.6)
	check(h.level == 1 and h.day == 1 and h.player == 3 and not k.visible and not game.lair(Health.KUKURIGU).visible and not game.bar.visible,"Back to the first morning")
