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
var treasure := preload("res://portal.gd").new()
var curse := preload("res://portal.gd").new()
var bonus_label := preload("res://satchel.gd").new()
var tally := preload("res://purse.gd").new()
var back_gate := preload("res://portal.gd").new()
var portal := preload("res://portal.gd").new()
var shop := preload("res://shop.gd").new()
var checkpoint := preload("res://checkpoint.gd").new()
var sea := preload("res://sea_pair.gd").new()
var forge := preload("res://forge.gd").new()
var moth := preload("res://fire_moth.gd").new()
var court := preload("res://moon_court.gd").new()
var morning: Sky
var spawn: Vector3
var twin := Jelly.new()
var twin_hearts := HeartMeter.new()
var other := Motion.new()
var twin_shadow := MeshInstance3D.new()
var twin_mat := ShaderMaterial.new()
var warning_motion := Motion.new()
var final_enemy: Node3D
var rose_time := 2.
var blue_time := 2.
var respawn_age := 2.
var passage := MORNING
var title := preload("res://title_card.gd").new()
var jelly := Jelly.new()
var sun := Sun.new()
var wings: Array[Sun] = []
const LOOK_SPEED := .0024
var yaw := 0.
var pitch := deg_to_rad(-4.5)
const AIR := {
	1: {"ambient":"bce3ff","light":.41,"haze":"b0dfdc","fog":.0012,"exposure":.90,"contrast":1.,"colour":1.},
	2: {"ambient":"b6b8ff","light":.42,"haze":"3a2a66","fog":0.,"exposure":.94,"contrast":1.03,"colour":1.05},
	3: {"ambient":"ffdcae","light":.40,"haze":"ffd9a0","fog":.0008,"exposure":.90,"contrast":1.07,"colour":1.08},
	4: {"ambient":"8a6bff","light":.42,"haze":"3a0f4a","fog":.022,"exposure":.95,"contrast":1.06,"colour":1.08},
	5: {"ambient":"a99cff","light":.30,"haze":"4a1420","fog":.006,"exposure":.95,"contrast":1.04,"colour":1.04},
	6: {"ambient":"a8e0b4","light":.34,"haze":"2f5a40","fog":.0,"exposure":.95,"contrast":1.05,"colour":1.06},
	7: {"ambient":"9fd4ff","light":.40,"haze":"0d3f6c","fog":.030,"exposure":.94,"contrast":1.05,"colour":1.08},
}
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
	add_child(treasure)
	add_child(curse)
	add_child(vault)
	add_child(portal)
	add_child(back_gate)
	add_child(shop)
	shop.hide()
	add_child(sea)
	add_child(forge)
	forge.hide()
	add_child(moth)
	add_child(court)
	court.hide()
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
	for material in [twin.skin,twin.bell,twin.face.lips]:
		material.set_shader_parameter("moon",1.)
	twin.face.recolor(Color(1.,.10,.16))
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
	setup_sound()
	moth.marked.connect(sound(preload("res://art/foley/warning.wav"),-13).play)
	moth.fired.connect(sound(preload("res://art/foley/rush.wav"),-11).play)
	moth.resolved.connect(on_lunge)
	sea.warn.connect(sound(preload("res://art/foley/warning.wav"),-13).play)
	sea.fire.connect(sound(preload("res://art/foley/rush.wav"),-12).play)
	sea.impact.connect(on_lunge)
	motion.warned.connect(on_warning)
	motion.resolved.connect(on_lunge)
	other.warned.connect(on_warning.bind(true))
	other.resolved.connect(on_lunge.bind(true))
	if DisplayServer.is_touchscreen_available():
		input_word = "Tap"
	elif not Input.get_connected_joypads().is_empty():
		select_pad(Input.get_connected_joypads()[0])
	if get_tree().current_scene == self:
		checkpoint.resume(self)
	advance(0.)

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
	for gate in [portal,treasure,curse,back_gate]:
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

