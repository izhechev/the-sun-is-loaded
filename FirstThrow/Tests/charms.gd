# The fifty treasures from the trophy on: what each of them does, that two of a kind do more than one, and that a saved run keeps what they have done.
extends SceneTree

const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Goods := preload("res://goods.gd")
const Trim := preload("res://trim.gd")
const DT := 1./60.
var failed := 0
var passed := 0
var game
var h
var c

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

# A room on the old floor, with a bag. 1 has one jelly, 2 two of them, 5 a moth and 7 a crab and a squid.
func start(bag := {}, room := 2, morning := 1) -> void:
	if is_instance_valid(game):
		game.free()
	Health.rigged = Health.CLASSIC.duplicate(true)
	Health.rigged.gifts = Items.TREASURES.slice(0,Health.GIFTS)
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.title.opening = false
	h = game.health
	c = game.charms
	h.seed_text = "CHARMS22"
	h.day = morning
	h.bag = bag
	h.player = h.most()
	h.fill()
	h.traps = []
	for i in room-1:
		h._rooms[i] = h._rooms[i].map(func(_one: int) -> int: return 0)
	h._arrive(room,false)
	game.advance(.1)
	game.calm = false
	game.breath = 99.

func hit(i := 0, returning := false) -> void:
	game.on_boop(returning,i)

func lost(i := 0) -> int:
	return Health.full(game.cast[i],game.cast.size(),h.day)-h.foes[i]

