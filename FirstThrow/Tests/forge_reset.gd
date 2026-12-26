# Exercise actual walking, portal thresholds, per-trip drops and run resets.
extends SceneTree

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
	await process_frame
	preload("res://health.gd").rigged = [0,4,1,5]
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var h = game.health
	for i in 5:
		h.hit_jelly()
	game.advance(2.)
	h.enter_portal(2)
	for i in 5:
		h.hit_jelly()
		h.hit_jelly(true)
	game.advance(2.)
	h.enter_portal(5)
	game.advance(.85)
	h.power = h.Power.NOVA
	game.use_power()
	check(h.jelly == 3 and h.spent,"Nova removes two moth hearts")
	walk(["walk_left"],1.)
	walk(["walk_forward"],1.85)
	check(h.level == 2 and not game.moth.visible,"Walk back during a live fight")
	h.enter_portal(5)
	game.advance(11.5)
	check(h.level == 1 and h.player == 3 and h.xp == 0,"Three fireballs reset the run")
	check(not game.forge.visible and not game.moth.visible and game.jelly.visible,"Glasshouse restored")
	check(h.map_flags()==0 and h.power==0 and game.loot.is_empty(),"Clear run progress")
	game.queue_free()
	await create_timer(.48).timeout
	print("Forge reset — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 5 else 1)