func on_health_changed(player_count: int, jelly_count: int) -> void:
	display_health(player_count, jelly_count)
	twin_hearts.display(health.twin)
	update_tally()
	if health.portal_open:
		return
	final_enemy = null
	if sea.visible:
		for i in 2:
			if sea.alive[i] and (health.twin if i else jelly_count) == 0:
				var guardian := sea.squid if i else sea.crab
				scatter(guardian.position,i==1)
				sea.defeat(i)
				final_enemy = guardian
				if not health.depleted():
					jelly_death_sound.play()
	if health.level == Health.FORGE and jelly_count == 0 and moth.visible:
		scatter(moth.body.position,false)
		moth.cancel()
		final_enemy = moth
	if jelly_count == 0 and jelly.visible and not jelly.model.top_level:
		lose_jelly(false)
		final_enemy = jelly
	if health.level == 2 and health.twin == 0 and twin.visible and not twin.model.top_level:
		lose_jelly(true)
		final_enemy = twin
	if health.depleted():
		death_length = remaining_death_time()
		# Slow the sound with the animation when the sun still has a long way back.
		var cue := jelly_death_sound if player_count > 0 else player_death_sound
		cue.pitch_scale = Health.EMPTY_SECONDS / death_length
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
		if health.player > 0 and (DisplayServer.get_name() == "headless" or get_window().has_focus()):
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
				bell.play()
				player_hearts.display(health.player)
				update_tally()
		elif event.keycode == KEY_R or event.physical_keycode == KEY_R:
			use_power()
		elif event.keycode == KEY_Q or event.physical_keycode == KEY_Q:
			health.use_pill()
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
	if health.jelly > 0 and not moth.visible and not sea.visible:
		motion.begin(aim)
	if health.twin > 0 and not sea.visible and other.phase == Motion.Phase.IDLE:
		other.begin(aim)
		other.duration += 1.7
	launch_sound.play()
	update_hint()

func use_power() -> void:
	if not health.activate():
		return
	launch_sound.play()
	if health.power == Health.Power.NOVA:
		on_boop(false,false,true)
		on_boop(false,true,true)
	update_tally()

func on_boop(returning: bool, second := false, nova := false) -> void:
	if health.depleted() or (health.twin if second else health.jelly) == 0:
		return
	var actor := twin if second else jelly
	if sea.visible:
		sea.hurt[1 if second else 0] = .21
	elif moth.visible:
		moth.hurt = .24
	else:
		actor.boop(returning)
	health.hit_jelly(second,returning,nova)
	var impact := bell if (health.twin if second else health.jelly) == 0 else jelly_hit_sound
	impact.pitch_scale = 1.26 if returning else .92
	impact.play()
	sight.hit_left = .15

func on_catch() -> void:
	first = false
	glove.set_flight(false)
	catch_sound.play()

func on_warning(second := false) -> void:
	warning_motion = other if second else motion
	lane.aim_at(warning_motion.landing,warning_motion.destination,Motion.HALF_WIDTH)

func on_lunge(connected: bool, second := false) -> void:
	lane.hide()
	if health.depleted() or (health.twin if second else health.jelly) == 0:
		return
	var attacker := other if second else motion
	if connected:
		if health.bonus == Health.SHIELD:
			health.bonus = 0
			update_tally()
			feedback = "Blocked!"
			feedback_left = .7
			nerves_of(second).seethe(.8)
			return
		health.hit_player()
		if not moth.visible and not sea.visible:
			footwork.bump((camera.position.x-attacker.landing.x)*.2)
		glove.bump()
		var impact := bump_sound if health.player == 0 else player_hit_sound
		impact.play()
		feedback = "Hit!" if moth.visible or sea.visible else "Bumped!"
		nerves_of(second).gloat(1.1)
	else:
		feedback = "Dodged!"
		nerves_of(second).seethe(.7)
	feedback_left = .66

