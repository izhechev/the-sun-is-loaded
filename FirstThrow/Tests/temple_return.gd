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
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var h = game.health
	for room in [1,2,5]:
		for i in 5:
			h.hit_foe()
			h.hit_foe(1)
		game.advance(2.)
		h.enter_portal(2 if room == 1 else (5 if room == 2 else 7))
	check(h.level == 7,"Reach temple")
	h.bag = {h.Items.NOVA:1}
	game.use_power(h.Items.NOVA)
	check(h.jelly == 2 and h.twin == 2,"Supernova hits both guardians")
	walk(["walk_left"],1.05)
	walk(["walk_forward"],1.99)
	check(h.level==5 and not game.temple.visible,"Retreat to cleared Forge")
	h.enter_portal(7)
	check(h.jelly==2 and h.twin==2,"Preserve guardian hearts")
	h.pocket = [3]
	h.use_pill()
	for i in 3:
		h.hit_foe()
		h.hit_foe(1)
	check(h.depleted() and h.xp == 60,"Beat both guardians at once")
	game.advance(2.)
	check(h.portal_open and h.active_effect == 3 and h.speed() != 1.,"The pill waits for the next fight")
	game.queue_free()
	await process_frame
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	for room in [1,2,5]:
		for i in 5:
			h.hit_foe()
			h.hit_foe(1)
		game.advance(2.)
		h.enter_portal(2 if room == 1 else (5 if room == 2 else 7))
	game.advance(13.)
	check(h.level==1 and h.player==3 and h.xp==0 and not game.temple.visible,"Death restarts in Glasshouse")
	check(h._rooms[6] == [5,5] and h.map_flags()==0,"Reset temple")
	game.queue_free()
	await create_timer(.48).timeout
	print("Temple return — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed==8 else 1)
