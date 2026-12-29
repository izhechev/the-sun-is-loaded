# The traps: which rooms get one, whose turn it is, what each of them does to you and how you get out of its way.
extends SceneTree

const Health := preload("res://health.gd")
const Trap := preload("res://trap.gd")
const DT := 1./60.
const NAMES := {1:"creeper",2:"blade",4:"thorns",5:"fire",7:"eye"}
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

# A game in this room, with its trap in it. `fight` is who is there, by number in the pool.
func enter(room: int, fight := 0, trapped := true) -> void:
	if is_instance_valid(game):
		game.queue_free()
	Health.rig([0,4,1,5])
	Health.rigged.order = [7,2,5,1] if room != 7 else [1,2,5,7]
	var first: int = Health.rigged.order[0]
	Health.rigged.doors = {3:first,4:first,6:2}
	Health.rigged.fights[maxi(0,Health.ARENAS.find(room))] = fight
	Health.rigged.traps = [room] if trapped else []
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	if room in Health.ARENAS:
		h._arrive(room,false)
	else:
		for i in 7:
			h._rooms[i].fill(0)
		h._arrive(room,false)
	game.advance(1.)

# Keep the monsters out of it, so only the trap can hurt you.
func alone() -> void:
	game.breath = 99.
	for i in 2:
		var foe = game.beast(i)
		if foe:
			foe.cancel()

# Let the trap begin its next attack, with you at `at`.
func wake(at: Vector2) -> void:
	for i in 400:
		alone()
		for brain in [game.motion,game.other]:
			if brain.phase != game.Motion.Phase.SETTLE:
				brain.enter(game.Motion.Phase.SETTLE,9.)
		game.trap.wait = 9.
		if game.trap.phase == Trap.Phase.REST:
			break
		game.advance(DT)
	game.camera.position.x = at.x
	game.camera.position.z = at.y
	game.trap.wait = 0.
	game.breath = 0.
	for i in 400:
		game.advance(DT)
		if game.trap.busy():
			return

func step(seconds: float) -> void:
	for i in roundi(seconds/DT):
		game.advance(DT)

# Walk with these keys until `done` says stop.
func walk(keys: Array, done: Callable, most := 6.) -> float:
	for key in keys:
		Input.action_press(key)
	var t := 0.
	while t < most and not done.call():
		game.advance(DT)
		t += DT
	for key in keys:
		Input.action_release(key)
	return t

func jump() -> void:
	game.footwork.request_jump()

# Until the attack is over.
func finish() -> void:
	for i in 600:
		if not game.trap.busy():
			return
		game.advance(DT)

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	dealing()
	saving()
	turns()
	blade()
	fire()
	eye()
	creeper()
	thorns()
	mercy()
	voices()
	if is_instance_valid(game):
		game.free()
	print("Traps — %d passed, %d failed" % [passed,failed])
	quit(1 if failed else 0)

# --- Which rooms have one ---

func dealing() -> void:
	Health.rigged = {}
	var seen := {}
	var wrong := 0
	var pairs := {}
	for i in 3000:
		var plan := Health.lay_out(preload("res://seed.gd").fresh(),1)
		var list: Array = plan.traps
		if list.size() != 2 or list[0] == list[1] or plan.order[0] in list or list.any(func(room: int) -> bool: return not NAMES.has(room)):
			wrong += 1
		for room in list:
			seen[room] = seen.get(room,0)+1
		pairs[[mini(list[0],list[1]),maxi(list[0],list[1])]] = true
	check(wrong == 0,"%d of 3000 floors have the wrong number of traps, or one in the first room" % wrong)
	check(seen.size() == 5,"Not every trap turns up")
	check(pairs.size() == 10,"Not every two traps turn up together")
	check(seen[4] > 1300 and seen[4] < 1700,"The Thorn Vault is trapped too often or too rarely")
	for room in Health.ARENAS:
		check(seen[room] > 950 and seen[room] < 1300,"%s turns up too often or too rarely: %d" % [NAMES[room],seen[room]])
	var a := Health.lay_out("ABCDEFGH",1)
	check(a.traps == Health.lay_out("ABCDEFGH",1).traps,"One seed deals two different pairs of traps")
	check(Health.lay_out("ABCDEFGH",2,a).traps.size() == 2,"The second day has no traps")
	# The website deals the same floors from the same seeds (docs/site.js), and its film plays this one.
	var film := Health.lay_out("VHXP4ARV",1)
	check(film.order == [7,1,5,2] and film.doors == {3:7,4:7,6:5} and film.looks == {1:1,2:1,5:2,7:2,8:0,9:3,6:0} and film.fights == [47,37,29,13] and film.traps == [2,4] and film.hidden == 5 and film.corn == [7],
		"Seed VHXP 4ARV deals another floor than on the website")
	# The tests of everything else play on the old floor, and nothing there is trapped.
	Health.rig([0,4,1,5])
	check(Health.lay_out("ABCDEFGH",1).get("traps",[]).is_empty(),"The classic floor has traps")
	enter(2,0,false)
	check(game.trap == null and game.traps.values().all(func(device: Trap) -> bool: return not device.visible),"A trap in a room that has none")
	check(game.title.danger == "","The title warns of a trap that isn't there")
	step(20.)
	check(game.traps.values().all(func(device: Trap) -> bool: return not device.busy()),"A trap strikes in a room that has none")
	for room in NAMES:
		enter(room)
		check(game.trap == game.traps[room] and game.trap.visible and game.trap.armed,"The %s is not there" % NAMES[room])
		check(game.title.danger == game.trap.card and game.trap.card != "","The title doesn't warn of the %s" % NAMES[room])
		for sound in game.trap.cues:
			check(game.foley.SOUNDS.has(sound),"%s has no sound" % sound)

