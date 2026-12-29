# The six other secret rooms: who hides them, what you do in each, and that nobody gets rich by coming back.
extends SceneTree

const DT := 1./60.
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Pills := preload("res://pills.gd")
const Seed := preload("res://seed.gd")
const Places := preload("res://places.gd")
const EXPECTED := 86
enum { PALACE, CLUB, SLOTS, STARS, TROVE, SPRING, CABINET }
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

# Into the secret room behind the first room, on a morning of your choice.
func start(kind: int, seed_text := "ABCDEFGH", bag := {}, coins := 0) -> void:
	if is_instance_valid(game):
		game.free()
	Health.rigged = Health.CLASSIC.duplicate(true)
	Health.rigged.hidden = 1
	Health.rigged.looks[Health.SECRET] = kind
	Health.rigged.gifts = Items.TREASURES.slice(0,Health.GIFTS)
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	h.seed_text = seed_text
	h.bag = bag.duplicate()
	h.coins = coins
	h._rooms[0] = [0]
	h.broken = [1]
	h._arrive(1,false)
	game.advance(1.)
	h.enter_portal(Health.SECRET)
	game.advance(.6)

func press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func walk(key: String, seconds: float) -> void:
	Input.action_press(key)
	game.advance(seconds)
	Input.action_release(key)
	game.advance(DT)

# Walk until you stand there.
func go(x: float, z: float) -> void:
	for i in 900:
		var gap := Vector2(x-game.camera.position.x,z-game.camera.position.z)
		var keys := []
		if absf(gap.x) > .03:
			keys.append("walk_right" if gap.x > 0. else "walk_left")
		if absf(gap.y) > .03:
			keys.append("walk_back" if gap.y > 0. else "walk_forward")
		if keys.is_empty():
			break
		for key in keys:
			Input.action_press(key)
		game.advance(DT)
		for key in keys:
			Input.action_release(key)
	game.advance(DT)

func lying(kind: int) -> int:
	return game.loot.filter(func(pick): return pick.trip == Health.SECRET and pick.kind == kind and pick.going < 0.).size()

func again() -> void:
	h.enter_portal(1)
	game.advance(.5)
	h.enter_portal(Health.SECRET)
	game.advance(.5)

# Save, close, open.
func reopen() -> bool:
	var slot = game.checkpoint
	var path: String = OS.get_temp_dir().path_join("dens-%d.json" % OS.get_process_id())
	slot.path = path
	if not slot.save(game):
		return false
	game.free()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	game.checkpoint.path = path
	var fine: bool = game.checkpoint.resume(game)
	game.advance(.1)
	return fine

