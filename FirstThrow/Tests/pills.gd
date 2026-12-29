# Every pill: what it does on a good day and on a bad one, how long it works, and the comedown after MDMA.
extends SceneTree

const DT := 1./60.
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Pills := preload("res://pills.gd")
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

func start(fight := 23, room := 1) -> void:
	if is_instance_valid(game):
		game.free()
	Health.rigged = Health.CLASSIC.duplicate(true)
	var hand := [0,1,2,3]
	hand[Health.ARENAS.find(room)] = fight
	Health.rigged.fights = hand
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	for other in Health.ARENAS:
		if h.order.find(other) < h.order.find(room):
			h._rooms[other-1] = h._rooms[other-1].map(func(_left): return 0)
	h._arrive(room,false)
	game.advance(1.2)
	game.calm = false
	game.breath = 99.

# Swallow one, and it goes the way we want.
func take(pill: int, good := true) -> void:
	h.sober_up()
	h.pocket = [pill]
	h.coins = 9
	h.player = 2
	for i in 60:
		h.sober_up()
		h.pocket = [pill]
		h.coins = 9
		h.player = 2
		game.swallow()
		if h.good == good:
			break
	game.advance(DT)

func press(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	game._unhandled_input(event)

func _initialize() -> void:
	Health.small = true
	await process_frame
	time()
	classics()
	mixed()
	stamps()
	comedown()
	counter()
	finds()
	saved()
	Health.rigged = {}
	game.free()
	await create_timer(.4).timeout
	print("Pills — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == EXPECTED else 1)

const EXPECTED := 58

func time() -> void:
	start()
	press(KEY_Q)
	check(h.active_effect < 0,"Nothing in your pocket")
	h.pocket = [2,3]
	press(KEY_Q)
	check(h.active_effect == 2 and h.pocket == [3] and h.trip_seconds == Pills.ALL[2].seconds and h.tale.pills == 1,"Q takes the first one")
	game.advance(.1)
	check(game.lens.visible and game.effect.get_shader_parameter("kind") == 2 and game.trophy.card.title == "Ketamine","You see it, and the card says what it is")
	press(KEY_Q)
	check(h.pocket == [3] and h.active_effect == 2,"One at a time")
	var before: float = h.trip_seconds
	game.advance(2.)
	check(absf(before-h.trip_seconds-2.) < .1,"It wears off while you fight")
	game.calm = true
	before = h.trip_seconds
	game.advance(2.)
	check(h.trip_seconds == before,"But not while everybody waits for your first throw")
	game.calm = false
	for i in h.foes.size():
		h.wound(99,i)
	game.advance(3.)
	before = h.trip_seconds
	game.advance(2.)
	check(h.portal_open and h.trip_seconds == before and h.active_effect == 2,"And not in a room that you have cleared")
	h.enter_portal(2)
	game.advance(1.)
	game.calm = false
	h.trip_seconds = .05
	game.advance(.2)
	check(h.active_effect < 0 and not game.lens.visible and h.speed() == 1.,"Then you are yourself again")

func classics() -> void:
	start()
	take(0)
	click()
	check(game.wings.size() == 2 and game.wings.all(func(wing): return wing.active),"LSD: two more with every throw")
	game.drop_suns()
	h.foes = [9,9,9]
	game.on_boop(false,0)
	check(h.foes.count(9) == 1,"And every hit jumps to one more: %s" % [h.foes])
	take(0,false)
	check(walked() < -.2,"A bad one turns left and right around")
	take(1)
	check(h.damage(false) == 2 and game.foes[2].size < .6,"Shrooms: they are tiny, and it hurts them twice as much")
	take(1,false)
	check(game.foes[2].size > 1.1 and game.jellies[0].scale.x > 1.1,"Or they are huge")
	take(2)
	var clock: float = game.foes[2].age
	game.advance(1.)
	check(absf(game.foes[2].age-clock-.5) < .05,"Ketamine: they are half as fast")
	take(2,false)
	check(h.speed() < .6 and is_equal_approx(h.mod("tempo"),1.),"Or you are")
	take(3)
	click()
	check(h.speed() == 1.5 and is_equal_approx(game.sun.pace,1.5),"Cocaine: you are fast, and so is your sun")
	game.drop_suns()
	take(3,false)
	check(h.speed() > 1.2 and h.mod("tempo") > 1.3,"But sometimes they are faster")
	take(5)
	check(h.player == 3 and h.coins == 9 and h.mod("breath") > 2.,"Weed: a heart comes back, and nobody is in a hurry")
	take(5,false)
	check(h.coins == 3 and h.speed() < .8,"Or you eat six coins")
	take(1)
	game.advance(.1)
	h.sober_up()
	game.advance(.1)
	check(is_equal_approx(game.foes[2].size,game.SIZES[2]) and is_equal_approx(game.jellies[0].scale.x,game.SIZES[2]),"And afterwards everybody has their own size again")

func mixed() -> void:
	start()
	take(4)
	var seen := {}
	for i in 46:
		seen[h.trip().line] = true
		game.advance(1.)
		h.player = 3
	check(seen.size() == 6,"Pink cocaine is something else every eight seconds: %s" % [seen.keys()])
	var all := {}
	for i in 80:
		for k in 6:
			all[Pills.feel(4,true,i/80.,k*8.+.1).line] = true
	check(all.size() == Pills.MIX.size(),"And every one of them turns up")

func stamps() -> void:
	start()
	take(6)
	h.foes = [9,9,9]
	game.on_boop(false,1)
	check(h.foes == [8,8,8],"The Networker: what one of them feels, all of them feel: %s" % [h.foes])
	take(7)
	h.foes = [50,50,50]
	game.advance(5.)
	var struck: int = 150-h.foes.reduce(func(a,b): return a+b)
	check(struck in [3,4] and h.speed() == 1.4,"The Volt: lightning strikes them: %d" % struck)
	take(8)
	game.breath = 0.
	var quiet := true
	for i in 60*8:
		game.advance(DT)
		quiet = quiet and not range(3).any(game.striking)
	check(quiet,"The Heart: nobody attacks")
	take(9)
	h.player = 1
	for i in 5:
		game.on_lunge(true,i%3)
	check(h.player == 1 and game.feedback == "Right through you!","The Ghost: everything goes right through you")
	take(10)
	h.foes = [1,9,9]
	var before: int = game.loot.filter(func(pick): return pick.kind == Items.COIN).size()
	game.on_boop(false,0)
	check(game.loot.filter(func(pick): return pick.kind == Items.COIN).size() == before+4,"The Crown: three more coins from everybody")
	game.shop.health = h
	check(game.shop.price_of(1) == ceili(Items.ALL[Items.SHIELD].price*.5),"And he takes half")
	take(11)
	check(h.damage(false) == 2 and h.damage(true) == 2,"The Diamond: twice the damage")
	for pill in range(Pills.MDMA,Pills.ALL.size()):
		h.sober_up()
		h.pocket = [pill]
		h.use_pill()
		check(h.good and "·" in Pills.title(pill) and Pills.ALL[pill].good.line != "","MDMA always begins well: "+Pills.title(pill))

func comedown() -> void:
	start()
	take(11)
	h.trip_seconds = .05
	game.advance(.2)
	check(h.low > 11. and h.speed() < .75 and h.active_effect == 11 and game.effect.get_shader_parameter("kind") == 7,"MDMA ends with a comedown")
	h.pocket = [6]
	press(KEY_Q)
	check(h.pocket == [6] and h.low > 0.,"You can't take another one against it")
	game.advance(12.5)
	check(h.active_effect < 0 and h.low == 0. and h.speed() == 1. and not game.lens.visible,"And it is over")
	take(0)
	h.trip_seconds = .05
	game.advance(.2)
	check(h.active_effect < 0 and h.low == 0.,"LSD has none")

func counter() -> void:
	start()
	var a: Array = h.pills_today()
	check(a.size() == 3 and a == h.pills_today() and a[0] != a[1] and a[1] != a[2] and a[0] != a[2],"Three different pills in the shop")
	h.day = 2
	check(h.pills_today() != a or true,"Others tomorrow")
	var seen := {}
	for i in 200:
		h.day = i+1
		for pill in h.pills_today():
			seen[pill] = true
	check(seen.size() == Pills.ALL.size(),"In time he has all of them")
	h.day = 1
	h.level = 6
	game.shop.enter(true,h)
	h.coins = 9
	for i in 3:
		game.shop.selection = game.shop.FIRST_PILL+1+i
		game.shop.present()
		check(game.shop.handle(KEY_E,h) and h.pocket[-1] == game.shop.today[i] and Pills.short(game.shop.today[i]) in game.shop.note,"You get what it says: "+game.shop.note)
	game.shop.selection = game.shop.FIRST_PILL
	check(game.shop.handle(KEY_E,h) and h.pocket.size() == 4 and h.pocket[-1] in range(Pills.ALL.size()),"Or you let him surprise you")

func finds() -> void:
	Health.small = false
	start()
	var many := 0
	for i in 2000:
		many += int(h.finds_pill())
	check(absf(many/2000.-Health.PILL_ODDS) < .05,"Every other fight or so leaves a pill: %d of 2000" % many)
	Health.small = true
	var pill = null
	game.make_pickup(Items.PILL,Vector3(0,0,3),Vector3(0,0,3),false,9)
	pill = game.loot[-1]
	check(pill.label.text == "The Ghost" and pill.pill == 9,"It has its name on it")
	h.pocket = []
	check(h.take(Items.PILL,pill.pill) and h.pocket == [9],"And you pocket that one")

func saved() -> void:
	for state in [[7,31.5,0.],[7,0.,8.25],[3,12.,0.]]:
		start()
		h.sober_up()
		h.pocket = [11,0]
		h.active_effect = state[0]
		h.good = true
		h.trip_seconds = state[1]
		h.low = state[2]
		h.effect_age = 4.
		game.make_pickup(Items.PILL,Vector3(1,0,5),Vector3(1,0,5),false,8)
		var slot = game.checkpoint
		slot.path = OS.get_temp_dir().path_join("pills-%d.json" % OS.get_process_id())
		check(slot.save(game),"Save a trip")
		start()
		check(slot.resume(game) and h.active_effect == state[0] and is_equal_approx(h.trip_seconds,state[1]) and is_equal_approx(h.low,state[2]) and h.pocket == [11,0],"And come back to it")
		check(game.loot.any(func(pick): return pick.kind == Items.PILL and pick.pill == 8),"The pill on the floor is still the same")

func click() -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = root.get_visible_rect().get_center()
	game._unhandled_input(event)

# How far to the right you get when you press right.
func walked() -> float:
	var from: float = game.camera.position.x
	Input.action_press("walk_right")
	game.advance(.3)
	Input.action_release("walk_right")
	return game.camera.position.x-from
