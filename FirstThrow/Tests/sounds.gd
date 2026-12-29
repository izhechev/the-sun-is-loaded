# Every action makes its sound, once, at its moment. Runs with the Dummy audio driver.
extends SceneTree

var game
var h
var failed := 0
var passed := 0
var log: Array[String] = []

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL  %s   heard %s" % [label,log])

# What was heard since the last time somebody asked.
func heard() -> Array:
	var list := log.duplicate()
	log.clear()
	return list

func only(sounds: Array, label: String) -> void:
	var got := log.duplicate()
	check(got == sounds,"%s, expected %s" % [label,sounds])
	log.clear()

func count(sound: String) -> int:
	return log.count(sound)

func wait(seconds: float) -> void:
	for i in roundi(seconds*60.):
		game.advance(1./60.)

func walk(keys: Array, seconds: float) -> void:
	for key in keys:
		Input.action_press(key)
	wait(seconds)
	for key in keys:
		Input.action_release(key)

func press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func clear_room() -> void:
	while h.jelly > 0 or h.twin > 0:
		h.hit_foe(1 if h.jelly == 0 else 0)

func go(room: int) -> void:
	h.enter_portal(room)
	wait(.5)

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	game = load("res://first_throw.tscn").instantiate()
	h = game.health
	game.foley.heard.connect(func(sound: String) -> void: log.append(sound))
	root.add_child(game)
	game.set_physics_process(false)
	files()
	start()
	things()
	rooms()
	vaults()
	powers()
	pills()
	shop()
	attacks()
	floors()
	await menu()
	game.queue_free()
	await create_timer(.4,true).timeout
	print("Sounds — %d passed, %d failed" % [passed,failed])
	quit(1 if failed else 0)

func files() -> void:
	var quiet := []
	for sound in game.foley.SOUNDS:
		for player in game.foley.players[sound]:
			var clip: AudioStreamWAV = player.stream
			if clip == null or clip.loop_mode != AudioStreamWAV.LOOP_DISABLED or clip.get_length() < .01 or clip.get_length() > 4.3 or player.volume_db > 0.:
				quiet.append(sound)
	check(quiet.is_empty(),"Every sound has a file that plays once: %s" % [quiet])
	var limited := false
	for i in AudioServer.get_bus_effect_count(0):
		limited = limited or AudioServer.get_bus_effect(0,i) is AudioEffectHardLimiter
	check(limited,"Many sounds at once stay below the limit")
	seed(41)
	var dice := randi()
	seed(41)
	for sound in ["step_marble","coin","browse"]:
		game.foley.play(sound)
	game.foley.coin()
	check(randi() == dice,"Sounds have their own dice")
	game.foley.advance(2.)
	log.clear()

func start() -> void:
	# The first step already happened while the game was starting.
	game.start_round(true)
	wait(.5)
	only(["morning"],"Waking up")
	wait(.5)
	only([],"Standing still is quiet")
	walk(["walk_back"],2.)
	var steps := count("step_marble")
	check(steps >= 4 and steps <= 6 and log.size() == steps,"Steps on stone")
	log.clear()
	press(KEY_SPACE)
	walk(["walk_forward"],.9)
	only([],"No steps in the air")
	wait(.3)
	walk(["walk_left"],3.)
	log.clear()
	walk(["walk_left"],1.)
	only([],"No steps against a wall")
	walk(["walk_right"],.7)
	log.clear()

func things() -> void:
	for kind in 5:
		game.make_pickup(kind,Vector3(0,1,2),Vector3(0,0,2))
	wait(.4)
	only([],"Nothing is out yet")
	wait(.2)
	only(["appear"],"Things that come out together make one sound")
	for pick in game.loot:
		pick.queue_free()
	game.loot.clear()
	# Lay down one thing at a time and walk over it.
	var names := ["coin","heart","flare","shield","pill"]
	for kind in 5:
		game.camera.position = Vector3(0,2.,5.75)
		h.player = 2
		h.bag = {}
		h.pocket = []
		game.make_pickup(kind,Vector3(0,1,4),Vector3(0,0,4.2))
		wait(1.2)
		log.clear()
		walk(["walk_forward"],.5)
		check(count(names[kind]) == 1 and game.loot.is_empty(),"You hear what you picked up: "+names[kind])
		wait(1.2)
	log.clear()
	h.bag = {}
	h.pocket = []
	h.player = 3
	wait(1.5)
	game.make_pickup(1,Vector3(0,1,2),game.camera.position*Vector3(1,0,1))
	wait(1.2)
	log.clear()
	walk(["walk_left"],.1)
	check(count("heart") == 0 and game.loot.size() == 1,"A heart you cannot take stays quiet")
	game.loot[0].queue_free()
	game.loot.clear()
	wait(1.5)
	log.clear()
	# Five coins in one frame.
	var versions := []
	var times := []
	var clock := 0.
	for i in 5:
		game.foley.take(0)
	var seen := 0
	while clock < 1.:
		game.advance(1./60.)
		clock += 1./60.
		while seen < count("coin"):
			seen += 1
			versions.append(game.foley.latest["coin"])
			times.append(clock)
	var apart := true
	for i in range(1,times.size()):
		apart = apart and times[i]-times[i-1] > .05
	check(count("coin") == 5 and versions == [0,1,2,3,4] and apart,"Five coins climb, one after another: %s %s" % [versions,times])
	log.clear()
	wait(1.5)
	game.foley.take(0)
	check(game.foley.latest["coin"] == 0,"Later the climb starts over")
	log.clear()