func saving() -> void:
	enter(2,4)
	var keeper = game.checkpoint
	keeper.path = "user://trap_test.json"
	h.traps = [2,4]
	check(keeper.save(game),"A run with traps can't be saved")
	var data: Dictionary = keeper.read_slot(keeper.path)
	check(data.version == keeper.VERSION and Health.numbers(data.traps) == [2,4],"The save doesn't know the traps")
	h.traps = []
	check(keeper.resume(game) and h.traps == [2,4] and game.trap == game.traps[2] and game.trap.armed,"The traps are gone after loading")
	var good: Dictionary = keeper.snapshot(game)
	check(keeper.valid(good),"A good save is refused")
	var first: int = h.order[0]
	for bad in [[2],[2,2],[2,4,5],[first,4],[2,3],[2,6],[2,8],"2,4",null,[2,"4"],[2.5,4]]:
		var copy: Dictionary = good.duplicate(true)
		copy.traps = bad
		check(not keeper.valid(copy),"A save with the traps %s is accepted" % str(bad))
	# Runs from version 5 have none and still load.
	var old: Dictionary = good.duplicate(true)
	old.erase("traps")
	check(not keeper.valid(old),"A new run may leave out its traps")
	old.version = 5
	old.rooms = old.rooms.map(func(hearts: Array) -> Array: return (hearts+[0,0]).slice(0,2))
	old.looks = old.looks.slice(0,4)
	old.loot = []
	old.merge({"power":2,"bonus":0,"pocket":-1,"spent":true,"gifts":[1,2,3]},true)
	for key in ["bag","used","sold","bitten"]:
		old.erase(key)
	var fresh: Dictionary = keeper.renew(old)
	check(keeper.valid(fresh) and fresh.traps.is_empty() and fresh.used == [[Health.Items.NOVA,1]],"A run from version 5 no longer loads")
	var none: Dictionary = good.duplicate(true)
	none.traps = []
	check(keeper.valid(none),"A run without traps can't be saved again")
	for end in ["",".bak",".tmp"]:
		if FileAccess.file_exists(keeper.path+end):
			DirAccess.remove_absolute(keeper.path+end)

# --- One thing at a time ---

