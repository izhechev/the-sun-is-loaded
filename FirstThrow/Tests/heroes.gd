# Everybody you can play: how their weapon flies, whom it hits and how often, what they start with, and that a saved run remembers them.
extends SceneTree

const DT := 1./60.
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Heroes := preload("res://heroes.gd")
var failed := 0
var passed := 0
var game
var h
var hits := []

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func start(who: int, fight := 0, room := 1, tough := false) -> void:
	if is_instance_valid(game):
		game.free()
	Health.small = not tough
	Health.rigged = Health.CLASSIC.duplicate(true)
	var hand := [0,1,2,3]
	hand[Health.ARENAS.find(room)] = fight
	Health.rigged.fights = hand
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	h.become(who)
	for other in Health.ARENAS:
		if h.order.find(other) < h.order.find(room):
			h._rooms[other-1] = h._rooms[other-1].map(func(_left): return 0)
	h._arrive(room,false)
	game.advance(1.2)
	game.calm = false
	game.breath = 99.
	hits.clear()

# Throw at empty air where somebody stands still, and write down who gets touched when.
func fly(from: Array, sizes: Array, aim: Vector3, hold := 0.) -> Array:
	var heard := []
	var weapon = Heroes.weapon(game.armed)
	root.add_child(weapon)
	weapon.booped.connect(func(back, seat): heard.append([back,seat,weapon.share_back if back else weapon.share]))
	weapon.launch(Vector3(.2,1.5,4.6),aim)
	var held := true
	for i in 300:
		weapon.idle(DT,false)
		if held and i*DT >= hold:
			weapon.let_go()
			held = false
		if weapon.active:
			weapon.advance(DT,Vector3(.2,1.5,4.6),from,from,sizes)
	check(not weapon.active,"%s: it comes to an end" % Heroes.ALL[game.armed].name)
	weapon.free()
	return heard

func click(down := true) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = root.get_visible_rect().get_center()
	game._unhandled_input(event)

func face(at: Vector3) -> void:
	var to: Vector3 = at-game.camera.position
	game.yaw = atan2(-to.x,-to.z)
	game.pitch = asin(to.normalized().y)
	game.update_view()

