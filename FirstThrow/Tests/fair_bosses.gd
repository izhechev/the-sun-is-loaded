# The two bosses of the Night Fair. Every attack in every stage is played by somebody who stands still, by somebody who only walks from wall to wall,
# and by somebody who reads it. Then the fights in the real game: how they come in, their open mouths, what you can hit back, what they lose, saving and winning.
extends SceneTree

const DT := 1./60.
const WALK := 2.
const SIDE := 1.55
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Top := preload("res://fair/big_top.gd")
const Pup := preload("res://fair/puppeteer.gd")
const RUNS := 40
const EXPECTED := 165
var failed := 0
var passed := 0
var hits: Array = []
var thrown := 0.
var game
var h
var l

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func _initialize() -> void:
	await process_frame
	var only := OS.get_cmdline_user_args()
	if not "game" in only:
		all_duels()
	if not "duels" in only:
		for part in [arrival,throat,returned,flags,saving,winning,losing]:
			part.call()
		game.free()
	Health.rigged = {}
	await create_timer(.48).timeout
	print("Fair bosses — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and (passed == EXPECTED or only) else 1)

func all_duels() -> void:
	duels(Top,"lights",Top.LIGHTS)
	duels(Top,"clubs",Top.CLUBS)
	duels(Top,"ball",Top.BALL)
	duels(Top,"rope",Top.SKIP)
	duels(Top,"parade",Top.OPEN)
	duels(Pup,"clap",Pup.CLAP)
	duels(Pup,"threads",Pup.THREADS)
	duels(Pup,"pull",Pup.PULL)
	duels(Pup,"king",Pup.KING)
	duels(Pup,"house",Pup.LAUGH)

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

# Somebody who has understood it. It takes a fifth of a second to notice anything.
func clever(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
	if it is Top:
		match it.act:
			Top.LIGHTS:
				var t: float = it.clock-it.ROLL[it.stage]
				if t < .18:
					return Vector2.ZERO
				return flee(at,way,func(p: Vector2) -> float: return range(it.BEAMS[it.stage]).map(func(i: int) -> float: return p.distance_to(Vector2(it.lights[i].at.x,it.lights[i].at.z))-it.LIT).min(),maxf(.02,it.STOP-t))
			Top.BALL:
				var due: Array = it.balls.filter(func(ball: Dictionary) -> bool: return ball.state == 1 and ball.clock > .18)
				if due.is_empty():
					return Vector2.ZERO
				# First out from under the one that comes down next, and if possible away from the other one as well.
				due.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.clock > b.clock)
				return flee(at,way,func(p: Vector2) -> float:
					var room := 0.
					for k in due.size():
						room += [1.,.3,.1,.05][k]*minf(.21,p.distance_to(Vector2(due[k].to.x,due[k].to.z))-it.HEAVY)
					return room,maxf(.02,it.FLIGHT[it.stage]-due[0].clock))
			Top.PARADE:
				if it.clock < (it.round_-1)*it.ROW_GAP[it.stage]+.18:
					return way
				return Vector2(to(at.x,it.COLUMN[it.free]),0.)
	if it is Pup:
		match it.act:
			Pup.CLAP:
				if it.clock < it.AIM[it.stage]-it.STILL+.18:
					return Vector2.ZERO
				return flee(at,way,func(p: Vector2) -> float: return absf(p.x-it.spot)-it.HALF,maxf(.02,it.AIM[it.stage]-it.clock))
			Pup.PULL:
				if it.clock < .18:
					return Vector2.ZERO
				return Vector2(0.,1.) if it.forward else Vector2(-it.side,0.)
			Pup.KING:
				# One throw takes a while.
				thrown += DT
				if thrown > .85 and it.clock > .5 and it.king_dizzy <= 0. and it.king_left > 0:
					thrown = 0.
					it.knock(1)
			Pup.FACADE:
				if it.clock < .20:
					return Vector2.ZERO
				return Vector2(to(at.x,it.window_at),0.)
	return Vector2.ZERO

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

func duels(kind: Script, name: String, act: int) -> void:
	for stage in 3:
		var jumps: bool = (kind == Top and act == Top.SKIP) or (kind == Pup and act == Pup.THREADS)
		# The clubs come down everywhere but where you stand.
		var still: bool = kind == Top and act == Top.CLUBS
		var idle := share(kind,act,stage,stand,stay)
		var lazy := share(kind,act,stage,stroll,stay)
		var good := share(kind,act,stage,clever,hop if jumps else stay)
		print("%s, stage %d: standing %.2f (at most %d hits), pacing %.2f (%d), clever %.2f" % [name,stage+1,idle[0],idle[1],lazy[0],lazy[1],good[0]])
		check(idle[0] == (0. if still else 1.),"%s and somebody who stands still in stage %d: %.2f" % [name,stage+1,idle[0]])
		check(lazy[0] > (.3 if kind == Top and act == Top.BALL else .45),"Walking up and down beats the %s in stage %d: %.2f" % [name,stage+1,lazy[0]])
		check(good[0] == 0. and maxi(idle[1],lazy[1]) <= 2,"There is no way out of the %s in stage %d: %.2f, at most %d and %d hits" % [name,stage+1,good[0],idle[1],lazy[1]])

# --- In the real game ---

const KINDS := {Health.BIG_TOP:["The Big Top","The Sawdust Ring",3,"top"],Health.PUPPETEER:["The Puppeteer","The Grand Stage",4,"pup"]}

func start(kind: int) -> void:
	if is_instance_valid(game):
		game.free()
	Health.rigged = Health.CLASSIC.duplicate(true)
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.title.opening = false
	h = game.health
	h.day = KINDS[kind][2]
	h.world = 1
	h.looks[8] = Health.BOSSES.find(kind)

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
	h._rooms[7] = [maxi(1,int(h._rooms[7][0]*share_left+.001))]
	h._arrive(8,false)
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
	for kind in KINDS:
		start(kind)
		for i in 7:
			h._rooms[i].fill(0)
		h.fill()
		h._arrive(8,false)
		game.advance(.1)
		l = game.chief()
		check(h.jelly == l.most and l.most == Health.full(kind,1,h.day) and l.most > 30 and l.TITLE == KINDS[kind][0] and game.bar.title == l.TITLE and game.lair(kind).visible,"%s is there, in a place of its own" % KINDS[kind][0])
		check(preload("res://places.gd").ALL[h.place()].name == KINDS[kind][1] and h.place() == [48,58][kind-Health.BIG_TOP],"And that place is called %s" % KINDS[kind][1])
		check(l.radii() == Vector3.ZERO and l.act == l.REST,"Nobody can hit it before it is there")
		game.advance(2.9)
		check(l.radii() != Vector3.ZERO and l.daylight() == 0. and l.stage == 0,"Then it is there, and it is still night")
		check(game.seats() == 2+l.loose() and range(l.loose()).all(func(k: int) -> bool: return l.loose_size(k) == Vector3.ZERO),"There is nothing else to hit yet")
		var before: int = h.jelly
		shoot(l.center())
		game.advance(.8)
		check(h.jelly == before-1,"A sun costs it a heart")

func throat() -> void:
	for kind in KINDS:
		bottom(kind)
		attack(l.gulp)
		game.advance(.8)
		check(l.gaping() and game.sight.bait_at.x > 0.,"The open mouth of %s is marked" % l.TITLE)
		check(game.girth_of(1) == l.GULLET,"And it is something to aim at")
		shoot(l.mouth())
		game.advance(.75)
		check(h.jelly == l.most-3 and l.act == l.CHOKE and game.feedback == l.CRY,"A sun in there costs three hearts")
		check(not game.foley.playing(KINDS[kind][3]+("_open" if kind == Health.BIG_TOP else "_laugh")),"And it is quiet")
		game.advance(l.stunned+.1)
		check(h.player == 3 and l.act == l.REST,"Nothing comes out of it any more")
		bottom(kind)
		attack(l.gulp)
		game.advance(l.breaths[0]+.05)
		check(l.act == l.gulp+1,"Whoever waits gets to see what is behind it")

func returned() -> void:
	# The heavy ball goes back where it came from.
	var sent := 0
	for wait in [.25,.55,.85,1.15]:
		bottom(Health.BIG_TOP)
		attack(Top.BALL)
		until(func() -> bool: return l.balls[0].state == 1 and l.balls[0].clock > wait)
		var seen: Vector2 = game.camera.unproject_position(l.balls[0].at)
		check(game.girth_of(2) != Vector3.ZERO and Rect2(Vector2.ZERO,game.get_viewport().get_visible_rect().size).grow(-30).has_point(seen),"A ball is in the air, you can see it all the way, and it can be hit: %s" % seen)
		shoot(l.balls[0].at)
		until(func() -> bool: return l.balls[0].state != 1,1.)
		if l.balls[0].state != 2:
			continue
		sent += 1
		check(game.feedback == l.parry(),"The sun sends it back: %s" % game.feedback)
		var left: int = h.jelly
		until(func() -> bool: return l.balls[0].state == 0,1.)
		game.advance(DT)
		check(h.jelly <= left-2,"And it hurts")
	print("The ball came back %d times out of 4" % sent)
	check(sent == 4,"Aim at it and throw: %d of 4" % sent)
	var before := 0
	# The cross.
	bottom(Health.PUPPETEER)
	attack(Pup.PULL)
	l.forward = false
	l.side = 1.
	var x: float = game.camera.position.x
	game.advance(1.)
	check(game.camera.position.x > x+.4 and l.tug().x > 1.,"He pulls: %.2f" % (game.camera.position.x-x))
	check(game.hint.message.contains("Walk to the left"),"And you are told what to do: %s" % game.hint.message)
	before = h.jelly
	shoot(l.cross.position)
	check(until(func() -> bool: return l.act == l.REST,1.) and game.feedback == "Cut loose!" and l.tug() == Vector2.ZERO,"A hit on the cross, and you are free: %s" % game.feedback)
	game.advance(DT)
	check(h.jelly <= before-2 and not game.foley.playing("pup_pull") and h.player == 3,"That hurts him, and not you")
	bottom(Health.PUPPETEER)
	attack(Pup.PULL)
	l.front_first = true
	l.hook(game.camera.position)
	check(l.forward,"He can pull you toward himself as well")
	Input.action_press("walk_back")
	game.advance(l.LONG[0]+.1)
	Input.action_release("walk_back")
	check(h.player == 3 and game.camera.position.z > Pup.FRONT and not l.forward,"Whoever walks back stays out of the hole")
	# The king.
	bottom(Health.PUPPETEER)
	attack(Pup.KING)
	game.advance(.6)
	check(l.king.visible and game.girth_of(3) != Vector3.ZERO,"The king is on his way")
	before = h.jelly
	var z: float = l.king_at.z
	for i in l.BLOWS[0]:
		until(func() -> bool: return l.loose_size(1) != Vector3.ZERO)
		shoot(l.loose_at(1))
		until(func() -> bool: return l.king_dizzy > .3,1.)
		if l.king_left > 0:
			game.advance(.5)
	check(l.king_left == 0 and game.feedback == "He falls apart!" and l.king_at.z < z+.6,"Two suns, and he is a heap of wood")
	check(h.jelly <= before-2,"His master feels it")
	check(until(func() -> bool: return l.act == l.REST) and h.player == 3 and not game.foley.playing("pup_march"),"And it is quiet on the stage")

# It loses a piece at two thirds and at one third.
func flags() -> void:
	for kind in KINDS:
		bottom(kind,2./3.)
		h.jelly = l.most*2/3+1
		l.feel(h.jelly)
		l.cancel()
		l.stage = 0
		l.trim()
		var pieces: Array = [l.parts.Flag1,l.parts.Flag2] if kind == Health.BIG_TOP else [l.parts.Shard0,l.parts.Shard1]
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
	for kind in KINDS:
		bottom(kind,.5)
		var left: int = h.jelly
		var day: int = h.day
		var slot = game.checkpoint
		slot.path = OS.get_temp_dir().path_join("fair-boss-%d.json" % OS.get_process_id())
		check(slot.save(game),"Save in the middle of the fight with %s" % l.TITLE)
		Health.rigged = {}
		game.free()
		game = load("res://first_throw.tscn").instantiate()
		root.add_child(game)
		game.set_physics_process(false)
		h = game.health
		game.checkpoint.path = slot.path
		check(game.checkpoint.resume(game) and h.level == 8 and h.jelly == left and h.day == day and h.world == 1 and game.lair(kind).visible,"Resume in the same place with the same health")
		l = game.chief()
		check(l.TITLE == KINDS[kind][0] and l.alive and l.stage == 1 and l.daylight() > .15,"And it has lost what it had lost")
		DirAccess.remove_absolute(slot.path)

func winning() -> void:
	for kind in KINDS:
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

func losing() -> void:
	bottom(Health.PUPPETEER,.4)
	h.player = 1
	attack(Pup.THREADS)
	game.advance(2.6)
	check(h.player == 0,"A string can be your last")
	game.advance(3.)
	check(h.day == 1 and h.world == 0 and h.level == h.order[0] and h.player == 3 and not game.lair(Health.PUPPETEER).visible,"A new run begins at the lake")