func turns() -> void:
	for entry in [[2,0],[2,10],[2,4],[5,1],[5,6],[7,2],[7,5],[1,0],[1,4],[1,6]]:
		var room: int = entry[0]
		enter(room,entry[1])
		var traps := 0
		var blows := 0
		var clash := 0
		var early := 0.
		var was := false
		var before := [false,false]
		var since := 9.
		for i in 60*60:
			h.player = 3
			# A jelly only gets angry when you throw. High over their heads, so nobody falls.
			if i%130 == 60:
				game.pitch = .6
				game.update_view()
				game._unhandled_input(click())
			game.advance(DT)
			var busy: bool = game.trap.busy()
			since += DT
			if busy and not was:
				traps += 1
				if traps == 1:
					early = i*DT
				if game.striking(0) or game.striking(1):
					clash += 1
			if was and not busy:
				since = 0.
			for k in 2:
				var now: bool = game.striking(k)
				if now and not before[k]:
					blows += 1
					# They leave you a moment after the trap.
					if busy or since < .70:
						clash += 1
				before[k] = now
			was = busy
		var label := "%s with fight %d" % [NAMES[room],entry[1]]
		check(clash == 0,"%s: %d attacks at the same time" % [label,clash])
		check(traps >= 5 and traps <= 10,"%s strikes %d times in a minute" % [label,traps])
		check(blows >= traps,"%s: the monsters only got %d turns" % [label,blows])
		check(early > 2.,"%s strikes after %.1f s" % [label,early])
	# While the room is frozen, so is the trap.
	enter(2,0)
	wake(Vector2(0,5.75))
	step(.5)
	h.freeze = 3.
	var clock: float = game.trap.clock
	var at: Vector3 = game.trap.model.position
	step(2.)
	check(game.trap.clock == clock and game.trap.model.position == at,"The blade moves while time stands still")
	step(1.2)
	check(game.trap.clock > clock,"The blade stays frozen")

# How many hearts you lose while the attack runs.
func loss(room: int, at: Vector2, act: Callable, fight := 0) -> int:
	if not is_instance_valid(game) or h.level != room or game.cast != Health.POOL[fight]:
		enter(room,fight)
	wake(at)
	h.player = 3
	act.call()
	finish()
	step(.5)
	return 3-h.player

# --- Each of them ---

func blade() -> void:
	check(loss(2,Vector2(0,5.75),func() -> void: pass) == 1,"The blade doesn't cut you, or cuts twice")
	check(loss(2,Vector2(1.5,8.8),func() -> void: pass) == 1,"The blade doesn't find you in the corner")
	check(loss(2,Vector2(0,5.75),func() -> void:
		walk([],func() -> bool: return game.trap.phase == Trap.Phase.STRIKE)
		step(.25)
		jump()) == 1,"You can jump over a blade that flies at your chest")
	# Out of the lane in time, from everywhere, also on a bad trip.
	var late := 0
	for x in [-1.5,-.8,0.,.8,1.5]:
		for z in [4.7,5.75,9.2]:
			for slow in [false,true]:
				var key := "walk_left" if x > 0. else "walk_right"
				var lost := loss(2,Vector2(x,z),func() -> void:
					h.active_effect = 0 if slow else -1
					h.good = false
					# You see it, and a third of a second later you move.
					step(game.trap.times[1]*game.trap.LOCK+.34)
					var from: float = game.camera.position.x
					walk([key],func() -> bool: return absf(game.camera.position.x-from) > .95))
				late += lost
	check(late == 0,"%d times the blade can't be avoided" % late)
	h.active_effect = -1
	# The lane on the floor is exactly what it reaches: its edge still counts, a hand's breadth further doesn't.
	for entry in [[.50,1],[.74,0]]:
		for key in ["walk_left","walk_right"]:
			check(loss(2,Vector2(0,5.75),func() -> void:
				step(game.trap.times[1]*game.trap.LOCK+.05)
				var goal: float = entry[0]
				walk([key],func() -> bool: return absf(game.camera.position.x) > goal-.02)) == entry[1],"The blade %s you %.2f m beside its lane" % ["misses" if entry[1] else "hits",entry[0]])
	# It comes back through the same lane.
	check(loss(2,Vector2(0,5.75),func() -> void:
		step(.9)
		walk(["walk_right"],func() -> bool: return game.camera.position.x > .80)
		walk([],func() -> bool: return game.trap.phase == Trap.Phase.STRIKE and game.trap.clock > .74)
		walk(["walk_left"],func() -> bool: return game.camera.position.x < .1)) == 1,"Nothing happens when you step back too early")
	var trap = game.trap
	wake(Vector2(0,5.75))
	finish()
	step(1.2)
	check(trap.phase == Trap.Phase.REST and trap.model.position.is_equal_approx(trap.BED) and is_zero_approx(trap.spin),"The blade doesn't fit its bed")
	check(not trap.lane.visible,"The lane stays on the floor")
	# What the floor shows is what it reaches.
	check(is_equal_approx(trap.lane.scale.x,trap.HALF*2.),"The lane is not as wide as the blade")