func nerves_of(second := false) -> RefCounted:
	if sea.visible:
		return sea.nerves[1 if second else 0]
	return moth.nerves if moth.visible else (twin if second else jelly).nerves

# They smell the last heart, and they all laugh when you fall.
func set_mood(frozen: bool) -> void:
	for nerves in [jelly.nerves,twin.nerves,moth.nerves,sea.nerves[0],sea.nerves[1]]:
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
	var branching := health.portal_open and health.level in [1,2]
	next.x = clampf(next.x+travel.x,-2.14 if branching else spawn.x-SIDE_LIMIT,2.14 if branching else spawn.x+SIDE_LIMIT)
	var near := NEAR_DISTANCE
	if health.portal_open:
		near = -1.52 if health.level in [3,4] else .99
		if branching and locked_curse() and next.x > .78:
			near = 2.
	elif back_gate.visible and not sun.active:
		near -= 1.28*smoothstep(1.03,1.42,spawn.x-next.x)
	next.z = clampf(next.z+travel.y,spawn.z+near,spawn.z+FAR_DISTANCE)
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
	chart.refresh(health.level,health.map_flags())
	bonus_label.refresh(health)
	shop.count(health.coins)
	sun.set_powered(health.bonus == Health.FLARE)

func scatter(at: Vector3, second: bool) -> void:
	for heart in [false,true]:
		var x := (.58 if heart else -.58) if health.level not in [2,Health.TEMPLE] else (1. if second else -1.)*(.46 if heart else 1.27)
		make_pickup(1 if heart else 0,at,Vector3(x,0.,spawn.z+2.99))

func make_pickup(kind: int, at: Vector3, landing: Vector3) -> void:
	var pick := Drop.new()
	add_child(pick)
	loot.append(pick)
	pick.setup(health.level,kind,at,landing,Health.NAMES[health.substance])

func reward() -> void:
	if not health.claim():
		return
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
		if pick.visible and pick.advance(dt,camera.position,walked) and health.take(pick.kind):
			player_hearts.display(health.player)
			update_tally()
			loot.remove_at(i)
			pick.queue_free()

func open_paths() -> void:
	if health.level == 1:
		portal.open_at(Vector3(0,0,spawn.z),2,true,"Moon Court")
		treasure.open_at(Vector3(-1.54,0,spawn.z),3,true,"Treasure")
		curse.open_at(Vector3(1.54,0,spawn.z),4,true,"Cursed" if health.claimed&8 else "Cursed  −1 HP")
	else:
		if health.level == 2:
			curse.open_at(Vector3(-1.54,0,spawn.z),Health.SHOP,true,"Shop")
			portal.open_at(Vector3(0,0,spawn.z),1,true,"Glasshouse")
			treasure.open_at(Vector3(1.54,0,spawn.z),Health.FORGE,true,"Ember Forge")
		elif health.level == Health.SHOP:
			portal.open_at(Vector3(-1.54,0,spawn.z),2,true,"Moon Court")
		elif health.level == Health.FORGE:
			moth.hide()
			portal.open_at(Vector3(0,0,spawn.z),2,true,"Moon Court")
			treasure.open_at(Vector3(1.54,0,spawn.z),Health.TEMPLE,true,"Sunken Temple")
		elif health.level == Health.TEMPLE:
			portal.open_at(Vector3(0,0,spawn.z),Health.FORGE,false,"Ember Forge")
		else:
			portal.open_at(Vector3(0,0,-1.68),1,false,"Glasshouse")
	for item in [jelly,twin,jelly.burst,twin.burst,shade,twin_shadow]:
		item.hide()

func travel(dt: float, walked: bool) -> void:
	if not portal.visible:
		open_paths()
	for gate in [portal,treasure,curse]:
		if not gate.visible:
			continue
		if gate.advance(dt,camera.position) and walked:
			health.enter_portal(gate.destination)
			return

func locked_curse() -> bool:
	return health.level == 1 and health.player <= 1 and (health.claimed&8) == 0

