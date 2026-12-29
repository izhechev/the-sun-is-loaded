# Walk the forge route and check locked shots, powers, and revisits.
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
	h.enter_portal(5)
	check(h.level == 2,"No shortcut to forge")
	for i in 5:
		h.hit_foe()
		h.hit_foe(1)
	game.advance(2.)
	check(game.portal.visible and game.portal.destination == 5 and game.left_gate.destination == 1 and game.right_gate.destination == 6,"On ahead, back on the left, the shop on the right")
	walk(["walk_forward"],2.18)
	check(h.level == 5 and game.forge.visible and game.member(Health.MOTH).visible and not game.jelly.visible,"Walk to the forge")
	check(game.chart.current == 5 and not h.claim(),"Forge is not a vault")
	game.advance(2.)
	check(game.member(Health.MOTH).line.visible and game.member(Health.MOTH).missile.visible,"Moth marks a target")
	var target: Vector3 = game.member(Health.MOTH).locked
	walk(["walk_right"],.53)
	check(game.member(Health.MOTH).locked == target,"Aim stays locked")
	game.advance(1.2)
	check(h.player == 3 and not game.member(Health.MOTH).missile.visible,"Sidestep")
	game.advance(3.1)
	check(h.player == 2,"Standing still costs one heart")
	h.bag = {h.Items.SHIELD:1}
	game.advance(3.1)
	check(h.player == 2 and h.bag.is_empty(),"Shield absorbs a fireball")
	h.bag = {h.Items.FREEZE:1}
	game.use_power(h.Items.FREEZE)
	var age: float = game.member(Health.MOTH).age
	game.advance(2.9)
	check(game.member(Health.MOTH).age == age,"Freeze the moth")
	h.hit_foe()
	h.enter_portal()
	check(h.level == 2 and h.portal_open and not game.member(Health.MOTH).visible,"Retreat")
	h.enter_portal(5)
	check(h.jelly == 4 and h.player == 2,"Return to a wounded moth")
	game.advance(2.15)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = game.camera.unproject_position(game.member(Health.MOTH).body.position)
	click.pressed = true
	game._unhandled_input(click)
	game.advance(.55)
	check(h.jelly < 4,"Throw hits the flying target")
	for i in 4:
		h.hit_foe()
	game.advance(2.2)
	check(h.xp == 40 and h.map_flags()&16 and not game.member(Health.MOTH).visible and game.left_gate.destination==2,"Clear the forge")
	check(game.loot.size()+h.coins==8,"Four unique pairs of drops")
	walk(["walk_left"],.72)
	walk(["walk_forward"],2.5)
	check(h.level == 2 and h.portal_open,"Walk back to Moon Court")
	h.enter_portal(5)
	game.advance(.2)
	check(h.portal_open and not game.member(Health.MOTH).visible and h.xp==40,"No farming")
	game.queue_free()
	await create_timer(.48).timeout
	print("Forge — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 17 else 1)