func fire() -> void:
	enter(5,1)
	var trap = game.trap
	var wrong := 0
	var seen := {}
	for i in 24:
		wake(Vector2(0,5.75))
		var dark: int = trap.dark
		seen[dark] = true
		h.player = 3
		game.camera.position.x = trap.LANES[i%3]
		finish()
		if (3-h.player) != (0 if i%3 == dark else 1):
			wrong += 1
		step(.7)
	check(wrong == 0,"%d fires burn the wrong gutter" % wrong)
	check(seen.size() == 3,"The dark gutter is always the same")
	# From one wall to the other, on a bad trip, a third of a second after the first sign.
	var late := 0
	for x in [-1.5,1.5]:
		for z in [4.7,9.2]:
			for i in 7:
				h.player = 3
				h.active_effect = 0
				h.good = false
				wake(Vector2(x,z))
				step(.34)
				var goal: float = trap.LANES[trap.dark]
				walk(["walk_right" if goal > game.camera.position.x else "walk_left"],func() -> bool: return absf(game.camera.position.x-goal) < .10,1.6)
				finish()
				late += 3-h.player
				step(.7)
	h.active_effect = -1
	check(late == 0,"%d fires can't be avoided" % late)
	h.player = 3
	wake(Vector2(0,5.75))
	game.camera.position.x = trap.LANES[(trap.dark+1)%3]
	walk([],func() -> bool: return trap.phase == Trap.Phase.STRIKE)
	jump()
	finish()
	check(h.player == 2,"You can jump over a wall of fire")
	step(1.)
	check(trap.fires.all(func(row: Array) -> bool: return row.all(func(flame) -> bool: return not flame.visible)),"It keeps burning")
	check(trap.marks.all(func(lane) -> bool: return not lane.visible),"The marks stay on the floor")

func eye() -> void:
	var open := func() -> bool: return game.trap.phase == Trap.Phase.STRIKE
	check(loss(7,Vector2(0,5.75),func() -> void: pass,2) == 0,"The eye hurts you although you stand still")
	check(loss(7,Vector2(0,5.75),func() -> void:
		walk([],open)
		step(.5)
		walk(["walk_left"],func() -> bool: return false,.3),2) == 1,"The eye doesn't see you walk")
	check(loss(7,Vector2(0,5.75),func() -> void:
		walk([],open)
		step(.5)
		jump(),2) == 1,"The eye doesn't see you jump")
	check(loss(7,Vector2(0,5.75),func() -> void:
		walk(["walk_right"],open)
		step(.2),2) == 0,"There is no time to let go of the keys")
	check(loss(7,Vector2(1.,7.),func() -> void:
		walk(["walk_left"],func() -> bool: return game.trap.clock > 1.1)
		walk([],open)
		step(.4)
		game._unhandled_input(click()),2) == 0,"You may not even throw while it stares")
	# An eclipse stops the eye too. Whatever you do in those three seconds, it didn't see.
	check(loss(7,Vector2(0,5.75),func() -> void:
		walk([],open)
		step(.5)
		check(game.trap.glare() > .5,"You don't see that you stand in its light")
		h.freeze = 1.
		step(.1)
		check(game.hint.message.contains("You can move") and not game.hint.warning and game.trap.glare() == 0.,"The hint doesn't say that you may move now")
		walk(["walk_left"],func() -> bool: return h.freeze <= .02,3.),2) == 0,"The eye saw you although it was frozen")
	check(loss(7,Vector2(0,5.75),func() -> void:
		walk([],open)
		step(.3)
		h.freeze = .5
		step(.9)
		walk(["walk_left"],func() -> bool: return false,.3),2) == 1,"After an eclipse the eye is blind")
	step(2.)
	check(game.trap.model.position.is_equal_approx(game.trap.SOCKET) or game.trap.model.position.distance_to(game.trap.SOCKET) < .1,"The eye doesn't go home")
	check(game.trap.upper.rotation.x == 0. and not game.trap.ray.visible,"The eye doesn't shut")

func click() -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = root.get_visible_rect().get_center()
	return event

