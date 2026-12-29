# The shopkeeper on a bad day: his attacks, his storeroom, and how sorry he is afterwards.
extends "shared/bossduel.gd"

const Penko := preload("res://dens/penko.gd")

func label() -> String:
	return "Bai Penko"

func expected() -> int:
	return 91

func room() -> int:
	return Health.SHOP

func kinds() -> Dictionary:
	return {Health.PENKO:{"title":"Bai Penko","place":"Closing Time","number":16,"day":4,"world":1,"sound":"penko_inhale","pieces":["Hat","Cigar"]}}

func all_duels() -> void:
	duels(Penko,"receipt",Penko.RECEIPT,true)
	duels(Penko,"sale",Penko.SALE)
	duels(Penko,"drawer",Penko.DRAWER)
	duels(Penko,"tags",Penko.TAGS)
	duels(Penko,"smoke",Penko.SMOKE)

func clever(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
	match it.act:
		Penko.SALE:
			if it.done >= it.SALES[it.stage] or it.clock < .2 or it.swapped and it.stage > 0 and it.clock < it.READ[it.stage]*it.SWAP+.2:
				return way if it.clock > .2 and it.done < it.SALES[it.stage] else Vector2.ZERO
			return Vector2(to(at.x,it.LANES[it.best()]),0.)
		Penko.DRAWER:
			if it.clock < it.AIM[it.stage]-it.STILL+.18 or it.clock > it.AIM[it.stage]:
				return Vector2.ZERO
			return flee(at,way,func(p: Vector2) -> float: return absf(p.x-it.spot)-it.HALF,maxf(.02,it.AIM[it.stage]-it.clock))
		Penko.TAGS:
			var coming: Array = it.flying.filter(func(tag: Dictionary) -> bool: return tag.live and tag.age > .30+it.HANG+.16)
			if coming.is_empty():
				return Vector2.ZERO
			var left := 9.
			for tag in coming:
				left = minf(left,(at.z-tag.at.z)/tag.way.z)
			return flee(at,way,func(p: Vector2) -> float: return coming.map(func(tag: Dictionary) -> float: return absf(p.x-tag.at.x-tag.way.x*(p.y-tag.at.z)/tag.way.z)-it.SHARP).min(),maxf(.02,left))
		Penko.PUFF:
			return Vector2(to(at.x,.75*it.fan),0.) if it.clock > .2 else Vector2.ZERO
	return Vector2.ZERO

func special() -> void:
	# A tag that you hit goes back to him.
	bottom(Health.PENKO)
	attack(Penko.TAGS)
	check(until(func() -> bool: return l.loose_size(0) != Vector3.ZERO,2.),"A price tag hangs in the air")
	var before: int = h.jelly
	shoot(l.loose_at(0))
	check(until(func() -> bool: return game.feedback == "Sent back!",1.5),"Your throw knocks it back: %s" % game.feedback)
	game.advance(.6)
	check(h.jelly <= before-2 and h.player == 3 and not l.flying[0].live,"And it costs him two hearts: %d" % (before-h.jelly))
	# The drawer drops a coin, but not for ever.
	bottom(Health.PENKO)
	var coins := 0
	for i in 7:
		h.player = 3
		attack(Penko.DRAWER)
		until(func() -> bool: return l.act == l.REST,9.)
		game.advance(.5)
	coins = h.coins+game.loot.filter(func(pick: Node3D) -> bool: return pick.kind == Items.COIN).size()
	check(coins == 4,"Four coins are all there is in his drawer: %d" % coins)
	# The prices.
	bottom(Health.PENKO,.5)
	attack(Penko.SALE)
	check(l.best() != l.lane_of(game.camera.position.x),"The best price is never where you are")
	var first: int = l.best()
	game.advance(.6)
	check(l.signs_up == 1. and game.lair(Health.PENKO).signs.all(func(sign_: Node3D) -> bool: return sign_.visible and sign_.position.y > -.1) and game.hint.message.contains("discount"),"You can read them: %s" % game.hint.message)
	check(until(func() -> bool: return l.swapped,2.) and l.best() != first,"Once he is angry he changes them")
	# The smoke, and the fan.
	bottom(Health.PENKO)
	attack(Penko.SMOKE)
	check(until(func() -> bool: return l.act == Penko.PUFF,4.),"He breathes out")
	game.advance(.5)
	check(l.fog > .3 and l.puffs.visible and game.hint.message.contains("fan"),"There is smoke everywhere, but not next to the fan: %s" % game.hint.message)
	h.player = 1
	until(func() -> bool: return h.player == 0,3.)
	check(h.player == 0,"He can be the end of you")
	game.advance(3.)
	check(h.day == 1 and h.level == h.order[0] and h.player == 3 and not h.sorry() and not game.lair(Health.PENKO).visible,"The next run begins without him")
	# When he has a bad day, and what that says on the door.
	var bad := 0
	var first_day := 0
	var twice := 0
	for i in 400:
		var text := "PENKO%d" % i
		first_day += Health.mood_of(text,1)
		for turn in 4:
			var many: int = range(1,Health.SPAN+1).map(func(day: int) -> int: return Health.mood_of(text,turn*Health.SPAN+day)).reduce(func(a: int, b: int) -> int: return a+b)
			bad += many
			twice += int(many > 1)
	check(first_day == 0 and twice == 0 and bad > 1100 and bad < 1300,"Never on the first day, never twice in one dimension, and three times out of four: %d of 1600" % bad)
	check(preload("res://places.gd").sign_of(16) == "Shop?!","The sign over the door warns you")

func winning() -> void:
	bottom(Health.PENKO,.05)
	check(not game.shop.visible and game.hint.message != "","The shop is closed as long as he is angry")
	h.jelly = 2
	h.player = 2
	h.coins = 0
	h.hit_foe()
	h.hit_foe()
	check(h.depleted() and not l.alive and h.xp == 50 and h.tale.bosses == 1,"His last heart")
	check(game.loot.size() == 7 and game.loot.any(func(pick: Node3D) -> bool: return pick.kind == h.amends()) and h.amends() not in h.gifts,"Coins, a heart and a treasure that is nowhere else today")
	game.advance(5.)
	var set_: Node3D = game.lair(Health.PENKO)
	check(h.portal_open and game.portal.visible and set_.keeper.visible and set_.dawn > .95,"He sits on his crate and is himself again")
	check(game.shop.visible and game.shop.menu.visible and game.shop.away,"And he sells")
	h.coins = 100
	h.player = 1
	var price: int = game.shop.price_of(0)
	var usual := price
	h.looks[Health.SHOP] = 0
	usual = game.shop.price_of(0)
	h.looks[Health.SHOP] = 1
	check(price == ceili(usual*.5) and price < usual,"Everything costs half: %d instead of %d" % [price,usual])
	game.loot.clear()
	var event := InputEventKey.new()
	event.keycode = KEY_E
	event.physical_keycode = KEY_E
	event.pressed = true
	game._unhandled_input(event)
	check(h.player == 2 and h.coins == 100-price,"You can buy there")
	# Save, come back, leave, come back once more.
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("penko-%d.json" % OS.get_process_id())
	check(slot.save(game),"Save in his storeroom")
	Health.rigged = {}
	game.free()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	game.checkpoint.path = slot.path
	check(game.checkpoint.resume(game) and h.level == Health.SHOP and h.depleted() and h.sorry(),"Resume there")
	game.advance(.5)
	check(game.shop.visible and game.lair(Health.PENKO).keeper.visible and game.portal.visible,"He still sits there")
	DirAccess.remove_absolute(slot.path)
	var back: int = h.back()
	h._rooms[back-1] = h._rooms[back-1].map(func(_one: int) -> int: return 0)
	h.enter_portal(back)
	game.advance(.5)
	check(h.level == back and not game.lair(Health.PENKO).visible and not game.shop.visible,"Through the portal, back to the floor")
	h.enter_portal(Health.SHOP)
	game.advance(.5)
	check(h.level == Health.SHOP and h.depleted() and game.shop.visible and game.lair(Health.PENKO).keeper.visible and not game.bar.visible,"And when you come back there is no second fight")
