# Exercise actual walking, portal thresholds, per-trip drops and run resets.
extends SceneTree

const Health := preload("res://health.gd")
var game
var failed := 0
var passed := 0

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func walk(keys: Array, seconds: float) -> void:
	for key in keys:
		Input.action_press(key)
	game.advance(seconds)
	for key in keys:
		Input.action_release(key)
	game.advance(.033)

func _initialize():
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var h = game.health
	for i in 5:
		h.hit_foe()
	game.advance(2.)
	h.enter_portal(2)
	for i in 5:
		h.hit_foe()
		h.hit_foe(1)
	game.advance(2.)
	h.enter_portal(5)
	h.enter_portal(7)
	check(h.level == 5,"Temple locked until the moth dies")
	for i in 5:
		h.hit_foe()
	game.advance(2.)
	check(h.map_flags()&64 == 0 and h.xp == 40,"One remaining fight")
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("temple-%d.json"%OS.get_process_id())
	var old = slot.snapshot(game)
	# A run from the time when you could carry one power, one item and one pill, and every room counted two monsters.
	old.version = 6
	old.rooms = old.rooms.map(func(hearts): return (hearts+[0,0]).slice(0,2))
	old.level = 2
	old.power = 3
	old.bonus = 2
	old.pocket = 4
	old.spent = false
	old.gifts = [1,2,3]
	old.looks = old.looks.slice(0,4)
	old.loot = old.loot.map(func(drop): return drop.slice(0,4))
	for key in ["bag","used","sold","bitten"]:
		old.erase(key)
	old.coins = 1
	old.active_effect = 1
	old.trip_seconds = 97.4
	old.good = true
	old.clear_met = true
	old.combat_time = 5.
	for key in ["who","low","effect_age"]:
		old.erase(key)
	var file := FileAccess.open(slot.path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	game.free()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	check(slot.resume(game) and h.level==2 and h.portal_open and h.xp==40 and h.coins==1,"Upgrade old run")
	check(h.bag == {h.Items.TRIPLE:1,h.Items.FLARE:1,h.Items.KERNEL:1} and h.pocket == [4] and h.active_effect==1,"Keep power, gear, pill and timer")
	for room in [5,7]:
		game.advance(.8)
		Input.action_press("walk_forward")
		for i in 180:
			game.advance(1./60.)
			if h.level == room:
				break
		Input.action_release("walk_forward")
		game.advance(.09)
		check(h.level == room,"Walk to room "+str(room))
	check(game.temple.visible and game.member(Health.CRAB).alive and game.member(Health.SQUID).alive and not game.jelly.visible and not game.twin.visible,"Only temple enemies")
	check(game.chart.current==7 and h.jelly==5 and h.twin==5,"Two sets of hearts")
	game.advance(3.43)
	check(game.member(Health.CRAB).wave.visible and game.sight.wave_time > 0.,"Wave warning")
	game.footwork.request_jump()
	game.advance(.7)
	check(h.player==3 and game.feedback=="Dodged!","Jump the wave")
	game.advance(1.3)
	check(game.member(Health.SQUID).bubble.visible,"Bubble telegraph")
	walk(["walk_right"],.46)
	game.advance(1.45)
	check(h.player==3,"Dodge bubble")
	game.advance(3.1)
	check(h.player==2,"Standing wave damage")
	game.advance(3.1)
	check(h.player==1,"Bubble damage")
	h.player = 3
	h.bag = {h.Items.FREEZE:1}
	game.use_power(h.Items.FREEZE)
	var age: float = game.member(Health.CRAB).age
	game.advance(.4)
	check(game.member(Health.CRAB).age==age,"Freeze")
	shoot(game.member(Health.CRAB).center())
	game.advance(2.)
	check(h.jelly < 5,"Sun hits crab")
	if h.jelly > 0:
		for i in 5:
			h.hit_foe()
	check(h.xp==50 and not game.member(Health.CRAB).alive,"One crab reward")
	game.advance(.4)
	check(slot.save(game),"Mid-fight save")
	game.free()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	check(slot.resume(game) and h.level==7 and not game.member(Health.CRAB).alive and game.member(Health.SQUID).alive,"Only squid resumes")
	game.advance(1.)
	shoot(game.member(Health.SQUID).center())
	game.advance(.6)
	check(h.twin < 5,"Sun hits squid")
	for i in 5:
		h.hit_foe(1)
	game.advance(2.4)
	check(h.xp==60 and game.left_gate.destination==5 and h.map_flags()&64,"Temple complete")
	walk(["walk_left"],1.0)
	walk(["walk_forward"],2.4)
	check(h.level==5 and h.portal_open,"Return to Ember Forge")
	h.enter_portal(7)
	game.advance(1.)
	check(h.portal_open and h.xp==60 and not game.member(Health.CRAB).visible and not game.member(Health.SQUID).visible,"Revisit without farming")
	game.queue_free()
	await create_timer(.48).timeout
	print("Temple — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func shoot(at: Vector3) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.camera.unproject_position(at)
	game._unhandled_input(event)
