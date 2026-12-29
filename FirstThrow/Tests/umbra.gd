# The boss: the way in, its three attacks, what its health does to it, saving, winning and losing.
extends SceneTree

const Health := preload("res://health.gd")
const DT := 1./60.
var game
var h
var u
var failed := 0
var passed := 0

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func walk(keys: Array, seconds: float) -> void:
	for key in keys:
		Input.action_press(key)
	game.advance(seconds)
	for key in keys:
		Input.action_release(key)
	game.advance(.033)

func shoot(at: Vector3) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.camera.unproject_position(at)
	game._unhandled_input(event)

func start() -> void:
	if is_instance_valid(game):
		game.queue_free()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	u = game.member(Health.UMBRA)

# Straight into the hall, with the boss in place and quiet.
func hall(left := 30) -> void:
	start()
	for i in 7:
		h._rooms[i].fill(0)
	h._rooms[7] = [left]
	h._arrive(8,false)
	u.pause = 99.
	game.advance(3.2)
	u.pause = 99.

func attack(act: int) -> void:
	u.cancel()
	u.pause = 99.
	u.begin(act,game.camera.position)
	u.sideshow = false

func _initialize():
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	for part in [way_in,arrival,slam,comets,gulp,bite,crown,items,saving,winning,losing,old_save]:
		await part.call()
	game.queue_free()
	await create_timer(.48).timeout
	print("Umbra — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 56 else 1)

func way_in() -> void:
	start()
	h.deal([0,4,1,5])
	for room in [1,2,5,7]:
		for i in 5:
			h.hit_foe()
			h.hit_foe(1)
		if room == 7:
			h.enter_portal(8)
			check(h.level == 7,"The boss's door opens after the fight")
		game.advance(2.2)
		if room != 7:
			h.enter_portal(2 if room == 1 else (5 if room == 2 else 7))
	check(game.portal.visible and game.portal.destination == 8 and game.portal.horns.visible and not game.left_gate.horns.visible,"A horned portal to the boss")
	game.advance(.8)
	walk(["walk_forward"],2.3)
	check(h.level == 8 and game.lair(Health.UMBRA).visible and u.alive and h.jelly == h.full(h.UMBRA),"Walk into Eclipse Hall")
	check(game.bar.visible and not game.first_health.visible and not game.second_health.visible and game.chart.current == 8,"A health bar instead of hearts")
	h.enter_portal(7)
	h.enter_portal(1)
	h.enter_portal()
	check(h.level == 8 and not game.back_gate.visible,"No way out during the fight")

func arrival() -> void:
	start()
	for i in 7:
		h._rooms[i].fill(0)
	h._arrive(8,false)
	check(u.daylight() == 1. and u.radii() == Vector3.ZERO,"It starts in daylight, out of reach")
	shoot(u.HOME)
	game.advance(1.2)
	check(h.jelly == 30,"No hits while it slides in front of the sun")
	game.advance(1.4)
	check(u.daylight() == 0. and game.lair(Health.UMBRA).dawn == 0.,"Total eclipse")
	check(u.skull.position.distance_to(u.HOME) < .8 and u.radii() != Vector3.ZERO,"In place")

func slam() -> void:
	for jump in [false,true]:
		hall()
		attack(u.Act.SLAM)
		check(u.warning() < 0. and u.wave_eta(game.camera.position) > 1.,"A countdown before the slam")
		var jumped := false
		for i in 200:
			var eta: float = u.wave_eta(game.camera.position)
			if jump and not jumped and eta >= 0. and eta < .40:
				game.footwork.request_jump()
				jumped = true
			game.advance(DT)
		check(h.player == (3 if jump else 2),"Jump over the ring" if jump else "Standing still costs a heart")
	hall(15)
	attack(u.Act.SLAM)
	check(u.volley == 2,"Two rings in the second third")
	for i in 330:
		var eta: float = u.wave_eta(game.camera.position)
		if eta >= 0. and eta < .40:
			game.footwork.request_jump()
		game.advance(DT)
	check(h.player == 3,"There is time to jump both")

func comets() -> void:
	hall()
	attack(u.Act.COMETS)
	game.advance(.3)
	var spot: Vector3 = u.shots[0].to
	check(u.shots[0].line.visible and u.warning() > 0.,"It marks where you stand")
	walk(["walk_right"],.5)
	check(u.shots[0].to == spot,"The mark stays put")
	game.advance(1.6)
	check(h.player == 3 and not u.flying(),"Sidestep the comet")
	attack(u.Act.COMETS)
	game.advance(2.2)
	check(h.player == 2,"A comet costs a heart")
	hall(6)
	attack(u.Act.COMETS)
	game.advance(1.45)
	check(u.launched == 3,"Three in a row in the last third")
	var way := "walk_right"
	for i in 200:
		if game.camera.position.x > 1.3:
			way = "walk_left"
		Input.action_press(way)
		game.advance(DT)
		Input.action_release(way)
	h.player = 3
	attack(u.Act.COMETS)
	game.advance(4.)
	check(h.player == 1,"Standing through all three costs two, never one per comet")

func gulp() -> void:
	hall()
	attack(u.Act.GULP)
	game.advance(.6)
	check(u.gaping() and game.hint.message == "Throw the sun into its mouth!" and game.sight.bait_at.x > 0.,"The open mouth is marked")
	shoot(u.mouth())
	game.advance(.75)
	check(h.jelly == 25 and u.act == u.Act.CHOKE,"A sun in the mouth costs it five and stops the bite")
	game.advance(1.2)
	check(h.jelly == 24 and h.player == 3,"The way back is an ordinary hit")
	hall()
	attack(u.Act.GULP)
	game.advance(.6)
	shoot(u.center()+Vector3(0,.95,0))
	game.advance(.75)
	check(h.jelly == 29 and u.act == u.Act.GULP,"A sun in the forehead does not stop it")

func bite() -> void:
	for dodge in [false,true]:
		hall()
		var from: Vector3 = game.camera.position
		attack(u.Act.GULP)
		if dodge:
			walk(["walk_left"],.75)
		else:
			game.advance(.75)
		game.advance(1.9)
		check(h.player == (3 if dodge else 2),"Step out of the lane" if dodge else "The bite costs a heart")
		if not dodge:
			check(absf(from.distance_to(game.camera.position)-.64) < .02,"It pushes you back")
	hall()
	attack(u.Act.GULP)
	game.advance(1.7)
	game.footwork.request_jump()
	game.advance(.7)
	check(h.player == 2,"You cannot jump over a head that size")

func crown() -> void:
	hall()
	h.player = 2
	for i in 9:
		h.hit_foe()
	check(u.stage == 0 and u.suns[0].visible and game.loot.is_empty(),"Three suns above two thirds")
	attack(u.Act.COMETS)
	game.advance(.4)
	h.hit_foe()
	check(u.stage == 1 and not u.suns[0].visible and u.act == u.Act.ROAR and not u.flying(),"One goes out at two thirds, and it stops to roar")
	check(game.loot.size() == 1 and game.loot[0].kind == 1,"A heart falls out if you need one")
	h.player = 3
	for i in 10:
		h.hit_foe()
	check(u.stage == 2 and not u.suns[1].visible and u.suns[2].visible and game.loot[1].kind == 0,"The second at one third, with a coin for a healthy player")
	game.advance(2.6)
	check(u.eyes.all(func(eye): return eye.ball.visible and eye.open > .3),"Every eye is open in the last third")
	h.player = 2
	walk(["walk_left"],.40)
	check(h.player == 3,"You can reach the heart during the fight")

func items() -> void:
	hall()
	h.bag = {h.Items.NOVA:1}
	h.used = {}
	game.use_power(h.Items.NOVA)
	check(h.jelly == 27,"Supernova takes three times your damage")
	h.bag = {h.Items.FREEZE:1}
	h.used = {}
	attack(u.Act.COMETS)
	game.advance(.4)
	game.use_power(h.Items.FREEZE)
	var age: float = u.age
	game.advance(2.5)
	check(u.age == age and h.player == 3,"Solar Eclipse holds it")
	hall()
	h.bag = {h.Items.SHIELD:1}
	attack(u.Act.COMETS)
	game.advance(2.4)
	check(h.player == 3 and h.bag.is_empty(),"A shield takes one comet")
	# Two attacks at the same moment.
	hall(9)
	u.begin(u.Act.SLAM,game.camera.position)
	u.volley = 1
	u.sideshow = true
	game.advance(3.6)
	check(h.player == 2,"A ring and a comet together cost one heart")

func saving() -> void:
	hall(17)
	h.day = 3
	h.fill()
	h._rooms[7] = [17]
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("umbra-%d.json" % OS.get_process_id())
	check(slot.save(game),"Save in the middle of the fight")
	start()
	check(slot.resume(game) and h.level == 8 and h.jelly == 17 and h.day == 3,"Resume with the same health and day")
	check(u.alive and u.stage == 1 and not u.suns[0].visible and u.suns[1].visible,"And the same crown")

func winning() -> void:
	hall(2)
	h.player = 2
	h.coins = 4
	h.xp = 60
	h.bag = {h.Items.TRIPLE:1}
	h.pocket = [3]
	h.gifts[4] = h.Items.COFFEE     # a treasure that doesn't touch hearts or coins
	h.hit_foe()
	h.hit_foe()
	check(h.depleted() and h.xp == 110 and game.loot.size() == 7,"Fifty XP and a hoard")
	check(not game.boss_death_sounds[Health.UMBRA].playing or is_equal_approx(game.death_length,3.6),"A longer fall than the others")
	game.advance(1.)
	check(u.visible and not game.portal.visible,"It takes its time")
	game.advance(3.)
	check(h.portal_open and not u.visible and game.portal.visible and game.portal.destination == 1 and game.lair(Health.UMBRA).dawn > .95,"Daylight, and a way on")
	check(h.map_flags() & 128 != 0,"The map marks it")
	Input.action_press("walk_forward")
	game.advance(2.6)
	Input.action_release("walk_forward")
	check(h.level == 1 and h.day == 2 and h.player == 3 and h.coins > 4,"Walk into the next morning, with what lay in the way")
	check(h.count(h.Items.TRIPLE) >= 1 and h.pocket == [3] and h.xp == 110 and h.claimed == 0,"You keep everything you carry")
	check(h._rooms[7] == [40] and h.map_flags() == 0 and game.loot.is_empty() and game.title.line == "Day 2","Every room starts over, and the boss has ten hearts more")
	check(h.jelly == 6,"Somebody is waiting for you, one heart stronger")

func losing() -> void:
	hall(12)
	h.day = 2
	h.coins = 9
	for i in 3:
		h.hit_player()
	game.advance(.6)
	check(u.visible and u.nerves.laugh > 0.,"It laughs when you fall")
	game.advance(1.4)
	check(h.level == 1 and h.day == 1 and h.coins == 0 and h.player == 3 and not u.visible and not game.lair(Health.UMBRA).visible and not game.bar.visible,"Back to the first morning")

func old_save() -> void:
	start()
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("umbra-old-%d.json" % OS.get_process_id())
	var file := FileAccess.open(slot.path,FileAccess.WRITE)
	file.store_string("{ this is no run")
	file.close()
	check(not slot.resume(game) and slot.save(game),"A file that can't be read doesn't keep you from saving")
	check(FileAccess.file_exists(slot.path+".broken") and slot.resume(game),"It is put aside, and the new run loads")
	DirAccess.remove_absolute(slot.path+".broken")
	check(not slot.valid({"version":8}) and not slot.valid(slot.renew({"version":7})) and not slot.valid(slot.renew({"version":4})),"Nonsense is no run")
