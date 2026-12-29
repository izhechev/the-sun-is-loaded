# The ten treasures that came with the popcorn: what each of them does, and that two of them do twice as much.
extends SceneTree

const DT := 1./60.
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Toad := preload("res://pond_toad.gd")
var failed := 0
var passed := 0
var game
var h

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func start(fight: int, bag := {}, room := 1) -> void:
	if is_instance_valid(game):
		game.free()
	Health.rigged = Health.CLASSIC.duplicate(true)
	Health.rigged.hidden = 2
	var hand := [0,1,2,3]
	hand[Health.ARENAS.find(room)] = fight
	Health.rigged.fights = hand
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	h.bag = bag.duplicate()
	for other in Health.ARENAS:
		if h.order.find(other) < h.order.find(room):
			h._rooms[other-1] = h._rooms[other-1].map(func(_left): return 0)
	h._arrive(room,false)
	h.player = h.most()
	game.display_health()
	game.update_tally()
	game.advance(1.2)
	game.calm = false
	game.breath = 99.

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	baby()
	butter()
	cob()
	chart()
	piggy()
	egg()
	umbrella()
	globe()
	honey()
	firework()
	saved()
	Health.rigged = {}
	await create_timer(.4).timeout
	print("Gifts — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == 39 else 1)

func baby() -> void:
	start(23,{Items.BABY:1})
	check(game.babies.suns.size() == 1 and game.babies.suns[0].visible,"It is with you")
	var total: int = h.foes.reduce(func(a,b): return a+b)
	var times := 0
	for i in 60*13:
		game.breath = 99.
		game.advance(DT)
		var left: int = h.foes.reduce(func(a,b): return a+b)
		times += int(left < total)
		total = left
	check(times in [3,4] and h.xp <= 10,"About every four seconds it hits somebody: %d times" % times)
	start(0,{Items.BABY:19})
	check(range(8).map(game.babies.strength).reduce(func(a,b): return a+b) == 19 and game.babies.suns.size() == 8,"Nineteen of them hit as hard as nineteen")
	# In peace they stay with you.
	start(0,{Items.BABY:2})
	h.wound(9,0)
	game.advance(9.)
	check(game.babies.clocks.max() < 0.,"Nobody is there, so they stay")
	h.enter_portal(3)
	game.advance(.5)
	check(game.babies.suns[0].global_position.distance_to(game.camera.position) < 2.6,"They come along into the next room")

func butter() -> void:
	start(0,{Items.BUTTER:1,Items.KERNEL:1})
	check(h.bang() == 5 and is_equal_approx(h.bang_reach(),2.5),"Five hearts instead of three")
	h.own(Items.BUTTER)
	check(h.bang() == 7 and is_equal_approx(h.bang_reach(),2.9),"And seven with two")

func cob() -> void:
	start(4,{Items.COB:2})
	h.wound(9,0)
	check(not game.loot.any(func(pick): return pick.kind == Items.KERNEL),"Not before the fight is won")
	h.wound(9,1)
	check(game.loot.filter(func(pick): return pick.kind == Items.KERNEL).size() == 2,"A kernel for each cob")

func chart() -> void:
	start(0)
	check(not game.chart.met(7) and not game.chart.met(Health.SECRET),"You know little")
	h.own(Items.MAP)
	game.update_tally()
	check(Health.ARENAS+Health.SIDES+[Health.SECRET] == (Health.ARENAS+Health.SIDES+[Health.SECRET]).filter(game.chart.met),"Then you know every room")
	game.split_rock()
	check(game.loot.filter(func(pick): return pick.kind == Items.COIN).size() == 3,"Three coins in a rock instead of one")

func piggy() -> void:
	start(0,{Items.PIGGY:1})
	h.coins = 9
	check(h.damage(false) == 1 and h.damage(true) == 1,"Too poor")
	h.coins = 25
	check(h.damage(false) == 3 and h.damage(true) == 3,"Two more with 25 coins")
	h.own(Items.PIGGY)
	check(h.damage(false) == 5,"Four more with two of them")
	game.on_boop(false,0)
	check(h.empty(h.foes),"And it counts")

func egg() -> void:
	start(0,{Items.EGG:1})
	h.player = 1
	game.on_lunge(true,0)
	check(h.player == 3 and h.count(Items.EGG) == 0 and not h.depleted(),"You get up again")
	game.advance(DT)
	check(h.freeze > 1. and game.feedback == "Back again!" and game.fireworks.visible,"And everybody stands still for a moment")
	h.player = 1
	game.on_lunge(true,0)
	check(h.player == 0 and h.depleted(),"But only once")
	start(0,{Items.EGG:2,Items.CORE:1})
	h.player = 1
	h.hit_player()
	check(h.player == 4 and h.count(Items.EGG) == 1,"With all your hearts, and the other egg is still there")

func umbrella() -> void:
	start(0,{Items.UMBRELLA:1,Items.SHIELD:1})
	game.on_lunge(true,0)
	check(h.player == 3 and h.count(Items.SHIELD) == 1 and game.feedback == "Blocked!","The umbrella first")
	check(game.bonus_label.chips.any(func(chip): return chip.icon == Items.UMBRELLA and chip.used),"Now it is folded up")
	game.on_lunge(true,0)
	check(h.player == 3 and h.count(Items.SHIELD) == 0,"Then the shield")
	game.on_lunge(true,0)
	check(h.player == 2,"Then you")
	h.foes = [0]
	h._after_hit()
	game.advance(3.)
	h.enter_portal(2)
	game.on_lunge(true,0)
	check(h.player == 2 and h.stopped == 1,"In the next room it is open again")
	h.own(Items.UMBRELLA)
	game.on_trap(true)
	check(h.player == 2 and h.stopped == 2,"A second one stops a second hit, and it works against traps")

func globe() -> void:
	start(0,{Items.GLOBE:1})
	game.on_lunge(true,0)
	check(h.player == 2 and is_equal_approx(h.freeze,2.),"Two seconds")
	var clock: float = game.motion.time_left if "time_left" in game.motion else 0.
	game.advance(1.)
	check((game.motion.time_left if "time_left" in game.motion else 0.) == clock and h.freeze < 1.1,"Nobody moves")
	h.own(Items.GLOBE)
	game.on_lunge(true,0)
	check(is_equal_approx(h.freeze,4.),"Four with two of them")
	game.advance(.1)
	check(game.miracle.visible and game.miracle.whole > 3.8,"And you see it")

func honey() -> void:
	start(11,{Items.HONEY:1})
	var toad = game.member(Health.TOAD)
	var before: float = toad.age
	game.advance(.5)
	var usual: float = toad.age-before
	game.on_boop(false,0)
	check(is_equal_approx(game.sticky[0],2.) and h.foes == [4],"Honey sticks to it")
	before = toad.age
	game.advance(.5)
	check(absf((toad.age-before)/usual-.5) < .05 and game.spark.syrups[0].visible,"It is half as fast: %.2f" % ((toad.age-before)/usual))
	game.advance(1.7)
	check(game.sticky[0] == 0. and not game.spark.syrups[0].visible,"After two seconds it is gone")
	h.own(Items.HONEY)
	game.on_boop(false,0)
	check(is_equal_approx(game.sticky[0],4.),"Four seconds with two pots")

func firework() -> void:
	start(23,{Items.FIREWORK:1})
	h.foes = [9,9,9]
	for i in 4:
		game.on_boop(false,0)
	check(h.foes == [5,9,9] and h.fuse == 4,"Four hits: nothing yet")
	game.on_boop(true,1)
	check(h.foes == [3,6,7] and h.fuse == 0 and game.fireworks.visible,"The fifth hits everybody for two: %s" % [h.foes])
	game.advance(1.2)
	check(not game.fireworks.visible,"And burns out")

func saved() -> void:
	start(23,{Items.FIREWORK:1,Items.UMBRELLA:2,Items.GLOBE:3})
	h.fuse = 3
	h.stopped = 1
	h.freeze = 5.5
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("gifts-%d.json" % OS.get_process_id())
	check(slot.save(game),"Save it")
	start(0)
	check(slot.resume(game) and h.fuse == 3 and h.stopped == 1 and h.freeze > 5.4,"And load it: %d %d %.1f" % [h.fuse,h.stopped,h.freeze])
	game.free()
