# Run from Tests with godot --headless --path ../Game --script "$PWD/movement.gd"
extends SceneTree

const DT := 1.0 / 60.0
const KEYS := [KEY_W, KEY_A, KEY_S, KEY_D]
var game
var camera: Camera3D
var spawn: Vector3
var target: Vector3
var events: Array[String] = []
var passed := 0
var failed := 0

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	if "--verify-exit-code" in OS.get_cmdline_user_args():
		check(false, "Deliberate failure to test the runner")
	else:
		for test in ["setup", "directions", "focus_change", "boundaries", "moving_throw"]:
			if call(test) != true:
				check(false, test + " stopped before it finished")
				break
	keys(KEYS, false)
	if is_instance_valid(game):
		await create_timer(.48).timeout
		game.queue_free()
		await create_timer(.30).timeout
	print("Movement — %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL  " + label)

func setup() -> bool:
	var scene := load("res://first_throw.tscn") as PackedScene
	if scene == null:
		return false
	game = scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	camera = game.camera
	spawn = camera.position
	target = game.jelly.global_position
	game.sun.booped.connect(func(back: bool, _seat: int): events.append("back" if back else "out"))
	game.sun.caught.connect(func(): events.append("caught"))
	return true

func keys(codes: Array, down: bool, logical: Key = KEY_NONE) -> void:
	for code in codes:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code if logical == KEY_NONE else logical
		event.pressed = down
		Input.parse_input_event(event)
	Input.flush_buffered_events()

func walk(codes: Array, frames := 6, logical: Key = KEY_NONE) -> Vector3:
	var before := camera.position
	keys(codes, true, logical)
	for i in frames:
		game.advance(DT)
	keys(codes, false, logical)
	return camera.position - before

func directions() -> bool:
	var forward := walk([KEY_W])
	var back := walk([KEY_S])
	var left := walk([KEY_A])
	var right := walk([KEY_D])
	check(forward.normalized().is_equal_approx(Vector3.FORWARD), "W moves forward")
	check(back.normalized().is_equal_approx(Vector3.BACK), "S moves back")
	check(left.normalized().is_equal_approx(Vector3.LEFT), "A moves left")
	check(right.normalized().is_equal_approx(Vector3.RIGHT), "D moves right")
	check(camera.position.distance_to(spawn) < .001, "Equal steps return to the start")
	var diagonal := walk([KEY_W, KEY_D])
	check(diagonal.x > 0 and diagonal.z < 0 and absf(diagonal.x + diagonal.z) < .001, "W and D move diagonally")
	check(absf(diagonal.length() - forward.length()) < .001, "Diagonal speed matches walking speed")
	walk([KEY_S, KEY_A])
	check(walk([KEY_W, KEY_S]).is_zero_approx(), "W and S cancel")
	check(walk([KEY_A, KEY_D]).is_zero_approx(), "A and D cancel")
	check(walk([KEY_W], 6, KEY_Z).is_equal_approx(forward), "Physical W works when the key is labeled Z")
	walk([KEY_S])
	check(not game.sun.active and events.is_empty(), "Movement never launches the sun")
	check(game.jelly.global_position.is_equal_approx(target), "The jelly stays in place")
	return true

func focus_change() -> bool:
	keys([KEY_A], true)
	game.advance(DT)
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	keys([KEY_A], false)
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(walk([], 30).is_zero_approx(), "Releasing a key while unfocused prevents drift")
	check(walk([KEY_D], 1).x > 0, "Movement resumes after regaining focus")
	return true

func moving_throw() -> bool:
	camera.position = spawn
	game.advance(.0)
	var origin: Vector3 = game.hand
	var mouse := InputEventMouseButton.new()
	mouse.position = root.get_visible_rect().get_center()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	game._unhandled_input(mouse)
	check(game.sun.active, "Click starts a throw")
	check(walk([KEY_W]).z < 0 and game.sun.active, "Walking continues during the throw")
	for i in 150:
		if game.sun.elapsed >= 1.65 or not game.sun.active:
			break
		game.advance(DT)
	var before_catch: Vector3 = game.hand
	keys([KEY_D], true)
	for i in 60:
		if not game.sun.active:
			break
		game.advance(DT)
	keys([KEY_D], false)
	check(events == ["out", "caught"], "Hit on the way out and catch after the dodge")
	check(game.hand.x > before_catch.x and origin.distance_to(game.hand) > .01, "The hand moves during the return")
	check(not game.sun.active and game.sun.position.distance_to(game.hand) < .001, "The sun reaches the new hand position")
	check(game.hint.visible and root.get_visible_rect().encloses(game.hint.get_rect()), "The replay prompt fits in the window")
	return true

func boundaries() -> bool:
	for code in [KEY_W, KEY_S, KEY_A, KEY_D]:
		var travel := walk([code], 600)
		check(travel.length() > .01 and walk([code], 60).is_zero_approx(), "Stops at the edge for " + OS.get_keycode_string(code))
		check(is_equal_approx(camera.position.y, spawn.y), "The camera stays level")
		check(game.jelly.global_position.is_equal_approx(target), "The jelly stays put at the edge")
		check(camera.is_position_in_frustum(target), "The jelly stays in view at the edge")
	check(not game.sun.active and events.is_empty(), "No extra throws during movement")
	return true
