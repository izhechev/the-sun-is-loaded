# Run against the project or the exported pack with the Dummy audio driver.
extends SceneTree

var game
var failed := 0
var passed := 0
var finished := []

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	if "--verify-exit-code" in OS.get_cmdline_user_args():
		check(false, "Deliberate failure to test the runner")
	elif await exercise() != true:
		check(false, "Sound tests stopped early")
	if is_instance_valid(game):
		game.queue_free()
	await create_timer(.32).timeout
	print("Death sounds — %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL  " + label)

func exercise() -> bool:
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var jelly: AudioStreamPlayer = game.jelly_death_sound
	var player: AudioStreamPlayer = game.player_death_sound
	jelly.finished.connect(func(): finished.append("jelly"))
	player.finished.connect(func(): finished.append("player"))
	var nodes: int = game.find_children("*","AudioStreamPlayer",true,false).size()
	check(jelly.stream == load("res://art/foley/jelly_death.wav"), "Jelly has the pop")
	check(player.stream == load("res://art/foley/player_death.wav"), "Player has the falling gauntlet")
	for cue: AudioStreamPlayer in [jelly, player]:
		check(not cue.playing and not cue.autoplay, "No death sound on launch")
		check(cue.stream.loop_mode == AudioStreamWAV.LOOP_DISABLED, "Death cannot loop")
		check(cue.bus == &"Master" and cue.volume_db > -22 and cue.volume_db < 0, "Audible gain on the game bus")
		check(cue.stream.get_length() > .5 and cue.stream.get_length() < game.Health.EMPTY_SECONDS, "Sound ends before refill")
	game.on_lunge(false)
	check(not player.playing and not jelly.playing, "Dodging is quiet")
	var expected := []
	for away in [true, false]:
		for side in ["jelly", "player"]:
			var cue := jelly if side == "jelly" else player
			var other := player if side == "jelly" else jelly
			var hit: Callable = game.on_boop.bind(true) if side == "jelly" else game.on_lunge.bind(true)
			var lives: int = game.Health.full(game.Health.JELLY,2) if side == "jelly" else game.Health.PLAYER_MAX
			if away:
				game.sun.launch(game.hand, game.jelly.body_center())
			for i in lives - 1:
				hit.call()
				check(not cue.playing and not other.playing, "Ordinary damage has no death sound")
			hit.call()
			check(cue.playing and not other.playing, "Just the correct death sound starts for " + side)
			check(game.bell.playing if side == "jelly" else game.bump_sound.playing, "Final hit still sounds")
			var length: float = game.Sun.DURATION if away else game.Health.EMPTY_SECONDS
			check(is_equal_approx(cue.pitch_scale * length, game.Health.EMPTY_SECONDS), "Timing follows the throw and resets the next round")
			var playback := cue.get_stream_playback()
			game.advance(.28)
			game.health.hit_player()
			game.health.hit_foe()
			game.advance(.30)
			check(cue.playing and cue.get_stream_playback() == playback and not other.playing, "The same sound continues through the animation")
			# The dummy mixer runs on its own thread and can lag behind a scene timer.
			# Check duration in audio time, then wait for the real completion signal.
			check(cue.stream.get_length() / cue.pitch_scale < length - .08, "Sound leaves a quiet gap before refill")
			var deadline := Time.get_ticks_msec() + 3000
			while cue.playing and Time.get_ticks_msec() < deadline:
				await process_frame
			await process_frame
			expected.append(side)
			check(finished == expected and not cue.playing, "Exactly one sound finishes per death")
			game.advance(length - .58 + .04)
			game.health.enter_portal()
			check(not game.health.depleted() and not jelly.playing and not player.playing, "Refilling does not replay either sound")
	check(nodes == game.find_children("*","AudioStreamPlayer",true,false).size(), "Repeated deaths reuse the same players")
	return true
