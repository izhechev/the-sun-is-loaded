# Check both one-shot animations against the same physics steps as the game.
extends SceneTree

const DT := 1. / 60.
var game
var failed := 0
var passed := 0
var hearts := []
var catches := 0

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	if "--verify-exit-code" in OS.get_cmdline_user_args():
		check(false, "Deliberate failure to test the runner")
	else:
		for test in ["player", "jelly", "during_warning", "during_throw", "repeated"]:
			if call(test) != true:
				check(false, test + " stopped before it finished")
				break
	await create_timer(.62).timeout
	if is_instance_valid(game):
		game.queue_free()
	await create_timer(.32).timeout
	print("Death animations — %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL  " + label)

func start() -> void:
	if is_instance_valid(game):
		game.queue_free()
	hearts.clear()
	catches = 0
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.health.changed.connect(func(): hearts.append([game.health.player,game.health.jelly]))
	game.sun.caught.connect(func(): catches += 1)

func click() -> void:
	var mouse := InputEventMouseButton.new()
	mouse.position = game.camera.unproject_position(game.jelly.body_center())
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	game._unhandled_input(mouse)

func restored() -> bool:
	var glove = game.glove
	var rose = game.jelly
	return game.death_length == 0. and game.death_progress == 0. \
		and game.vignette.get_shader_parameter("fall") == 0. and glove.fall == 0. \
		and not glove.embers.visible and glove.spool.scale == Vector3.ONE \
		and not rose.burst.visible and not rose.burst.crosses.visible \
		and rose.eyes[0].visible and rose.eyes[1].visible and rose.model.visible \
		and not rose.model.top_level and rose.model.transform.is_equal_approx(Transform3D.IDENTITY) \
		and game.sight.visible

func player() -> bool:
	start()
	check(restored(), "No death effect on launch")
	click()
	for f in 700:
		game.advance(DT)
		if f == 603:
			check(game.health.player == 1 and restored(), "Two ordinary lunges do not trigger death")
		if f == 618:
			check(game.health.player == 0 and game.glove.fall > 0., "Third lunge starts the first-person fall")
			check(game.glove.position.y > game.glove.base.y + .04, "The gauntlet lifts before dropping")
			check(game.glove.embers.visible and game.glove.spool.scale.x < .85, "The held sun loses light")
			check(not game.jelly.burst.visible and not game.jelly.model.top_level, "The jelly stays alive")
		if f == 654:
			check(game.glove.position.y < game.glove.base.y - .29, "Gauntlet falls below the view")
			check(game.vignette.get_shader_parameter("fall") > .60, "Eyelids close while empty")
			check(game.player_hearts.visible and game.first_health.visible, "Both heart meters stay above the eyelids")
			check(not game.hint.visible and not game.sight.visible, "No floating prompts while the eyes are shut")
			click()
			check(not game.sun.active and game.health.player == 0, "A click cannot restart the death sequence")
		if f == 675:
			check(game.glove.fall > .9 and game.health.player == 0, "The view reopens before the refill")
	check(restored() and hearts.back() == [3,5], "Player animation clears on the same step as the refill")
	click()
	check(game.sun.active, "Throwing works again immediately")
	return true

