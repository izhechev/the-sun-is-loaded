# The pool of fights: what a morning can deal, and every fight in it from the first attack to the last heart.
extends SceneTree

const DT := 1./60.
const Health := preload("res://health.gd")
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

func start() -> void:
	if is_instance_valid(game):
		game.queue_free()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health

func shoot(at: Vector3) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.camera.unproject_position(at)
	game._unhandled_input(event)

func _initialize():
	await process_frame
	rolls()
	fights()
	mixed_save()
	game.queue_free()
	await create_timer(.48).timeout
	print("Pool — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 69 else 1)

func rolls() -> void:
	var seen := {}
	var starts := {}
	var floors := {}
	var fair := true
	var fresh := true
	var home := true
	var dry := true
	var hung := true
	var joined := true
	var ashore := 0
	var crabs := 0
	var health := Health.new()
	for i in 600:
		var before: Dictionary = health.today()
		health.new_seed()
		var hand: Array = health.fights
		var path: Array = health.order
		var unique := {}
		var hearts := 0
		for id in hand:
			unique[id] = true
			seen[id] = true
		for pair in health._rooms.slice(0,7):
			hearts += pair.x+pair.y
		fair = fair and unique.size() == 4 and hand.filter(func(id): return id < Health.LONE).size() == 2 and Health.opener(health.today()) < Health.LONE and hearts == 30
		for k in 4:
			var room: int = Health.ARENAS[k]
			var who := health.cast_in(room)
			fresh = fresh and path[k] != before.order[k] and (Health.LOOKS[room] == 1 or health.looks[room] != before.looks[room])
			home = home and Health.HOMES[room].has(hand[k])
			if room in [1,Health.FORGE]:
				dry = dry and Health.CRAB not in who and Health.SQUID not in who
			if room == Health.TEMPLE:
				dry = dry and Health.MOTH not in who
			if Health.CRAB in who:
				crabs += 1
				ashore += 1 if room != Health.TEMPLE else 0
			hung = hung and health.side_doors(room).size() <= (2 if room == path[0] else 1)
		fresh = fresh and Health.opener(health.today()) != Health.opener(before)
		hung = hung and health.doors[Health.SHOP] != path[0] and health.doors.values().all(func(room): return room in path)
		# Every door leads both ways, the last fight leads to the boss, and nothing is out of reach.
		var reached := [path[0]]
		for room in reached:
			for to in health.ways(room):
				joined = joined and (to == Health.ECLIPSE or room in health.ways(to))
				if to not in reached and to != Health.ECLIPSE:
					reached.append(to)
		joined = joined and reached.size() == 7 and health.onward(path[3]) == Health.ECLIPSE and health.back(path[0]) == 0
		starts[path[0]] = true
		floors[str(health.today())] = true
	check(fair,"Four different fights: two singles, two pairs, a single first, thirty hearts")
	check(fresh,"No room stands where it stood last time or looks the same, and somebody else opens")
	check(seen.size() == Health.POOL.size() and starts.size() == 4,"Every fight comes up, and every room can be the first")
	check(floors.size() > 590,"Floors practically never repeat")
	check(home and dry,"Everybody stays where they belong: sea creatures by the water, the moth out of it")
	check(crabs > 300 and ashore < crabs*.35,"Most crabs are in the temple")
	check(hung,"The chest, the cursed room and the shop hang on fight rooms, and the shop never on the first")
	check(joined,"Every door leads somewhere and back, and the boss waits behind the last fight")
	var one := Health.lay_out("K7QM2RTX",1)
	var two := Health.lay_out("K7QM2RTX",2,one)
	check(one == Health.lay_out("K7QM2RTX",1) and two == Health.lay_out("K7QM2RTX",2,one) and Health.unlike(two,one),"A seed always deals the same days, and every day is another one")
	check(one != Health.lay_out("K7QM2RTY",1),"Another seed, another floor")
	start()
	var old: String = h.seed_text
	var first: Dictionary = h.today()
	for i in 3:
		h.hit_player()
	game.advance(1.6)
	check(h.seed_text != old and Health.unlike(h.today(),first) and h.level == h.order[0] and h.jelly == 5,"Falling starts another run")
	for room in Health.ARENAS:
		h._rooms[room-1] = Vector2i.ZERO
	h._arrive(Health.ECLIPSE,false)
	h.wound(99)
	game.advance(6.)
	var next: Dictionary = h.tomorrow()
	var yesterday: Dictionary = h.today()
	check(game.portal.visible and game.portal.destination == next.order[0] and game.portal.place%10 == next.order[0],"The boss's portal shows where tomorrow starts")
	h.enter_portal()
	check(h.day == 2 and h.today().order == next.order and h.today().fights == next.fights and h.level == next.order[0] and Health.unlike(h.today(),yesterday),"And there you wake up")

# Stand still in each fight for a while, then win it.
func fights() -> void:
	Health.rig([0,1,2,3])
	start()
	for id in h.POOL.size():
		var who: Array = h.POOL[id]
		var label := "Fight %d: " % id
		var hand := [0,1,2,3]
		hand[1] = id
		if id < 4 and id != 1:
			hand[id] = 1
		h.deal(hand)
		h._rooms[0] = Vector2i.ZERO
		h._arrive(2,false)
		var stage := true
		for i in 2:
			var foe = game.beast(i)
			var there: bool = foe.visible if foe else ([game.jelly,game.twin][i].visible)
			stage = stage and there == (who[i] != h.NOBODY or foe == null and there and who[i] == h.JELLY)
		for creature in [game.moth,game.crab,game.squid,game.umbra]:
			stage = stage and creature.visible == (creature == game.beast(0) or creature == game.beast(1))
		check(stage and game.jelly.visible == (who[0] == h.JELLY) and game.twin.visible == (who[1] == h.JELLY),label+"only those two are here")
		game.advance(1.)
		shoot(game.primary_center())
		var overlap := 0
		var landed := {}
		for i in 60*24:
			h.player = 3
			var before := game.feedback_left as float
			game.advance(DT)
			if game.striking(0) and game.striking(1):
				var both := true
				for k in 2:
					var brain = game.other if k else game.motion
					if game.beast(k) == null and not brain.charging():
						both = false
				overlap += 1 if both else 0
			if game.feedback_left > before:
				landed[1-game.turn] = true
		check(overlap == 0,label+"never two attacks at once")
		check(landed.size() == (1 if who[1] == h.NOBODY else 2),label+"everybody attacks")
		h.player = 3
		var drops: int = game.loot.size()
		var gained: int = h.xp
		if who[1] != h.NOBODY:
			for i in 5:
				h.hit_jelly(true)
			game.advance(2.5)
			var foe = game.beast(1)
			check(not h.depleted() and not (foe.visible if foe else game.twin.visible) and game.loot.size() == drops+2,label+"one falls, the other stays")
		for i in 5:
			h.hit_jelly()
		game.advance(2.4)
		check(h.portal_open and h.xp-gained == (10 if who[1] == h.NOBODY else 20),label+"won")

func mixed_save() -> void:
	start()
	h.deal([3,8,2,6])
	h._rooms[0] = Vector2i.ZERO
	h._arrive(2,false)
	for i in 5:
		h.hit_jelly()
	h.hit_jelly(true)
	game.advance(1.6)
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("pool-%d.json" % OS.get_process_id())
	check(slot.save(game),"Save a mixed fight")
	start()
	check(slot.resume(game) and h.fights == [3,8,2,6] and h.jelly == 0 and h.twin == 4,"The same fights come back")
	check(not game.crab.visible and game.twin.visible and game.jelly_hearts.caption.text == "Crab" and game.twin_hearts.caption.text == "Jelly","With the same survivor")
	var data = slot.snapshot(game)
	data.fights = [1,1,2,3]
	check(not slot.valid(data),"A hand with a repeat is not a run")
	data.fights = [3,8,2,6]
	data.rooms[0] = [6,0]
	check(not slot.valid(data),"Nobody has more hearts than they were born with")
