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
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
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

# Walk up to the chest, wait until the treasure has shown itself, and walk into it.
func exercise() -> bool:
	var Health := preload("res://health.gd")
	var Items := preload("res://items.gd")
	Health.rigged = {}
	var seen := {}
	var five := true
	for i in 700:
		var plan: Dictionary = Health.lay_out(preload("res://seed.gd").fresh(),1)
		seen[plan.gifts[0]] = true
		for item in plan.gifts:
			five = five and item in Items.TREASURES and plan.gifts.count(item) == 1
		five = five and plan.gifts.size() == Health.GIFTS
	check(five and seen.size() == Items.TREASURES.size(),"Six different treasures a day, and every one of them can be in the chest")
	Health.rig([0,4,1,5])
	for power in [Items.FREEZE,Items.NOVA,Items.TRIPLE]:
		game = load("res://first_throw.tscn").instantiate()
		root.add_child(game)
		game.set_physics_process(false)
		var h = game.health
		for i in 5:
			h.hit_foe()
		game.advance(2.)
		h.gifts[0] = power
		h.bag = {}
		game.update_tally()
		h.enter_portal(3)
		Input.action_press("walk_forward")
		game.advance(1.1)
		Input.action_release("walk_forward")
		check(h.rewarded() and game.treasure() != null and h.bag.is_empty() and not game.bonus_label.visible,"The chest opens, and you don't have it yet")
		check(game.camera.position.z > 3.7,"The chest is in your way while the treasure rises")
		game.advance(1.6)
		var pick = game.treasure()
		check(pick.kind == power and pick.ready_to_take() and pick.item.position.y > 1.8 and game.trophy.card.visible and game.trophy.card.title == Items.ALL[power].name and h.bag.is_empty(),"It floats over the chest, with its name and what it does")
		check(game.last_message.begins_with("Walk on"),"The hint says how to take it")
		# Go away and come back: it is still there.
		h.enter_portal()
		check(not game.trophy.card.visible,"The card stays in the vault")
		h.enter_portal(3)
		game.advance(.5)
		check(game.treasure() == pick and pick.visible and game.vault.sunk == 0. and h.bag.is_empty(),"It waits for you")
		Input.action_press("walk_forward")
		game.advance(1.6)
		Input.action_release("walk_forward")
		check(h.bag == {power:1} and game.treasure() == null and game.trophy.thing != null and game.trophy.card.visible and game.bonus_label.visible,"Walk into it, and you hold it up")
		game.advance(3.2)
		check(game.trophy.thing == null and not game.trophy.card.visible and game.vault.sunk == 1.,"Then it is in your satchel, and the chest is out of the way")
		use()
		check(h.charges(power) == 1,"No spending in the vault")
		h.enter_portal()
		h.enter_portal(3)
		game.reward()
		check(h.bag == {power:1} and h.rewarded() and game.treasure() == null,"One treasure for each chest")
		h.enter_portal()
		h.enter_portal(2)
		game.advance(.9)
		use()
		if power == Items.FREEZE:
			throw_sun()
			var origin: Vector3 = game.motion.position
			game.advance(2.1)
			check(game.motion.position == origin and not game.sun.active and h.freeze > 0.,"Frozen enemies and live throw")
			use()
			game.advance(1.)
			check(h.freeze == 0. and h.charges(power) == 0,"No second freeze")
		if power == Items.NOVA:
			check(h.jelly == 2 and h.twin == 2,"Three times your damage for both")
			use()
			check(h.jelly == 2 and h.twin == 2,"No second nova")
		if power == Items.TRIPLE:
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
		check(h.level == 1 and h.bag == {Items.KERNEL:1} and h.used.is_empty(),"Reset on death")
		if power != Items.TRIPLE:
			game.queue_free()
	return true
