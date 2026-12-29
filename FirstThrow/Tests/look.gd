extends SceneTree

var game
var failed := false

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failed = true

func turn(x: float, y := 0.) -> void:
	var motion := InputEventMouseMotion.new()
	motion.screen_relative = Vector2(x,y)/game.LOOK_SPEED
	root.push_input(motion,true)

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await create_timer(.45).timeout
	var cam: Camera3D = game.camera
	var live := DisplayServer.get_name() != "headless"
	if live:
		check(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED,"Capture the mouse")
	turn(PI/2.)
	check(cam.basis.z.x < -.99,"Look right")
	var start := cam.position
	Input.action_press("walk_forward")
	game.move_player(.1)
	Input.action_release("walk_forward")
	check(cam.position.x > start.x+.19 and is_equal_approx(start.z,cam.position.z),"Walk right")
	turn(PI/2.)
	await create_timer(.2).timeout
	check(cam.basis.z.z < -.99,"Look back")
	check(game.sight.mouse_at == root.get_visible_rect().get_center(),"Center sight")
	var click := InputEventMouseButton.new()
	click.position = Vector2(70,80) if live else game.sight.mouse_at
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	root.push_input(click,true)
	check(game.sun.active and game.sun.center.z > start.z and game.sun.turnaround.z > game.sun.center.z,"Throw behind spawn")
	check(absf(game.sun.center.x-cam.position.x)<.01,"Aim straight")
	turn(-PI,-5.)
	check(cam.rotation.x > 1. and cam.rotation.x < PI/2.,"Look up")
	turn(0.,5.)
	check(cam.rotation.x < -1. and cam.rotation.x > -PI/2.,"Look down")
	turn(0.,deg_to_rad(-71.5))
	await create_timer(2.2).timeout
	check(not game.sun.active,"Catch after turning")
	unload_current_scene()
	await create_timer(.4).timeout
	print("Mouse look verified" if not failed else "Mouse look failed")
	quit(1 if failed else 0)
