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
	check(h.level == 1 and not game.portal.visible and game.loot.is_empty(), "First trip starts clean")
	h.hit_player()
	for i in 5:
		h.hit_foe()
	game.advance(.5)
	check(not game.portal.visible and h.xp == 10 and game.loot.size() == 2, "Kill awards XP and drops a coin and a heart")
	game.advance(2.)
	check(h.level == 1 and h.portal_open and game.portal.visible and h.coins == 0 and h.player == 2, "Wait for the player")
	walk(["walk_left"], .33)
	walk(["walk_forward"], 1.34)
	check(h.level == 1 and h.coins == 1 and h.player == 2, "Pass outside the gate and miss the heart")
	walk(["walk_forward"], .74)
	check(h.level == 2 and h.player == 2 and h.jelly == 5 and h.twin == 5, "Walking in carries health to the pair")
	check(game.twin.visible and game.back_gate.visible and not game.garden.visible, "Moon Court with return gate")
	h.hit_foe()
	for i in 5:
		h.hit_foe(1)
	game.advance(1.3)
	check(h.jelly == 4 and h.twin == 0 and not game.twin.visible and game.jelly.visible, "One kill leaves the other alive")
	check(h.xp == 20 and not h.portal_open, "The remaining jelly keeps the main gate closed")
	walk(["walk_left","walk_forward"],1.98)
	check(h.level == 1 and h.portal_open and h.jelly == 0 and not game.jelly.visible, "Return to a cleared room mid-fight")
	check(h.player == 2 and h.xp == 20 and h.coins == 1, "No automatic healing or repeat rewards")
	walk(["walk_forward"],2.25)
	check(h.level == 2 and h.player == 3 and h.coins == 1, "Pick up the saved heart when walking through")
	check(h.jelly == 4 and h.twin == 0 and not game.twin.visible, "Both enemy states persist")
	for i in 4:
		h.hit_foe()
	game.advance(1.4)
	check(h.xp == 30 and game.portal.visible and game.loot.size() == 4, "Three unique kills in two trips")
	walk(["walk_forward"],4.8)
	check(h.level == 5 and not h.portal_open, "Straight ahead leads on, and holding forward crosses only once")
	walk(["walk_left","walk_forward"],1.98)
	check(h.level == 2 and h.portal_open and not game.twin.visible and not game.jelly.visible, "Moon Court remains clear")
	check(h.xp == 30 and h.coins == 1, "No farming a cleared room")
	check(not h.collect(true), "Full health leaves spare hearts on the ground")
	game.free()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	for i in 5:
		h.hit_foe()
	game.advance(1.3)
	walk(["walk_forward"],2.05)
	check(h.level == 2 and h.coins == 1 and h.xp == 10, "New run can reach second trip")
	for i in 3:
		h.hit_player()
	game.advance(1.48)
	check(h.level == 1 and h.jelly == 5 and h.player == 3 and h.twin == 0, "Defeat restarts the Glasshouse")
	check(h.coins == 0 and h.xp == 0 and game.loot.is_empty(), "Death clears rewards")
	check(game.glove.revive < 1. and game.jelly.sparks[0].visible, "Player and enemy respawn together")
	game.advance(1.)
	check(game.glove.revive == 1. and not game.jelly.sparks[0].visible, "Both respawn effects settle")
	game.queue_free()
	await create_timer(.48).timeout
	print("Trips — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 22 else 1)
