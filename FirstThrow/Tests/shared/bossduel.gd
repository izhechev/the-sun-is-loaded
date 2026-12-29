# What the tests of the bosses of the other dimensions share. Every attack in every stage is played by somebody who stands still, by somebody who only walks
# from wall to wall, and by somebody who reads it. Then the fights in the real game: how they come in, their open mouths, what they lose, saving and winning.
extends SceneTree

const DT := 1./60.
const WALK := 2.
const SIDE := 1.55
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const RUNS := 40
var failed := 0
var passed := 0
var hits: Array = []
var game
var h
var l

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

# --- What each test fills in ---

func label() -> String:
	return "Bosses"

func expected() -> int:
	return 0

# By number in the game: title, name of its place, number of that place, day, dimension, the sound of its open mouth, and the two things it loses.
func kinds() -> Dictionary:
	return {}

# The room they wait in.
func room() -> int:
	return Health.ECLIPSE

func all_duels() -> void:
	pass

# What only these bosses do.
func special() -> void:
	pass

# Somebody who has understood it. It takes a fifth of a second to notice anything.
func clever(_it: Node3D, _at: Vector3, _way: Vector2) -> Vector2:
	return Vector2.ZERO

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	var only := OS.get_cmdline_user_args()
	if not "game" in only:
		all_duels()
	if not "duels" in only:
		for part in [arrival,throat,special,flags,saving,winning]:
			part.call()
		game.free()
	Health.rigged = {}
	await create_timer(.48).timeout
	print("%s — %d passed, %d failed" % [label(),passed,failed])
	quit(0 if failed == 0 and (passed == expected() or only) else 1)

# --- Duels ---

# One attack in one of its three stages, against somebody who starts here. `wish` says where they go, `leap` when they jump.
func duel(it: Node3D, act: int, from: Vector2, way: Vector2, wish: Callable, leap: Callable) -> int:
	var viewer := Vector3(from.x,2.,from.y)
	var height := 0.
	var air := -1.
	it.hearts = [it.most,it.most/2,it.most/5][it.stage]
	it.cancel()
	it.mercy = 0.
	it.prey = viewer
	it.pause = 99.
	for i in 24:
		way = wish.call(it,viewer,way)
		viewer = step(viewer,way)
		it.advance(DT,viewer,0.,true)
	hits.clear()
	it.start(act,viewer)
	for i in 1200:
		way = wish.call(it,viewer,way)
		viewer = step(viewer,way)
		var pull: Vector2 = it.tug()
		viewer.x = clampf(viewer.x+pull.x*DT,-SIDE,SIDE)
		viewer.z = clampf(viewer.z+pull.y*DT,4.55,9.4)
		if air < 0. and leap.call(it,viewer):
			air = 0.
		if air >= 0.:
			air += DT
			height = maxf(0.,4.*1.12*(air/.96)*(1.-air/.96))
			if air >= .96:
				air = -1.
				height = 0.
		viewer.y = 2.+height
		it.advance(DT,viewer,height,true)
		if it.act == it.REST:
			break
	return hits.count(true)

func step(viewer: Vector3, way: Vector2) -> Vector3:
	var go := way.limit_length(1.)*WALK*DT
	return Vector3(clampf(viewer.x+go.x,-SIDE,SIDE),viewer.y,clampf(viewer.z+go.y,4.55,9.4))

func stroll(_it: Node3D, at: Vector3, way: Vector2) -> Vector2:
	var go := way.x if way.x != 0. else 1.
	return Vector2(-go if absf(at.x) >= SIDE-.001 and signf(at.x) == go else go,0.)

func stand(_it: Node3D, _at: Vector3, _way: Vector2) -> Vector2:
	return Vector2.ZERO

func stay(_it: Node3D, _viewer: Vector3) -> bool:
	return false

func hop(it: Node3D, viewer: Vector3) -> bool:
	var eta: float = it.wave_eta(viewer)
	return eta >= 0. and eta < .42

func to(x: float, goal: float) -> float:
	return 0. if absf(goal-x) < .05 else signf(goal-x)

# The direction in which there is most room after so many seconds. If it is fine to stay, you stay.
func flee(at: Vector3, way: Vector2, room: Callable, left: float) -> Vector2:
	var best := Vector2.ZERO
	var most := -9.
	for k in 9:
		var go := Vector2.ZERO if k == 8 else Vector2.from_angle(k*PI/4.)
		var p := Vector2(at.x,at.z)
		for i in 12:
			p = (p+go*WALK*left/12.).clamp(Vector2(-SIDE,4.55),Vector2(SIDE,9.4))
		var least := minf(room.call(p),.30)+(.01 if go == way.limit_length(1.) else 0.)+(.02 if k == 8 else 0.)
		if least > most:
			most = least
			best = go
	return best

