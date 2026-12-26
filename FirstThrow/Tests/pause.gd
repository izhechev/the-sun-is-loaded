extends SceneTree

var passed := 0
var failed := 0

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func key(code: Key, echo := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	event.echo = echo
	root.push_input(event,true)

func _initialize() -> void:
	await process_frame
	preload("res://health.gd").rigged = [0,4,1,5]
	var game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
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
	game.advance(3.1)
	h.power = h.Power.NOVA
	h.pocket = 0
	var ball: Vector3 = game.moth.missile.position
	var eye: Vector3 = game.camera.position
	key(KEY_ESCAPE)
	check(paused and game.get_node("PauseMenu").visible,"Pause the game")
	key(KEY_ESCAPE,true)
	key(KEY_R)
	key(KEY_Q)
	key(KEY_SPACE)
	Input.action_press("walk_right")
	await create_timer(.36,true).timeout
	Input.action_release("walk_right")
	check(paused and current_scene == game,"Holding Esc never quits or resumes")
	check(game.moth.missile.visible and ball == game.moth.missile.position,"Fireball stays put")
	check(game.camera.position == eye and not game.footwork.airborne,"No movement")
	check(not h.spent and h.pocket == 0,"No powers consumed")
	key(KEY_ESCAPE)
	check(not paused and not game.get_node("PauseMenu").visible,"Esc resumes")
	await create_timer(.14).timeout
	check(ball != game.moth.missile.position,"Fireball resumes")
	key(KEY_ESCAPE)
	await process_frame
	for down in [true,false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = Vector2(600,378)
		click.pressed = down
		root.push_input(click,true)
	check(not paused and not game.sun.active,"Resume button never throws")
	unload_current_scene()
	await create_timer(.4,true).timeout
	print("Pause — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 8 else 1)
