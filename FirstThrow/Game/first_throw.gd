extends Node3D

const Shade = preload("res://shade.gdshader")
const Garden = preload("res://lesson_garden.gd")
const Glove = preload("res://throwing_glove.gd")
const Jelly = preload("res://jelly.gd")
const Sun = preload("res://sun.gd")
const Hint = preload("res://hint.gd")
const Footwork = preload("res://footwork.gd")
const Motion = preload("res://jelly_motion.gd")
const Sight = preload("res://sight.gd")
const Lane = preload("res://charge_lane.gd")
const Health = preload("res://health.gd")
const HeartMeter = preload("res://heart_meter.gd")

const WALK_SPEED := 2.0
const SIDE_LIMIT := 1.55
const NEAR_DISTANCE := 3.65
const FAR_DISTANCE := 8.5
const HAND_DEPTH := 1.54
const FIELD := 51.
const Trim = preload("res://trim.gd")
const Places = preload("res://places.gd")
const MORNING := Color(1.,.86,.57)

var garden := Garden.new()
const Drop = preload("res://drop.gd")
var release_forward := false
var loot: Array[Drop] = []
var lens := ColorRect.new()
var miracle := preload("res://miracle.gd").new()
var effect := ShaderMaterial.new()
var chart := preload("res://trip_map.gd").new()
var vault := preload("res://vault.gd").new()
var left_gate := preload("res://portal.gd").new()
var right_gate := preload("res://portal.gd").new()
var bonus_label := preload("res://satchel.gd").new()
var tally := preload("res://purse.gd").new()
var back_gate := preload("res://portal.gd").new()
var portal := preload("res://portal.gd").new()
var shop := preload("res://shop.gd").new()
var checkpoint := preload("res://checkpoint.gd").new()
const Creature := preload("res://creature.gd")
var court := preload("res://moon_court.gd").new()
var forge := preload("res://forge.gd").new()
var temple := preload("res://temple.gd").new()
var hall := preload("res://eclipse_hall.gd").new()
var moth := preload("res://fire_moth.gd").new()
var crab := preload("res://coral_crab.gd").new()
var squid := preload("res://lantern_squid.gd").new()
var umbra := preload("res://umbra.gd").new()
var bar := preload("res://boss_bar.gd").new()
const Trap := preload("res://trap.gd")
var traps := {1:preload("res://trap_creeper.gd").new(),2:preload("res://trap_blade.gd").new(),4:preload("res://trap_thorns.gd").new(),
	Health.FORGE:preload("res://trap_fire.gd").new(),Health.TEMPLE:preload("res://trap_eye.gd").new()}
var trap: Trap = null   # the one in this room, if there is one
var cast: Array = [Health.NOBODY,Health.NOBODY]   # who is in this room, left and right
var turn := 0       # whose attack comes next when two creatures share a room
var breath := 0.    # seconds of peace between two attacks
var calm := false   # nobody in the Glasshouse attacks before your first throw
var last_down := -1 # who fell last; that fall keeps pace with the sun on its way back
var morning: Sky
var spawn: Vector3
var twin := Jelly.new()
var twin_hearts := HeartMeter.new()
var other := Motion.new()
var twin_shadow := MeshInstance3D.new()
var twin_mat := ShaderMaterial.new()
var warning_motion := Motion.new()
var rose_time := 2.
var blue_time := 2.
var respawn_age := 2.
var passage := MORNING
var title := preload("res://title_card.gd").new()
var foley := preload("res://foley.gd").new()
var arrival := ""   # what you are about to hear: a new morning, or the other side of a portal
var jelly := Jelly.new()
var sun := Sun.new()
var wings: Array[Sun] = []
const LOOK_SPEED := .0024
var yaw := 0.
var pitch := deg_to_rad(-4.5)
var camera := Camera3D.new()
var focus := CameraAttributesPractical.new()
var shade := MeshInstance3D.new()
var contact := ShaderMaterial.new()
var glove := Glove.new()
var hint := Hint.new()
var sight := Sight.new()
var lane := Lane.new()
var health := Health.new()
var player_hearts := HeartMeter.new()
var vignette := ShaderMaterial.new()
var death_length := 0.
var death_progress := 0.
var jelly_hearts := HeartMeter.new()
var footwork := Footwork.new()
var motion := Motion.new()
var launch_sound: AudioStreamPlayer
var bell: AudioStreamPlayer
var catch_sound: AudioStreamPlayer
var bump_sound: AudioStreamPlayer
var jelly_hit_sound: AudioStreamPlayer
var player_hit_sound: AudioStreamPlayer
var jelly_death_sound: AudioStreamPlayer
var player_death_sound: AudioStreamPlayer
var umbra_death_sound: AudioStreamPlayer
var hand: Vector3
var input_word := "Click"
var first := true
var last_message := ""
var feedback := ""
var feedback_left := 0.
var pad_id := -1