func creeper() -> void:
	var sides := {}
	var missed := 0
	var hurt := 0
	var off := 0.
	for fight in [0,4]:
		enter(1,fight)
		var trap = game.trap
		for at in [Vector2(0,5.75),Vector2(-1.5,4.6),Vector2(1.5,4.6),Vector2(-1.5,9.3),Vector2(1.5,9.3),Vector2(0,7.5)]:
			for i in 4:
				# You stand there.
				h.player = 3
				wake(at)
				var said: float = trap.wave_eta(game.camera.position)
				var took := 0.
				while trap.busy() and h.player == 3:
					game.advance(DT)
					took += DT
				if h.player != 2:
					missed += 1
				off = maxf(off,absf(took-said))
				sides[trap.side] = true
				finish()
				step(.4)
				# You jump when it says so.
				h.player = 3
				wake(at)
				walk([],func() -> bool: return trap.wave_eta(game.camera.position) < .50)
				jump()
				finish()
				hurt += 3-h.player
				step(1.5)
	check(missed == 0,"%d times the creeper goes past you" % missed)
	check(hurt == 0,"%d times it gets you in the air" % hurt)
	check(off < .06,"The countdown is %.2f s wrong" % off)
	check(sides.size() == 2,"It always comes from the same side")
	# Too early is no good either.
	h.player = 3
	wake(Vector2(0,5.75))
	jump()
	finish()
	check(h.player == 2,"A jump at the very beginning saves you")
	step(1.6)
	check(not game.trap.model.visible,"It doesn't go back into the pond")

func thorns() -> void:
	enter(4)
	var trap = game.trap
	check(is_equal_approx(game.camera.position.z,trap.START),"You start too close to the thorns")
	# Walk on without looking: they stop you, and you don't get through before they sink.
	h.player = 3
	var through := 0
	var stings := 0
	for i in 12:
		game.camera.position.z = trap.START
		h.player = 3
		trap.age = i*trap.CYCLE/12.
		var before: float = game.camera.position.z
		Input.action_press("walk_forward")
		for k in roundi(2.2/DT):
			game.advance(DT)
			for row in 2:
				var wall: float = trap.ROWS[row]
				if trap.rise[row] > .5 and before > wall and game.camera.position.z <= wall:
					through += 1
			before = game.camera.position.z
		Input.action_release("walk_forward")
		stings += 3-h.player
		game.advance(.4)
		h.claimed = 0
		trap.arm(0,true)
		for pick in game.loot:
			pick.queue_free()
		game.loot.clear()
	check(through == 0,"%d steps through standing thorns" % through)
	check(stings >= 1,"The thorns never sting anybody")
	# Wait until they sink, then walk. Also on a bad trip.
	for slow in [false,true]:
		enter(4)
		trap = game.trap
		h.active_effect = 0 if slow else -1
		h.good = false
		walk([],func() -> bool: return trap.rise[1] == 0. and trap.age > trap.CYCLE and fposmod(trap.age,trap.CYCLE) > 2.)
		walk(["walk_forward"],func() -> bool: return h.rewarded(),4.)
		check(h.rewarded() and h.player == 3,"You can't walk through after they sank%s" % (" on a bad trip" if slow else ""))
		step(1.)
		check(trap.rise == [0.,0.] and not trap.armed,"The thorns don't stay down after you have the crystal")
		walk(["walk_back"],func() -> bool: return game.camera.position.z > 6.5,4.)
		step(5.)
		check(h.player == 3 and game.camera.position.z > 6.,"The way back is not free")
	# They never take the last heart. They only push.
	enter(4)
	trap = game.trap
	for side in [1.,-1.]:
		h.player = 1
		trap.stung = [false,false]
		trap.age = trap.CYCLE+.3
		game.camera.position.z = trap.ROWS[0]+.12*side
		step(.8)
		check(h.player == 1,"The thorns take your last heart")
		check((game.camera.position.z-trap.ROWS[0])*side >= trap.REACH-.02,"You stand in the thorns")
	h.player = 3
	h.bag = {h.Items.SHIELD:1}
	trap.stung = [false,false]
	trap.age = trap.CYCLE*3.+.3
	game.camera.position.z = trap.ROWS[0]+.12
	step(.8)
	check(h.player == 3 and h.bag.is_empty(),"The shield doesn't stop a thorn")

# --- What all of them have in common ---

