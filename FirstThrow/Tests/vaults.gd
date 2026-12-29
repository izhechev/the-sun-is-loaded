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
	press.keycode = KEY_Q
	game._unhandled_input(press)

func _initialize():
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	if exercise() != true:
		check(false, "Incomplete room test")
	game.queue_free()
	await create_timer(.48).timeout
	print("Vaults — %d passed, %d failed" % [passed, failed])
	quit(0 if not failed else 1)

func exercise() -> bool:
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var h = game.health
	check(game.chart.visible and game.chart.current==1 and h.map_flags()==0,"Map starts in Glasshouse")
	h.prize = h.Items.PILL
	h.gifts[0] = h.Items.LENS
	h.hit_player()
	h.hit_player()
	h.bag = {}
	for i in 5:
		h.hit_foe()
	game.advance(2.)
	check(h.map_flags()==1 and game.left_gate.visible and game.right_gate.visible,"Three routes unlock")
	walk("walk_right",.94)
	walk("walk_forward",2.4)
	check(h.player==1 and h.level==1 and game.locked_gate() != null,"Cannot spend the final heart")
	walk("walk_back",2.)
	walk("walk_left",1.87)
	walk("walk_forward",2.8)
	check(h.level==3 and game.chart.current==3 and h.player==1,"Walk into treasure with one heart")
	game.advance(1.)
	check(not h.rewarded() and h.bag.is_empty(),"Chest waits for approach")
	walk("walk_forward",1.)
	check(h.rewarded() and h.map_flags()==5 and game.vault.chest.visible,"Open chest")
	game.advance(1.6)
	var prize = game.loot.filter(func(p): return p.label != null)[0]
	var tilt: float = game.camera.rotation.x
	check(prize.label.modulate.a==0.,"As long as the treasure shows itself, nothing else has a name")
	prize.quiet_name(game.camera)
	check(prize.label.modulate.a==1.,"The prize shows its name")
	game.camera.rotation.x = tilt+.32
	prize.quiet_name(game.camera)
	check(prize.label.modulate.a==0. and prize.label.outline_modulate.a==0.,"The name makes room for the hint at the bottom edge")
	game.camera.rotation.x = tilt
	walk("walk_forward",.55)
	check(h.bag == {h.Items.LENS:1} and game.treasure() == null,"Walk into the treasure")
	game.advance(.5)
	for side in ["walk_left","walk_right"]:
		walk(side,.95 if side == "walk_left" else 1.85)
		walk("walk_forward",.45)
	walk("walk_left",.85)
	walk("walk_forward",2.45)
	check(h.level==1 and h.coins==3 and h.player==2 and h.pocket == [h.substance],"Collect three coins, a heart and a pill from both sides of the chest")
	h.enter_portal(3)
	game.reward()
	check(h.coins==3 and game.loot.size()==2,"Chest cannot be farmed")
	h.enter_portal()
	walk("walk_right",.94)
	walk("walk_forward",1.95)
	check(h.level==4 and h.player==1 and game.vault.jewel.visible,"Curse charges once on entry")
	walk("walk_forward",1.1)
	game.advance(1.2)
	walk("walk_forward",2.4)
	check(h.level==1 and h.coins==8 and h.xp==30 and h.player==1,"Curse gives five coins and 20 XP with a free exit")
	h.enter_portal(4)
	game.reward()
	check(h.level==4 and h.coins==8 and h.xp==30 and h.player==1,"Return to spent vault without a charge or new rewards")
	h.enter_portal()
	h.enter_portal(2)
	game.calm = false
	game.breath = 99.
	for i in h.Pills.MDMA:
		var seconds: float = h.Pills.ALL[i].seconds
		h.substance=i
		h.pocket = [i]
		use()
		check(h.pocket.is_empty() and h.trip_seconds==seconds,"Q consumes one pill")
		game.advance(.6)
		check(game.lens.visible and game.effect.get_shader_parameter("kind")==i and not h.trip().is_empty(),"Timed effect for "+h.Pills.ALL[i].name)
		use()
		check(h.trip_seconds < seconds-.5,"Empty slot cannot retrigger")
		h.tick_bonus(seconds,true)
		game.advance(.01)
		check(not game.lens.visible and h.speed()==1.,"Movement and lens restore")
	h.bag = {}
	h.player = 1      # a good pill may have brought a heart back
	h.take(h.Items.FLARE)
	game.on_boop(true)
	check(h.jelly==3,"Twinflare doubles return damage")
	h.bag = {}
	h.take(h.Items.SHIELD)
	game.on_lunge(true)
	check(h.player==1 and h.bag.is_empty(),"Shield absorbs exactly one lunge")
	game.on_lunge(true)
	game.advance(1.45)
	check(h.coins==0 and h.xp==0 and h.map_flags()==0 and game.loot.is_empty(),"Death reset")
	return true