func rooms() -> void:
	clear_room()
	wait(2.5)
	check(count("portal") == 1 and count("appear") == 1 and count("gate") == 0,"Portals open once")
	log.clear()
	go(2)
	only(["gate","room_2"],"Through a portal, and the room says its name")
	clear_room()
	wait(2.5)
	check(count("portal") == 1 and count("appear") == 1,"Both fell, everything came out")
	log.clear()
	go(1)
	only(["gate"],"A room you know keeps quiet")
	go(2)
	log.clear()

func vaults() -> void:
	go(1)
	log.clear()
	h.player = 3
	Input.action_press("walk_right")
	wait(.75)
	Input.action_release("walk_right")
	Input.action_press("walk_forward")
	for i in 260:
		game.advance(1./60.)
		if h.level == 4:
			break
	Input.action_release("walk_forward")
	wait(.6)
	check(h.level == 4 and h.player == 2 and count("prick") == 1 and count("gate") == 1 and count("room_4") == 1,"The thorns take a heart")
	log.clear()
	wait(5.)
	check(count("pulse") == 4 and log.size() == 4,"The crystal beats, every 1.25 s")
	log.clear()
	walk(["walk_forward"],1.1)
	check(count("crystal") == 1,"The crystal breaks")
	log.clear()
	wait(3.)
	check(count("pulse") == 0 and count("crystal") == 0 and count("appear") == 1,"Its heart has stopped")
	go(1)
	log.clear()
	h.enter_portal(4)
	wait(.5)
	check(count("prick") == 0 and h.player >= 2,"The second visit is free")
	go(1)
	go(3)
	log.clear()
	walk(["walk_forward"],1.1)
	check(count("chest") == 1 and count("crystal") == 0,"The chest opens")
	log.clear()
	wait(1.)
	check(count("chest") == 0 and count("appear") == 1,"And only once")
	go(1)
	go(2)
	log.clear()

func powers() -> void:
	go(5)
	check(count("room_5") == 1,"Ember Forge")
	h.bag = {h.Items.FREEZE:1}
	h.used = {}
	h.player = 3
	log.clear()
	press(KEY_R)
	only(["eclipse"],"Solar Eclipse")
	wait(3.2)
	check(count("second") == 2 and count("thaw") == 1 and log.size() == 3,"Two seconds pass, then it thaws")
	log.clear()
	press(KEY_R)
	only(["deny"],"Used up")
	wait(.2)
	h.bag = {h.Items.NOVA:1}
	h.used = {}
	log.clear()
	press(KEY_R)
	check(count("nova") == 1 and count("deny") == 0,"Supernova")
	wait(.5)
	log.clear()

func pills() -> void:
	press(KEY_Q)
	only(["deny"],"Nothing in your pocket")
	h.pocket = [0]
	press(KEY_Q)
	only(["trip_good" if h.good else "trip_bad"],"You hear whether it was a good one")
	h.pocket = [1]
	wait(.2)
	log.clear()
	press(KEY_Q)
	only(["deny"],"One at a time")
	h.pocket = []
	h.active_effect = 0
	game.calm = false
	h.trip_seconds = .05
	wait(.2)
	check(count("sober") == 1,"It wears off")
	log.clear()