func _ready() -> void:
	add_child(garden)
	garden.setup()
	camera.environment = garden.daybreak()
	morning = camera.environment.sky
	add_child(left_gate)
	add_child(right_gate)
	add_child(vault)
	add_child(portal)
	add_child(back_gate)
	add_child(shop)
	shop.hide()
	for place in [court,forge,temple,hall]:
		add_child(place)
	for creature in [moth,crab,squid,umbra]:
		add_child(creature)
	for device: Trap in traps.values():
		add_child(device)
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		travel_light()
	focus.dof_blur_far_enabled = true
	focus.dof_blur_far_distance = 7.5
	focus.dof_blur_far_transition = 11.
	focus.dof_blur_amount = .026
	camera.attributes = focus
	camera.position = Vector3(0,Footwork.EYE_HEIGHT,5.75)
	camera.rotation_degrees.x = -4.5
	add_child(camera)
	camera.make_current()
	fit_window()
	get_viewport().size_changed.connect(fit_window)
	var frame := get_viewport().get_visible_rect().size
	jelly.position = camera.project_position(frame*.5-Vector2(.072,.01)*minf(frame.y,frame.x/Glove.SHAPE),4.86)
	spawn = jelly.position
	motion.setup(spawn)
	warning_motion = motion
	add_child(twin)
	twin.hide()
	add_child(jelly)
	var disc := PlaneMesh.new()
	disc.size = Vector2(2.2,1.84)
	shade.mesh = disc
	shade.name = "Hover shadow"
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	contact.shader = Shade
	shade.material_override = contact
	add_child(shade)
	twin_shadow.mesh = disc
	twin_mat.shader = Shade
	twin_shadow.material_override = twin_mat
	twin_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(twin_shadow)
	twin_shadow.hide()
	add_child(lane)
	add_child(sun)
	sun.booped.connect(on_boop)
	sun.twin_booped.connect(on_boop.bind(true))
	sun.caught.connect(on_catch)
	camera.add_child(glove)
	setup_ui()
	add_child(preload("res://clarity.gd").new())
	add_child(preload("res://pause_menu.gd").new(sight))
	add_child(foley)
	setup_sound()
	var alarm := sound(preload("res://art/foley/warning.wav"),-13)
	var whoosh := sound(preload("res://art/foley/rush.wav"),-12)
	for creature in [moth,crab,squid,umbra]:
		creature.marked.connect(alarm.play)
		creature.made.connect(foley.play)
		creature.resolved.connect(on_attack.bind(creature))
	for device: Trap in traps.values():
		device.made.connect(foley.play)
		device.resolved.connect(on_trap)
	umbra.fired.connect(whoosh.play)
	vault.beat.connect(foley.play.bind("pulse"))
	var roar := sound(preload("res://art/foley/umbra_roar.wav"),-7)
	umbra.woke.connect(roar.play)
	umbra.shed.connect(func(_at: Vector3) -> void: roar.play())
	umbra.shed.connect(on_shed)
	umbra.slammed.connect(sound(preload("res://art/foley/umbra_slam.wav"),-8).play)
	umbra.breathed.connect(sound(preload("res://art/foley/umbra_breath.wav"),-12).play)
	umbra.choked.connect(sound(preload("res://art/foley/umbra_choke.wav"),-7).play)
	motion.warned.connect(on_warning)
	motion.resolved.connect(on_lunge)
	other.warned.connect(on_warning.bind(true))
	other.resolved.connect(on_lunge.bind(true))
	if DisplayServer.is_touchscreen_available():
		input_word = "Tap"
	elif not Input.get_connected_joypads().is_empty():
		select_pad(Input.get_connected_joypads()[0])
	start_round(true)
	respawn_age = 2.
	if get_tree().current_scene == self:
		checkpoint.resume(self)
	advance(0.)

# The version for the browser has a simpler renderer and often a weaker computer. There only the soft discs lie under
# the monsters, and the reflections of the sky stand still.
func travel_light() -> void:
	for light: Light3D in find_children("*","Light3D",true,false):
		light.shadow_enabled = false
	for sky: Sky in [morning,court.sky,forge.sky,temple.sky,hall.sky,vault.sky,shop.sky]:
		sky.process_mode = Sky.PROCESS_MODE_QUALITY

func setup_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	lens.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effect.shader = preload("res://trip_effect.gdshader")
	lens.material = effect
	ui.add_child(lens)
	lens.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lens.hide()
	ui.add_child(miracle)
	var edge := ColorRect.new()
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette.shader = preload("res://edge_light.gdshader")
	edge.material = vignette
	ui.add_child(edge)
	edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(player_hearts)
	ui.add_child(jelly_hearts)
	player_hearts.setup("You", Health.PLAYER_MAX, false)
	jelly_hearts.setup("Jelly", Health.JELLY_MAX, true)
	ui.add_child(twin_hearts)
	twin_hearts.setup("Blue", Health.JELLY_MAX,true)
	twin_hearts.position.y += 56.
	twin_hearts.hide()
	ui.add_child(bar)
	for gate in [portal,left_gate,right_gate,back_gate]:
		ui.add_child(gate.caption)
	ui.add_child(chart)
	ui.add_child(bonus_label)
	bonus_label.position = Vector2(26,128)
	ui.add_child(tally)
	tally.position = Vector2(26,82)
	update_tally()
	health.entered.connect(start_round)
	health.changed.connect(on_health_changed)
	display_health(health.player, health.jelly)
	ui.add_child(hint)
	ui.add_child(sight)
	ui.add_child(shop.menu)
	ui.add_child(title)

# The creature on the left or on the right. A jelly is not one of them: jelly_motion.gd moves it.
func beast(i: int) -> Creature:
	match cast[i]:
		Health.MOTH:
			return moth
		Health.CRAB:
			return crab
		Health.SQUID:
			return squid
		Health.UMBRA:
			return umbra
	return null

func left_in(i: int) -> int:
	return health.twin if i else health.jelly

func on_health_changed(player_count: int, jelly_count: int) -> void:
	display_health(player_count, jelly_count)
	twin_hearts.display(health.twin)
	update_tally()
	if cast[0] == Health.UMBRA:
		bar.set_left(jelly_count)
		umbra.feel(jelly_count)
	if health.portal_open:
		return
	for i in 2:
		if cast[i] == Health.NOBODY or left_in(i) > 0:
			continue
		var foe := beast(i)
		if foe:
			if foe.alive:
				last_down = i
				spoils(foe.center(),i)
				foe.defeat()
				foley.hush(foe.cues)
				breath = maxf(breath,1.)
				if not health.depleted():
					jelly_death_sound.pitch_scale = 1.
					jelly_death_sound.play()
		else:
			var actor := twin if i else jelly
			if actor.visible and not actor.model.top_level:
				last_down = i
				lose_jelly(i == 1)
	if health.depleted():
		if trap:
			trap.retire()
			foley.hush(trap.cues)
		death_length = remaining_death_time()
		# Slow the sound with the animation when the sun still has a long way back.
		var cue := jelly_death_sound if player_count > 0 else player_death_sound
		cue.pitch_scale = Health.EMPTY_SECONDS / death_length
		if player_count > 0 and cast[0] == Health.UMBRA:
			cue = umbra_death_sound
		cue.play()
		feedback_left = 0.
		lane.hide()

func remaining_death_time() -> float:
	var flight := Sun.DURATION - sun.elapsed if sun.active else 0.
	return health.time_until_refill(flight)

func display_health(player_count: int, jelly_count: int) -> void:
	player_hearts.display(player_count)
	jelly_hearts.display(jelly_count)