func share(kind: Script, act: int, stage: int, wish: Callable, leap: Callable) -> Array:
	var it: Node3D = kind.new()
	root.add_child(it)
	it.resolved.connect(func(hit: bool) -> void: hits.append(hit))
	it.enter(Vector3.ZERO,true,true)
	it.age = 4.
	it.stage = stage
	it.rng.seed = 11+act
	var struck := 0
	var most := 0
	for i in RUNS:
		var n := duel(it,act,Vector2(lerpf(-SIDE,SIDE,(i*.618)-floorf(i*.618)),[4.8,5.75,7.4][i%3]),Vector2(1. if i%2 else -1.,0.),wish,leap)
		struck += int(n > 0)
		most = maxi(most,n)
	it.free()
	return [struck/float(RUNS),most]

# `jumps`: a clever player needs his legs for it. `still`: it comes down everywhere but where you stand. `lazy_least`: so often it has to hit somebody who only walks up and down.
func duels(kind: Script, name: String, act: int, jumps := false, still := false, lazy_least := .45) -> void:
	# `-- duels broom` plays only the broom.
	var only := Array(OS.get_cmdline_user_args()).filter(func(word: String) -> bool: return word not in ["duels","game"])
	if only and name not in only:
		return
	for stage in 3:
		var idle := share(kind,act,stage,stand,stay)
		var lazy := share(kind,act,stage,stroll,stay)
		var good := share(kind,act,stage,clever,hop if jumps else stay)
		print("%s, stage %d: standing %.2f (at most %d hits), pacing %.2f (%d), clever %.2f" % [name,stage+1,idle[0],idle[1],lazy[0],lazy[1],good[0]])
		check(idle[0] == (0. if still else 1.),"%s and somebody who stands still in stage %d: %.2f" % [name,stage+1,idle[0]])
		check(lazy[0] > lazy_least,"Walking up and down beats the %s in stage %d: %.2f" % [name,stage+1,lazy[0]])
		check(good[0] == 0. and maxi(idle[1],lazy[1]) <= 2,"There is no way out of the %s in stage %d: %.2f, at most %d and %d hits" % [name,stage+1,good[0],idle[1],lazy[1]])

# --- In the real game ---

func start(kind: int) -> void:
	if is_instance_valid(game):
		game.free()
	Health.rigged = Health.CLASSIC.duplicate(true)
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.title.opening = false
	h = game.health
	h.day = kinds()[kind].day
	h.world = kinds()[kind].world
	h.looks[8] = maxi(0,Health.BOSSES.find(kind))
	h.looks[Health.SHOP] = int(kind == Health.PENKO)

func shoot(at: Vector3) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.camera.unproject_position(at)
	game._unhandled_input(event)

# Straight to the last room, with the boss in place and quiet.
func bottom(kind: int, share_left := 1.) -> void:
	start(kind)
	for i in 7:
		h._rooms[i].fill(0)
	h.fill()
	h.traps = []
	h._rooms[room()-1] = [maxi(1,int(h._rooms[room()-1][0]*share_left+.001))]
	h._arrive(room(),false)
	l = game.chief()
	l.pause = 99.
	game.advance(3.4)
	l.pause = 99.

func attack(act: int) -> void:
	l.cancel()
	l.pause = 99.
	l.start(act,game.camera.position)

# Until something is so, or it takes too long.
func until(done: Callable, long := 2.) -> bool:
	for i in int(long*60.):
		if done.call():
			return true
		game.advance(DT)
	return false

func arrival() -> void:
	for kind: int in kinds():
		start(kind)
		for i in 7:
			h._rooms[i].fill(0)
		h.fill()
		h._arrive(room(),false)
		game.advance(.1)
		l = game.chief()
		check(h.jelly == l.most and l.most == Health.full(kind,1,h.day) and l.most > 30 and l.TITLE == kinds()[kind].title and game.bar.title == l.TITLE and game.lair(kind).visible,"%s is there, in a place of its own" % kinds()[kind].title)
		check(preload("res://places.gd").ALL[h.place()].name == kinds()[kind].place and h.place() == kinds()[kind].number,"And that place is called %s" % kinds()[kind].place)
		check(l.radii() == Vector3.ZERO and l.act == l.REST,"Nobody can hit it before it is there")
		game.advance(2.9)
		check(l.radii() != Vector3.ZERO and l.daylight() == 0. and l.stage == 0,"Then it is there, and it is still night")
		check(game.seats() == 2+l.loose() and range(l.loose()).all(func(k: int) -> bool: return l.loose_size(k) == Vector3.ZERO),"There is nothing else to hit yet")
		var before: int = h.jelly
		shoot(l.center())
		game.advance(.8)
		check(h.jelly == before-1,"A sun costs it a heart")

