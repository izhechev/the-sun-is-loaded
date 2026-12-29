# Every item, alone and stacked: what it does to the sun, to you, to the monsters and to your purse.
extends SceneTree

const DT := 1./60.
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
var game
var h
var failed := 0
var passed := 0

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

# Moon Court with one of the fights of the pool, and nothing in your bag.
func start(fight := 4, bag := {}) -> void:
	if is_instance_valid(game):
		game.free()
	Health.rig([0,1,2,3])
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	var hand := [0,1,2,3]
	if fight > 3:
		hand[1] = fight
	else:
		hand[1] = fight
		hand[fight] = 1
	h.deal(hand)
	h._rooms[0].fill(0)
	h._arrive(2,false)
	h.bag = bag
	h.player = h.most()
	game.display_health()
	game.update_tally()
	game.advance(1.2)

func shoot(at: Vector3) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.camera.unproject_position(at)
	game._unhandled_input(event)

func press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

# Nobody attacks for a while.
func peace(seconds: float) -> void:
	for i in roundi(seconds/DT):
		game.breath = 9.
		game.advance(DT)

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	sun()
	you()
	monsters()
	purse()
	bag()
	await shop()
	saving()
	game.free()
	Health.rigged = {}
	await create_timer(.48).timeout
	print("Items — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 49 else 1)

func sun() -> void:
	start(4,{Items.FLARE:3})
	check(h.damage(true) == 4 and h.damage(false) == 1,"Three Twinflares: four damage on the way back")
	start(4,{Items.LENS:2})
	check(h.damage(false) == 3 and h.damage(true) == 1,"Two magnifying glasses: three on the way out")
	game.on_boop(false,1)
	check(h.foes == [5,2],"Only the one you hit feels it")
	start()
	shoot(game.center_of(0))
	peace(.35)
	var plain: float = game.sun.scale.x
	var slow: float = game.sun.left()
	start(4,{Items.FAT:2,Items.COFFEE:3})
	shoot(game.center_of(0))
	check(is_equal_approx(game.sun.girth,1.6) and is_equal_approx(game.sun.pace,1.54),"Two fat suns and three coffees")
	peace(.35)
	check(game.sun.scale.x > plain*1.3 and game.sun.left() < slow*.62,"It is bigger and back sooner")
	peace(1.)
	check(not game.sun.active,"In your hand after two thirds of the time")
	start(4,{Items.TRIPLE:3})
	shoot(game.center_of(0))
	peace(.4)
	var paths := {}
	for flying in [game.sun]+game.wings:
		paths[snappedf(flying.center.x,.01)] = flying.active
	check(game.wings.size() == 6 and paths.size() == 7 and paths.values().all(func(on): return on),"Three triple suns are seven suns on seven paths")
	peace(1.8)
	check(game.wings.all(func(wing): return not wing.active) and not game.sun.active,"All of them come home")
	# Two monsters in line: the sun goes through both, on its way out and on its way back.
	start()
	var from := [Vector3(0,1.5,1.4),Vector3(0,1.5,.4)]
	var hits := []
	for link in game.sun.booped.get_connections():
		game.sun.booped.disconnect(link.callable)
	game.sun.booped.connect(func(back, seat): hits.append([back,seat]))
	game.sun.launch(Vector3(.2,1.5,4.6),Vector3(0,1.5,.9))
	for i in 130:
		game.sun.advance(DT,Vector3(.2,1.5,4.6),from,from,[Vector3.ONE*.5,Vector3.ONE*.5])
	check(hits == [[false,0],[false,1],[true,1],[true,0]],"Everybody in its way is hit once on each way")

func you() -> void:
	start(4,{Items.SHIELD:3})
	for i in 3:
		game.on_lunge(true,0)
	check(h.player == 3 and h.bag.is_empty(),"Three shields stop three hits, and then they are gone")
	game.on_lunge(true,0)
	check(h.player == 2,"The fourth one gets through")
	h.own(Items.CORE,2)
	game.display_health()
	check(h.most() == 5 and h.player == 4 and game.player_hearts.hearts.size() == 5,"Two big hearts: room for five, and two of them full")
	check(h.collect(true) and h.player == 5 and not h.collect(true),"You can fill them, and no more")
	start(4,{Items.CORE:13})
	check(h.player == 16 and game.player_hearts.slots.columns == 6 and game.tally.position.y > 140.,"Sixteen hearts stand in three rows")
	start(4,{Items.CORE:19})
	check(h.player == 22 and game.player_hearts.count.text == "22 / 22" and game.tally.position.y < 90.,"Twenty-two are one heart and a number")
	start(4,{Items.SHOES:5})
	check(is_equal_approx(h.speed(),1.6),"Five pairs of sneakers")
	start(4,{Items.SPRING:2})
	var top := 0.
	var jumps := []
	game.footwork.jumped.connect(func(): jumps.append(game.footwork.height))
	press(KEY_SPACE)
	for i in 200:
		if i in [24,48,72]:
			press(KEY_SPACE)
		game.breath = 9.
		game.advance(DT)
		top = maxf(top,game.footwork.height)
	check(jumps.size() == 3 and jumps[1] > .8 and top > 1.5 and top <= 1.9,"Two springs: two more jumps in the air, and the ceiling holds")
	check(game.footwork.height == 0. and not game.footwork.airborne,"And you come down again")
	start(4,{Items.FANG:1})
	h.player = 1
	h.xp = 0
	for i in 4:
		h.foes = [1,1]
		h.portal_open = false
		h.wound(1,0)
	check(h.player == 2 and h.bitten == 0,"One fang: a heart for every fourth monster")
	h.bag = {Items.FANG:4}
	for i in 5:
		h.foes = [1,1]
		h.wound(1,0)
	check(h.player == 3 and h.bitten == Health.BITE,"Four fangs: one for each, and the rest waits")

func monsters() -> void:
	start(4,{Items.CACTUS:2})
	game.on_lunge(true,1)
	check(h.player == 2 and h.foes == [5,1],"Two cactuses: whoever hits you loses four")
	start(36,{Items.PRISM:1})
	game.on_boop(false,0)
	var hurt: int = h.foes.filter(func(left): return left == 1).size()
	check(h.foes[0] == 1 and hurt == 2,"A prism passes the hit on to one other")
	start(36,{Items.PRISM:9})
	game.on_boop(false,0)
	check(h.foes == [1,1,1,1],"Nine of them reach everybody")
	start(4,{Items.CHILI:2})
	game.on_boop(false,0)
	check(h.foes[0] == 4 and game.burn[0] > 1.,"It catches fire")
	peace(1.3)
	check(h.foes == [2,5] and game.burn[0] == 0.,"And burns for two")
	start(4,{Items.ICE:1})
	game.on_boop(false,0)
	check(game.chill[0] == 2. and game.spark.blocks[0] != null,"The first hit freezes")
	var where: Vector3 = game.brains[0].position
	var phase: int = game.brains[0].phase
	peace(1.9)
	check(game.brains[0].position == where and game.brains[0].phase == phase and game.spark.blocks[0].visible,"It stands still in its block")
	peace(.4)
	game.on_boop(false,0)
	check(game.chill[0] == 0. and h.foes[0] == 3,"Only the first one")
	start(2,{Items.ICE:3})
	game.breath = 0.
	for i in 600:
		game.advance(DT)
		if game.member(Health.CRAB).striking and game.member(Health.CRAB).clock > .5:
			break
	game.on_boop(false,0)
	h.player = 3
	var clock: float = game.member(Health.CRAB).clock
	game.advance(5.8)
	check(game.member(Health.CRAB).clock == clock and h.player == 3,"Three ice cubes stop an attack for six seconds")
	start(41,{Items.NOVA:3,Items.FREEZE:2})
	press(KEY_F)
	press(KEY_F)
	check(h.foes.max() == 0 and h.charges(Items.NOVA) == 2,"One supernova is enough for four small ones, and none goes to waste")
	start(36,{Items.FREEZE:2})
	press(KEY_R)
	peace(.2)
	press(KEY_R)
	check(h.charges(Items.FREEZE) == 1 and h.freeze > 2.7,"A second eclipse waits until the first is over")
	peace(3.)
	press(KEY_R)
	press(KEY_R)
	check(h.charges(Items.FREEZE) == 0 and h.freeze == 3.,"And then there is none left today")
	h.new_morning()
	check(h.charges(Items.FREEZE) == 2,"Tomorrow there are two again")

func purse() -> void:
	start(1,{Items.CLOVER:3})
	for i in 5:
		h.hit_foe()
	check(game.loot.filter(func(pick): return pick.kind == Items.COIN).size() == 4,"Three clovers: four coins from one moth")
	start(4,{})
	game.make_pickup(Items.COIN,Vector3(0,1,3),Vector3(1.,0,3.9))
	peace(1.6)
	check(h.coins == 0,"A coin out of reach stays there")
	h.own(Items.MAGNET)
	peace(2.4)
	check(h.coins == 1 and game.loot.is_empty(),"Unless you have a magnet")
	game.make_pickup(Items.HEART,Vector3(0,1,3),Vector3(.8,0,3.6))
	peace(2.4)
	check(game.loot.size() == 1,"It leaves a heart that you don't need")

func bag() -> void:
	start(4,{})
	for item in Items.ALL:
		h.own(item,2)
	h.pocket = [0,0,3]
	game.display_health()
	game.update_tally()
	var label = game.bonus_label
	check(label.rows.size() == 4 and label.chips.size() == Items.ALL.size()-3+1,"Everything is on show: powers and the next pill as lines, the rest as pictures")
	check(label.get_rect().end.y < game.chart.position.y and label.size.x < 360.,"All of it fits over the map, on the left quarter of the screen")
	check(Items.ALL.keys().all(func(item): return game.trophy.Goods.picture(item) != null),"Every item has its picture")
	var menu = game.get_node("PauseMenu")
	menu.measure_bag()
	check(menu.carried().size() == Items.ALL.size() and menu.bag.custom_minimum_size.x+452.+22. < 1280. and menu.bag.custom_minimum_size.y < 700.,"And the pause menu lists it")

func shop() -> void:
	start(4,{})
	h._rooms[1].fill(0)
	h._arrive(Health.SHOP,false)
	h.coins = 60
	var wares := []
	for i in game.shop.ROWS:
		wares.append(game.shop.name_of(i))
	check(wares.slice(3,6) == h.gifts.slice(1,4).map(func(item): return Items.ALL[item].name) and wares.size() == 10 and wares[2] == "Corn Kernel","Three treasures of the day are for sale")
	press(KEY_DOWN)
	for i in 3:
		press(KEY_E)
	check(h.count(Items.SHIELD) == 3 and h.coins == 60-4-5-6,"Three shields, each a little dearer")
	for i in 2:
		press(KEY_DOWN)
	var price: int = game.shop.price_of(3)
	press(KEY_E)
	check(h.count(h.gifts[1]) == 1 and game.shop.price_of(3) == price+5 and game.trophy.thing != null and game.trophy.card.visible == false,"A treasure lands in your hand")
	game.advance(.6)
	check(game.trophy.card.visible and game.trophy.card.title == Items.ALL[h.gifts[1]].name,"With a card that says what it is")
	for i in 4:
		press(KEY_DOWN)
	press(KEY_E)
	press(KEY_E)
	check(h.pocket.size() == 2,"Your pocket holds more than one pill")
	await process_frame

func saving() -> void:
	start(36,{Items.PRISM:7,Items.SHIELD:2,Items.CORE:4,Items.NOVA:2})
	h.used = {Items.NOVA:1}
	h.pocket = [5,5,1]
	h.sold = [1,1,3]
	h.bitten = 2
	h.foes = [2,0,1,2]
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("items-%d.json" % OS.get_process_id())
	check(slot.save(game),"Save a full bag in a crowd")
	var kept: Dictionary = h.bag.duplicate()
	start()
	check(slot.resume(game) and h.bag == kept and h.used == {Items.NOVA:1} and h.pocket == [5,5,1] and h.sold == [1,1,3] and h.player == 7 and h.bitten == 2 and h.foes == [2,0,1,2],"Everything comes back")
	var data = slot.snapshot(game)
	data.bag.append([Items.PRISM,1])
	var twice: bool = slot.valid(data)
	data = slot.snapshot(game)
	data.player = 9
	check(not twice and not slot.valid(data),"Nobody smuggles in a heart or an item that counts twice")
