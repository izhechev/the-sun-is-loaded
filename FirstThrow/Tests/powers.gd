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

func walk(key: String, seconds: float) -> void:
	Input.action_press(key)
	game.advance(seconds)
	Input.action_release(key)
	game.advance(.05)

func use() -> void:
	var press := InputEventKey.new()
	press.pressed = true
	press.keycode = KEY_R
	game._unhandled_input(press)

func _initialize():
	await process_frame
	preload("res://health.gd").rigged = [0,4,1,5]
	if exercise() != true:
		check(false, "Incomplete room test")
	game.queue_free()
	await create_timer(.48).timeout
	print("Powers — %d passed, %d failed" % [passed, failed])
	quit(0 if not failed else 1)

func throw_sun() -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = root.get_visible_rect().get_center()
	game._unhandled_input(click)

func exercise() -> bool:
	var seen := {}
	for i in 120:
		var roll := preload("res://health.gd").new()
		roll.level = 3
		roll.claim()
		seen[roll.power] = true
	check(seen.size() == 3 and not seen.has(0),"Three possible chest rolls")
	for power in [1,2,3]:
		game = load("res://first_throw.tscn").instantiate()
		root.add_child(game)
		game.set_physics_process(false)
		var h = game.health
		for i in 5:
			h.hit_jelly()
		game.advance(2.)
		h.enter_portal(3)
		game.reward()
		var rolled: int = h.power
		check(rolled > 0 and game.bonus_label.visible,"Chest reveals a power")
		use()
		check(not h.spent,"No spending in the vault")
		h.enter_portal()
		h.enter_portal(3)
		game.reward()
		check(h.power == rolled and h.rewarded(),"No reroll")
		h.power = power
		h.enter_portal()
		h.enter_portal(2)
		game.advance(.9)
		use()
		if power == 1:
			throw_sun()
			var origin: Vector3 = game.motion.position
			game.advance(2.1)
			check(game.motion.position == origin and not game.sun.active and h.freeze > 0.,"Frozen enemies and live throw")
			use()
			game.advance(1.)
			check(h.freeze == 0. and h.spent,"No second freeze")
		if power == 2:
			check(h.jelly == 3 and h.twin == 3,"Damage both")
			use()
			check(h.jelly == 3 and h.twin == 3,"No second nova")
		if power == 3:
			throw_sun()
			game.advance(.3)
			check(game.wings.size()==2 and game.wings[0].center.x < game.sun.center.x and game.wings[1].center.x > game.sun.center.x,"Three paths")
			game.advance(1.8)
			check(not game.wings[0].active and not game.wings[1].active and not game.sun.active,"Catch all")
			throw_sun()
			check(game.wings[0].active and game.wings[1].active,"Repeat passive")
		for i in 3:
			h.hit_player()
		game.advance(3.)
		check(h.level == 1 and h.power == 0 and not h.spent,"Reset on death")
		if power != 3:
			game.queue_free()
	return true