func mercy() -> void:
	for entry in [[2,0],[5,1],[1,0]]:
		var room: int = entry[0]
		enter(room,entry[1])
		var trap = game.trap
		var trouble := func() -> void:
			if room == 5:
				game.camera.position.x = game.trap.LANES[(game.trap.dark+1)%3]
		# A shield takes the blow.
		h.player = 3
		h.bag = {h.Items.SHIELD:1}
		wake(Vector2(0,5.75))
		trouble.call()
		finish()
		check(h.player == 3 and h.bag.is_empty(),"The shield doesn't stop the %s" % NAMES[room])
		# The last monster falls in the middle of an attack: it breaks off.
		h.player = 3
		wake(Vector2(0,5.75))
		trouble.call()
		walk([],func() -> bool: return trap.warning() > .8)
		h.wound(99)
		h.wound(99,1)
		step(.05)
		check(not trap.busy(),"The %s doesn't break off" % NAMES[room])
		step(4.)
		check(h.player == 3 and not trap.busy() and not trap.armed,"The %s goes on without monsters" % NAMES[room])
		check(h.portal_open,"The doors stay shut behind the %s" % NAMES[room])
		quiet(room)
		step(12.)
		check(trap.phase == Trap.Phase.REST,"The %s wakes up in an empty room" % NAMES[room])
		# When you come back it is still there, and still quiet.
		h._rooms[room-1].fill(0)
		h._arrive(room,false)
		check(trap.visible and not trap.armed and game.title.danger == "","The %s is not at rest when you come back" % NAMES[room])
		# Your last heart: a new run, and nothing left of the trap.
		enter(room,entry[1])
		trap = game.trap
		h.player = 1
		wake(Vector2(0,5.75))
		trouble.call()
		walk([],func() -> bool: return h.player == 0,4.)
		check(h.player == 0,"The %s spares your last heart" % NAMES[room])
		step(2.5)
		check(h.player == 3 and h.level == h.order[0] and game.trap == null and not trap.visible,"After the %s no new run begins" % NAMES[room])
	# The same for the eye, which has nothing to say either once everybody is gone.
	enter(7,2)
	wake(Vector2(0,5.75))
	walk([],func() -> bool: return game.trap.phase == Trap.Phase.STRIKE)
	step(.4)
	h.wound(99)
	h.wound(99,1)
	step(4.)
	check(h.portal_open and not game.trap.armed and not game.trap.busy(),"The eye goes on without monsters")
	quiet(7)
	# A hit makes them laugh.
	enter(2,0)
	wake(Vector2(0,5.75))
	walk([],func() -> bool: return h.player == 2)
	check(game.jelly.nerves.laugh > .5,"Nobody laughs")
	check(game.feedback == "Hit!","The screen doesn't say what happened")

# The room is won: from now on the hint talks about the doors.
func quiet(room: int) -> void:
	check(game.hint.visible and not game.hint.warning and game.hint.message == game.way_out(),
		"The room is won and the hint still says \"%s\" in the room of the %s" % [game.hint.message,NAMES[room]])

# You hear every trap wake up, strike and go home, each time in the same order.
func voices() -> void:
	var songs := {1:["creeper_rise","creeper_slam","creeper_sweep","creeper_sink"],2:["blade_wake","blade_aim","blade_fly","blade_bed"],
		5:["fire_hiss","fire_burst"],7:["eye_wake","eye_stare","eye_shut"],4:["thorns_stir","thorns_up","thorns_up","thorns_down"]}
	for room in songs:
		enter(room,2 if room == 7 else 0)
		var heard := []
		var own: Array = game.foley.SOUNDS.keys().filter(func(sound: String) -> bool: return sound.begins_with(NAMES[room]+"_"))
		if room == 4:
			game.trap.age = game.trap.CYCLE*2.-.1
		game.foley.heard.connect(func(sound: String) -> void:
			if sound in own:
				heard.append(sound))
		if room == 4:
			step(3.)
		else:
			wake(Vector2(0,5.75))
			finish()
			step(1.)
		check(heard == songs[room],"The %s sounds like %s" % [NAMES[room],heard])
		check(own.all(func(sound: String) -> bool: return sound in songs[room]),"The %s has a sound that nobody hears" % NAMES[room])
	# When you leave in the middle of it, you leave its noise behind.
	enter(5,1)
	wake(Vector2(0,5.75))
	step(.5)
	check(game.foley.playing("fire_hiss"),"The gas makes no noise")
	h.enter_portal()
	check(h.level != 5 and not game.foley.playing("fire_hiss") and not game.traps[5].visible,"The forge follows you into the next room")