func start_round(fresh_run: bool) -> void:
	passage = MORNING if fresh_run else passage_to(health.level)
	death_length = 0.
	death_progress = 0.
	final_enemy = null
	for pick in loot:
		if fresh_run:
			pick.queue_free()
		else:
			pick.visible = pick.trip == health.level
	if fresh_run:
		loot.clear()
	back_gate.hide()
	portal.hide()
	treasure.hide()
	curse.hide()
	vault.hide()
	shop.enter(health.level == Health.SHOP)
	var temple := health.level == Health.TEMPLE
	sea.enter(temple,health.jelly>0,health.twin>0)
	var fire := health.level == Health.FORGE
	forge.visible = fire
	moth.reset(Vector3(0,1.94,spawn.z),fire and health.jelly > 0)
	jelly_hearts.visible = temple or fire or health.level <= 2
	if health.level in [3,4]:
		vault.enter(health.level == 4,health.rewarded())
	var pair := health.level == 2
	garden.visible = health.level == 1
	court.visible = pair
	camera.environment.sky = forge.sky if fire else (court.sky if pair else morning)
	camera.environment.fog_density = 0. if pair else .0012
	camera.environment.fog_light_color = Color("106882") if temple else Color("b0dfdc")
	if temple:
		camera.environment.sky = sea.sky
		camera.environment.fog_density = .036
	set_air()
	camera.position = Vector3(0,Footwork.EYE_HEIGHT,5.75)
	yaw = 0.
	pitch = deg_to_rad(-4.5)
	camera.rotation = Vector3(pitch,0.,0.)
	footwork.airborne = false
	footwork.buffer = 0.
	footwork.height = 0.
	footwork.push_time = Footwork.BUMP_DURATION
	release_forward = not fresh_run
	move_player(0.)
	jelly.end_death()
	twin.end_death()
	jelly.visible = not temple and not fire and health.jelly > 0
	shade.visible = jelly.visible
	twin.visible = not temple and health.twin > 0
	twin_shadow.visible = twin.visible
	if (fire or pair or temple) and not health.portal_open:
		back_gate.open_at(spawn,{2:1,Health.FORGE:2,Health.TEMPLE:Health.FORGE}[health.level])
		back_gate.position = spawn + Vector3(-1.91,-.28,1.58)
		back_gate.rotation.y = .57
		back_gate.width = .65
	twin_hearts.visible = pair or temple
	twin_hearts.caption.text = "Squid" if temple else "Blue"
	twin_hearts.owner_name = twin_hearts.caption.text
	jelly_hearts.caption.text = "Moth" if fire else ("Rose" if pair else "Jelly")
	if temple:
		jelly_hearts.caption.text = "Crab"
	jelly_hearts.owner_name = jelly_hearts.caption.text
	jelly_hearts.caption.modulate = Color("ffa4ac") if pair else Color.WHITE
	twin_hearts.caption.modulate = Color("79ebff")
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
	title.arrive(health.level,health.map_flags() & (1<<(health.level-1)) != 0)
	first = true

# Each room has its own ambient colour, haze and grade, so no two trips share a mood.
func set_air() -> void:
	var air := camera.environment
	var mood: Dictionary = AIR.get(health.level,AIR[1])
	if health.level in [3,4]:
		air.sky = vault.sky
	elif health.level == Health.SHOP:
		air.sky = shop.sky
	air.ambient_light_color = Color(mood.ambient)
	air.ambient_light_energy = mood.light
	air.fog_light_color = Color(mood.haze)
	air.fog_density = mood.fog
	air.tonemap_exposure = mood.exposure
	air.adjustment_enabled = true
	air.adjustment_contrast = mood.contrast
	air.adjustment_saturation = mood.colour