func throat() -> void:
	for kind: int in kinds():
		bottom(kind)
		attack(l.gulp)
		game.advance(.8)
		check(l.gaping() and game.sight.bait_at.x > 0.,"The open mouth of %s is marked" % l.TITLE)
		check(game.girth_of(1) == l.GULLET,"And it is something to aim at")
		shoot(l.mouth())
		game.advance(.75)
		check(h.jelly == l.most-5 and l.act == l.CHOKE and game.feedback == l.CRY,"A sun in there costs five hearts")
		check(not game.foley.playing(kinds()[kind].sound),"And it is quiet")
		game.advance(l.stunned+.1)
		check(h.player == 3 and l.act == l.REST,"Nothing comes out of it any more")
		bottom(kind)
		attack(l.gulp)
		# Not everybody lets you stand in front of an open mouth.
		Input.action_press("walk_back")
		game.advance(l.breaths[0]+.05)
		Input.action_release("walk_back")
		check(l.act == l.gulp+1,"Whoever waits gets to see what is behind it")

# It loses a piece at two thirds and at one third.
func flags() -> void:
	for kind: int in kinds():
		bottom(kind,2./3.)
		h.jelly = l.most*2/3+1
		l.feel(h.jelly)
		l.cancel()
		l.stage = 0
		l.trim()
		var pieces: Array = kinds()[kind].pieces.map(func(piece: String) -> Node3D: return l.parts[piece])
		check(pieces.all(func(piece: Node3D) -> bool: return piece.visible),"%s has both of them" % l.TITLE)
		h.player = 2
		shoot(l.center())
		check(until(func() -> bool: return l.stage == 1,1.5) and l.act == l.ROAR and not pieces[0].visible and pieces[1].visible,"At two thirds the first one is gone")
		check(game.loot.size() == 1 and game.loot[0].kind == Items.HEART,"A heart falls down if you need one")
		game.advance(1.8)
		var night: float = l.daylight()
		h.wound(h.jelly-l.most/3,0)
		check(l.stage == 2 and not pieces[1].visible,"The other one at one third")
		game.advance(3.)
		check(l.daylight() > night+.1 and game.lair(kind).dawn == l.daylight(),"And it gets lighter: %.2f, %.2f" % [night,l.daylight()])
		l.cancel()
		l.pause = 99.
		h.bag = {Items.FREEZE:1}
		h.used = {}
		game.use_power(Items.FREEZE)
		var age: float = l.age
		game.advance(2.5)
		check(l.age == age,"Solar Eclipse holds it")

func saving() -> void:
	for kind: int in kinds():
		bottom(kind,.5)
		var left: int = h.jelly
		var day: int = h.day
		var slot = game.checkpoint
		slot.path = OS.get_temp_dir().path_join("boss-%d.json" % OS.get_process_id())
		check(slot.save(game),"Save in the middle of the fight with %s" % l.TITLE)
		Health.rigged = {}
		game.free()
		game = load("res://first_throw.tscn").instantiate()
		root.add_child(game)
		game.set_physics_process(false)
		h = game.health
		game.checkpoint.path = slot.path
		check(game.checkpoint.resume(game) and h.level == room() and h.jelly == left and h.day == day and h.world == kinds()[kind].world and game.lair(kind).visible,"Resume in the same place with the same health")
		l = game.chief()
		check(l.TITLE == kinds()[kind].title and l.alive and l.stage == 1 and l.daylight() > .15,"And it has lost what it had lost")
		DirAccess.remove_absolute(slot.path)

func winning() -> void:
	for kind: int in kinds():
		bottom(kind,.05)
		h.jelly = 2
		var day: int = h.day
		h.player = 2
		h.coins = 4
		h.hit_foe()
		Health.rigged = {}
		h.hit_foe()
		check(h.depleted() and not l.alive and h.xp == 50 and game.death_length > 3.,"The last heart of %s" % l.TITLE)
		check(game.loot.size() == 7 and game.loot.any(func(pick: Node3D) -> bool: return pick.kind == h.gifts[4]),"A hoard and a treasure")
		game.advance(5.)
		check(h.portal_open and game.portal.visible and game.lair(kind).dawn > .95,"It is day, and there is a way on")
		Input.action_press("walk_forward")
		game.advance(2.8)
		Input.action_release("walk_forward")
		check(h.day == day+1 and h.world == (day/2)%Health.WORLDS.size() and h.level == h.order[0],"The next morning: day %d in %s" % [h.day,Health.WORLDS[h.world].name])