func setup_sound() -> void:
	launch_sound = sound(preload("res://art/foley/spool.wav"),-11)
	bell = sound(preload("res://art/foley/bell.wav"),-7)
	catch_sound = sound(preload("res://art/foley/catch.wav"),-8)
	bump_sound = sound(preload("res://art/foley/bump.wav"),-11)
	jelly_hit_sound = sound(preload("res://art/foley/jelly_hit.wav"),-8)
	player_hit_sound = sound(preload("res://art/foley/player_hit.wav"),-9)
	jelly_death_sound = sound(preload("res://art/foley/jelly_death.wav"),-7)
	player_death_sound = sound(preload("res://art/foley/player_death.wav"),-10)
	umbra_death_sound = sound(preload("res://art/foley/umbra_fall.wav"),-6)
	footwork.jumped.connect(sound(preload("res://art/foley/jump.wav"),-16).play)
	footwork.landed.connect(sound(preload("res://art/foley/land.wav"),-20).play)
	for brain in [motion,other]:
		brain.hopped.connect(sound(preload("res://art/foley/bounce.wav"),-19).play)
		brain.warned.connect(sound(preload("res://art/foley/warning.wav"),-11).play)
		brain.lunged.connect(sound(preload("res://art/foley/rush.wav"),-14).play)

