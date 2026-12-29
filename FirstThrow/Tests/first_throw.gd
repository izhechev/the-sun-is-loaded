# Run this SceneTree script against the project or the exported pack.
extends SceneTree

var game
var jelly: Node3D
var events: Array[String] = []
var passed := 0
var failed := 0

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	if "--verify-exit-code" in OS.get_cmdline_user_args():
		check(false, "Deliberate failure to test the runner")
	elif call("exercise_scene") != true:
		check(false, "The scene test stopped before it finished")
	await create_timer(.57).timeout
	for child in root.get_children():
		if child.name.begins_with("Run"):
			child.queue_free()
	await create_timer(.31).timeout
	print("First Throw — %d passed, %d failed" % [passed, failed])
	quit(1 if failed>0 else 0)

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL  " + label)

func fresh() -> void:
	if is_instance_valid(game):
		game.queue_free()
	game = load("res://first_throw.tscn").instantiate()
	game.name = "Run"+str(passed)
	root.add_child(game)
	game.set_physics_process(false)
	jelly = game.jelly
	game.sun.booped.connect(func(back: bool, _seat: int):events.append("back" if back else "out"))
	game.sun.caught.connect(func():events.append("caught"))
	events.clear()

func exercise_scene() -> bool:
	fresh()
	check(same_jelly() and idle(),"Opens directly into a safe room")
	var start := jelly.global_position
	for i in 600:
		game.advance(1./60.)
	check(events.is_empty() and idle() and same_jelly() and start.is_equal_approx(jelly.global_position),"Waits for the first throw")
	var frame := root.get_visible_rect()
	check(frame.encloses(game.hint.get_rect()),"The control strip fits the viewport")
	check(absf(game.hint.get_rect().get_center().x-frame.get_center().x)<1.,"Hint stays centered")
	var mouse := InputEventMouseButton.new()
	mouse.position = frame.size*Vector2(.16,.27)
	mouse.button_index = MOUSE_BUTTON_RIGHT
	mouse.pressed = true
	game._unhandled_input(mouse)
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = false
	game._unhandled_input(mouse)
	var key := InputEventKey.new()
	key.pressed = true
	for code in [KEY_W,KEY_A,KEY_S,KEY_D]:
		key.keycode = code
		key.physical_keycode = code
		game._unhandled_input(key)
	key.keycode = KEY_SPACE
	key.physical_keycode = KEY_SPACE
	key.echo = true
	game._unhandled_input(key)
	check(events.is_empty() and idle() and not game.footwork.airborne,"Right click, mouse release, WASD and key repeat never throw or jump")
	key.echo = false
	game._unhandled_input(key)
	game.advance(.15)
	check(game.footwork.airborne and not game.sun.active,"Space jumps instead of throwing")
	mouse.pressed = true
	var touch := InputEventScreenTouch.new()
	touch.position = frame.size*Vector2(.455,.49)
	touch.pressed = true
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_A
	pad.pressed = true
	if not throw_once(mouse,1./60.,false,["caught"]):
		return false
	mouse.position = frame.size*Vector2(.455,.49)
	for event in [mouse,touch,pad]:
		if not throw_once(event,1./60.,false,["out","caught"]):
			return false
	for dt in [1./144.,1./12.,.25]:
		if not throw_once(mouse,dt,true,["out","caught"]):
			return false
	for i in 600:
		game.advance(1./60.)
	check(events == ["out","caught"] and idle() and same_jelly(),"No queued throws, replacements or automatic next stage")
	return true

func idle() -> bool:
	return not game.sun.active and not game.sun.is_visible_in_tree()

func same_jelly() -> bool:
	return is_instance_valid(jelly) and game.jelly == jelly and jelly.is_visible_in_tree()

func throw_once(event: InputEvent, dt: float, repeat: bool, expected: Array) -> bool:
	fresh()
	var label := "%s at %.1f FPS — " % [event.get_class(),1./dt]
	game._unhandled_input(event)
	check(game.sun.active and game.sun.is_visible_in_tree(),label+"launches the sun")
	var crossed := false
	var visible := true
	for i in ceili(2.5 / dt):
		if not game.sun.active:
			break
		if repeat:
			game._unhandled_input(event)
		game.advance(dt)
		crossed = crossed or game.sun.global_position.z < game.sun.center.z-.5
		visible = visible and same_jelly() and game.sun.active == game.sun.is_visible_in_tree()
	check(crossed and visible,label+"flies past the target plane and returns")
	check(events == expected,label+"expected "+str(expected)+" and got "+str(events))
	check(game.hint.visible and root.get_visible_rect().encloses(game.hint.get_rect()),label+"next prompt visible after return")
	check(idle() and game.hand.is_equal_approx(game.sun.global_position),label+"caught within 2.5 seconds")
	return true