func _initialize() -> void:
	await process_frame
	Health.small = false
	shelf()
	strength()
	Health.small = true
	for part in [aim,rows,knocks,shields,revenge,time,moves,finds,shopping,rolls,mornings,saved,crowded]:
		part.call()
	game.free()
	Health.rigged = {}
	await create_timer(.4).timeout
	print("Charms — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == 135 else 1)

func shelf() -> void:
	var fresh := range(Items.TROPHY,Items.LAST+1)
	check(fresh.size() == 50 and Items.TREASURES.size() == 77 and Items.TREASURES.all(func(one: int) -> bool: return Items.TREASURES.count(one) == 1),"Fifty more, and 77 all together")
	var names := {}
	for item in Items.ALL:
		names[Items.ALL[item].name] = true
	check(names.size() == Items.ALL.size(),"Each has its own name")
	check(fresh.all(func(item: int) -> bool: return Trim.wide(Trim.TEXT,Items.ALL[item].does,15) < 268.),"What they do fits into the shop: %s" % str(fresh.filter(func(item: int) -> bool: return Trim.wide(Trim.TEXT,Items.ALL[item].does,15) >= 268.).map(func(item: int) -> String: return Items.ALL[item].name)))
	check(fresh.all(func(item: int) -> bool: return Items.ALL[item].price in range(5,21) and Goods.picture(item) != null),"Each has a price and a picture")
	var whole := true
	for item in fresh:
		var thing := Goods.make(item)
		whole = whole and thing.find_children("*","MeshInstance3D",true,false).size() > 0
		thing.free()
	check(whole,"And a model")
	# New treasures don't change the floors that a seed deals.
	var plan := Health.lay_out("KUKURIGU",1)
	check(plan.gifts.size() == Health.GIFTS and plan.gifts != Health.lay_out("KUKURIGU",2).gifts and plan.gifts == Health.lay_out("KUKURIGU",1).gifts,"A seed always hides the same ones")
	var seen := {}
	for i in 300:
		for item in Health.lay_out("CHARM%d" % i,1).gifts:
			seen[item] = true
	check(seen.size() == 77,"All of them turn up: %d" % seen.size())

# How much stronger they make you, and only as long as it is true.
func strength() -> void:
	start({},1)
	check(h.damage(false) == 10 and h.damage(true) == 10,"Ten without anything")
	h.bag = {Items.CONTRACT:1}
	check(h.damage(false) == 16 and h.most() == 2,"The contract: six more, one heart less")
	h.bag = {Items.CONTRACT:9}
	check(h.most() == 1,"But one heart always stays")
	h.bag = {Items.DIPLOMA:2}
	h.xp = 399
	check(h.damage(false) == 10,"Not enough school")
	h.xp = 1210
	check(h.damage(true) == 28,"Two diplomas and 1210 XP: %d" % h.damage(true))
	h.bag = {Items.ALBUM:1,Items.MAP:1,Items.ICE:1,Items.HONEY:1,Items.CHILI:1,Items.MAGNET:1,Items.SHOES:1,Items.COB:1,Items.EGG:1}
	check(h.damage(false) == 10,"Nine different ones don't fill a page")
	h.own(Items.PRISM)
	check(h.damage(false) == 13,"Ten do")
	h.bag = {Items.BROKEN_HEART:1}
	h.player = 2
	check(h.damage(false) == 10,"The broken heart waits")
	h.player = 1
	check(h.damage(false) == 16,"For your last one")
	h.player = 3
	h.bag = {Items.HEAVY_CROWN:2}
	check(h.damage(false) == 16,"Two crowns")
	h.hit_player()
	check(h.damage(false) == 10,"A hit takes them off")
	h._arrive(1,false)
	check(h.damage(false) == 16,"And in the next room you wear them again")
	h.bag = {Items.PIGGY:1,Items.CREDIT_CARD:1}
	h.coins = -10
	check(h.damage(false) == 10,"Debts don't make you weaker")
	start({Items.SUNFLOWER:1},1)
	game.advance(.6)
	check(h.steady and h.damage(false) == 13 and game.tally.get("harm") != 10,"The sunflower likes it when you stand")
	Input.action_press("walk_left")
	game.advance(.3)
	check(not h.steady and h.damage(false) == 10,"And not when you walk")
	Input.action_release("walk_left")
	start({Items.CAPE:1},1)
	game.footwork.request_jump()
	game.advance(.2)
	check(h.aloft and h.damage(false) == 16,"The cape works in the air")
	game.advance(1.2)
	check(not h.aloft and h.damage(false) == 10,"And not on the ground")
	start({Items.SOLAR:1},1)
	game.advance(2.6)
	check(not h.charged and h.damage(false) == 10,"The panel needs three seconds")
	game.advance(.7)
	check(h.charged and h.damage(false) == 16,"Now it is full")
	game.fire(game.get_viewport().get_visible_rect().get_center())
	check(h.charged and h.damage(false) == 16,"The throw takes it along")
	game.advance(2.)
	game.fire(game.get_viewport().get_visible_rect().get_center())
	check(not h.charged and h.damage(false) == 10,"The next one doesn't")

# What only counts for one hit.
func aim() -> void:
	start({Items.DARTBOARD:1})
	c.touch_at = game.center_of(0)+Vector3(.9,0,0)*game.girth_of(0).x
	hit()
	check(lost() == 1,"At the edge the dartboard doesn't help")
	c.touch_at = game.center_of(0)
	hit()
	check(lost() == 3,"In the middle it does: %d" % lost())
	start({Items.PAINT:1})
	hit()
	hit()
	check(lost() == 3 and lost(1) == 0,"Whoever has paint on them takes more: %d" % lost())
	start({Items.DRILL:1},8)
	for i in 6:
		hit()
	check(lost() == 1+2+3+3+3+3,"The drill gets better twice: %d" % lost())
	game.fire(game.get_viewport().get_visible_rect().get_center())
	c.found = false
	c.thrown(Vector2.ZERO)
	hit()
	check(lost() == 16,"And a miss starts over: %d" % lost())
	start({Items.BOWLING:1})
	game.struck.clear()
	hit(0)
	hit(1)
	check(lost(0) == 1 and lost(1) == 2,"The second one takes more: %d, %d" % [lost(0),lost(1)])
	start({Items.TROPHY:1})
	hit()
	check(lost() == 1,"The trophy doesn't care about jellies")
	start({Items.TROPHY:2},8)
	hit()
	check(lost() == 5,"But about bosses: %d" % lost())
	start({Items.ICE_CREAM:1},8)
	hit()
	check(lost() == 1,"Nobody is slow yet")
	game.sticky[0] = 1.
	hit()
	check(lost() == 4,"Now somebody is: %d" % lost())
	game.sticky[0] = 0.
	for i in 3:
		hit()
	check(game.sticky[0] > 1.5,"The fifth hit slows them down by itself")
	start({Items.SLOTS:1},8)
	var before: int = h.foes[0]
	var won := 0
	for i in 600:
		h.foes[0] = before
		hit()
		won += int(before-h.foes[0] == 6)
	check(won > 65 and won < 140,"The slot machine wins about every sixth time: %d of 600" % won)
	start({Items.BOOMERANG:1})
	var middle: Vector2 = game.camera.unproject_position(game.center_of(0))
	for i in 3:
		game.sun.stop()
		game.fire(middle)
	check(c.stray == 1 and game.wings.size() == 1 and game.wings[0].active,"The third throw brings one for the other jelly")
	h.foes = [5,5]
	check(until(func() -> bool: return h.foes[1] < 5,2.),"And that one hits it")
	start({Items.BOOMERANG:3},1)
	game.fire(game.camera.unproject_position(game.center_of(0)))
	check(c.stray == 0,"With three of them every throw has a second one, and if there is nobody else it helps the first")

func until(done: Callable, long := 2.) -> bool:
	for i in int(long*60.):
		if done.call():
			return true
		game.advance(DT)
	return false

# What happens to everybody else.
func rows() -> void:
	start({Items.DOMINO:1})
	h.foes = [1,5]
	hit(0)
	check(h.foes[0] == 0 and h.foes[1] == 5,"One falls")
	game.advance(.05)
	check(h.foes[1] == 3,"And hits the next: %d" % h.foes[1])
	h.foes = [0,1]
	c.felled(0)
	game.advance(.05)
	check(h.depleted(),"The last one can fall like that too")
	game.advance(.2)
	start({Items.LUCKY_CAT:1},1)
	h.foes = [50]
	for i in 4:
		c.found = false
		for k in 6:
			hit()
	check(game.loot.is_empty(),"The cat counts throws, however many suns are in them")
	c.found = false
	hit()
	check(game.loot.size() == 1 and game.loot[0].kind == Items.COIN,"The fifth one is a coin")
	start({Items.SNUFFER:1},1,20)
	h.foes[0] = 3
	hit()
	check(h.foes[0] == 0,"Whoever has hardly anything left goes out")
	start({Items.SNUFFER:1},1,20)
	h.foes[0] = 12
	hit()
	check(h.foes[0] == 11,"Whoever has more doesn't")
	start({Items.GARLIC:2})
	check(h.foes == [5,5],"The garlic takes a moment")
	game.advance(1.7)
	check(h.foes == [3,3],"Then everybody feels it: %s" % str(h.foes))
	game.advance(3.)
	check(h.foes == [3,3],"But only once")
	start({Items.TRAIN:1})
	check(until(func() -> bool: return c.ride >= 0.,6.) and c.toy(Items.TRAIN).visible,"The train comes")
	game.advance(1.6)
	check(h.foes == [4,4] and not c.toy(Items.TRAIN).visible,"It runs over everybody once and is gone: %s" % str(h.foes))
	check(not until(func() -> bool: return c.ride >= 0.,9.) and until(func() -> bool: return c.ride >= 0.,3.),"The next one comes after twelve seconds")
	start({Items.DRUM:1})
	for i in 2:
		c.on_landed()
	check(h.foes == [5,5],"Two landings are not enough")
	c.on_landed()
	check(h.foes == [4,4],"The third shakes everybody")
	game.footwork.request_jump()
	game.advance(1.1)
	check(c.landings == 1,"It counts real landings")

func knocks() -> void:
	start({Items.GLOVE:1},1)
	h.foes = [50]
	for i in 4:
		c.found = false
		hit()
		hit()
	check(c.daze[0] == 0.,"Four punches")
	c.found = false
	hit()
	check(c.daze[0] > 1. and game.eager(0) == false,"The fifth one knocks it out")
	var at: Vector3 = game.center_of(0)
	game.advance(.5)
	check(c.stars.visible and at.distance_to(game.center_of(0)) < .10,"It stands there and sees stars: %.3f" % at.distance_to(game.center_of(0)))
	game.advance(1.2)
	check(c.daze[0] == 0. and not c.stars.visible,"And then it is awake again")
	start({Items.GLOVE:5},8)
	c.found = false
	hit()
	check(c.daze[0] > 0. and c.daze[0] <= .5,"A boss gets over it sooner")
	start({Items.SALT:1,Items.KERNEL:1},1)
	h.foes = [50]
	game.bang(game.center_of(0)-Vector3.UP*.5)
	check(c.daze[0] > 1.9,"Salted popcorn stuns")

# What keeps a blow away.
func shields() -> void:
	start({Items.PILLOW:1})
	game.on_lunge(true,0)
	check(h.player == 2 and c.safe == 2.,"The pillow comes after the hit")
	game.on_lunge(true,1)
	check(h.player == 2 and game.feedback == "Soft!","The next one doesn't hurt")
	game.advance(2.1)
	game.on_lunge(true,1)
	check(h.player == 1,"After two seconds it does again")
	start({Items.LITTLE_MOON:1,Items.SHIELD:1})
	game.on_lunge(true,0)
	check(h.player == 3 and h.moon > 19. and h.count(Items.SHIELD) == 1,"The little moon goes first")
	game.on_lunge(true,0)
	check(h.player == 3 and h.count(Items.SHIELD) == 0,"While it is away the shield has to")
	h.moon = .05
	game.advance(.2)
	check(h.moon == 0. and c.toy(Items.LITTLE_MOON).visible,"And then it is back")
	start({Items.MIRROR:1},8)
	var bounced := 0
	for i in 400:
		h.player = 3
		h.foes = [30]
		game.on_lunge(true,0)
		bounced += int(h.player == 3 and h.foes[0] == 28)
	check(bounced > 70 and bounced < 135,"The mirror sends back about every fourth: %d of 400" % bounced)
	h._rooms[6] = [0,0]
	start({Items.HELMET:1},8)
	check(h.count(Items.SHIELD) == 2 and h.charges(Items.HELMET) == 0,"Two shields for the boss")
	h._arrive(8,false)
	check(h.count(Items.SHIELD) == 2,"But not each time you look at him")
	start({Items.HELMET:1},2)
	check(h.count(Items.SHIELD) == 0,"And none for jellies")
	start({Items.TEDDY:1})
	h.player = 2
	game.on_lunge(true,0)
	check(h.player == 3 and h.charges(Items.TEDDY) == 0,"The teddy hugs you when only one heart is left")
	h.player = 2
	c.safe = 0.
	game.on_lunge(true,0)
	check(h.player == 1,"Once a day")

# What it costs them.
func revenge() -> void:
	start({Items.GONG:1})
	game.on_lunge(true,0)
	check(h.player == 2 and h.foes == [3,3],"You get hit, and so does everybody: %s" % str(h.foes))
	start({Items.CLOUD:1})
	game.on_lunge(false,1)
	check(h.foes == [5,4] and h.player == 3,"Whoever misses gets struck by lightning")
	game.on_lunge(false,1)
	check(h.foes == [5,4],"But not twice in the same moment")
	game.advance(1.)
	game.on_lunge(false,1)
	check(h.foes == [5,3],"The next time again")
	start({Items.MOUSETRAP:1})
	check(c.toy(Items.MOUSETRAP).visible,"The trap is out")
	game.on_lunge(true,1)
	check(h.foes == [5,2] and h.player == 2 and c.snapped,"The first one walks into it")
	game.on_lunge(true,0)
	game.advance(.1)
	check(h.foes == [5,2] and not c.toy(Items.MOUSETRAP).visible,"And only the first")

# What takes time away from them.
func time() -> void:
	start({Items.DUCK:1},1)
	check(c.peace > 3.8 and game.breath >= 3.8,"They look at the duck")
	game.breath = c.peace
	game.advance(3.5)
	check(c.toy(Items.DUCK).visible and game.breath > 0.,"It is still there")
	game.advance(1.2)
	check(not c.toy(Items.DUCK).visible and game.breath == 0.,"Now it is over")
	start({Items.DUCK:1},8)
	check(game.chief().pause > 5.,"Even a boss does: %.1f" % game.chief().pause)
	start({Items.HOURGLASS:2})
	game.breath = 3.
	game.advance(1.)
	check(absf(game.breath-(3.-1./1.5)) < .02,"Two hourglasses make a breath half as long again: %.2f" % game.breath)
	start({Items.CUCKOO:1})
	game.advance(14.5)
	check(h.freeze == 0.,"Not yet")
	game.advance(.6)
	check(h.freeze > 1.,"Cuckoo: %.2f" % h.freeze)
	game.advance(2.)
	check(h.freeze == 0. and c.bird < CUCKOO_AGAIN,"And it goes on")

const CUCKOO_AGAIN := 14.9

func moves() -> void:
	start({Items.SKATEBOARD:1})
	var x: float = game.camera.position.x
	var event := InputEventKey.new()
	event.keycode = KEY_SHIFT
	event.physical_keycode = KEY_SHIFT
	event.pressed = true
	Input.action_press("walk_left")
	game._unhandled_input(event)
	game.advance(.32)
	Input.action_release("walk_left")
	check(game.camera.position.x < x-1.5,"The board takes you to the wall: %.2f" % (game.camera.position.x-x))
	check(not c.dash(Vector2(1.,0.)),"It needs a break")
	game.advance(2.4)
	check(c.dash(Vector2.ZERO),"And without a direction it goes where there is room")
	game.advance(.35)
	check(game.camera.position.x > -.4,"That is the other side: %.2f" % game.camera.position.x)
	start({})
	check(not c.dash(Vector2(1.,0.)),"Without a board you walk")
	start({Items.FEATHER:1})
	game.footwork.request_jump()
	var long := 0.
	while game.footwork.airborne or long == 0.:
		game.footwork.glide = 1.3
		game.footwork.advance(DT)
		long += DT
	check(long > 1.45 and long < 1.75,"With the feather a jump takes longer: %.2f" % long)
	start({Items.ANCHOR:1})
	game.footwork.bump(0.)
	check(absf(game.footwork.push.length()-.64*.4) < .01,"The anchor holds you: %.2f" % game.footwork.push.length())

func finds() -> void:
	start({Items.SOUP:1})
	h.player = 1
	h.collect(true)
	check(h.player == 3,"Soup makes two out of one heart")
	h.player = 2
	h.collect(true)
	check(h.player == 3 and not h.collect(true),"And never too many")
	start({Items.THREAD:1},8)
	h.wound(999)
	check(h.grown == 1 and h.most() == 4 and h.player == 4,"A boss is worth a heart")
	start({Items.THREAD:1},8)
	h.grown = 3
	h.player = 5
	h.wound(999)
	check(h.grown == 3 and h.most() == 6,"Three grow on one thread")
	start({Items.RIBBON:2},8)
	h.wound(999)
	check(game.loot.filter(func(pick: Node3D) -> bool: return pick.kind in Items.TREASURES).size() == 3,"Two more treasures from the boss")
	start({Items.WISHBONE:1},3)
	h.claimed = 0
	game.reward()
	var shown: Array = game.loot.filter(func(pick: Node3D) -> bool: return pick.on_show)
	check(shown.size() == 2 and shown[0].kind != shown[1].kind and shown[0].landing.distance_to(shown[1].landing) > 1.,"Two to choose from")
	game.advance(2.4)
	var chosen: Node3D = shown[1]
	game.camera.position = Vector3(chosen.landing.x,2.,chosen.landing.z+.9)
	Input.action_press("walk_forward")
	check(until(func() -> bool: return h.count(chosen.kind) == 1 if is_instance_valid(chosen) else true,1.5),"You take one")
	Input.action_release("walk_forward")
	game.advance(1.)
	check(not game.loot.any(func(pick: Node3D) -> bool: return pick.on_show) and h.bag.keys().filter(func(item: int) -> bool: return item in Items.TREASURES).size() == 2,"And the other one flies away")
	start({Items.HORSESHOE:3})
	Health.small = false
	var coins := 0
	var pills := 0
	for i in 2000:
		coins += int(h.leaves(false))
		pills += int(h.finds_pill())
	Health.small = true
	check(coins > 1860 and pills > 1420 and pills < 1620,"With three horseshoes nearly everybody leaves something: %d, %d of 2000" % [coins,pills])
	start({Items.SUGAR:1})
	var good := 0
	for i in 60:
		h.sober_up()
		h.pocket = [0]
		h.use_pill()
		good += int(h.good)
	check(good == 60,"Sugar makes every pill a good one")
	start({Items.GARDEN_GLOVES:1},1)
	h.foes = [0]
	h.portal_open = true
	h.player = 1
	h.enter_portal(4)
	check(h.level == 4 and h.player == 1 and not h.prick(),"Garden gloves: in for free, and the thorns can't hurt")

func shopping() -> void:
	start({Items.SHOPPING_BAG:1},6)
	var shop = game.shop
	check(shop.price_of(3) == 0,"The first thing is free")
	shop.selection = 3
	check(shop.handle(KEY_E,h) and h.coins == 0 and h.count(shop.kind_of(3)) >= 1,"Even a treasure")
	check(shop.price_of(3) > 0 and shop.price_of(0) == 3 and not shop.handle(KEY_E,h),"The second one isn't")
	start({Items.CREDIT_CARD:1},6)
	shop = game.shop
	shop.selection = 1
	check(shop.price_of(1) == 4 and shop.handle(KEY_E,h) and h.coins == -4 and h.count(Items.SHIELD) == 1,"Buy now, pay later")
	check(shop.handle(KEY_E,h) and h.coins == -9 and not shop.handle(KEY_E,h),"Up to ten coins")
	h.pocket = [2]
	h.active_effect = -1
	h.use_pill()
	check(h.coins == -9,"No pill eats your debts")
	h.collect(false)
	check(h.coins == -8,"You pay with the next ones you find")

func rolls() -> void:
	start({Items.DICE:1},3)
	h.claimed = 0
	check(not c.can_roll(),"Nothing to roll yet")
	game.reward()
	game.advance(2.2)
	var old: int = game.treasure().kind
	check(c.can_roll() and game.way_out().contains("rolls again"),"The hint says you could: %s" % game.way_out())
	game.reach_out()
	check(game.treasure().kind != old and h.charges(Items.DICE) == 0 and h.count(Items.DICE) == 1,"Another treasure, and you keep the dice")
	game.advance(2.2)
	check(not c.can_roll() and not game.way_out().contains("rolls again"),"Until tomorrow")
	var next: int = game.treasure().kind
	h.bag.erase(next)
	game.camera.position = Vector3(game.treasure().landing.x,2.,game.treasure().landing.z+.9)
	Input.action_press("walk_forward")
	check(until(func() -> bool: return h.count(next) == 1,1.5),"You can take it")
	Input.action_release("walk_forward")

func mornings() -> void:
	start({Items.LUNCHBOX:1},8)
	Health.rigged = {}
	h.day = 1
	h.player = 1
	h.wound(999)
	h.player = 1
	h.portal_open = true
	h.enter_portal(h.tomorrow().order[0])
	check(h.day == 2 and h.player == 3,"The lunchbox: two hearts in the morning")
	start({Items.MATRYOSHKA:2},8)
	Health.rigged = {}
	h.day = 1
	h.sunrise()
	check(h.unwrapped.is_empty() and h.bag == {Items.MATRYOSHKA:2},"The second day is in the same dimension")
	h.sunrise()
	var dolls: int = h.bag.values().reduce(func(a: int, b: int) -> int: return a+b)
	check(h.day == 3 and dolls == 4 and game.trophy.visible,"On the third morning there is something in both of them: %d" % dolls)
	check(h.unwrapped.is_empty(),"And you only unwrap it once")

func saved() -> void:
	start({Items.THREAD:1,Items.CREDIT_CARD:1,Items.CONTRACT:1,Items.TEDDY:1,Items.DICE:1},2)
	h.grown = 2
	h.coins = -7
	h.player = 4
	h.used = {Items.TEDDY:1}
	h.foes = [3,5]
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("charms-%d.json" % OS.get_process_id())
	check(slot.save(game),"A run with charms can be saved")
	var text := FileAccess.get_file_as_string(slot.path)
	Health.rigged = {}
	game.free()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	c = game.charms
	game.checkpoint.path = slot.path
	check(game.checkpoint.resume(game) and h.grown == 2 and h.coins == -7 and h.player == 4 and h.most() == 4 and h.charges(Items.TEDDY) == 0 and h.foes == [3,5],"And goes on like that")
	# Somebody who writes into the file gets nothing.
	for wrong in [["coins",-11],["grown",4],["player",5]]:
		var data: Dictionary = JSON.parse_string(text)
		data[wrong[0]] = wrong[1]
		check(not game.checkpoint.valid(data),"A made-up %s" % wrong[0])
	var old: Dictionary = JSON.parse_string(text)
	old.version = 12
	old.erase("grown")
	old.coins = 5
	old.player = 2
	check(game.checkpoint.valid(game.checkpoint.renew(old)),"A run from before the charms goes on")
	DirAccess.remove_absolute(slot.path)

# Everything at once, three of each.
func crowded() -> void:
	var bag := {}
	for item in Items.TREASURES:
		bag[item] = 3
	start(bag,2)
	check(game.bonus_label.visible and game.belongings().end.y < game.chart.position.y,"All 77 fit on the screen, above the map: %.0f, %.0f" % [game.belongings().end.y,game.chart.position.y])
	h.foes = [100000,100000]
	h.player = h.most()
	for i in 40:
		game.fire(game.get_viewport().get_visible_rect().get_center())
		game.advance(.3)
		if i%5 == 0:
			game.on_lunge(i%2 == 0,i/5%2)
	check(h.foes.all(func(left: int) -> bool: return left < 100000) and h.player > 0,"And nothing breaks when they all work at the same time: %s" % str(h.foes))
	var menu = game.get_node("PauseMenu")
	menu.measure_bag()
	check(menu.bag.custom_minimum_size.y <= 690. and menu.bag.custom_minimum_size.x+menu.card.custom_minimum_size.x+22. <= 1200.,"The pause menu shows them all: %s" % str(menu.bag.custom_minimum_size))
