# Run with Godot in headless mode against the project or the exported pack.
extends SceneTree

const Health := preload("res://health.gd")
const Meter := preload("res://heart_meter.gd")
const DT := 1. / 60.

var game
var failed := 0
var passed := 0
var changes := []
var shots := []

func _initialize() -> void:
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	if "--verify-exit-code" in OS.get_cmdline_user_args():
		check(false, "Deliberate failure to test the runner")
	else:
		for test in ["heart_rules", "layout", "player_damage", "jelly_damage", "last_throw", "overlay_input"]:
			if await call(test) != true:
				check(false, test + " stopped before it finished")
				break
	await create_timer(.62).timeout
	if is_instance_valid(game):
		game.queue_free()
	await create_timer(.32).timeout
	print("Health — %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL  " + label)

func heart_rules() -> bool:
	var health := Health.new()
	check(health.player == 3 and health.jelly == 5, "Three player hearts and five jelly hearts")
	health.changed.connect(func(): changes.append([health.player,health.jelly]))
	health.advance(10., false)
	check(changes.is_empty(), "No health event while idle")
	health.hit_foe()
	health.hit_player()
	health.hit_player()
	health.hit_player()
	check(changes == [[3,4], [2,4], [1,4], [0,4]], "One heart per hit, independent counts")
	for i in 12:
		health.hit_foe()
		health.hit_player()
	health.advance(Health.EMPTY_SECONDS - .01, false)
	check(health.depleted() and changes.size() == 4, "No extra damage or repeated refill while empty")
	health.advance(.02, false)
	check(not health.depleted() and changes.back() == [3,5], "Both counters refill together")
	health.advance(100., false)
	check(changes.size() == 5, "Refills only once")
	for rate in [12, 30, 60, 144]:
		health = Health.new()
		health.hit_player()
		for i in 5:
			health.hit_foe()
		if health.twin > 0:
			for i in 5:
				health.hit_foe(1)
		var elapsed := 0.
		while health.depleted() and elapsed < 2.:
			health.advance(1. / rate, false)
			if health.portal_open:
				health.enter_portal()
			elapsed += 1. / rate
		check(absf(elapsed - Health.EMPTY_SECONDS) <= 1. / rate + .001, "Brief empty state at %d FPS" % rate)
		check(health.player == 2 and health.jelly == 5 and health.twin == 5, "Health carries over at %d FPS" % rate)
	return true

func layout() -> bool:
	var viewport := SubViewport.new()
	root.add_child(viewport)
	var left := Meter.new()
	var right := Meter.new()
	viewport.add_child(left)
	viewport.add_child(right)
	left.setup("You", 3, false)
	right.setup("Jelly", 5, true)
	left.display(3)
	right.display(5)
	for dimensions in [Vector2i(1200,750), Vector2i(900,600), Vector2i(1280,720), Vector2i(2560,1080), Vector2i(1080,2340)]:
		viewport.size = dimensions
		await process_frame
		await process_frame
		var screen := Rect2(Vector2.ZERO, dimensions)
		var a := left.get_global_rect()
		var b := right.get_global_rect()
		check(screen.encloses(a) and screen.encloses(b), "Both meters fit " + str(dimensions))
		check(a.end.x < screen.get_center().x - 90 and b.position.x > screen.get_center().x + 90, "Middle clear for feedback " + str(dimensions))
		check(a.position == Vector2.ONE * Meter.INSET and b.end.x == dimensions.x - Meter.INSET, "Meters anchored to corners " + str(dimensions))
		for meter in [left, right]:
			var fits := true
			for heart in meter.hearts:
				fits = fits and meter.get_global_rect().encloses(heart.get_global_rect())
			check(fits, "No clipped hearts in " + meter.name + " " + str(dimensions))
	viewport.queue_free()
	return true

func start() -> void:
	if is_instance_valid(game):
		game.set_process_unhandled_input(false)
		game.queue_free()
	changes.clear()
	shots.clear()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.health.changed.connect(func(): changes.append([game.health.player,game.health.jelly]))
	game.sun.booped.connect(func(back,_seat): shots.append("back" if back else "out"))
	game.sun.caught.connect(func(): shots.append("caught"))

