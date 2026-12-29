extends SceneTree

const Health := preload("res://health.gd")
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
	preload("res://health.gd").small = true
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
	var ball: Vector3 = game.member(Health.MOTH).missile.position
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
	check(game.member(Health.MOTH).missile.visible and ball == game.member(Health.MOTH).missile.position,"Fireball stays put")
	check(game.camera.position == eye and not game.footwork.airborne,"No movement")
	check(h.charges(h.Items.NOVA) == 1 and h.pocket == [0],"No powers consumed")
	key(KEY_ESCAPE)
	check(not paused and not game.get_node("PauseMenu").visible,"Esc resumes")
	await create_timer(.14).timeout
	check(ball != game.member(Health.MOTH).missile.position,"Fireball resumes")
	key(KEY_ESCAPE)
	await process_frame
	click(game.get_node("PauseMenu").card.get_node("Resume").get_global_rect().get_center())
	check(not paused and not game.sun.active,"Resume button never throws")
	await licenses(game)
	seeds(game)
	unload_current_scene()
	await create_timer(.4,true).timeout
	print("Pause — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 24 else 1)

func click(at: Vector2, with := MOUSE_BUTTON_LEFT) -> void:
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = with
		event.position = at
		event.pressed = down
		root.push_input(event,true)

# An app is one file, so whose work is in it has to stand in the game.
func licenses(game) -> void:
	var menu = game.get_node("PauseMenu")
	menu.set_paused(true)
	await process_frame
	var link: Control = menu.card.get_node("Licenses")
	check(Rect2(Vector2.ZERO,menu.card.size).encloses(link.get_rect()) and link.position.y > 574.,"The licenses have a line of their own under the keys")
	click(link.get_global_rect().get_center())
	await process_frame
	check(paused and menu.papers.is_visible_in_tree() and not menu.card.is_visible_in_tree(),"A click opens them")
	var words: String = menu.small_print.get_parsed_text()
	var missing := ["Juan Linietsky","The FreeType Project","Fredoka Project Authors","Figtree Project Authors","SIL OPEN FONT LICENSE","Mozilla Public License","Zlib"].filter(func(name: String) -> bool: return not words.contains(name))
	check(missing.is_empty(),"They name the engine, its libraries and the typefaces, but not "+str(missing))
	check(menu.Licenses.plain().contains("The FreeType Project") and menu.Licenses.plain().contains("Figtree Project Authors"),"The website gets the same")
	var slider: VScrollBar = menu.small_print.get_v_scroll_bar()
	click(menu.small_print.get_global_rect().get_center(),MOUSE_BUTTON_WHEEL_DOWN)
	var wheel := slider.value
	key(KEY_PAGEDOWN)
	check(wheel > 0. and slider.value > wheel+100.,"The wheel and Page Down move them")
	check(slider.max_value > 20000. and Rect2(Vector2.ZERO,menu.papers.size).encloses(menu.small_print.get_rect()),"All of it is there, inside its frame")
	key(KEY_ESCAPE)
	check(paused and menu.card.is_visible_in_tree() and not menu.papers.visible,"Esc leads back to the card")
	menu.read_licenses(true)
	click(menu.papers.get_node("Back").get_global_rect().get_center())
	check(paused and menu.card.is_visible_in_tree() and not game.sun.active,"So does the button")
	menu.read_licenses(true)
	menu.set_paused(false)
	menu.set_paused(true)
	check(menu.card.is_visible_in_tree() and not menu.papers.visible,"The next pause starts with the card")
	menu.set_paused(false)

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
	check(paused and game.lineup.visible and not menu.visible and h.seed_text != old and h.unlike(h.today(),before),"A new run is a new floor, and first you choose who you are")
	game.lineup.close()
	check(h.player == 3 and h.coins == 0 and h.day == 1 and h.level == h.order[0] and not game.sun.active,"It starts from nothing, sun in hand")
	menu.set_paused(true)
	menu.begin("k7qm-2rt0")
	check(paused and menu.advice != menu.ABOUT,"Letters that can't be a seed start nothing")
	menu.begin("k7qm-2rtx")
	var floor_one: Dictionary = h.today()
	check(paused and game.lineup.visible and not menu.visible and h.seed_text == "K7QM2RTX","You can spell out a seed")
	game.lineup.close()
	h.start_over()
	h.start_over("K7QM2RTX")
	check(h.today() == floor_one,"And get the same rooms again")
	menu.set_paused(true)
	menu.letters.text = "k7qm 2rtx"
	menu.card.get_node("NewRun").pressed.emit()
	check(h.seed_text != "K7QM2RTX","The button never deals the floor you are on")