func _initialize() -> void:
	Health.small = true
	await process_frame
	turns()
	doors()
	club()
	slots()
	stars()
	trove()
	spring()
	cabinet()
	old()
	Health.rigged = {}
	await create_timer(.4).timeout
	print("Dens — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == EXPECTED else 1)

func turns() -> void:
	Health.rigged = {}
	var first := {}
	var fine := true
	for i in 300:
		var text := Seed.fresh()
		var week := range(1,8).map(func(day: int) -> int: return Health.den_of(text,day))
		first[week[0]] = first.get(week[0],0)+1
		week.sort()
		fine = fine and week == range(7) and Health.den_of(text,8) == Health.den_of(text,1)
	check(fine,"Seven days, seven different secrets, and then from the start")
	check(first.size() == 7 and first.values().min() > 18,"Every one of them can be the first: %s" % first)
	check(Health.lay_out("ABCDEFGH",3).looks[Health.SECRET] == Health.den_of("ABCDEFGH",3),"The plan of a day knows it")
	var run := Health.new()
	var same := 0
	for i in 60:
		var before: int = run.looks[Health.SECRET]
		run.start_over()
		same += int(run.looks[Health.SECRET] == before)
	check(same == 0,"And the next run has another one than the last")

func doors() -> void:
	for kind in 7:
		start(kind)
		var place: int = 9+10*kind
		check(h.level == Health.SECRET and h.place() == place and game.title.room == place and Places.SIGNS[place] == "Secret","%s has a name on its card" % Places.ALL[place].name)
		check((game.den() == null) == (kind == PALACE) and game.cinema.visible == (kind == PALACE) and (kind == PALACE or game.den().visible),"%s is what you see" % Places.ALL[place].name)
		check(game.camera.environment.sky == (game.cinema.sky if kind == PALACE else game.den().sky) and game.way_out() != "","With its own air and something to say: %s" % game.way_out())
		if kind != PALACE:
			go(-1.5,1.6)
			walk("walk_forward",.6)
			check(h.level == 1 and not game.dens[kind].visible,"And the way back is on the left")

func club() -> void:
	start(CLUB)
	go(0.,4.)
	check(h.rewarded() and lying(Items.PILL) == 5 and lying(Items.COIN) == 2,"A tray with five pills and two coins")
	var pills: Array = game.loot.filter(func(pick): return pick.kind == Items.PILL).map(func(pick): return pick.pill)
	check(pills.filter(func(pill): return pill >= Pills.MDMA).size() == 3 and pills.all(func(pill): return pills.count(pill) == 1),"Three of them MDMA, and no two the same: %s" % [pills])
	check(game.camera.position.z > game.spawn.z+2.4,"The tray stands in your way")
	check(reopen() and lying(Items.PILL) == 5,"They are still there tomorrow")
	again()
	check(lying(Items.PILL) == 5,"And nobody fills up the tray")

func pull() -> void:
	press(KEY_E)
	game.advance(2.6)

func slots() -> void:
	start(SLOTS,"ABCDEFGH",{},4)
	go(.4,3.3)
	var den = game.den()
	check("3 free" in game.way_out(),"Three on the house")
	go(.4,6.)
	press(KEY_E)
	check(h.pulls == 0 and game.way_out() == "Walk to the machine","Your arm is not that long")
	go(.4,3.3)
	h.player = 2
	press(KEY_E)
	check(h.pulls == 1 and h.coins == 4 and h.rewarded(),"E pulls the lever")
	game.advance(.4)
	press(KEY_E)
	check(h.pulls == 1,"Not while the reels turn")
	game.advance(2.2)
	var fine := true
	var out := [den.result]
	for i in 9:
		var shown := range(3).map(func(k: int) -> String:
			var side := roundi(fposmod(den.reels[k].rotation.x,TAU)/(TAU/8.))%8
			return den.FACES[(side*den.STEP[k]+k)%8])
		fine = fine and shown == den.show_ and (den.result != "miss" or shown.count(shown[0]) < 3) and (den.result in ["miss","pair"] or shown.count(den.result) == 3)
		h.player = 2
		if i == 2:
			check(h.coins == 4 and h.pulls == 3,"The third one is free too")
		if i == 6:
			check(h.pulls == 7 and h.coins == 0,"Then every pull costs a coin")
			press(KEY_E)
			check(h.pulls == 7,"And without a coin nothing moves")
			h.coins = 3
		pull()
		out.append(den.result)
	check(fine,"The reels show what you get")
	check(h.pulls == 10 and h.coins == 0 and game.way_out() == "Worn out","After ten pulls it is worn out")
	h.coins = 9
	pull()
	check(h.pulls == 10 and h.coins == 9,"Really")
	start(SLOTS,"ABCDEFGH",{},9)
	go(.4,3.3)
	var second := []
	for i in 5:
		h.player = 2
		pull()
		second.append(game.den().result)
	check(reopen() and h.pulls == 5,"It remembers how often you have pulled")
	go(.4,3.3)
	for i in 5:
		h.player = 2
		pull()
		second.append(game.den().result)
	check(second == out,"The same seed has the same luck, however often you leave: %s" % [out])
	var many := {}
	for i in 400:
		var luck := Seed.dice(Seed.fresh(),4041)
		game.den().draw(luck)
		many[game.den().result] = many.get(game.den().result,0)+1
	check(many.size() == 9 and many["miss"] in range(60,130) and many["star"] < 40,"Everything can come up: %s" % many)
	# What each of them pays.
	for entry in [["coin",Items.COIN,8],["pair",Items.COIN,2],["heart",Items.HEART,1],["pill",Items.PILL,1],["corn",Items.KERNEL,1],["shield",Items.SHIELD,1],["star",h.gifts[5],1]]:
		for pick in game.loot:
			pick.queue_free()
		game.loot.clear()
		game.den().result = entry[0]
		game.den().pay()
		check(lying(entry[1]) == entry[2],"%s pays %d" % [entry[0],entry[2]])
	h.player = 2
	game.den().result = "skull"
	game.den().pay()
	var after: int = h.player
	game.den().pay()
	check(after == 1 and h.player == 1,"Three skulls bite, but never your last heart")

func stars() -> void:
	start(STARS)
	var shown: Array = game.loot.filter(func(pick): return pick.on_show)
	var kinds := shown.map(func(pick): return pick.kind)
	check(shown.size() == 3 and kinds.all(func(kind): return kind in Items.TREASURES and kind not in h.gifts and kinds.count(kind) == 1),"Three treasures that are nowhere else today: %s" % [kinds])
	check(not h.rewarded(),"You haven't chosen yet")
	again()
	check(game.loot.filter(func(pick): return pick.on_show).map(func(pick): return pick.kind) == kinds,"They stay the same when you come back")
	check(reopen() and game.loot.map(func(pick): return pick.kind) == kinds,"And when you save")
	game.advance(2.)
	go(.56,3.3)
	check(game.treasure().kind == kinds[1] and game.trophy.card.title == Items.ALL[kinds[1]].name,"The card tells about the one in front of you")
	go(1.5,3.3)
	game.advance(.4)
	check(game.treasure().kind == kinds[2] and game.trophy.card.title == Items.ALL[kinds[2]].name,"And then about the next one")
	walk("walk_forward",.8)
	check(h.count(kinds[2]) == 1 and h.count(kinds[1]) == 0 and h.count(kinds[0]) == 0 and h.rewarded(),"You take one")
	game.advance(1.2)
	check(game.loot.is_empty(),"And the others fly home")
	again()
	check(game.loot.is_empty(),"For good")

# The dragon's eye: until it is open, or shut again.
func wait_for(phase: int) -> void:
	for i in 1200:
		if game.den().phase == phase:
			return
		game.advance(DT)

func trove() -> void:
	start(TROVE)
	check(lying(Items.COIN) == 16 and h.rewarded(),"Sixteen coins")
	check(game.den().spots().all(func(at: Vector3) -> bool: return absf(at.x) < 1.5 and at.z > game.spawn.z+.99 and at.z < 9.4),"All of them where you can walk")
	again()
	check(lying(Items.COIN) == 16,"Not one more when you come back")
	var den = game.den()
	h.player = 3
	wait_for(den.WAKE)
	check(game.way_out() == "!Stand still","It wakes up and the hint warns you")
	Input.action_press("walk_back")
	game.advance(.3)
	Input.action_release("walk_back")
	check(h.player == 3,"You may still move while the lid goes up")
	wait_for(den.STARE)
	game.advance(den.STARES+.1)
	check(h.player == 3 and den.phase == den.SLEEP,"Whoever stands still is fine")
	wait_for(den.STARE)
	walk("walk_forward",.4)
	game.advance(.5)
	check(h.player == 2,"Whoever moves gets burned")
	h.player = 1
	wait_for(den.STARE)
	walk("walk_left",.4)
	game.advance(.6)
	check(h.player == 1,"But never to death")
	h.own(Items.SHIELD)
	h.player = 2
	wait_for(den.STARE)
	walk("walk_right",.4)
	game.advance(.6)
	check(h.player == 2 and h.count(Items.SHIELD) == 0,"A shield stops the fire")
	# Everything, with patience.
	h.player = 3
	for at: Vector3 in den.spots():
		for i in 4000:
			if den.phase != den.SLEEP:
				game.advance(DT)
				continue
			var gap := Vector2(at.x-game.camera.position.x,at.z-game.camera.position.z)
			if gap.length() < .5:
				break
			var keys := []
			if absf(gap.x) > .1:
				keys.append("walk_right" if gap.x > 0. else "walk_left")
			if absf(gap.y) > .1:
				keys.append("walk_back" if gap.y > 0. else "walk_forward")
			for key in keys:
				Input.action_press(key)
			game.advance(DT)
			for key in keys:
				Input.action_release(key)
	check(h.coins == 16 and h.player == 3,"With patience you get all of it: %d coins, %d hearts" % [h.coins,h.player])
	game.advance(6.)
	check(den.phase == den.SLEEP and game.way_out().begins_with("Left portal"),"Without its gold it sleeps on")

func spring() -> void:
	start(SPRING)
	h.player = 1
	h.active_effect = Pills.MDMA
	h.low = 9.
	game.advance(1.6)
	check(game.treasure() and game.treasure().kind == Items.CORE,"A heart floats over the water")
	go(0.,3.4)
	walk("walk_forward",.8)
	check(h.most() == 4 and h.player == 4 and h.active_effect < 0 and h.rewarded(),"You are whole again, with one heart more, and sober")
	again()
	check(game.treasure() == null and reopen() and game.treasure() == null,"Once")

func cabinet() -> void:
	start(CABINET,"ABCDEFGH",{Items.PRISM:2,Items.LENS:1,Items.SHOES:1,Items.HONEY:1,Items.SHIELD:3})
	var kinds: Array = game.loot.map(func(pick): return pick.kind)
	check(kinds.size() == 3 and kinds.all(func(kind): return h.count(kind) > 0 and kind in Items.TREASURES),"Three things that you have: %s" % [kinds])
	game.advance(2.)
	var had: int = h.count(kinds[0])
	go(-.4,3.4)
	walk("walk_forward",.8)
	check(h.count(kinds[0]) == had+1 and h.rewarded(),"One of them twice")
	start(CABINET,"ABCDEFGH",{Items.PRISM:1})
	kinds = game.loot.map(func(pick): return pick.kind)
	check(kinds.size() == 3 and kinds[0] == Items.PRISM and kinds.count(Items.PRISM) == 1,"With empty pockets you see what you could have")

# A run from the version before.
func old() -> void:
	start(PALACE)
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("dens-old-%d.json" % OS.get_process_id())
	var data: Dictionary = slot.snapshot(game)
	data.version = 11
	data.looks = data.looks.slice(0,5)
	data.erase("pulls")
	var file := FileAccess.open(slot.path,FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	check(slot.resume(game) and h.level == Health.SECRET and h.looks[Health.SECRET] == PALACE and h.pulls == 0,"A run from before still has its popcorn")
	data = slot.snapshot(game)
	data.looks[5] = 7
	check(not slot.valid(data),"There is no eighth secret")
	data.looks[5] = 6
	data.pulls = 11
	check(not slot.valid(data),"And no eleventh pull")