func shown(p: int, j: int) -> bool:
	if game.health.player != p or game.health.jelly != j:
		return false
	for meter in [game.player_hearts, game.jelly_hearts]:
		var remaining := p if meter == game.player_hearts else j
		for i in meter.hearts.size():
			var expected := Meter.FULL if i < remaining else Meter.EMPTY
			if meter.hearts[i].texture != expected:
				return false
	return true

func click(at: Vector2) -> void:
	var mouse := InputEventMouseButton.new()
	mouse.position = at
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	root.push_input(mouse, true)
	mouse.pressed = false
	root.push_input(mouse, true)

func aim() -> Vector2:
	return game.camera.unproject_position(game.jelly.body_center())

func player_damage() -> bool:
	start()
	check(shown(3,5) and game.player_hearts.hearts.size() == 3 and game.jelly_hearts.hearts.size() == 5, "All eight slots start full")
	game.advance(2.)
	check(changes.is_empty(), "Waiting costs nothing")
	click(aim())
	for i in 640:
		game.advance(DT)
	check(shots == ["out", "caught"], "First aimed shot hits on the way out only")
	check(changes == [[3,4],[2,4],[1,4],[0,4]], "Each of three lunges takes one heart")
	check(shown(0,4), "Empty player row stays visible with the last jelly count")
	game.advance(1.)
	check(shown(3,5) and changes.size() == 5, "Player depletion restores both rows automatically")
	click(Vector2(50,62))
	game.advance(3.)
	check(shown(2,5), "Next lunge still deals one damage after a refill")
	return true

func jelly_damage() -> bool:
	start()
	for frame in 510:
		if frame in [0,130,320]:
			click(aim())
		if frame == 134:
			game.footwork.request_jump()
		game.advance(DT)
		if frame == 190:
			check(shown(3,3), "Clearing a lunge costs no heart")
		if frame == 241:
			check(shown(3,2), "Return contact costs the jelly one more heart")
		if frame == 431:
			check(shown(2,0), "All five jelly hearts are empty after five contacts")
	check(shots == ["out","caught","out","back","caught","out","back","caught"], "One contact per pass and a catch per throw")
	game.health.enter_portal()
	check(changes == [[3,4],[3,3],[3,2],[3,1],[2,1],[2,0],[2,5]], "A single transition after jelly depletion")
	check(shown(2,5), "Portal preserves the player row")
	return true

func last_throw() -> bool:
	start()
	for frame in 119:
		if frame == 0:
			click(aim())
		game.advance(DT)
	for i in 3:
		game.health.hit_foe()
	check(shown(3,1), "Jelly has one heart remaining")
	for frame in range(119, 260):
		if frame == 130:
			click(aim())
		if frame == 134:
			game.footwork.request_jump()
		game.advance(DT)
		if frame == 235:
			check(shown(3,0) and game.sun.active, "Do not refill under the returning sun")
	check(shots == ["out","caught","out","caught"] and game.health.portal_open, "The return skips the defeated body and opens a portal")
	game.health.enter_portal()
	check(shown(3,5) and changes.size() == 6, "The same throw cannot damage freshly refilled hearts")
	return true

func overlay_input() -> bool:
	for side in ["You","Jelly"]:
		start()
		await process_frame
		await process_frame
		var meter = game.player_hearts if side == "You" else game.jelly_hearts
		var clear := true
		for ui in meter.find_children("*", "Control", true, false):
			clear = clear and ui.get_mouse_filter_with_override() == Control.MOUSE_FILTER_IGNORE
		check(clear and meter.mouse_filter == Control.MOUSE_FILTER_IGNORE, side + " row ignores pointer input")
		click(meter.hearts[0].get_global_rect().get_center())
		check(game.sun.active, "Click over a heart still throws the sun")
		for i in 123:
			game.advance(DT)
		check(shown(3,5) and shots == ["caught"] and changes.is_empty(), "Missing the jelly costs neither side a heart")
	return true
