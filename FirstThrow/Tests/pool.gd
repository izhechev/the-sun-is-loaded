# The pool of fights: what a morning can deal, and every fight in it from the first attack to the last heart.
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
	preload("res://health.gd").small = true
	await process_frame
	rolls()
	dimensions()
	every_day()
	later()
	fights()
	mixed_save()
	runaway()
	threads()
	rubbish()
	sleeper()
	game.queue_free()
	await create_timer(.48).timeout
	print("Pool — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 50+3*Health.WORLDS.size()+4*Health.POOL.size() else 1)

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
		for id in hand:
			unique[id] = true
			seen[id] = true
		var many := path.map(func(room): return health.cast_in(room).size())
		fair = fair and unique.size() == 4 and many[0] == 1 and many.slice(1,3) in [[2,3],[3,2]] and many[3] in [3,4]
		for room in path:
			var hearts: Array = health._rooms[room-1]
			fair = fair and hearts.size() == health.cast_in(room).size() and hearts.all(func(left): return left == [5,5,3,2][hearts.size()-1])
		for k in 4:
			var room: int = Health.ARENAS[k]
			var who := health.cast_in(room)
			fresh = fresh and path[k] != before.order[k] and (Health.LOOKS[room] == 1 or health.looks[room] != before.looks[room])
			home = home and Health.HOMES[room].has(hand[k])
			if room in [1,Health.FORGE]:
				dry = dry and Health.CRAB not in who and Health.SQUID not in who
			if room == Health.TEMPLE:
				dry = dry and Health.MOTH not in who
			crabs += who.count(Health.CRAB)
			ashore += who.count(Health.CRAB) if room != Health.TEMPLE else 0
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
	check(fair,"Four different fights: one monster, then two and three, and three or four in front of the boss")
	check(fresh,"No room stands where it stood last time or looks the same, and somebody else opens")
	check(seen.size() == residents(0).size() and starts.size() == 4,"Every fight comes up, and every room can be the first")
	check(floors.size() > 590,"Floors practically never repeat")
	check(home and dry,"Everybody stays where they belong: sea creatures by the water, the moth out of it")
	check(crabs > 300 and ashore < crabs*.35,"Most crabs are in the temple")
	check(hung,"The chest, the cursed room and the shop hang on fight rooms, and the shop never on the first")
	check(joined,"Every door leads somewhere and back, and the boss waits behind the last fight")
	var one := Health.lay_out("K7QM2RTX",1)
	var two := Health.lay_out("K7QM2RTX",2,one)
	check(one == Health.lay_out("K7QM2RTX",1) and two == Health.lay_out("K7QM2RTX",2,one) and Health.unlike(two,one),"A seed always deals the same days, and every day is another one")
	check(one != Health.lay_out("K7QM2RTY",1),"Another seed, another floor")
	var fuller := true
	for i in 240:
		var morning := 1+i%8
		var plan := Health.lay_out(preload("res://seed.gd").fresh(),morning)
		var many: Array = plan.order.map(func(room): return Health.POOL[plan.fights[Health.ARENAS.find(room)]].size())
		# The first day in every dimension begins with one, until you have seen them all.
		if morning%2 == 1 and morning <= 2*Health.WORLDS.size():
			fuller = fuller and many[0] == 1 and many.slice(1,3) in [[2,3],[3,2]] and many[3] in [3,4]
		else:
			fuller = fuller and many[0] in [2,3] and many.min() >= 2 and many[3] == 4
	check(fuller,"A new dimension begins with one monster, every other day with two or three, and it ends with four")
	start()
	var old: String = h.seed_text
	var first: Dictionary = h.today()
	for i in 3:
		h.hit_player()
	game.advance(1.6)
	check(h.seed_text != old and Health.unlike(h.today(),first) and h.level == h.order[0] and h.jelly == 5,"Falling starts another run")
	for room in Health.ARENAS:
		h._rooms[room-1].fill(0)
	h._arrive(Health.ECLIPSE,false)
	h.wound(99)
	game.advance(6.)
	var next: Dictionary = h.tomorrow()
	var yesterday: Dictionary = h.today()
	check(game.portal.visible and game.portal.destination == next.order[0] and game.portal.place%10 == next.order[0],"The boss's portal shows where tomorrow starts")
	h.enter_portal()
	check(h.day == 2 and h.today().order == next.order and h.today().fights == next.fights and h.level == next.order[0] and Health.unlike(h.today(),yesterday),"And there you wake up")
	check(h.foes.size() >= 2 and h.foes[0] == [5,5,3,2][h.foes.size()-1]+1,"Where everybody is one heart stronger")

# Every fight that can happen in a dimension.
func residents(world: int) -> Dictionary:
	var all := {}
	for room in Health.WORLDS[world].homes:
		all.merge(Health.WORLDS[world].homes[room])
	return all

# Every two days another dimension, with its own rooms, monsters and bosses, and then again from the start.
func dimensions() -> void:
	var many := Health.WORLDS.size()
	var right := true
	var local := true
	var fresh := true
	var bosses := true
	var calm := true
	var seen: Array = range(many).map(func(_w): return {})
	var waited: Array = range(many).map(func(_w): return {})
	for i in 220:
		var text: String = preload("res://seed.gd").fresh()
		var before := {}
		for morning in range(1,2*many+3):
			var plan := Health.lay_out(text,morning,before)
			var world: int = plan.world
			right = right and world == ((morning-1)/2)%many and world == Health.world_of(morning)
			for k in 4:
				var room: int = Health.ARENAS[k]
				local = local and Health.WORLDS[world].homes[room].has(plan.fights[k]) and plan.looks[room] < Health.WORLDS[world].looks[room]
				seen[world][plan.fights[k]] = true
				if morning%2 == 0:
					fresh = fresh and Health.place_in(plan,room) not in Health.ARENAS.map(func(other): return Health.place_in(before,other))
			var boss: int = plan.looks[Health.ECLIPSE]
			waited[world][boss] = true
			# In the last dimension one of the others comes back, and on its second day the last one waits.
			var last: bool = world == many-1 and morning%2 == 0
			bosses = bosses and (Health.BOSSES[boss] == Health.BLACK_SUN if last else boss in Health.WORLDS[world].bosses) and (before.is_empty() or before.looks[Health.ECLIPSE] != boss)
			calm = calm and (world == 0 or plan.traps == [4])
			before = plan
	check(right,"Two days in each dimension, and after the last one it starts again")
	check(local,"Everybody stays in their own dimension")
	check(fresh,"The second day in a dimension shows none of the places of the first")
	check(bosses and range(many).all(func(w): return waited[w].size() == Health.WORLDS[w].bosses.size()+int(w == many-1)),"Every dimension has bosses of its own, never the same one two days running")
	check(calm,"There are only thorns in the other dimensions")
	for world in many:
		check(seen[world].size() == residents(world).size(),"Every fight of dimension %d comes up: %d of %d" % [world+1,seen[world].size(),residents(world).size()])
	var pool := range(Health.POOL.size())
	check(pool.all(func(id): return range(many).filter(func(w): return residents(w).has(id)).size() == 1),"Every fight belongs to exactly one dimension")

# Save and come back on every day, on a real floor, in the first room and in front of the boss.
func every_day() -> void:
	Health.rigged = {}
	var texts := ["KRUMBACH","FAIRFAIR","SUNSHINE"]
	for day in range(1,2*Health.WORLDS.size()+2):
		var right := true
		for text in texts.map(func(t): return preload("res://seed.gd").tidy(t)).filter(func(t): return t != ""):
			start()
			h.seed_text = text
			h.day = day
			h.settle(Health.lay_out(text,day,Health.lay_out(text,day-1) if day > 1 else {}))
			for room in [h.order[0],4,Health.ECLIPSE]:
				h._arrive(room,false)
				game.advance(.3)
				var before: Dictionary = h.today()
				var slot = game.checkpoint
				slot.path = OS.get_temp_dir().path_join("days-%d.json" % OS.get_process_id())
				right = right and slot.save(game)
				start()
				game.checkpoint.path = slot.path
				right = right and game.checkpoint.resume(game) and h.day == day and h.level == room and h.today() == before and h.world == Health.world_of(day)
		check(right,"A run can be saved and goes on where it was on day %d" % day)

# play/?day=3
func later() -> void:
	start()
	h.seed_text = "FAIRFA23"
	h.skip_to(3)
	var plan := Health.lay_out("FAIRFA23",3,Health.lay_out("FAIRFA23",2,Health.lay_out("FAIRFA23",1)))
	check(h.day == 3 and h.world == 1 and h.today().fights == plan.fights and h.level == plan.order[0] and h.foes == [Health.full(h.cast_in(h.level)[0],1,3)] and h.bag.values().reduce(func(a,b): return a+b) == 5 and h.coins == 16 and game.stage().visible,"You can start on a later day, with what you would have found by then")

# Who stands in each seat, as you see it.
func seated(i: int) -> Node3D:
	return game.beast(i) if game.beast(i) else game.jellies[i]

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
		h._rooms[0].fill(0)
		h._arrive(2,false)
		var here := range(who.size()).map(seated)
		var stage: bool = here.all(func(one): return one.visible)
		for one in game.everybody()+game.jellies:
			stage = stage and one.visible == (one in here)
		# They have room: nobody stands inside anybody else.
		game.advance(1.6)
		for i in who.size():
			for j in i:
				var gap: Vector3 = (game.center_of(i)-game.center_of(j))/(game.girth_of(i)+game.girth_of(j))
				stage = stage and gap.length() > .95
		check(stage,label+"only they are here, each in their own place")
		# A throw into the sky wakes them all and hurts nobody.
		shoot(Vector3(0,3.6,.9))
		var overlap := 0
		var landed := {}
		var last := []
		for i in 60*(18+12*who.size()):
			h.player = 3
			game.advance(DT)
			var busy := range(who.size()).filter(func(k): return game.beast(k).busy() if game.beast(k) else game.brains[k].charging())
			overlap += 1 if busy.size() > 1 else 0
			for k in busy:
				if k not in last:
					landed[k] = landed.get(k,0)+1
			last = busy
		check(overlap == 0,label+"never two attacks at once")
		check(landed.size() == who.size() and landed.values().max() <= landed.values().min()*2+1,label+"everybody attacks, and nobody much more than the others")
		h.player = 3
		var drops: int = game.loot.size()
		var gained: int = h.xp
		var fell := true
		for k in range(who.size()-1,0,-1):
			# Far enough away that nobody pulls you onto a coin.
			game.camera.position.z = 8.6
			h.wound(9,k)
			game.advance(2.5)
			fell = fell and not h.depleted() and not seated(k).visible and seated(0).visible
			h.player = 3
		game.camera.position.z = 8.6
		h.wound(9,0)
		game.advance(2.6)
		var coins: int = game.loot.slice(drops).filter(func(pick): return pick.kind == 0).size()
		check(fell and h.portal_open and h.xp-gained == 10*who.size() and coins == who.size(),label+"they fall one by one, each with a coin")

func mixed_save() -> void:
	start()
	h.deal([3,8,2,6])
	h._rooms[0].fill(0)
	h._arrive(2,false)
	for i in 5:
		h.hit_foe()
	h.hit_foe(1)
	game.advance(1.6)
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("pool-%d.json" % OS.get_process_id())
	check(slot.save(game),"Save a mixed fight")
	start()
	check(slot.resume(game) and h.fights == [3,8,2,6] and h.jelly == 0 and h.twin == 4,"The same fights come back")
	check(not game.member(Health.CRAB).visible and game.twin.visible and game.first_health.title == "Crab" and game.second_health.title == "Jelly","With the same survivor")
	var data = slot.snapshot(game)
	data.fights = [1,1,2,3]
	check(not slot.valid(data),"A hand with a repeat is not a run")
	data.fights = [3,8,2,6]
	check(slot.valid(data),"But this one is")
	data.rooms[0] = [6]
	check(not slot.valid(data),"Nobody has more hearts than they were born with")

# You can leave a fight through the left portal. But if you come back, the door falls shut until you have faced three attacks.
func runaway() -> void:
	Health.rigged = {}
	start()
	h.start_over("SUNFLAKE")
	for item in [Items.DUCK,Items.UMBRELLA,Items.LITTLE_MOON,Items.GARLIC]:
		h.bag[item] = 1
	var second: int = h.order[1]
	h._rooms[h.order[0]-1].fill(0)
	h._arrive(second,false)
	check(h.shut == 0 and game.back_gate.visible and game.charms.peace > 0. and game.charms.sick > 0. and h.shelter(),"The first time the door is open, and everything works that works in every room")
	game.advance(1.)
	var fresh: Array = h.foes.duplicate()
	h.wound(fresh[0],0)
	h.wound(1,1)
	h.enter_portal(h.back())
	check(h.level == h.order[0] and h._rooms[second-1][0] == 0 and h._rooms[second-1][1] == fresh[1]-1,"You run. Who is gone stays gone, and who is hurt stays hurt: %s" % [h._rooms[second-1]])
	check(h.fled == 1<<second,"And the game remembers where you ran from")
	h.enter_portal(second)
	check(h.shut == 3 and not game.back_gate.visible and game.feedback == "The door fell shut behind you" and h.foes[1] == fresh[1]-1,"You come back, and the door falls shut")
	check(game.charms.peace == 0. and game.charms.sick < 0. and not h.shelter() and h.moon > 0.,"What works once in every room has worked")
	h.enter_portal(h.back())
	check(h.level == second,"There is no way out")
	game.on_lunge(false,1)
	game.on_lunge(false,1)
	check(not game.back_gate.visible and h.shut == 1,"Two attacks are not enough")
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("runaway-%d.json" % OS.get_process_id())
	check(slot.save(game),"Save it")
	var data: Dictionary = slot.read_slot(slot.path)
	check(int(data.fled) == 1<<second and data.for_fun,"Both are in the saved run")
	# A run from the version before this one doesn't know either of them.
	data = data.duplicate(true)
	data.version = 13
	data.grown = 2
	data.bag.append([Items.THREAD,1])
	data.erase("fled")
	data.erase("for_fun")
	data = slot.renew(data)
	check(slot.valid(data) and data.fled == 0 and not data.for_fun and data.grown == 2,"And an older run still loads, with all of its hearts")
	game.on_lunge(false,1)
	check(game.back_gate.visible and h.shut == 0,"After three of them it is open again")
	h.enter_portal(h.back())
	check(h.level == h.order[0],"And you can leave")
	h.sunrise()
	check(h.fled == 0,"Tomorrow nobody remembers")
	DirAccess.remove_absolute(slot.path)
	# Somebody closes the window.
	game.lineup.show()
	game.keep_run()
	check(not FileAccess.file_exists(slot.path),"While you choose who you are, there is no run to save")
	game.lineup.hide()
	game.keep_run()
	check(FileAccess.file_exists(slot.path) and slot.read_slot(slot.path).day == 2,"In the middle of one it is saved")
	for file in [slot.path,slot.path+".bak"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)

# A heart on your thread needs room for it. With enough contracts there is none, and a run with more hearts than you can have couldn't be saved.
func threads() -> void:
	start()
	h.start_over("SUNFLAKE")
	h.bag[Items.THREAD] = 1
	h.bag[Items.CONTRACT] = 4
	h.player = h.most()
	h._arrive(8,false)
	h.wound(h.foes[0])
	check(h.player == 1 and h.most() == 1 and h.grown == 1 and game.checkpoint.valid(game.checkpoint.snapshot(game)),"Four contracts, one heart, and the run can be saved: %d of %d" % [h.player,h.most()])
	h.bag.erase(Items.CONTRACT)
	h.start_over()
	check(h.player == 3 and h.grown == 0 and game.checkpoint.valid(game.checkpoint.snapshot(game)),"What has grown stays behind when a new run begins: %d hearts" % h.player)

# Files that somebody has edited, or that were never finished. The game doesn't take them, and it doesn't stumble.
func rubbish() -> void:
	start()
	h.start_over("SUNFLAKE")
	var slot = game.checkpoint
	var good: Dictionary = JSON.parse_string(JSON.stringify(slot.snapshot(game)))
	check(slot.valid(good),"This one is fine")
	var fine := true
	for key in good:
		for junk in [null,-7.,1e300,"",[[]],{"a":[1]},[[[1],2],["x",{}]],true]:
			for version in [7.,8.,9.,12.,13.,14.]:
				var bad: Dictionary = good.duplicate(true)
				bad.version = version
				bad[key] = junk
				# Whatever comes out is a run or it isn't. An error in between would leave neither.
				fine = fine and slot.valid(slot.renew(bad)) in [true,false]
	check(fine,"Rubbish in any place of it is no problem")

# A jelly does nothing before your first throw. That must not make it an easy prey for something that hits by itself.
func sleeper() -> void:
	start()
	h.start_over("SUNFLAKE")
	h.deal([0,8,2,6])
	h._rooms[h.order[0]-1].fill(0)
	h.order = [2,1,5,7]
	h._arrive(1,false)
	game.advance(6.)
	check(game.brains[0].phase == 0 and h.foes == [Health.full(Health.JELLY,1,1)],"It leaves you in peace")
	h.bag[Items.BABY] = 1
	game.update_tally()
	game.advance(6.)
	check(game.brains[0].phase != 0 and h.foes[0] < Health.full(Health.JELLY,1,1),"But when your Baby Sun hits it, it wakes up")