func attacks() -> void:
	h.player = 3
	h.bag = {}
	h.deal([1,4,2,3])
	wait(.5)
	log.clear()
	# The moth in the first room. It waits for your first throw.
	game.calm = false
	until("fizzle",6.)
	check(log.slice(0,2) == ["kindle","fireball"] or log.has("scorch"),"Its fire grows, flies and goes out")
	walk(["walk_left"],.1)
	log.clear()
	until("kindle",6.)
	check(game.foley.playing("kindle"),"The next one grows")
	clear_room()
	check(not game.foley.playing("kindle"),"It stops when the moth falls")
	wait(2.5)
	for pick in game.loot:
		pick.queue_free()
	game.loot.clear()
	go(2)
	clear_room()
	wait(2.5)
	go(5)
	h.player = 3
	log.clear()
	until("splash",6.)
	check(count("claws") == 1 and count("smash") == 1 and count("splash") == 1,"Claws, slam, wave")
	clear_room()
	wait(2.5)
	go(7)
	h.player = 3
	check(count("room_7") == 1,"Sunken Temple")
	log.clear()
	until("pop",6.)
	check(count("blow") == 1 and count("bubble") == 1 and count("pop") == 1,"Bubble blown, sent and popped")
	log.clear()
	h.player = 3
	walk(["walk_back"],1.)
	check(count("step_wet") >= 2 and count("step_marble") == 0,"Wet steps in the temple")
	clear_room()
	wait(2.5)
	go(8)
	check(count("room_8") == 1,"Eclipse Hall")
	log.clear()
	h.player = 3
	h.bag = {h.Items.SHIELD:1}
	game.on_lunge(true)
	check(count("block") == 1 and h.player == 3,"The shield takes it")
	game.on_lunge(false)
	check(count("dodge") == 1,"It goes past you")
	log.clear()
	for i in 40:
		h.player = 3
		wait(.5)
		if (count("comet") or count("impact")) and count("bite"):
			break
	check(count("comet")+count("impact") > 0 and count("bite") > 0,"Comets and teeth")
	log.clear()

func until(sound: String, limit: float) -> void:
	for i in roundi(limit*60.):
		game.advance(1./60.)
		if sound in log or sound == "fizzle" and "scorch" in log:
			return

func shop() -> void:
	clear_room()
	wait(2.5)
	go(2)
	go(6)
	check(count("room_6") == 1,"The bell over the door")
	wait(.5)
	log.clear()
	h.coins = 3
	h.player = 3
	h.bag = {}
	press(KEY_DOWN)
	only(["browse"],"One line further")
	press(KEY_E)
	only(["deny"],"Not enough coins")
	press(KEY_UP)
	wait(.3)
	log.clear()
	press(KEY_E)
	only(["deny"],"Hearts already full")
	h.player = 2
	wait(.3)
	press(KEY_E)
	only(["buy"],"Bought")
	wait(.6)
	only(["heart"],"And it is yours")
	walk(["walk_back"],1.2)
	check(count("step_wood") >= 2 and log.size() == count("step_wood"),"Steps on wood")
	log.clear()

# What the four bosses live on: stone, snow that melts, and a well that fills up again.
func floors() -> void:
	for look in 4:
		h.looks[8] = look
		h.player = 3
		h._arrive(8,false)
		var chief: Node3D = game.chief()
		chief.pause = 99.
		wait(3.5)
		log.clear()
		walk(["walk_left"],.9)
		walk(["walk_right"],.9)
		var dry: String = ["step_marble","step_marble","step_snow","step_marble"][look]
		check(count(dry) >= 2 and count(dry) == log.filter(func(cue: String) -> bool: return cue.begins_with("step")).size(),"Steps in place %d: %s" % [h.place(),log])
		if look < 2:
			continue
		h.wound(99 if look == 2 else 24)
		wait(5.)
		log.clear()
		walk(["walk_left"],.9)
		walk(["walk_right"],.9)
		var later: String = "step_soft" if look == 2 else "step_wet"
		check(count(later) >= 2 and count(dry) == 0,"%s once the boss has had enough: %s" % [later,log])
	h.looks[8] = 0
	log.clear()

func menu() -> void:
	var pause: CanvasLayer = game.get_node("PauseMenu")
	game.foley.advance(1.)
	pause.set_paused(true)
	only(["pause"],"Everything stops")
	var player: AudioStreamPlayer = game.foley.players["pause"][0]
	check(paused and player.can_process() and player.playing,"You hear it while the game stands still")
	check(not game.foley.players["chest"][0].can_process(),"The rest of the game holds its breath")
	pause.exit.mouse_entered.emit()
	only(["hover"],"Over a button")
	pause.set_paused(false)
	only(["resume"],"And goes on")
	await process_frame