func show_respawn() -> void:
	var t := minf(1.,respawn_age/.72)
	glove.revive = t
	if respawn_age <= .8 or jelly.sparks[0].visible or twin.sparks[0].visible:
		jelly.respawn(t if health.jelly > 0 else 1.)
		if health.level == 2:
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
		for gate in [portal,treasure,curse,back_gate]:
			if gate.visible and absf(camera.position.x-gate.position.x) < gate.width and not (gate==curse and locked_curse()):
				var close := 1.-smoothstep(.55,1.22,camera.position.z-gate.position.z)
				if close > fade:
					fade = close
					tint = passage_to(gate.destination)
	vignette.set_shader_parameter("gate",fade)
	vignette.set_shader_parameter("gate_tint",Vector3(tint.r,tint.g,tint.b))

# The light you walk through is the light of the room on the other side.
func passage_to(level: int) -> Color:
	return (Trim.ROOMS[level] as Color).lerp(Color.WHITE,.18)

func lose_jelly(second: bool) -> void:
	var actor := twin if second else jelly
	var brain := other if second else motion
	scatter(actor.body_center(),second)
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
		if actor == final_enemy and health.depleted():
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

func wait_for_lane(brain, peer) -> bool:
	return brain.phase == Motion.Phase.SETTLE and (peer.charging() or peer.phase == Motion.Phase.RECOVER)

func secondary_center() -> Vector3:
	return sea.squid.position if sea.visible else twin.body_center()

func primary_center() -> Vector3:
	if sea.visible:
		return sea.crab.position
	return moth.body.position if moth.visible else jelly.body_center()

func step(dt: float) -> void:
	var seconds := ceili(health.freeze)
	var frozen := health.freeze > 0.
	health.freeze = maxf(0.,health.freeze-dt)
	health.blast = maxf(0.,health.blast-dt)
	var fighting := sea.visible or moth.visible or motion.phase != Motion.Phase.IDLE or other.phase != Motion.Phase.IDLE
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
	if health.level in [3,4]:
		if walked and camera.position.z <= 4.12 and absf(camera.position.x)<1.12:
			reward()
		vault.animate(dt,health.rewarded())
	pickups(dt,walked and footwork.push_time >= Footwork.BUMP_DURATION)
	if sea.visible:
		if health.depleted():
			sea.cancel(2.)
			sea.pose(dt)
		elif not frozen:
			sea.advance(dt,camera.position,footwork.height)
	elif moth.visible:
		if health.depleted():
			moth.cancel()
			if health.jelly == 0:
				moth.collapse(death_progress)
			else:
				moth.linger(dt,camera.position)
		elif not frozen:
			moth.advance(dt,camera.position)
	elif not frozen and not health.depleted():
		if health.jelly > 0 and not wait_for_lane(motion,other):
			motion.advance(dt,camera.position,footwork.height)
		if health.twin > 0 and not wait_for_lane(other,motion):
			other.advance(dt,camera.position,footwork.height)
	jelly.position = motion.position
	twin.position = other.position
	set_mood(frozen)
	glove.revive = minf(1.,respawn_age/.72)
	glove.advance(dt,false)
	jelly.advance(dt,sun.position if sun.active else hand,motion)
	if health.level == 2:
		twin.advance(dt,sun.position if sun.active else hand,other)
	if sun.active:
		var a := jelly.body_radii() if health.jelly > 0 else Vector3.ZERO
		if moth.visible and health.jelly > 0:
			a = Vector3(.74,.68,.44)
		var b := twin.body_radii() if health.twin > 0 else Vector3.ZERO
		if sea.visible:
			a = Vector3(.72,.51,.54) if health.jelly > 0 else Vector3.ZERO
			b = Vector3(.55,.7,.52) if health.twin > 0 else Vector3.ZERO
		for wing in wings:
			if wing.active:
				wing.advance(dt,hand,old_body,primary_center(),a,old_twin,secondary_center(),b)
				if not wing.active:
					wing.trail.clear_surfaces()
		sun.advance(dt,hand,old_body,primary_center(),a,old_twin,secondary_center(),b)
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
	lens.visible = health.active_effect >= 0
	if lens.visible:
		var elapsed := health.effect_age
		effect.set_shader_parameter("strength", smoothstep(0.,.39,elapsed)*(smoothstep(0.,.48,health.trip_seconds) if health.clear_met else 1.))
		effect.set_shader_parameter("clock",elapsed)
		effect.set_shader_parameter("kind",health.active_effect)
		effect.set_shader_parameter("blend",health.mix_seed)
	show_respawn()
	for gate in [portal,treasure,curse]:
		gate.place_caption(camera,bonus_label.get_rect() if bonus_label.visible else Rect2())
		if title.covers(gate.caption.get_rect()):
			gate.caption.hide()
	animate_enemy(jelly,motion,health.jelly==0,rose_time,shade,contact)
	animate_enemy(twin,other,health.twin==0,blue_time,twin_shadow,twin_mat)
	glove.set_fall(death_progress if health.player == 0 else 0.)
	vignette.set_shader_parameter("hit",glove.hit_weight if health.player > 0 else 0.)
	vignette.set_shader_parameter("fall", glove.fall)
	sight.visible = not health.depleted()
	focus.dof_blur_far_distance = camera.position.z+1.25
	if lane.visible:
		lane.timing(warning_motion.progress() if warning_motion.phase==Motion.Phase.WARNING else 1.)
	var attacker := twin if warning_motion == other else jelly
	var marker := attacker.target.to_global(Vector3(0,1.28,0))
	if moth.visible:
		marker = moth.body.position+Vector3.UP*1.22
	var head := get_viewport().get_visible_rect().get_center()
	if camera.is_position_behind(marker):
		head.x = 0. if camera.to_local(marker).x < 0. else head.x*2.
	else:
		head = camera.unproject_position(marker)
	sight.wave_countdown(sea.wave_eta(camera.position))
	sight.show_power(health.freeze)
	miracle.play(health.freeze,health.blast)
	var fire_warning := moth.visible and moth.line.visible
	sight.advance(dt,not health.depleted() and (fire_warning or warning_motion.phase==Motion.Phase.WARNING),head,moth.clock/moth.WINDUP if fire_warning else warning_motion.progress(),not sun.active)
	update_hint()

