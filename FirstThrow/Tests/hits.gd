extends SceneTree

var failed := 0
var passed := 0

func check(ok: bool, label: String):
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func _initialize():
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	var game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var jelly = game.jelly
	var glove = game.glove
	var squish: AudioStreamPlayer = game.jelly_hit_sound
	var clank: AudioStreamPlayer = game.player_hit_sound
	for cue in [squish, clank]:
		check(cue.stream.loop_mode == AudioStreamWAV.LOOP_DISABLED, "Hit sound plays once")
		check(cue.stream.get_length() < .35, "Short hit sound")
	game.on_lunge(false)
	check(not squish.playing and not clank.playing, "Dodging makes no hit sound")
	game.advance(.05)
	check(glove.hit_weight == 0. and jelly.model.transform == Transform3D.IDENTITY, "Dodge stays calm")
	for returning in [false, true]:
		game.on_boop(returning)
		check(squish.playing and not clank.playing and not game.bell.playing, "Jelly hit only")
		check(is_equal_approx(squish.pitch_scale, 1.26 if returning else .92), "Pitch follows the pass")
		squish.stop()
		game.advance(.05)
		check(jelly.bell.get_shader_parameter("hit") > .8, "Shell lights up")
		check(jelly.model.scale.y < .9 and glove.hit_weight == 0., "Only jelly recoils")
		check((jelly.model.position.z > 0.) == returning, "Direction matches pass")
		game.advance(.16)
		check(jelly.model.scale.y > 1., "Jelly springs back")
		game.advance(.23)
		check(jelly.model.transform == Transform3D.IDENTITY and jelly.skin.get_shader_parameter("hit") == 0., "Jelly settles")
		game.on_lunge(true)
		check(clank.playing and not squish.playing and not game.bump_sound.playing, "Player hit only")
		clank.stop()
		game.advance(.05)
		check(game.vignette.get_shader_parameter("hit") > .9, "Edge pulse")
		check(glove.position.x < glove.base.x - .04, "Wrist recoils")
		game.advance(.39)
		check(glove.hit_weight == 0. and game.vignette.get_shader_parameter("hit") == 0., "Wrist settles")
	game.on_lunge(true)
	game.advance(.06)
	check(not clank.playing and game.bump_sound.playing, "No extra clank on death")
	check(glove.fall > 0. and glove.hit_weight == 0., "Fatal lunge uses fall")
	game.advance(1.4)
	for i in 5:
		squish.stop()
		game.on_boop(false)
		game.advance(.05)
	check(not squish.playing and game.bell.playing, "No extra squish on death")
	check(jelly.model.top_level and jelly.bell.get_shader_parameter("hit") == 0., "Final sun hit uses burst")
	game.advance(1.4)
	game.health.enter_portal()
	check(jelly.model.transform == Transform3D.IDENTITY and not game.health.depleted(), "Reset clears poses")
	game.queue_free()
	await create_timer(.38).timeout
	print("Hit reactions — %d passed, %d failed" % [passed,failed])
	quit(0 if not failed and passed == 33 else 1)
