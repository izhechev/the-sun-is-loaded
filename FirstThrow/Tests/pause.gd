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
	preload("res://health.gd").rig([0,4,1,5])
	var game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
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
	game.advance(3.1)
	h.bag = {h.Items.NOVA:1}
	h.pocket = [0]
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
	check(h.charges(h.Items.NOVA) == 1 and h.pocket == [0],"No powers consumed")
	key(KEY_ESCAPE)
	check(not paused and not game.get_node("PauseMenu").visible,"Esc resumes")
	await create_timer(.14).timeout
	check(ball != game.moth.missile.position,"Fireball resumes")
	key(KEY_ESCAPE)
	await process_frame
	var resume: Button = game.get_node("PauseMenu").card.get_node("Resume")
	for down in [true,false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = resume.get_global_rect().get_center()
		click.pressed = down
		root.push_input(click,true)
	check(not paused and not game.sun.active,"Resume button never throws")
	seeds(game)
	unload_current_scene()
	await create_timer(.4,true).timeout
	print("Pause — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 15 else 1)

# The seed on the card, a run you ask for, and a run you spell out.
func seeds(game) -> void:
	var h = game.health
	var menu = game.get_node("PauseMenu")
	h.get_script().rigged = {}
	h.start_over()
	game.advance(1.)
	h.hit_player()
	h.coins = 7
	var old: String = h.seed_text
	var before: Dictionary = h.today()
	var throw := InputEventMouseButton.new()
	throw.button_index = MOUSE_BUTTON_LEFT
	throw.pressed = true
	throw.position = Vector2(600,300)
	game._unhandled_input(throw)
	game.advance(.3)
	menu.set_paused(true)
	check(old.length() == 8 and menu.letters.text == old.left(4)+" "+old.right(4),"The card shows the seed")
	menu.card.get_node("NewRun").pressed.emit()
	check(not paused and not menu.visible and h.seed_text != old and h.unlike(h.today(),before),"A new run is a new floor")
	check(h.player == 3 and h.coins == 0 and h.day == 1 and h.level == h.order[0] and not game.sun.active,"It starts from nothing, sun in hand")
	menu.set_paused(true)
	menu.begin("k7qm-2rt0")
	check(paused and menu.advice != menu.ABOUT,"Letters that can't be a seed start nothing")
	menu.begin("k7qm-2rtx")
	var floor_one: Dictionary = h.today()
	check(not paused and h.seed_text == "K7QM2RTX","You can spell out a seed")
	h.start_over()
	h.start_over("K7QM2RTX")
	check(h.today() == floor_one,"And get the same rooms again")
	menu.set_paused(true)
	menu.letters.text = "k7qm 2rtx"
	menu.card.get_node("NewRun").pressed.emit()
	check(h.seed_text != "K7QM2RTX","The button never deals the floor you are on")