func jelly() -> bool:
	start()
	for f in 505:
		if f in [0,130,320]:
			click()
		if f == 134:
			game.footwork.request_jump()
		game.advance(DT)
		if f == 400:
			check(game.health.jelly == 1 and restored(), "Four contacts leave the swimming pose intact")
		if f == 417:
			check(game.health.jelly == 0 and game.jelly.model.top_level, "Final return hit starts the jelly animation")
			check(game.jelly.burst.crosses.visible and not game.jelly.eyes[0].visible, "Eyes change on the final hit")
			check(game.glove.fall == 0. and game.vignette.get_shader_parameter("fall") == 0., "The player's vision is unaffected")
		if f == 432:
			var size: Vector3 = game.jelly.model.global_transform.basis.get_scale()
			check(size.x > 1.22 and size.y < .65, "Jelly compresses before the burst")
		if f == 450:
			check(game.jelly.burst.visible and not game.jelly.model.visible, "The body gives way to droplets")
			check(game.jelly.burst.shadow_weight == 0., "No shadow under a missing body")
			var count := 0
			for bead in game.jelly.burst.drops:
				if bead.visible and bead.global_transform.is_finite():
					count += 1
			check(count >= 8, "Droplets leave the body in world space")
			check(not game.lane.visible and not game.sight.warned, "No warning from a defeated jelly")
			click()
			check(not game.sun.active and game.health.jelly == 0, "A click cannot interrupt the burst")
		if f == 475:
			check(game.health.jelly == 0 and not game.jelly.model.visible, "The jelly stays gone until the player crosses")
	game.health.enter_portal()
	game.advance(0.)
	check(catches == 3 and restored(), "All three throws return and the swimming pose is restored")
	check(hearts == [[3,4],[3,3],[3,2],[3,1],[2,1],[2,0],[2,5]], "The animation never adds damage or a second refill")
	return true

func during_warning() -> bool:
	start()
	click()
	for f in 130:
		game.advance(DT)
	for i in 3:
		game.health.hit_foe()
	var camera_before: Vector3 = game.camera.position
	check(game.lane.visible, "Active warning before the last sun hit")
	click()
	for f in range(130, 270):
		game.advance(DT)
		if f == 156:
			check(game.health.jelly == 0 and not game.lane.visible and not game.hint.visible, "Death clears the marked lunge")
			check(game.death_length > game.Health.EMPTY_SECONDS, "Animation follows the outstanding throw")
		if f == 231:
			check(game.sun.active and game.health.jelly == 0 and game.jelly.model.top_level, "The return pass cannot restart or cut short the animation")
	check(game.camera.position == camera_before and game.health.player == 3, "The defeated jelly cannot shove the player")
	game.health.enter_portal()
	game.advance(0.)
	check(catches == 2 and restored() and hearts.count([3,5]) == 1, "The catch finishes one recovery")
	return true

func during_throw() -> bool:
	start()
	click()
	for f in 157:
		game.advance(DT)
	game.health.hit_player()
	game.health.hit_player()
	click()
	for f in range(157, 300):
		game.advance(DT)
		if f == 190:
			check(game.health.player == 0 and game.sun.active, "A lunge can be fatal while the sun is away")
			check(not game.glove.embers.visible and not game.glove.spool.visible, "No duplicate sun in the falling hand")
		if f == 260:
			check(game.health.player == 0 and game.glove.fall > .75, "The fall and the longer flight share one clock")
	check(restored() and game.glove.spool.visible and catches == 2, "The sun reaches the recovered hand")
	return true

func repeated() -> bool:
	start()
	var nodes: int = game.jelly.find_children("*","MeshInstance3D",true,false).size()
	for rate in [12,30,60,144]:
		for side in ["jelly","player"]:
			while not game.health.depleted():
				if side == "jelly":
					game.health.hit_foe()
				else:
					game.health.hit_player()
			var previous := -1.
			var seen := false
			var monotonic := true
			for frame in rate * 2:
				game.advance(1. / rate)
				if game.health.portal_open:
					game.health.enter_portal()
					game.advance(0.)
				if not game.health.depleted():
					break
				monotonic = monotonic and game.death_progress >= previous
				previous = game.death_progress
				seen = seen or (game.jelly.burst.visible if side == "jelly" else game.glove.fall > .6)
			var label := "%s, %d FPS" % [side,rate]
			check(seen and monotonic and previous > .90, "A single full animation at " + label)
			check(restored() and game.health.player == 3 and game.health.jelly == 5, "Restores all poses at " + label)
	check(game.jelly.find_children("*","MeshInstance3D",true,false).size() == nodes, "Repeated deaths use the same set of meshes")
	return true
