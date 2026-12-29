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
	for i in 5:
		h.hit_foe()
	game.advance(2.)
	h.enter_portal(2)
	h.enter_portal(6)
	check(h.level == 2,"Shop waits for Moon Court clear")
	for i in 5:
		h.hit_foe()
		h.hit_foe(1)
	game.advance(2.)
	walk(["walk_right"],.72)
	walk(["walk_forward"],2.25)
	check(h.level == 6 and game.shop.visible and game.shop.menu.visible,"Walk into shop")
	h.coins = 15
	h.bag = {}
	press(KEY_E)
	check(h.coins == 15,"Full hearts cost nothing")
	h.player = 2
	press(KEY_E)
	check(h.player == 3 and h.coins == 12,"Buy heart")
	press(KEY_DOWN)
	press(KEY_E)
	check(h.bag == {h.Items.SHIELD:1} and h.coins == 8,"Buy shield")
	press(KEY_E)
	check(h.coins == 3 and h.bag == {h.Items.SHIELD:2},"And another one, for five")
	for i in 2:
		press(KEY_UP)
	var pill: int = game.shop.today[2]
	press(KEY_E)
	check(h.coins == 1 and h.pocket == [pill] and h.bag == {h.Items.SHIELD:2},"Buy the last pill in the list")
	press(KEY_E)
	check(h.coins == 1 and h.pocket == [pill],"Too few coins buy nothing")
	press(KEY_Q)
	game.advance(.4)
	h.coins = 1
	check(h.pocket.is_empty() and h.active_effect == pill and game.lens.visible,"You can take it right there")
	h.sober_up()
	h.active_effect = 5
	h.trip_seconds = 20.
	game.shop.selection = game.shop.FIRST_PILL
	press(KEY_E)
	check(h.pocket.size() == 1 and h.coins == 0,"Mystery pill")
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("shop-test-%d.json" % OS.get_process_id())
	var count: int = game.loot.size()
	check(slot.save(game),"Save shop")
	check(slot.save(game),"Back up previous save")
	var file := FileAccess.open(slot.path,FileAccess.WRITE)
	file.store_string("incomplete")
	file.close()
	game.queue_free()
	await process_frame
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	check(slot.resume(game),"Recover a damaged save")
	h = game.health
	check(h.level == 6 and h.bag == {h.Items.SHIELD:2} and h.coins == 0 and h.pocket.size() == 1 and h.active_effect == 5 and game.loot.size() == count,"Restore shop state")
	check(not slot.resume(game),"No stale checkpoint")
	walk(["walk_left"],.68)
	walk(["walk_forward"],3.2)
	check(h.level == 2 and not game.shop.menu.visible and h.portal_open,"Return to Moon Court")
	check(not game.shop.handle(KEY_E,h),"Cannot shop outside")
	game.queue_free()
	await create_timer(.48).timeout
	print("Shop — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 17 else 1)

func press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)