func sound(clip: AudioStream, volume: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = clip
	player.volume_db = volume
	add_child(player)
	return player

func select_pad(id: int) -> void:
	if pad_id != id:
		pad_id = id
		input_word = "Press A"
		sight.aim(get_viewport().get_visible_rect().get_center(),true)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		pad_id = -1
		input_word = "Click"
		if health.player > 0 and (DisplayServer.get_name() == "headless" or get_window().has_focus()) and not sight.settling():
			var delta: Vector2 = event.screen_relative
			yaw = wrapf(yaw-delta.x*LOOK_SPEED,-PI,PI)
			pitch = clampf(pitch-delta.y*LOOK_SPEED,deg_to_rad(-76.),deg_to_rad(76.))
			update_view()
			sight.aim(get_viewport().get_visible_rect().get_center())
		return
	if event is InputEventJoypadMotion and absf(event.axis_value)>.22:
		select_pad(event.device)
		return
	if not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey:
		if shop.visible and event.keycode in [KEY_UP,KEY_DOWN,KEY_E,KEY_ENTER]:
			if shop.handle(event.keycode,health):
				foley.play("buy")
				# What you bought lands in your hand right after the bell.
				foley.play(["heart","shield","flare","pill"][mini(shop.selection,3)],1.,.42)
				player_hearts.display(health.player)
				update_tally()
			else:
				foley.play("browse" if event.keycode in [KEY_UP,KEY_DOWN] else "deny")
		elif event.keycode == KEY_R or event.physical_keycode == KEY_R:
			use_power()
		elif event.keycode == KEY_Q or event.physical_keycode == KEY_Q:
			if health.use_pill():
				foley.play("trip_good" if health.good else "trip_bad")
			else:
				foley.play("deny")
			update_tally()
		elif health.player > 0 and (event.keycode == KEY_SPACE or event.physical_keycode == KEY_SPACE):
			footwork.request_jump()
		return
	if health.player == 0:
		return
	if event is InputEventJoypadButton:
		select_pad(event.device)
		if event.button_index == JOY_BUTTON_B:
			footwork.request_jump()
			return
	if sun.active or health.depleted():
		return
	var pointer: Vector2
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pad_id = -1
		input_word = "Click"
		pointer = get_viewport().get_visible_rect().get_center() if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else event.position
		sight.aim(pointer)
	elif event is InputEventScreenTouch:
		pad_id = -1
		input_word = "Tap"
		pointer = event.position
	elif event is InputEventJoypadButton and event.button_index == JOY_BUTTON_A:
		pointer = sight.mouse_at
	else:
		return
	if not get_viewport().get_visible_rect().has_point(pointer):
		return
	# Sample the clicked ray once. The jelly can leave that line on either pass.
	var ray := camera.project_ray_normal(pointer)
	var origin := camera.project_ray_origin(pointer)
	var target := jelly
	if health.twin > 0:
		var gap := pointer.distance_to(camera.unproject_position(secondary_center()))
		if health.jelly == 0 or gap < pointer.distance_to(camera.unproject_position(primary_center())):
			target = twin
	# Use the jelly plane ahead and a finite reach when looking across or away from it.
	var depth := maxf(origin.z-(secondary_center().z if target == twin else primary_center().z),1.82)
	var reach := depth/maxf(-ray.z,.65)
	var aim := origin+ray*reach
	aim.y = maxf(.255,aim.y)
	feedback_left = .0
	if calm:
		calm = false
		breath = .9
	glove.set_flight(true)
	sun.launch(hand,aim,yaw)
	if health.power == Health.Power.TRIPLE:
		if wings.is_empty():
			for i in 2:
				var wing := Sun.new()
				add_child(wing)
				wing.booped.connect(on_boop)
				wing.twin_booped.connect(on_boop.bind(true))
				wings.append(wing)
		for i in 2:
			var offset := camera.basis.x*(1. if i else -1.)*reach*.235
			wings[i].set_powered(health.bonus == Health.FLARE)
			wings[i].launch(hand,aim+offset,yaw)
	if cast[0] == Health.JELLY and health.jelly > 0:
		motion.begin(aim)
	if cast[1] == Health.JELLY and health.twin > 0 and other.phase == Motion.Phase.IDLE:
		other.begin(aim)
		other.duration += 1.7
	launch_sound.play()
	update_hint()

func use_power() -> void:
	if not health.activate():
		foley.play("deny")
		return
	foley.play("nova" if health.power == Health.Power.NOVA else "eclipse")
	if health.power == Health.Power.NOVA:
		on_boop(false,false,true)
		on_boop(false,true,true)
	else:
		for creature in [moth,crab,squid,umbra]:
			foley.hush(creature.cues)
	update_tally()

func on_boop(returning: bool, second := false, nova := false) -> void:
	if cast[0] == Health.UMBRA and second:
		if not nova:
			feed()
		return
	if health.depleted() or left_in(1 if second else 0) == 0:
		return
	var foe := beast(1 if second else 0)
	if foe:
		foe.strike()
	else:
		(twin if second else jelly).boop(returning)
	health.hit_jelly(second,returning,nova)
	var impact := bell if left_in(1 if second else 0) == 0 else jelly_hit_sound
	impact.pitch_scale = 1.26 if returning else .92
	impact.play()
	sight.hit_left = .15

# Straight into the open mouth.
func feed() -> void:
	if health.depleted() or not umbra.swallow():
		return
	umbra.strike()
	health.wound(umbra.FEAST)
	bell.pitch_scale = .8
	bell.play()
	sight.hit_left = .15
	feedback = "Swallowed!"
	feedback_left = .9

# One of the suns in its crown has come loose.
func on_shed(at: Vector3) -> void:
	make_pickup(1 if health.player < Health.PLAYER_MAX else 0,at,Vector3(-.9 if umbra.stage == 1 else .9,0.,5.0))

func on_catch() -> void:
	first = false
	glove.set_flight(false)
	catch_sound.play()

func on_warning(second := false) -> void:
	warning_motion = other if second else motion
	lane.aim_at(warning_motion.landing,warning_motion.destination,Motion.HALF_WIDTH)

func on_attack(connected: bool, creature: Creature) -> void:
	on_lunge(connected,creature == beast(1))

func on_lunge(connected: bool, second := false) -> void:
	var i := 1 if second else 0
	if beast(i) == null:
		lane.hide()
	# In a pair the other one is next, after a breath. Two jellies keep out of each other's way by themselves.
	turn = 1-i
	if beast(0) or beast(1):
		breath = maxf(breath,1.16 if beast(0) and beast(1) else .45)
	if health.depleted() or left_in(i) == 0:
		return
	var foe := beast(i)
	if connected:
		if health.bonus == Health.SHIELD:
			health.bonus = 0
			update_tally()
			foley.play("block")
			feedback = "Blocked!"
			feedback_left = .7
			nerves_of(second).seethe(.8)
			return
		health.hit_player()
		if foe == null or foe.shoves:
			footwork.bump((camera.position.x-(foe.center() if foe else (other if second else motion).landing).x)*.2)
		glove.bump()
		var impact := bump_sound if health.player == 0 else player_hit_sound
		impact.play()
		feedback = "Hit!" if foe else "Bumped!"
		nerves_of(second).gloat(1.1)
	else:
		feedback = "Dodged!"
		nerves_of(second).seethe(.7)
		# Fire, water and bubbles make their own noise when they miss.
		if foe == null or foe == umbra:
			foley.play("dodge")
	feedback_left = .66

# What the trap of this room did to you, or tried to.
func on_trap(connected: bool) -> void:
	if health.player == 0 or health.depleted() and health.level != 4:
		return
	if not connected:
		feedback = "Dodged!"
		feedback_left = .66
		foley.play("dodge")
		for i in 2:
			if left_in(i) > 0:
				nerves_of(i == 1).seethe(.7)
		return
	if health.level == 4:
		# The thorns throw you out on the nearer side.
		footwork.bump(0.,trap.pushed)
	if health.bonus == Health.SHIELD:
		health.bonus = 0
		update_tally()
		foley.play("block")
		feedback = "Blocked!"
		feedback_left = .7
		return
	if health.level != 4:
		health.hit_player()
	elif not health.prick():
		glove.bump()
		bump_sound.play()
		feedback = "Bumped!"
		feedback_left = .66
		return
	glove.bump()
	(bump_sound if health.player == 0 else player_hit_sound).play()
	feedback = "Hit!"
	feedback_left = .66
	# There is nothing they like better.
	for i in 2:
		if left_in(i) > 0:
			nerves_of(i == 1).gloat(1.3)

func nerves_of(second := false) -> RefCounted:
	var foe := beast(1 if second else 0)
	return foe.nerves if foe else (twin if second else jelly).nerves

# They smell the last heart, and they all laugh when you fall.
func set_mood(frozen: bool) -> void:
	for nerves in [jelly.nerves,twin.nerves,moth.nerves,crab.nerves,squid.nerves,umbra.nerves]:
		nerves.hunger = 1. if health.player == 1 else 0.
		if health.player == 0:
			nerves.gloat(.3)
	jelly.held = frozen
	twin.held = frozen

func _physics_process(dt: float) -> void:
	advance(dt)

func move_player(dt: float) -> void:
	var direction := Input.get_vector("walk_left","walk_right","walk_forward","walk_back")
	if pad_id >= 0:
		var stick := Vector2(Input.get_joy_axis(pad_id,JOY_AXIS_LEFT_X),Input.get_joy_axis(pad_id,JOY_AXIS_LEFT_Y))
		if stick.length()>.18:
			direction = stick.limit_length()
		var aim := Vector2(Input.get_joy_axis(pad_id,JOY_AXIS_RIGHT_X),Input.get_joy_axis(pad_id,JOY_AXIS_RIGHT_Y))
		if aim.length()>.18:
			var frame := get_viewport().get_visible_rect().size
			sight.aim((sight.mouse_at+aim*dt*677.).clamp(Vector2.ONE,frame-Vector2.ONE),true)
	if release_forward:
		if direction.y >= -.05:
			release_forward = false
		else:
			direction.y = 0.
	var travel := direction.rotated(-yaw)*WALK_SPEED*health.speed()*dt + footwork.advance(dt)
	var next := camera.position
	var branching := health.portal_open and health.level in Health.ARENAS
	next.x = clampf(next.x+travel.x,-2.14 if branching else spawn.x-SIDE_LIMIT,2.14 if branching else spawn.x+SIDE_LIMIT)
	var near := NEAR_DISTANCE
	if health.portal_open:
		near = -1.52 if health.level in [3,4] else .99
		var shut := locked_gate()
		if shut and next.x*signf(shut.position.x) > .78:
			near = 2.
	elif back_gate.visible and not sun.active:
		near -= 1.28*smoothstep(1.03,1.42,spawn.x-next.x)
	next.z = clampf(next.z+travel.y,spawn.z+near,spawn.z+FAR_DISTANCE)
	if trap:
		next.z = trap.hold(camera.position.z,next.z)
	next.y = Footwork.EYE_HEIGHT + footwork.height
	camera.position = next
	update_view()

func update_view() -> void:
	camera.rotation = Vector3(maxf(pitch-deg_to_rad(7.5)*footwork.height,deg_to_rad(-85.)),yaw,0.)
	hand = camera.project_position(Glove.grip(get_viewport().get_visible_rect().size),HAND_DEPTH)

# A wide window shows more of the room to the sides, a tall one more floor and ceiling. Nothing gets cut off.
func fit_window() -> void:
	var frame := get_viewport().get_visible_rect().size
	var tall := frame.x/frame.y < Glove.SHAPE-.001
	camera.keep_aspect = Camera3D.KEEP_WIDTH if tall else Camera3D.KEEP_HEIGHT
	camera.fov = rad_to_deg(2.*atan(tan(deg_to_rad(FIELD*.5))*Glove.SHAPE)) if tall else FIELD
	if glove.is_node_ready():
		glove.settle()
	update_view()

func update_tally() -> void:
	tally.refresh(health.coins,health.xp)
	chart.refresh(health)
	bonus_label.refresh(health)
	shop.count(health.coins)
	sun.set_powered(health.bonus == Health.FLARE)

# Everything you beat drops a coin and a heart. The boss drops a hoard.
func spoils(at: Vector3, i: int) -> void:
	if cast[i] == Health.UMBRA:
		var kinds := [0,1,0,randi_range(Health.FLARE,Health.SHIELD),0,1,0]
		for k in kinds.size():
			make_pickup(kinds[k],at,Vector3((k-3)*.50,0.,spawn.z+3.05+.10*absf(k-3)))
		return
	for heart in [false,true]:
		var x := .58 if heart else -.58
		if cast[1] != Health.NOBODY:
			x = (1. if i else -1.)*(.46 if heart else 1.27)
		make_pickup(1 if heart else 0,at,Vector3(x,0.,spawn.z+2.99))

func make_pickup(kind: int, at: Vector3, landing: Vector3) -> void:
	var pick := Drop.new()
	add_child(pick)
	loot.append(pick)
	pick.setup(health.level,kind,at,landing,Health.NAMES[health.substance])

func reward() -> void:
	if not health.claim():
		return
	foley.play("chest" if health.level == 3 else "crystal")
	if trap:
		trap.retire()
		foley.hush(trap.cues)
	var start := Vector3(0,1.42,2.42)
	for i in 5:
		var kind := 0
		if health.level == 3:
			if i == 2:
				kind = health.prize
			elif i == 3:
				kind = 1
		make_pickup(kind,start,Vector3((i-2)*.49,0.,1.60+.12*absf(i-2)))
	update_tally()

func pickups(dt: float, walked: bool) -> void:
	for i in range(loot.size()-1,-1,-1):
		var pick := loot[i]
		if not pick.visible:
			continue
		var hidden := pick.age < Drop.RELEASE
		var reached := pick.advance(dt,camera.position,walked)
		pick.quiet_name(camera)
		if hidden and pick.age >= Drop.RELEASE:
			foley.play("appear")
		if reached and health.take(pick.kind):
			foley.take(pick.kind)
			player_hearts.display(health.player)
			update_tally()
			loot.remove_at(i)
			pick.queue_free()

# Straight ahead leads on, left leads back, and on the right is whatever hangs on this room.
# The first room has nothing behind it, so its left side can hold a second door.
func open_paths() -> void:
	# In a room that was already cleared they stand open when you walk in.
	if arrival.is_empty() and respawn_age > .1:
		foley.play("portal")
	if health.level in [3,4]:
		portal.open_at(Vector3(0,0,-1.68),health.back(),health.place(health.back()),false,name_of(health.back()))
	elif health.level == Health.SHOP:
		lead(portal,-1.54,health.back())
	elif health.level == Health.ECLIPSE:
		var next := health.tomorrow()
		var dawn: int = next.order[0]
		portal.open_at(Vector3(0,0,spawn.z),dawn,dawn+10*next.looks[dawn],false,"Next morning")
	else:
		lead(portal,0.,health.onward())
		if health.back():
			lead(left_gate,-1.54,health.back())
		var sides := health.side_doors()
		for i in sides.size():
			lead(right_gate if i == sides.size()-1 else left_gate,1.54 if i == sides.size()-1 else -1.54,sides[i])
	for item in [jelly,twin,jelly.burst,twin.burst,shade,twin_shadow]:
		item.hide()
	for creature in [moth,crab,squid,umbra]:
		creature.leave()

func lead(gate: Node3D, x: float, to: int) -> void:
	var words := Places.sign_of(health.place(to))
	if to == 4 and not health.claimed&8:
		words += "  −1 HP"
	gate.open_at(Vector3(x,0,spawn.z),to,health.place(to),true,words)

func name_of(room: int) -> String:
	return Places.ALL[health.place(room)].name

func travel(dt: float, walked: bool) -> void:
	if not portal.visible:
		open_paths()
	for gate in [portal,left_gate,right_gate]:
		if not gate.visible:
			continue
		if gate.advance(dt,camera.position) and walked:
			var hearts := health.player
			health.enter_portal(gate.destination)
			if health.player < hearts:
				foley.play("prick",1.,.12)
			return

# The cursed room takes a heart, and it won't take your last one.
func locked_gate() -> Node3D:
	if health.player <= 1 and (health.claimed&8) == 0:
		for gate in [left_gate,right_gate]:
			if gate.visible and gate.destination == 4:
				return gate
	return null

func start_round(fresh_run: bool) -> void:
	passage = MORNING if fresh_run else passage_to(health.place())
	arrival = "morning" if fresh_run else "portal"
	death_length = 0.
	death_progress = 0.
	for pick in loot:
		if fresh_run:
			pick.queue_free()
		else:
			pick.visible = pick.trip == health.level
	if fresh_run:
		loot.clear()
	back_gate.hide()
	portal.hide()
	left_gate.hide()
	right_gate.hide()
	vault.hide()
	shop.enter(health.level == Health.SHOP)
	cast = health.cast_in(health.level)
	var pair: bool = cast[1] != Health.NOBODY
	turn = 0 if health.jelly > 0 else 1
	breath = 0.
	last_down = -1
	calm = health.level == health.order[0]
	for creature in [moth,crab,squid,umbra]:
		creature.leave()
		foley.hush(creature.cues)
	umbra.stage = 0
	for i in 2:
		var foe := beast(i)
		if foe:
			foe.enter(Vector3((2*i-1)*1.05 if pair else 0.,1.94,spawn.z),left_in(i) > 0,not pair)
	if cast[0] == Health.UMBRA:
		umbra.feel(health.jelly)
		bar.setup(health.jelly,Health.BOSS_MAX)
	bar.visible = cast[0] == Health.UMBRA and health.jelly > 0
	for device: Trap in traps.values():
		device.leave()
		foley.hush(device.cues)
	trap = traps[health.level] if health.level in health.traps else null
	if health.level in [3,4]:
		vault.enter(health.level == 4,health.rewarded())
	if health.level == 1:
		garden.wear(health.looks[1])
	elif health.level == 2:
		court.wear(health.looks[2])
	elif health.level == Health.FORGE:
		forge.wear(health.looks[Health.FORGE])
	elif health.level == Health.TEMPLE:
		temple.wear(health.looks[Health.TEMPLE])
	garden.visible = health.level == 1
	court.visible = health.level == 2
	forge.visible = health.level == Health.FORGE
	temple.visible = health.level == Health.TEMPLE
	hall.visible = health.level == Health.ECLIPSE
	if trap:
		trap.arm(health.looks.get(health.level,0),health.trapped(),pair)
	court.things["Tiles"].set_shader_parameter("bed",1. if trap and court.visible else 0.)
	if temple.eye:
		# There is room for one eye in the wheel.
		temple.eye.visible = temple.worn == 1 and trap == null
	set_air()
	camera.position = Vector3(0,Footwork.EYE_HEIGHT,5.75)
	if health.level == 4 and trap and trap.armed:
		# Far enough away to see the thorns.
		camera.position.z = trap.START
	yaw = 0.
	pitch = deg_to_rad(-4.5)
	camera.rotation = Vector3(pitch,0.,0.)
	footwork.airborne = false
	footwork.buffer = 0.
	footwork.height = 0.
	footwork.push_time = Footwork.BUMP_DURATION
	release_forward = not fresh_run or health.day > 1
	move_player(0.)
	jelly.end_death()
	twin.end_death()
	var both: bool = cast[0] == Health.JELLY and cast[1] == Health.JELLY
	jelly.become(Jelly.native(health.place(),1 if both else 0))
	twin.become(Jelly.native(health.place(),2 if both else 0))
	jelly.visible = cast[0] == Health.JELLY and health.jelly > 0
	shade.visible = jelly.visible
	twin.visible = cast[1] == Health.JELLY and health.twin > 0
	twin_shadow.visible = twin.visible
	if health.level in Health.ARENAS and health.back() and not health.portal_open:
		back_gate.open_at(spawn,health.back(),health.place(health.back()))
		back_gate.position = spawn + Vector3(-1.91,-.28,1.58)
		back_gate.rotation.y = .57
		back_gate.width = .65
	jelly_hearts.visible = cast[0] != Health.NOBODY and cast[0] != Health.UMBRA
	twin_hearts.visible = pair
	name_tag(jelly_hearts,0)
	name_tag(twin_hearts,1)
	twin_hearts.display(health.twin)
	jelly_hearts.display(health.jelly)
	motion.setup(Vector3(-1.18,spawn.y,spawn.z) if pair else spawn,-1. if pair else 0.)
	other.setup(Vector3(1.18,spawn.y,spawn.z),1.)
	jelly.position = motion.home
	twin.position = other.home
	jelly.since_boop = 1.
	twin.since_boop = 1.
	jelly.advance(0.,hand,motion)
	twin.advance(0.,hand,other)
	lane.hide()
	feedback_left = 0.
	warning_motion = motion
	respawn_age = 0.
	title.arrive(health.place(),greeting(),health.map_flags() & (1<<(health.level-1)) != 0,trap.card if trap and trap.armed else "")
	first = true
	if fresh_run and get_tree().current_scene == self:
		health.remember()

# A new run, from the pause menu. A sun that is still flying is back in your hand at once.
func restart(wish := "") -> void:
	for flying in [sun]+wings:
		flying.active = false
		flying.hide()
		flying.trail.clear_surfaces()
	glove.set_flight(false)
	health.start_over(wish)
	advance(0.)

# What the title card says over the name of the room.
func greeting() -> String:
	var at := health.order.find(health.level)
	if at < 0:
		return Places.SIGNS[health.level]
	return "Day %d" % health.day if at == 0 and health.day > 1 else "Trip "+["one","two","three","four"][at]

# Two jellies go by their colours. Everybody else goes by what they are.
func name_tag(meter: HeartMeter, i: int) -> void:
	var who: int = cast[i]
	var words: String = ["","Jelly","Moth","Crab","Squid",""][who]
	var tint: Color = [Color.WHITE,Color("ffa4ac"),Color("ffb873"),Color("ff9c8e"),Color("c9b0ff"),Color.WHITE][who]
	if who == Health.JELLY:
		var actor := twin if i else jelly
		tint = Color(Jelly.KINDS[actor.kind].name)
		if cast[0] == cast[1]:
			words = actor.kind
	meter.caption.text = words
	meter.owner_name = words
	meter.caption.modulate = tint

# Each room has its own ambient colour, haze and grade, so no two trips share a mood.
func set_air() -> void:
	var air := camera.environment
	var mood: Dictionary = Places.ALL[health.place()].air
	if health.level in [3,4]:
		air.sky = vault.sky
	elif health.level == Health.SHOP:
		air.sky = shop.sky
	else:
		air.sky = {1:morning,2:court.sky,Health.FORGE:forge.sky,Health.TEMPLE:temple.sky,Health.ECLIPSE:hall.sky}[health.level]
	air.ambient_light_color = Color(mood.ambient)
	air.ambient_light_energy = mood.light
	air.fog_light_color = Color(mood.haze)
	air.fog_density = mood.fog
	air.tonemap_exposure = mood.exposure
	air.adjustment_enabled = true
	air.adjustment_contrast = mood.contrast
	air.adjustment_saturation = mood.colour
	if hall.visible:
		dim_hall()

# In Eclipse Hall the light follows the boss: day, total eclipse, and a new morning.
func dim_hall() -> void:
	hall.set_dawn(umbra.daylight())
	hall.breathe(camera.environment)
	hall.mirror(umbra.center(),umbra.glare(),umbra.blood)

func show_respawn() -> void:
	var t := minf(1.,respawn_age/.72)
	glove.revive = t
	if respawn_age <= .8 or jelly.sparks[0].visible or twin.sparks[0].visible:
		jelly.respawn(t if health.jelly > 0 else 1.)
		if cast[1] != Health.NOBODY:
			twin.respawn(t if health.twin > 0 else 1.)
			twin_hearts.refill(t)
		player_hearts.refill(t)
		jelly_hearts.refill(t)
	title.play(respawn_age)
	var fade := 1.-smoothstep(.0,.32,respawn_age)
	var tint := passage
	if health.player == 0:
		fade = smoothstep(.82,.99,death_progress)
		tint = MORNING
	else:
		for gate in [portal,left_gate,right_gate,back_gate]:
			if gate.visible and absf(camera.position.x-gate.position.x) < gate.width and gate != locked_gate():
				var close := 1.-smoothstep(.55,1.22,camera.position.z-gate.position.z)
				if close > fade:
					fade = close
					tint = passage_to(gate.place)
	vignette.set_shader_parameter("gate",fade)
	vignette.set_shader_parameter("gate_tint",Vector3(tint.r,tint.g,tint.b))

# The light you walk through is the light of the room on the other side.
func passage_to(place: int) -> Color:
	return (Places.ALL[place].ink as Color).lerp(Color.WHITE,.18)

func lose_jelly(second: bool) -> void:
	var actor := twin if second else jelly
	var brain := other if second else motion
	spoils(actor.body_center(),1 if second else 0)
	actor.begin_death()
	if brain == warning_motion:
		lane.hide()
	brain.enter(Motion.Phase.IDLE,1.)
	if second:
		blue_time = 0.
	else:
		rose_time = 0.
	if not health.depleted():
		jelly_death_sound.pitch_scale = 1.
		jelly_death_sound.play()

func animate_enemy(actor, brain, dead: bool, timer: float, disk, mat) -> void:
	if not actor.visible:
		return
	if dead:
		if health.depleted() and last_down == (1 if actor == twin else 0):
			actor.play_death(minf(.78,death_progress))
		elif timer >= .93:
			actor.hide()
			actor.burst.hide()
			disk.hide()
			return
		else:
			actor.play_death(minf(.78,timer/Health.EMPTY_SECONDS))
	actor.sidelight(sun.position,sun.active)
	var anchor: Vector3 = actor.model.global_position if dead else actor.position
	var height: float = actor.body_center().y-brain.home.y
	disk.position = Vector3(anchor.x,.049,anchor.z)
	disk.scale = Vector3.ONE*(1.+height*.32)*(1.-brain.dash*.2)
	var weight: float = actor.burst.shadow_weight if dead else 1.
	mat.set_shader_parameter("strength",clampf(.66-.37*height,.14,.78)*weight)

# Is an attack from this side on its way?
func striking(i: int) -> bool:
	if cast[i] == Health.NOBODY or left_in(i) == 0:
		return false
	var foe := beast(i)
	if foe:
		return foe.busy()
	var brain := other if i else motion
	return brain.charging() or brain.phase == Motion.Phase.RECOVER

# Only one of a pair attacks at a time. Two creatures take turns; a jelly comes in when it is ready.
# When it is the trap's turn, everybody waits for it.
func may_strike(i: int) -> bool:
	if calm or trap and (trap.busy() or trap.due()):
		return false
	var j := 1-i
	if cast[j] == Health.NOBODY or left_in(j) == 0:
		return breath <= 0.
	return breath <= 0. and not striking(j) and (beast(i) == null or beast(j) == null or turn == i)

func direct(dt: float, frozen: bool) -> void:
	if not frozen:
		breath = maxf(0.,breath-dt)
	for i in 2:
		var foe := beast(i)
		if foe:
			if foe.alive:
				if health.player == 0:
					foe.linger(dt,camera.position)
				elif not frozen:
					foe.advance(dt,camera.position,footwork.height,may_strike(i))
			elif foe.visible:
				foe.fallen = death_progress if health.depleted() and last_down == i else minf(1.,foe.fallen+dt/Health.EMPTY_SECONDS)
				foe.perish(foe.fallen)
				foe.visible = foe.fallen < 1.
		elif cast[i] == Health.JELLY and left_in(i) > 0 and not frozen and not health.depleted():
			var brain := other if i else motion
			if brain.phase != Motion.Phase.SETTLE or may_strike(i):
				brain.advance(dt,camera.position,footwork.height)
	if trap:
		trap.halt(frozen)
	if trap and not frozen:
		trap.advance(dt,camera.position,footwork.height,not calm and breath <= 0. and not striking(0) and not striking(1))
		if trap.busy():
			# Afterwards the monsters give you a moment, and then it is their turn again.
			breath = .8

func center_of(i: int) -> Vector3:
	var foe := beast(i)
	return foe.center() if foe else (twin if i else jelly).body_center()

func primary_center() -> Vector3:
	return center_of(0)

# The boss's open mouth counts as a second target.
func secondary_center() -> Vector3:
	return umbra.mouth() if cast[0] == Health.UMBRA else center_of(1)

func girth_of(i: int) -> Vector3:
	if cast[0] == Health.UMBRA and i == 1:
		return umbra.GULLET if umbra.gaping() else Vector3.ZERO
	if cast[i] == Health.NOBODY or left_in(i) == 0:
		return Vector3.ZERO
	var foe := beast(i)
	return foe.radii() if foe else (twin if i else jelly).body_radii()

func step(dt: float) -> void:
	foley.advance(dt)
	if arrival:
		foley.arrive(health.level,health.looks.get(health.level,0),title.quiet,arrival == "morning")
		arrival = ""
	var seconds := ceili(health.freeze)
	var frozen := health.freeze > 0.
	health.freeze = maxf(0.,health.freeze-dt)
	health.blast = maxf(0.,health.blast-dt)
	if frozen and seconds != ceili(health.freeze):
		foley.play("second" if health.freeze > 0. else "thaw")
	var fighting := not calm and (beast(0) != null or beast(1) != null) or motion.phase != Motion.Phase.IDLE or other.phase != Motion.Phase.IDLE
	if health.tick_bonus(dt,fighting) or seconds != ceili(health.freeze):
		update_tally()
	respawn_age += dt
	rose_time += dt
	blue_time += dt
	feedback_left = maxf(.0,feedback_left-dt)
	var old_body := primary_center()
	var old_twin := secondary_center()
	var previous := camera.position
	move_player(dt)
	var walked := previous.x != camera.position.x or previous.z != camera.position.z
	if not walked:
		foley.stand()
	elif not footwork.airborne and footwork.push_time >= Footwork.BUMP_DURATION:
		foley.walk(Vector2(camera.position.x-previous.x,camera.position.z-previous.z).length(),health.level)
	if health.level in [3,4]:
		if walked and camera.position.z <= 4.12 and absf(camera.position.x)<1.12:
			reward()
		vault.animate(dt,health.rewarded())
	pickups(dt,walked and footwork.push_time >= Footwork.BUMP_DURATION)
	direct(dt,frozen)
	jelly.position = motion.position
	twin.position = other.position
	set_mood(frozen)
	glove.revive = minf(1.,respawn_age/.72)
	glove.advance(dt,false)
	jelly.advance(dt,sun.position if sun.active else hand,motion)
	if cast[1] == Health.JELLY:
		twin.advance(dt,sun.position if sun.active else hand,other)
	if sun.active:
		var a := girth_of(0)
		var b := girth_of(1)
		for wing in wings:
			if wing.active:
				wing.advance(dt,hand,old_body,primary_center(),a,old_twin,secondary_center(),b)
				if not wing.active:
					wing.trail.clear_surfaces()
		sun.advance(dt,hand,old_body,primary_center(),a,old_twin,secondary_center(),b)
	if cast[0] == Health.UMBRA:
		umbra.inside = sun.active and ((sun.position-umbra.center())/umbra.SKULL).length() < 1.
		bar.advance(dt,smoothstep(2.1,3.1,umbra.age),umbra.nerves.rage)
	health.advance(dt, sun.active)
	if back_gate.visible:
		back_gate.advance(dt,camera.position)
		back_gate.scale *= .45
		if health.depleted():
			back_gate.hide()
		elif not sun.active and walked and camera.position.x < spawn.x-1.36 and camera.position.z < spawn.z+2.55:
			health.enter_portal()
			return
	if health.portal_open:
		travel(dt,walked)
	if death_length > 0.:
		death_progress = clampf(1. - remaining_death_time() / death_length, 0., 1.)

func advance(dt: float) -> void:
	# Keep the collision sweep and the jump clock accurate during long frames.
	var count := maxi(1,ceili(dt*60.-.00001))
	for i in count:
		step(dt/count)
	if sun.active:
		sun.draw_tail()
		for wing in wings:
			if wing.active:
				wing.draw_tail()
	else:
		sun.position = hand
	if lens.visible and health.active_effect < 0 and arrival.is_empty() and respawn_age > .1:
		foley.play("sober")
	lens.visible = health.active_effect >= 0
	if lens.visible:
		var elapsed := health.effect_age
		effect.set_shader_parameter("strength", smoothstep(0.,.39,elapsed)*(smoothstep(0.,.48,health.trip_seconds) if health.clear_met else 1.))
		effect.set_shader_parameter("clock",elapsed)
		effect.set_shader_parameter("kind",health.active_effect)
		effect.set_shader_parameter("blend",health.mix_seed)
	show_respawn()
	for gate in [portal,left_gate,right_gate]:
		gate.place_caption(camera,bonus_label.get_rect() if bonus_label.visible else Rect2())
		if title.covers(gate.caption.get_rect()):
			gate.caption.hide()
	animate_enemy(jelly,motion,health.jelly==0,rose_time,shade,contact)
	animate_enemy(twin,other,health.twin==0,blue_time,twin_shadow,twin_mat)
	glove.set_fall(death_progress if health.player == 0 else 0.)
	vignette.set_shader_parameter("hit",glove.hit_weight if health.player > 0 else 0.)
	vignette.set_shader_parameter("fall", glove.fall)
	vignette.set_shader_parameter("stare",trap.glare() if trap and trap.visible else 0.)
	sight.visible = not health.depleted()
	focus.dof_blur_far_distance = camera.position.z+(6.5 if hall.visible else 1.25)
	if hall.visible:
		dim_hall()
	if lane.visible:
		lane.timing(warning_motion.progress() if warning_motion.phase==Motion.Phase.WARNING else 1.)
	var alarm := warning_motion.progress() if warning_motion.phase == Motion.Phase.WARNING else -1.
	var marker := (twin if warning_motion == other else jelly).target.to_global(Vector3(0,1.28,0)) as Vector3
	var wave := -1.
	for i in 2:
		var foe := beast(i)
		if foe and foe.alive:
			if foe.warning() >= 0. and not (foe == umbra and umbra.gaping()):
				alarm = foe.warning()
				marker = foe.crest()
			if foe.wave_eta(camera.position) >= 0.:
				wave = foe.wave_eta(camera.position)
	if trap:
		if trap.warning() >= 0.:
			alarm = trap.warning()
			marker = trap.crest()
		if trap.wave_eta(camera.position) >= 0.:
			wave = trap.wave_eta(camera.position)
	var head := get_viewport().get_visible_rect().get_center()
	if camera.is_position_behind(marker):
		head.x = 0. if camera.to_local(marker).x < 0. else head.x*2.
	else:
		head = camera.unproject_position(marker)
	sight.wave_countdown(wave if not health.depleted() else -1.,"Creeper" if trap and trap.busy() else "Wave")
	sight.bait(umbra.gaping() and not health.depleted(),camera.unproject_position(umbra.mouth()),umbra.breath_drawn())
	sight.show_power(health.freeze)
	miracle.play(health.freeze,health.blast)
	sight.advance(dt,not health.depleted() and alarm >= 0.,head,maxf(0.,alarm),not sun.active)
	update_hint()

# In front of a door the hint says where it goes. From further away it names the one that leads on.
func way_out() -> String:
	if health.level == Health.ECLIPSE:
		return "Walk into the next morning"
	if health.level == Health.SHOP:
		return "Left portal   ·   "+name_of(health.back())
	if health.level in [3,4]:
		if not health.rewarded():
			return "Walk to the chest" if health.level == 3 else "Walk to the crystal"
		return "Return to "+name_of(health.back())
	for gate in [left_gate,right_gate]:
		if gate.visible and camera.position.x*signf(gate.position.x) > .78:
			if gate == locked_gate():
				return "You need 2 hearts"
			var words: String = Places.sign_of(gate.place)
			return words+" room" if gate.destination in [3,4] else ("Back to "+words if gate.destination == health.back() else words)
	var next: String = Places.sign_of(health.place(health.onward()))
	if camera.position.z < spawn.z+3.:
		return next
	return "Straight ahead   ·   "+next

func update_hint() -> void:
	var state := "again"
	if health.portal_open:
		state = way_out()
		# The thorns have something to say in a room without a fight.
		if trap and trap.armed and trap.words(camera.position):
			state = "!"+trap.words(camera.position)
	elif health.depleted():
		state = "flight"
	elif trap and trap.busy() and not trap.struck and trap.words(camera.position):
		state = ("" if trap.held else "!")+trap.words(camera.position)
	elif warning_motion.phase == Motion.Phase.WARNING:
		state = "warning"
	elif warning_motion.phase == Motion.Phase.LUNGE:
		state = "flight"
	elif striking(0) and beast(0):
		state = beast(0).instruction(camera.position)
	elif striking(1) and beast(1):
		state = beast(1).instruction(camera.position)
	elif feedback_left>.0:
		state = feedback
	elif calm:
		state = "start"
	elif beast(0) and health.jelly > 0:
		state = beast(0).instruction(camera.position)
	elif beast(1) and health.twin > 0:
		state = beast(1).instruction(camera.position)
	elif sun.active:
		state = "return" if first and sun.elapsed>.35 and sun.elapsed<1.53 else "flight"
	elif back_gate.visible and first:
		state = "Aim and throw   ·   Left portal returns to "+name_of(back_gate.destination)
	elif first:
		state = "start"
	elif not sun.out_hit and not sun.back_hit:
		state = "miss"
	var text := state+input_word
	if last_message != text:
		hint.present(state,input_word)
		last_message = text