func _initialize() -> void:
	Health.small = true
	await process_frame
	kits()
	luna()
	zvanko()
	poppy()
	echo()
	yana()
	fights()
	mouths()
	words()
	shelf()
	saved()
	Health.rigged = {}
	game.free()
	await create_timer(.4).timeout
	print("Heroes — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == EXPECTED else 1)

const EXPECTED := 101
const BALL := Vector3(.6,.6,.6)

func kits() -> void:
	for who in Heroes.ALL.size():
		var hero: Dictionary = Heroes.ALL[who]
		start(who)
		check(h.who == who and h.player == hero.hearts and h.most() == hero.hearts and h.bag == hero.bag and h.coins == hero.coins,"%s begins with the right things" % hero.name)
		check(game.armed == who and game.sun.get_script() == load(hero.script) and game.glove.rig.scene_file_path == hero.hand,"%s has the right weapon in the right hand" % hero.name)
		check(is_equal_approx(h.speed(),hero.speed) and game.player_hearts.most == hero.hearts,"%s has the right feet and hearts" % hero.name)
	h.own(Items.CORE)
	check(h.most() == 4,"A big heart is one more for anybody")
	h.start_over()
	check(h.who == Heroes.YANA and h.bag == Heroes.ALL[Heroes.YANA].bag,"After a fall you are who you were")

func luna() -> void:
	start(Heroes.LUNA)
	var heard := fly([Vector3(-1.2,1.5,0),Vector3(1.2,1.5,0),Vector3(0,1.5,0)],[BALL,BALL,BALL],Vector3(0,1.5,0))
	check(heard.map(func(one): return one[1]) == [1,2,0],"Right, middle, left, each of them once: %s" % [heard.map(func(one): return one[1])])
	check(heard[0][2].x > heard[1][2].x and heard[1][2] == heard[2][2],"The first one gets the most")
	heard = fly([Vector3(0,1.5,0)],[BALL],Vector3(0,1.5,0))
	check(heard.size() == 1,"Somebody alone is hit once")

func zvanko() -> void:
	start(Heroes.ZVANKO)
	var heard := fly([Vector3(-1.05,1.,0),Vector3(1.05,1.,0)],[BALL,BALL],Vector3(0,.6,0))
	check(heard.map(func(one): return [one[0],one[1]]) == [[false,0],[false,1],[true,0],[true,1]],"Between two of them it rings for both, and so does the echo: %s" % [heard])
	heard = fly([Vector3(0,1.5,0),Vector3(3.2,1.5,0)],[BALL,BALL],Vector3(0,1.5,0))
	check(heard.all(func(one): return one[1] == 0) and heard.size() == 2,"It doesn't ring for somebody far away")
	heard = fly([Vector3(0,1.5,2.)],[BALL],Vector3(0,1.5,0))
	check(heard.size() == 2,"Whoever is in its way stops it")

func poppy() -> void:
	start(Heroes.POPPY)
	seed(3)
	var near := 0
	var far := 0
	for i in 12:
		near += fly([Vector3(0,1.5,2.6)],[BALL],Vector3(0,1.5,2.6)).size()
		far += fly([Vector3(0,1.5,-3.)],[BALL],Vector3(0,1.5,-3.)).size()
	check(near/12. > 6.5 and far/12. < 4.5 and far/12. > 1.2,"From close up nearly all of it hits, from far away a few: %.1f and %.1f of 8" % [near/12.,far/12.])

func echo() -> void:
	start(Heroes.ECHO)
	var weapon = game.sun
	weapon.clock = weapon.BEAT*10.
	weapon.since = 9.
	weapon.launch(Vector3.ZERO,Vector3(0,0,-1))
	check(weapon.loud and weapon.flow == 0,"On the beat it is loud")
	var strong: float = weapon.notes[0].might
	for i in 4:
		weapon.idle(weapon.BEAT,false)
		weapon.launch(Vector3.ZERO,Vector3(0,0,-1))
	check(weapon.flow == 4 and weapon.might() > 1.15,"Beat after beat it flows")
	weapon.idle(weapon.BEAT*.5,false)
	weapon.launch(Vector3.ZERO,Vector3(0,0,-1))
	check(not weapon.loud and weapon.flow == 0,"Between two beats it is only a word")
	check(strong > weapon.WEAK*2.,"And a word is worth much less")
	weapon.stop()
	weapon.cool = 0.
	weapon.since = 9.
	var loud := 0
	for i in 600:
		weapon.idle(DT,false)
		if weapon.ready_():
			weapon.launch(Vector3.ZERO,Vector3(0,0,-1))
			loud += int(weapon.loud)
	check(loud <= 1,"Whoever sings all the time is never on the beat: %d" % loud)
	weapon.stop()

func yana() -> void:
	start(Heroes.YANA)
	var tap := fly([Vector3(0,1.5,0)],[BALL],Vector3(0,1.5,0))
	check(tap.map(func(one): return one[0]) == [false,true],"A tap hits once out there and once on the way home: %s" % [tap])
	var hold := fly([Vector3(0,1.5,0)],[BALL],Vector3(0,1.5,0),2.)
	check(hold.size() in range(7,11) and hold[-1][0] and not hold[-2][0],"Hold it, and it grinds: %d hits" % hold.size())
	var long := fly([Vector3(0,1.5,0)],[BALL],Vector3(0,1.5,0),9.)
	check(long.size() in range(9,13),"But not for ever: %d hits" % long.size())

# The real game, with real health: everybody can win a fight with two, and all of them take about as long.
func fights() -> void:
	var clocks := []
	for who in Heroes.ALL.size():
		start(who,4,1,true)
		seed(5+who)
		var clock := 0.
		var rest := .3
		var held := 0.
		while not h.depleted() and clock < 90.:
			game.breath = 99.
			rest -= DT
			var living: Array = range(2).filter(func(i): return h.foes[i] > 0)
			if game.sun.ready_() and rest <= 0. and (who != Heroes.ECHO or game.sun.off() < .04 and game.sun.since > .35):
				var at: Vector3 = game.center_of(living[0])
				if who in [Heroes.LUNA,Heroes.ZVANKO] and living.size() == 2:
					at = (game.center_of(0)+game.center_of(1))*.5
				face(at)
				click()
				rest = .25
				held = 0.
			held += DT
			if who == Heroes.YANA and held > 2.:
				click(false)
			game.advance(DT)
			clock += DT
		clocks.append(clock)
		check(h.depleted() and h.player == Heroes.ALL[who].hearts,"%s wins against two: %.1f s" % [Heroes.ALL[who].name,clock])
	check(clocks.max() < clocks.min()*2.4 and clocks.min() > 5.,"Nobody is twice as good as the others: %s" % [clocks.map(func(one): return snappedf(one,.1))])

# A boss's open mouth takes any weapon, and takes it once.
func mouths() -> void:
	for who in Heroes.ALL.size():
		start(who,0,1,true)
		for room in Health.ARENAS:
			h._rooms[room-1] = h._rooms[room-1].map(func(_left): return 0)
		h.looks[Health.ECLIPSE] = 0
		h._rooms[7] = [Health.full(Health.UMBRA)]
		h._arrive(Health.ECLIPSE,false)
		game.advance(5.)
		var u = game.chief()
		u.begin(u.Act.GULP,game.camera.position)
		game.advance(.7)
		check(u.gaping(),"The mouth is open")
		var before: int = h.jelly
		for i in 60:
			face(u.mouth())
			if game.sun.ready_():
				click()
			game.advance(DT)
			if not u.gaping():
				break
		var lost: int = before-h.jelly
		check(u.act == u.Act.CHOKE and lost >= 50 and lost <= 75,"%s feeds it, and it chokes: %d" % [Heroes.ALL[who].name,lost])

func words() -> void:
	start(Heroes.ECHO)
	check(Heroes.put("Throw the sun into its mouth!",Heroes.ECHO) == "Sing into its mouth!" and Heroes.put("Hit the ember with your sun",Heroes.LUNA) == "Hit the ember with your moon","The hints know what you throw")
	check(Heroes.put("Stay in the sun",Heroes.YANA) == "Stay in the sun","And the real sun stays the sun")
	for hero in Heroes.ALL:
		check(ResourceLoader.exists(hero.hand) and ResourceLoader.exists(hero.script) and (hero.shot == "" or game.foley.SOUNDS.has(hero.shot)) and hero.gift != "","%s is complete" % hero.name)

func shelf() -> void:
	start(Heroes.SUNNY)
	var line = game.lineup
	var chosen := []
	line.chosen.connect(func(who): chosen.append(who))
	line.who = 0
	line.open()
	check(line.visible and paused and line.toys.size() == 6,"Six toys on a stage, and the game waits")
	line.pick(4)
	line.pick(4)
	for i in 40:
		line._process(DT)
	check(line.who == 4 and line.toys[4].position.z > line.toys[3].position.z+.8,"Whoever you pick steps forward")
	var spot: Vector2 = line.camera.unproject_position(line.toys[1].position+Vector3.UP*.75)/(Vector2(line.stage.size)/root.get_visible_rect().size)
	check(line.under(spot) == 1,"You can point at them")
	line.decide()
	for i in 60:
		line._process(DT)
	check(chosen == [4] and not line.visible and not paused and h.who == 4 and game.armed == 4,"And off you go")

func saved() -> void:
	start(Heroes.ZVANKO)
	h.player = 4
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("heroes-%d.json" % OS.get_process_id())
	check(slot.save(game),"Save Zvanko's run")
	start(Heroes.SUNNY)
	check(slot.resume(game) and h.who == Heroes.ZVANKO and game.armed == Heroes.ZVANKO and h.player == 4 and h.most() == 4,"He is still there")
	# In the version before this one everybody was Sunny, and a monster had five hearts.
	var old: Dictionary = slot.snapshot(game)
	Health.small = false
	old.version = 10
	old.erase("who")
	old.erase("low")
	old.erase("effect_age")
	old.player = 3
	old.combat_time = 1.5
	old.clear_met = false
	old.rooms[0] = [3]
	old.rooms[1] = [5]
	old.active_effect = 2
	old.trip_seconds = 88.
	old.loot = [[1,Items.PILL,1.,5.,0]]
	old.sold = [1,12]
	var file := FileAccess.open(slot.path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	start(Heroes.LUNA,0,1,true)
	check(slot.resume(game) and h.who == Heroes.SUNNY and h.foes == [48] and h._rooms[1] == [80] and h.trip_seconds == 45. and h.sold == [1],"A run from the last version comes along: %s %s" % [h.foes,h._rooms])