func update_hint() -> void:
	var state := "again"
	if health.portal_open:
		state = "Return to Glasshouse"
		if health.level == 1:
			state = "Walk through a portal"
			if camera.position.x > .78:
				state = "You need 2 hearts" if locked_curse() else "Cursed room"
			elif camera.position.x < -.78:
				state = "Treasure room"
			elif camera.position.z < spawn.z+3.:
				state = "Moon Court"
		elif health.level == 2:
			state = "Left   ·   Shop      Right   ·   Ember Forge"
		elif health.level == Health.SHOP:
			state = "Left portal   ·   Moon Court"
		elif health.level == Health.FORGE:
			state = "Right portal   ·   Sunken Temple"
		elif health.level == Health.TEMPLE:
			state = "Return to Ember Forge"
		elif health.level in [3,4] and not health.rewarded():
			state = "Walk to the chest" if health.level == 3 else "Walk to the crystal"
	elif health.depleted():
		state = "flight"
	elif sea.visible:
		state = feedback if feedback_left > 0. else sea.instruction(camera.position)
	elif moth.visible:
		state = "Sidestep the fireball!" if moth.missile.visible else (feedback if feedback_left > 0. else "Aim for the moth")
	elif warning_motion.phase == Motion.Phase.WARNING:
		state = "warning"
	elif warning_motion.phase == Motion.Phase.LUNGE:
		state = "flight"
	elif feedback_left>.0:
		state = feedback
	elif sun.active:
		state = "return" if first and sun.elapsed>.35 and sun.elapsed<1.53 else "flight"
	elif back_gate.visible and first:
		state = "back"
	elif first:
		state = "start"
	elif not sun.out_hit and not sun.back_hit:
		state = "miss"
	var text := state+input_word
	if last_message != text:
		hint.present(state,input_word)
		last_message = text
