extends Node3D

const Shade = preload("res://shade.gdshader")
const Garden = preload("res://lesson_garden.gd")
const Glove = preload("res://throwing_glove.gd")
const Jelly = preload("res://jelly.gd")
const Sun = preload("res://sun.gd")
const Weapon := preload("res://weapon.gd")
const Heroes := preload("res://heroes.gd")
const Pills := preload("res://pills.gd")
const Honours := preload("res://honours.gd")
const Hint = preload("res://hint.gd")
const Footwork = preload("res://footwork.gd")
const Motion = preload("res://jelly_motion.gd")
const Sight = preload("res://sight.gd")
const Lane = preload("res://charge_lane.gd")
const Health = preload("res://health.gd")
const Items = preload("res://items.gd")
const HeartMeter = preload("res://heart_meter.gd")
const Goods := preload("res://goods.gd")
const HealthBar := preload("res://health_bar.gd")
const Keys := preload("res://keys.gd")

const WALK_SPEED := 2.0
const SIDE_LIMIT := 1.55
const NEAR_DISTANCE := 3.65
const FAR_DISTANCE := 8.5
const HAND_DEPTH := 1.54
const FIELD := 51.
const Trim = preload("res://trim.gd")
const Places = preload("res://places.gd")
const Packs := preload("res://packs.gd")
const MORNING := Color(1.,.86,.57)
# Where they stand when there are one, two, three or four of them: how far to the side, and how far toward you.
# The first two are in front. Behind them there is room for whoever can fly.
const SEATS := [[Vector2.ZERO],[Vector2(-1.05,0.),Vector2(1.05,0.)],[Vector2(-1.25,.05),Vector2(1.40,.05),Vector2(.08,-1.1)],
	[Vector2(-.95,.15),Vector2(.95,.15),Vector2(-2.35,-.8),Vector2(2.35,-.8)]]
const SIZES := [1.,1.,.84,.76]       # and the more there are, the smaller they get
const CROWD := 3                     # from here on they carry their hearts over their heads
const HOARD := Vector3(0.,0.,2.42)   # where the chest and the crystal stand
const BURN := 1.2                    # how long a chili takes to bite
const SLOW := .5                     # so fast is somebody with honey on
const SLOW_BOSS := .8
const LOOSE := 3                     # so many things of one monster can be hit back
const NEWS := ["There, there","Bounced off!","The moon took it!","Back again!","A secret room!","It sounds hollow","Solid rock"]   # what you hear about even in the middle of an attack
const RAVE := 3.75                    # two bars at 128 beats a minute
const HASTY := 1.12                    # so much faster is the shadow of a boss
const FEAST := 5.                     # so many times your damage a sun in the open mouth of a boss does
const HAZY := .06                    # so much of the haze there is in the sky
const NAMES := {Health.JELLY:"Jelly",Health.MOTH:"Moth",Health.CRAB:"Crab",Health.SQUID:"Squid",Health.TOAD:"Toad",Health.BAT:"Bat",Health.PUFFER:"Puffer",Health.CINDER:"Cinder",
	Health.SNAIL:"Snail",Health.HARE:"Hare",Health.KETTLE:"Kettle",Health.ANGLER:"Angler",
	Health.GUMMY:"Gummy",Health.FLOSS:"Floss",Health.NUTCRACKER:"Nutcracker",Health.JACK:"Jack",Health.PONY:"Pony",Health.BALLOON:"Balloon",
	Health.PLUSH:"Plush",Health.HAT:"Hat",Health.MIRROR:"Mirror",Health.DISCO:"Disco",
	Health.SHROOM:"Shroom",Health.MOLE:"Mole",Health.MANDRAKE:"Mandrake",Health.KARAKONDZHUL:"Karakondzhul",Health.TALASAM:"Talasam",Health.OWL:"Owl",
	Health.HEDGEHOG:"Hedgehog",Health.MARTENITSA:"Pizho and Penda",Health.SMOK:"Smok",Health.GEODE:"Geode",
	Health.SAUCER:"Saucer",Health.ASTRONAUT:"Astronaut",Health.ROCKET:"Rocket",Health.COMET:"Comet",Health.RINGO:"Ringo",Health.GLORP:"Glorp",
	Health.STAR:"Star",Health.NOTHING:"Nothing",Health.ROBOT:"Robot",Health.SPUTNIK:"Sputnik"}
const INKS := {Health.MOTH:Color("ffb873"),Health.CRAB:Color("ff9c8e"),Health.SQUID:Color("c9b0ff"),Health.TOAD:Color("d2a4ff"),Health.BAT:Color("ff9ac8"),Health.PUFFER:Color("ffe07a"),Health.CINDER:Color("ffa27a"),
	Health.SNAIL:Color("b4f07a"),Health.HARE:Color("ece4ff"),Health.KETTLE:Color("a4b0ff"),Health.ANGLER:Color("7ae8ff"),
	Health.GUMMY:Color("ff8a6a"),Health.FLOSS:Color("ffa6e0"),Health.NUTCRACKER:Color("ff9a8a"),Health.JACK:Color("7af0e0"),Health.PONY:Color("ffeecb"),Health.BALLOON:Color("d79aff"),
	Health.PLUSH:Color("a6c6ff"),Health.HAT:Color("b89cff"),Health.MIRROR:Color("ffd36a"),Health.DISCO:Color("a8f4ff"),
	Health.SHROOM:Color("ff8e7e"),Health.MOLE:Color("b8a4ff"),Health.MANDRAKE:Color("ffd394"),Health.KARAKONDZHUL:Color("ad98ff"),Health.TALASAM:Color("8ff0ff"),Health.OWL:Color("ffc880"),
	Health.HEDGEHOG:Color("e4a8ff"),Health.MARTENITSA:Color("ff9ea8"),Health.SMOK:Color("8ef2a4"),Health.GEODE:Color("ffa4f6"),
	Health.SAUCER:Color("c8a8ff"),Health.ASTRONAUT:Color("ffc67a"),Health.ROCKET:Color("ff9a94"),Health.COMET:Color("94d8ff"),Health.RINGO:Color("ffac84"),Health.GLORP:Color("94f8a8"),
	Health.STAR:Color("ffe070"),Health.NOTHING:Color("f4a4ff"),Health.ROBOT:Color("84f0ec"),Health.SPUTNIK:Color("c4d0ff")}
# A monster is made when a room first needs it, and a boss with his whole place on the morning of his day. This way the game starts quickly.
const SCRIPTS := {Health.MOTH:"fire_moth",Health.CRAB:"coral_crab",Health.SQUID:"lantern_squid",Health.UMBRA:"umbra",Health.TOAD:"pond_toad",Health.BAT:"night_bat",
	Health.PUFFER:"puffer",Health.CINDER:"cinder",Health.KUKURIGU:"kukurigu",Health.BABUGER:"babuger",Health.LAMYA:"lamya",
	Health.SNAIL:"shell_snail",Health.HARE:"moon_hare",Health.KETTLE:"kettle",Health.ANGLER:"angler",
	Health.GUMMY:"fair/gummy",Health.FLOSS:"fair/floss",Health.NUTCRACKER:"fair/nutcracker",Health.JACK:"fair/jack",Health.PONY:"fair/pony",Health.BALLOON:"fair/balloon",
	Health.PLUSH:"fair/plush",Health.HAT:"fair/hat",Health.MIRROR:"fair/mirror",Health.DISCO:"fair/disco",Health.BIG_TOP:"fair/big_top",Health.PUPPETEER:"fair/puppeteer",
	Health.SHROOM:"lower/shroom",Health.MOLE:"lower/mole",Health.MANDRAKE:"lower/mandrake",Health.KARAKONDZHUL:"lower/karakondzhul",Health.TALASAM:"lower/talasam",Health.OWL:"lower/owl",
	Health.HEDGEHOG:"lower/hedgehog",Health.MARTENITSA:"lower/martenitsa",Health.SMOK:"lower/smok",Health.GEODE:"lower/geode",Health.TORBALAN:"lower/torbalan",Health.BABA_MARTA:"lower/baba_marta",Health.PENKO:"dens/penko",
	Health.SAUCER:"sky/saucer",Health.ASTRONAUT:"sky/astronaut",Health.ROCKET:"sky/rocket",Health.COMET:"sky/comet",Health.RINGO:"sky/ringo",Health.GLORP:"sky/glorp",
	Health.STAR:"sky/star",Health.NOTHING:"sky/nothing",Health.ROBOT:"sky/robot",Health.SPUTNIK:"sky/sputnik",Health.BLACK_SUN:"sky/black_sun"}
const LAIRS := {Health.UMBRA:"eclipse_hall",Health.KUKURIGU:"daybreak_roof",Health.BABUGER:"midwinter_square",Health.LAMYA:"thirsty_well",
	Health.BIG_TOP:"fair/sawdust_ring",Health.PUPPETEER:"fair/grand_stage",Health.TORBALAN:"lower/under_bed",Health.BABA_MARTA:"lower/marta_yard",Health.PENKO:"dens/storeroom",Health.BLACK_SUN:"sky/summit"}
# The rooms you fight in, one dimension after another. The ones of the first are always there, the others are built when you come to them.
const STAGES := [{},{1:"fair/candy_row",2:"fair/carousel",Health.FORGE:"fair/theatre",Health.TEMPLE:"fair/mirrors"},
	{1:"lower/root_cellar",2:"lower/old_mill",Health.FORGE:"lower/meadow",Health.TEMPLE:"lower/crystal_mine"},
	{1:"sky/harbor",2:"sky/planets",Health.FORGE:"sky/works",Health.TEMPLE:"sky/milky"}]

# The secret rooms, one after another. The first one is the picture palace (cinema.gd).
const DENS := ["","club","slots","stars","trove","spring","cabinet"]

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
var hole := preload("res://portal.gd").new()      # the way into the secret room, behind you
var rock := preload("res://boulder.gd").new()
const Kernel := preload("res://kernel.gd")
var grains: Array[Kernel] = []                    # the corn you have thrown
var cinema := preload("res://cinema.gd").new()
var portal := preload("res://portal.gd").new()
var shop := preload("res://shop.gd").new()
var checkpoint := preload("res://checkpoint.gd").new()
const Creature := preload("res://creature.gd")
var honours := Honours.new()                      # what you have done in all your runs
var laurels := preload("res://honours_page.gd").new(honours)
var ending := preload("res://ending.gd").new()
var played := 0.         # the part of a second that isn't in the tale of this run yet
var lineup := preload("res://lineup.gd").new()    # where you choose who you are
var court := preload("res://moon_court.gd").new()
var forge := preload("res://forge.gd").new()
var temple := preload("res://temple.gd").new()
var lairs := {}      # where the bosses live, by boss
var stages := {}     # the rooms of the other dimensions, by room and dimension
var dens := {}       # and the secret rooms you have seen, by number
var been := 0        # the dimension that all of these belong to
var bar := preload("res://boss_bar.gd").new()
const Trap := preload("res://trap.gd")
var traps := {1:preload("res://trap_creeper.gd").new(),2:preload("res://trap_blade.gd").new(),4:preload("res://trap_thorns.gd").new(),
	Health.FORGE:preload("res://trap_fire.gd").new(),Health.TEMPLE:preload("res://trap_eye.gd").new()}
var trap: Trap = null   # the one in this room, if there is one
var cast: Array = []             # who is in this room, by seat
var foes: Array = []             # and the monster itself, or null where a jelly sits: jelly_motion.gd moves those
var packs := {}                  # every monster made so far, by kind
var patience: Array[float] = [0.,0.,0.,0.]   # how long everybody has waited since their last attack
var chill: Array[float] = [0.,0.,0.,0.]      # seconds left in the ice
var iced := {}                   # who has been frozen in this fight
var burn: Array[float] = [0.,0.,0.,0.]       # seconds until the fire bites
var sticky: Array[float] = [0.,0.,0.,0.]     # seconds left in the honey
var fallen_for: Array[float] = [2.,2.,2.,2.] # how long ago each jelly burst
var breath := 0.    # seconds of peace between two attacks
var calm := false   # nobody in the Glasshouse attacks before your first throw
var last_down := -1 # who fell last; that fall keeps pace with the sun on its way back
var morning: Sky
var spawn: Vector3
var jellies: Array[Jelly] = []   # one for each seat, made when a room first needs it
var brains: Array[Motion] = []
var shades: Array[MeshInstance3D] = []
var jelly: Jelly:                # the first two by name
	get:
		return jellies[0]
var twin: Jelly:
	get:
		return jellies[1]
var motion: Motion:
	get:
		return brains[0]
var other: Motion:
	get:
		return brains[1]
var second_health := HealthBar.new()
var pips := preload("res://pips.gd").new()
var numbers := preload("res://numbers.gd").new()
var homeward := false               # the sun that hits right now is on its way back
var warning_motion := Motion.new()
var respawn_age := 2.
var passage := MORNING
var darkness := 0.
var title := preload("res://title_card.gd").new()
var foley := preload("res://foley.gd").new()
var arrival := ""   # what you are about to hear: a new morning, or the other side of a portal
var sun: Weapon = Sun.new()      # what you throw. Most of it was written when that was always the sun
var wings: Array[Weapon] = []    # and the others that fly with it
var armed := Heroes.SUNNY        # whose it is
var trigger := false             # you hold the button
var felt := {}                   # what the pill did to you a moment ago
var struck := {}                 # whom this throw has hit already
var duel := {"hurt":0,"clock":0.} # how often you were hit in this room, and how long the fight has lasted
var bolt_in := 0.                # seconds until the next lightning
var rave := 0.                   # and until the music goes around again
const LOOK_SPEED := .0024
var yaw := 0.
var pitch := deg_to_rad(-4.5)
var camera := Camera3D.new()
var focus := CameraAttributesPractical.new()
var glove := Glove.new()
var trophy := preload("res://trophy.gd").new()
var spark := preload("res://spark.gd").new()
var babies := preload("res://familiar.gd").new()
var fireworks := preload("res://fireworks.gd").new()
var charms := preload("res://charms.gd").new()    # what the treasures do that came last
var hint := Hint.new()
var sight := Sight.new()
var lane := Lane.new()
var health := Health.new()
var player_hearts := HeartMeter.new()
var vignette := ShaderMaterial.new()
var death_length := 0.
var death_progress := 0.
var first_health := HealthBar.new()
var footwork := Footwork.new()
var launch_sound: AudioStreamPlayer
var bell: AudioStreamPlayer
var catch_sound: AudioStreamPlayer
var bump_sound: AudioStreamPlayer
var jelly_hit_sound: AudioStreamPlayer
var player_hit_sound: AudioStreamPlayer
var jelly_death_sound: AudioStreamPlayer
var player_death_sound: AudioStreamPlayer
var boss_death_sounds := {}
var hop_sound: AudioStreamPlayer
var warn_sound: AudioStreamPlayer
var rush_sound: AudioStreamPlayer
var alarm_sound: AudioStreamPlayer
var hand: Vector3
var input_word := "Click"
var first := true
var last_message := ""
var feedback := ""
var feedback_left := 0.
var pad_id := -1
var first_run := true
var haze := 0.       # how long you have been seeing things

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
	add_child(hole)
	add_child(rock)
	add_child(cinema)
	add_child(shop)
	shop.hide()
	for place in [court,forge,temple]:
		add_child(place)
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
	spawn = camera.project_position(frame*.5-Vector2(.072,.01)*minf(frame.y,frame.x/Glove.SHAPE),4.86)
	setup_sound()
	for i in 2:
		hatch()
	warning_motion = motion
	add_child(lane)
	load_up(sun)
	sun.caught.connect(on_catch)
	add_child(spark)
	add_child(fireworks)
	add_child(babies)
	babies.struck.connect(on_baby)
	charms.game = self
	add_child(charms)
	footwork.landed.connect(charms.on_landed)
	camera.add_child(glove)
	camera.add_child(trophy)
	setup_ui()
	add_child(preload("res://clarity.gd").new())
	add_child(preload("res://pause_menu.gd").new(sight))
	add_child(foley)
	add_child(lineup)
	add_child(laurels)
	add_child(ending)
	laurels.made.connect(foley.play)
	ending.made.connect(foley.play)
	ending.goes_on.connect(func() -> void:
		health.enter_portal()
		sight.capture())
	ending.starts_over.connect(func() -> void:
		var last := health.tell()
		health.start_over()
		choose(last))
	lineup.made.connect(foley.play)
	lineup.honours = honours
	lineup.laurels = laurels
	lineup.decided.connect(func() -> void:
		sight.may_hold = true
		sight.had = false
		sight.asked = -9999
		sight.hold())
	lineup.chosen.connect(on_chosen)
	health.over.connect(func(last: Dictionary) -> void:
		honours.add("falls")
		choose(last))
	for device: Trap in traps.values():
		device.made.connect(foley.play)
		device.resolved.connect(on_trap)
	vault.beat.connect(foley.play.bind("pulse"))
	babies.made.connect(foley.play)
	health.risen.connect(on_risen)
	if DisplayServer.is_touchscreen_available():
		input_word = "Tap"
	elif not Input.get_connected_joypads().is_empty():
		select_pad(Input.get_connected_joypads()[0])
	start_round(true)
	respawn_age = 2.
	if get_tree().current_scene == self:
		honours.recall()
		if Packs.wished_day() or not checkpoint.resume(self):
			choose()
		else:
			honours.asleep = health.for_fun
			tell_page(true)
	advance(0.)

# Before every run you choose who you are.
func choose(last := {}) -> void:
	if get_tree().current_scene != self:
		return
	sight.leave()
	honours.save()
	# Whoever starts on a later day only has a look around. Everybody is on the shelf then.
	honours.asleep = first_run and Packs.wished_day() > 0
	lineup.who = health.who
	lineup.open(last)
	tell_page(false)

# The window closes, and there was no time for the menu.
func keep_run() -> void:
	honours.save()
	if health.player > 0 and not lineup.visible:
		checkpoint.save(self)

# A browser can't save at the last moment. There the page asks before it closes in the middle of a run (browser/page.html).
func tell_page(running: bool) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.sunRuns = %s" % running)

func on_chosen(hero: int) -> void:
	drop_suns()
	health.become(hero)
	if Packs.wished_day() and first_run:
		health.skip_to(Packs.wished_day())
	honours.asleep = get_tree().current_scene != self or health.for_fun
	first_run = false
	tell_page(true)
	advance(0.)
	sight.capture()

# One more jelly, with its shadow and somebody who moves it.
func hatch() -> void:
	var seat := jellies.size()
	var actor := Jelly.new()
	add_child(actor)
	actor.hide()
	actor.position = spawn
	jellies.append(actor)
	var disc := PlaneMesh.new()
	disc.size = Vector2(2.2,1.84)
	var shade := MeshInstance3D.new()
	shade.mesh = disc
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var contact := ShaderMaterial.new()
	contact.shader = Shade
	shade.material_override = contact
	add_child(shade)
	shade.hide()
	shades.append(shade)
	var brain := Motion.new()
	brain.setup(spawn)
	brain.warned.connect(on_warning.bind(seat))
	brain.resolved.connect(on_lunge.bind(seat))
	brain.hopped.connect(hop_sound.play)
	brain.warned.connect(warn_sound.play)
	brain.lunged.connect(rush_sound.play)
	brains.append(brain)

# The monster number `copy` of its kind.
func member(who: int, copy := 0) -> Creature:
	if not packs.has(who):
		packs[who] = []
	while packs[who].size() <= copy:
		var made: GDScript = load("res://%s.gd" % SCRIPTS[who])
		adopt(who,made.new() if who in Health.CHIEFS else made.new(packs[who].size()))
	return packs[who][copy]

# The place where a boss waits for you.
func lair(who: int) -> Node3D:
	if not lairs.has(who):
		lairs[who] = load("res://%s.gd" % LAIRS[who]).new()
		add_child(lairs[who])
		if RenderingServer.get_current_rendering_method() == "gl_compatibility":
			dim_lights(lairs[who])
			lairs[who].sky.process_mode = Sky.PROCESS_MODE_QUALITY
	return lairs[who]

# The room of another dimension that you are in, or nothing in the first one.
func stage() -> Node3D:
	if health.world == 0 or health.level not in Health.ARENAS:
		return null
	var key := health.level+100*health.world
	if not stages.has(key):
		stages[key] = load("res://%s.gd" % STAGES[health.world][health.level]).new()
		add_child(stages[key])
		if RenderingServer.get_current_rendering_method() == "gl_compatibility":
			dim_lights(stages[key])
			stages[key].sky.process_mode = Sky.PROCESS_MODE_QUALITY
	return stages[key]

# The secret room you are in, or nothing if it is the picture palace, or none at all.
func den() -> Node3D:
	var kind: int = health.looks.get(Health.SECRET,0)
	if health.level != Health.SECRET or kind == 0:
		return null
	if not dens.has(kind):
		dens[kind] = load("res://dens/%s.gd" % DENS[kind]).new()
		dens[kind].game = self
		dens[kind].made.connect(foley.play)
		add_child(dens[kind])
		if RenderingServer.get_current_rendering_method() == "gl_compatibility":
			dim_lights(dens[kind])
			dens[kind].sky.process_mode = Sky.PROCESS_MODE_QUALITY
	return dens[kind]

func adopt(who: int, creature: Creature) -> void:
	packs[who].append(creature)
	add_child(creature)
	creature.hushed.connect(func() -> void: foley.hush(creature.cues))
	creature.marked.connect(alarm_sound.play)
	creature.made.connect(foley.play)
	creature.resolved.connect(on_attack.bind(creature))
	creature.backfired.connect(on_backfire.bind(creature))
	if who not in Health.CHIEFS:
		return
	creature.shed.connect(on_shed)
	if creature.has_signal("tossed"):
		creature.tossed.connect(func(at: Vector3) -> void: make_pickup(Items.COIN,at,Vector3(clampf(at.x,-1.4,1.4),0.,at.z)))
	if creature.has_signal("broke"):
		creature.broke.connect(func() -> void: foley.hush(creature.cues))
	creature.settle_in(lair(who))
	if who == Health.UMBRA:
		var roar := sound(preload("res://art/foley/umbra_roar.wav"),-7)
		creature.fired.connect(sound(preload("res://art/foley/rush.wav"),-12).play)
		creature.woke.connect(roar.play)
		creature.shed.connect(func(_at: Vector3) -> void: roar.play())
		creature.slammed.connect(sound(preload("res://art/foley/umbra_slam.wav"),-8).play)
		creature.breathed.connect(sound(preload("res://art/foley/umbra_breath.wav"),-12).play)
		creature.choked.connect(sound(preload("res://art/foley/umbra_choke.wav"),-7).play)

func everybody() -> Array:
	var all := []
	for pack in packs.values():
		all.append_array(pack)
	return all

# The version for the browser has a simpler renderer and often a weaker computer. There only the soft discs lie under
# the monsters, and the reflections of the sky stand still.
func travel_light() -> void:
	dim_lights(self)
	for sky: Sky in [morning,court.sky,forge.sky,temple.sky,vault.sky,shop.sky,cinema.sky]:
		sky.process_mode = Sky.PROCESS_MODE_QUALITY

func dim_lights(place: Node) -> void:
	for light: Light3D in place.find_children("*","Light3D",true,false):
		light.shadow_enabled = false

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
	ui.add_child(pips)
	ui.add_child(numbers)
	ui.add_child(player_hearts)
	ui.add_child(first_health)
	player_hearts.setup("You",health.most(),false)
	first_health.setup("Jelly",Health.TOUGH[0])
	first_health.position.y = 26.
	ui.add_child(second_health)
	second_health.setup("Blue",Health.TOUGH[1])
	second_health.position.y = 80.
	second_health.hide()
	ui.add_child(bar)
	for gate in [portal,left_gate,right_gate,back_gate,hole]:
		ui.add_child(gate.caption)
	ui.add_child(chart)
	ui.add_child(bonus_label)
	bonus_label.position = Vector2(26,128)
	ui.add_child(tally)
	tally.position = Vector2(26,82)
	update_tally()
	health.entered.connect(start_round)
	health.changed.connect(on_health_changed)
	health.wounded.connect(on_wounded)
	display_health()
	ui.add_child(hint)
	ui.add_child(sight)
	ui.add_child(trophy.card)
	ui.add_child(shop.menu)
	ui.add_child(title)
	get_viewport().size_changed.connect(update_tally)

# The monster in a seat. A jelly is not one of them: jelly_motion.gd moves it.
func beast(i: int) -> Creature:
	return foes[i] if i < foes.size() else null

func left_in(i: int) -> int:
	return health.foes[i] if i < health.foes.size() else 0

# How many are still standing.
func standing() -> int:
	return health.foes.filter(func(left: int) -> bool: return left > 0).size()

func boss() -> bool:
	return cast.size() == 1 and cast[0] in Health.CHIEFS

# The boss of today.
func chief() -> Creature:
	return foes[0] if boss() else null

func on_health_changed() -> void:
	display_health()
	update_tally()
	if boss():
		bar.set_left(health.jelly)
		chief().feel(health.jelly)
	if health.portal_open:
		return
	for i in cast.size():
		if left_in(i) > 0:
			continue
		thaw(i)
		burn[i] = 0.
		sticky[i] = 0.
		var foe := beast(i)
		if foe:
			if foe.alive:
				last_down = i
				beaten(i)
				spoils(foe.center(),i)
				foe.defeat()
				foley.hush(foe.cues)
				breath = maxf(breath,Health.breath(1.))
				if not health.depleted():
					jelly_death_sound.pitch_scale = 1.
					jelly_death_sound.play()
		else:
			var actor := jellies[i]
			if actor.visible and not actor.model.top_level:
				last_down = i
				lose_jelly(i)
	if health.depleted():
		for flying in [sun]+wings:
			flying.let_go()
		if trap:
			trap.retire()
			foley.hush(trap.cues)
		death_length = remaining_death_time()
		# Slow the sound with the animation when the sun still has a long way back.
		var cue := jelly_death_sound if health.player > 0 else player_death_sound
		cue.pitch_scale = Health.EMPTY_SECONDS / death_length
		if health.player > 0 and boss():
			cue = fall_of(cast[0])
		cue.play()
		feedback_left = 0.
		lane.hide()

# The last boss brings its own sound along with its dimension.
func fall_of(who: int) -> AudioStreamPlayer:
	if not boss_death_sounds.has(who):
		boss_death_sounds[who] = sound(load("res://art/sky/foley/bsun_fall.wav"),-6)
	return boss_death_sounds[who]

func remaining_death_time() -> float:
	return health.time_until_refill(maxf(.0,sun.left()))

func display_health() -> void:
	if player_hearts.most != health.most():
		player_hearts.refit("You",health.most())
		tally.position.y = 82.+player_hearts.deep()
		bonus_label.position.y = 128.+player_hearts.deep()
	player_hearts.display(health.player)
	first_health.display(health.jelly)
	second_health.display(health.twin)

func setup_sound() -> void:
	launch_sound = sound(preload("res://art/foley/spool.wav"),-11)
	bell = sound(preload("res://art/foley/bell.wav"),-7)
	catch_sound = sound(preload("res://art/foley/catch.wav"),-8)
	bump_sound = sound(preload("res://art/foley/bump.wav"),-11)
	jelly_hit_sound = sound(preload("res://art/foley/jelly_hit.wav"),-8)
	player_hit_sound = sound(preload("res://art/foley/player_hit.wav"),-9)
	jelly_death_sound = sound(preload("res://art/foley/jelly_death.wav"),-7)
	player_death_sound = sound(preload("res://art/foley/player_death.wav"),-10)
	for entry in [[Health.PENKO,preload("res://art/foley/penko_fall.wav"),-7],[Health.TORBALAN,preload("res://art/foley/torb_fall.wav"),-6],[Health.BABA_MARTA,preload("res://art/foley/marta_fall.wav"),-6],[Health.UMBRA,preload("res://art/foley/umbra_fall.wav"),-6],[Health.KUKURIGU,preload("res://art/foley/kuku_fall.wav"),-6],[Health.BABUGER,preload("res://art/foley/bab_fall.wav"),-6],[Health.LAMYA,preload("res://art/foley/lam_fall.wav"),-6],[Health.BIG_TOP,preload("res://art/foley/top_fall.wav"),-6],[Health.PUPPETEER,preload("res://art/foley/pup_fall.wav"),-6]]:
		boss_death_sounds[entry[0]] = sound(entry[1],entry[2])
	footwork.jumped.connect(sound(preload("res://art/foley/jump.wav"),-16).play)
	footwork.landed.connect(sound(preload("res://art/foley/land.wav"),-20).play)
	hop_sound = sound(preload("res://art/foley/bounce.wav"),-19)
	warn_sound = sound(preload("res://art/foley/warning.wav"),-11)
	rush_sound = sound(preload("res://art/foley/rush.wav"),-14)
	alarm_sound = sound(preload("res://art/foley/warning.wav"),-13)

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
		if not event.is_pressed() and pulls(event):
			trigger = false
			for flying in [sun]+wings:
				flying.let_go()
		return
	if event is InputEventKey:
		if Keys.learn(event):
			update_tally()
			last_message = ""
		var key := Keys.of(event)
		if shop.visible and key in [KEY_UP,KEY_DOWN,KEY_E,KEY_ENTER]:
			var had := health.coins
			if shop.handle(key,health):
				health.tale.spent += had-health.coins
				honours.add("spent",had-health.coins)
				foley.play("buy")
				# What you bought lands in your hand right after the bell.
				foley.take(shop.bought,.42)
				if Items.is_item(shop.bought):
					honours.collect("found",shop.bought)
					trophy.present(shop.bought,health.count(shop.bought))
				display_health()
				update_tally()
			else:
				foley.play("browse" if key in [KEY_UP,KEY_DOWN] else "deny")
		elif key == KEY_E:
			reach_out()
		elif key == KEY_R:
			use_power(Items.FREEZE if health.count(Items.FREEZE) else Items.NOVA)
		elif key == KEY_F:
			use_power(Items.NOVA)
		elif key == KEY_Q:
			swallow()
		elif key == KEY_SHIFT:
			charms.dash(heading())
		elif health.player > 0 and key == KEY_SPACE:
			footwork.request_jump()
		return
	if health.player == 0:
		return
	if event is InputEventJoypadButton:
		select_pad(event.device)
		if event.button_index == JOY_BUTTON_B:
			footwork.request_jump()
			return
		if event.button_index == JOY_BUTTON_X:
			reach_out()
			return
		if event.button_index == JOY_BUTTON_LEFT_SHOULDER:
			charms.dash(heading())
			return
	trigger = trigger or pulls(event)
	if not sun.ready_() or health.depleted() and not at_leisure():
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
	fire(pointer)

# Down it goes, and the card says what it does.
func swallow() -> void:
	if not health.use_pill():
		foley.play("deny")
		return
	foley.play("trip_good" if health.good else "trip_bad")
	trophy.tell(Pills.title(health.active_effect),health.trip().get("line",""),Goods.cap(health.active_effect),health.good or health.active_effect == 4)
	felt = health.trip()
	bolt_in = .8
	honours.add("pills")
	honours.add("bad",int(not health.good and health.active_effect != 4))
	if health.tale.stamps == 63:
		honours.earn("stamps")
	display_health()
	update_tally()

# Somebody is down. What was special about it?
func beaten(i: int) -> void:
	honours.add("beaten")
	charms.felled(i)
	if not boss():
		honours.collect("kinds",cast[i])
		return
	if honours.asleep:
		return
	honours.fell(Health.CHIEFS.find(cast[0]),health.who)
	honours.add("shadows",int(health.haunted()))
	if duel.hurt == 0:
		honours.add("danced")
		if cast[0] == Health.BLACK_SUN:
			honours.earn("eclipse")
	if health.player == 1:
		honours.add("nerves")
	if health.low > 0.:
		honours.add("never")
	if duel.clock < 20.:
		honours.earn("quick")
	if health.tale.today == 0:
		honours.earn("clean")
	if health.day == 2 and not health.bag.keys().any(func(item: int) -> bool: return item in Items.TREASURES and item not in Heroes.ALL[health.who].bag):
		honours.earn("poor")

# Is this the button that throws?
func pulls(event: InputEvent) -> bool:
	return event is InputEventScreenTouch or event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT or event is InputEventJoypadButton and event.button_index == JOY_BUTTON_A

# Where you look, at the distance of whoever is closest to it, and how far that is.
func aim_for(pointer: Vector2) -> Array:
	# Sample the clicked ray once. The jelly can leave that line on either pass.
	var ray := camera.project_ray_normal(pointer)
	var origin := camera.project_ray_origin(pointer)
	# The sun crosses its target's distance halfway out. The target is whatever can be hit closest to where you point.
	var target := center_of(0) if cast else spawn
	var closest := INF
	for i in targets():
		if girth_of(i) == Vector3.ZERO or camera.is_position_behind(center_of(i)):
			continue
		var gap := pointer.distance_to(camera.unproject_position(center_of(i)))
		if gap < closest:
			closest = gap
			# An open mouth is on the way to the head behind it.
			target = center_of(0 if boss() and i == 1 else i)
	# Use the plane it stands in, seen from where you look, and a finite reach when looking across or away from it.
	var forward := Vector3(-sin(yaw),0.,-cos(yaw))
	var depth := maxf((target-origin).dot(forward),1.82)
	var reach := depth/maxf(ray.dot(forward),.65)
	var aim := origin+ray*reach
	aim.y = maxf(.255,aim.y)
	return [aim,reach]

func fire(pointer: Vector2) -> void:
	var way := aim_for(pointer)
	var aim: Vector3 = way[0]
	feedback_left = .0
	struck.clear()
	if calm:
		calm = false
		breath = maxf(Health.breath(.9),charms.peace)
	if Heroes.ALL[armed].holds:
		glove.kick()
	else:
		glove.set_flight(true)
	charms.thrown(pointer)
	var fan := 2*health.count(Items.TRIPLE)+int(health.mod("wings",0.))
	var many := fan+int(charms.stray >= 0)
	charms.wing = fan
	while wings.size() < many:
		wings.append(load_up(Heroes.weapon(armed)))
	for flying in [sun]+wings:
		flying.girth = 1.+.30*health.count(Items.FAT)
		flying.pace = (1.+.18*health.count(Items.COFFEE))*health.mod("pace")
		flying.once = [] if not boss() else [0,1]+range(2,2+chief().loose()).filter(func(i: int) -> bool: return chief().part(i-2))
	sun.launch(hand,aim,yaw)
	for i in many:
		wings[i].set_powered(health.count(Items.FLARE) > 0)
		wings[i].follow(sun)
		wings[i].launch(hand,charms.stray_at() if i == fan else aim+beside(i,fan,way[1]),yaw)
	# The jellies wake up one after another.
	var late := 0.
	for i in cast.size():
		if cast[i] == Health.JELLY and left_in(i) > 0:
			if brains[i].phase == Motion.Phase.IDLE:
				brains[i].begin(aim)
				brains[i].duration += late
			late += 1.7
	match armed:
		Heroes.SUNNY: launch_sound.play()
		Heroes.ECHO: foley.play("mic_loud" if sun.loud else "mic_note",1.+.04*sun.flow)
		_: foley.play(Heroes.ALL[armed].shot)
	update_hint()

# They fan out to both sides, and closer together when there are many.
func beside(i: int, many: int, reach: float) -> Vector3:
	return camera.basis.x*(floorf(i/2.)+1.)*(1. if i%2 else -1.)*reach*minf(.235,1.2/many)

# One more of whatever you throw.
func load_up(one: Weapon) -> Weapon:
	add_child(one)
	one.made.connect(func(cue: String) -> void: foley.play(cue))
	one.booped.connect(func(returning: bool, seat: int) -> void:
		charms.touch_at = one.at
		on_boop(returning,seat,false,one.share_back if returning else one.share))
	return one

# Whoever you are takes their own weapon into their own hand.
func arm() -> void:
	if armed == health.who:
		return
	armed = health.who
	for old in [sun]+wings:
		old.stop()
		old.queue_free()
	wings.clear()
	sun = load_up(Heroes.weapon(armed))
	sun.caught.connect(on_catch)
	sun.position = hand
	glove.wear(armed)
	last_message = ""

# Is any of it still in the air?
func in_the_air() -> bool:
	return sun.active or wings.any(func(wing: Weapon) -> bool: return wing.active)

# Hold the button and you keep throwing. This asks the real button, because a letting go can get lost.
func keep_firing() -> void:
	if not trigger or not sun.ready_() or health.player == 0 or health.depleted() and not at_leisure() or respawn_age < .3:
		return
	if pad_id >= 0 and Input.is_joy_button_pressed(pad_id,JOY_BUTTON_A) or pad_id < 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		fire(sight.mouse_at if pad_id >= 0 else get_viewport().get_visible_rect().get_center())

func use_power(power: int) -> void:
	if not health.activate(power):
		foley.play("deny")
		return
	foley.play("nova" if power == Items.NOVA else "eclipse")
	if power == Items.NOVA:
		for i in cast.size():
			on_boop(false,i,true)
	else:
		for creature in everybody():
			foley.hush(creature.cues)
	update_tally()

# In a room that you have cleared you can still throw at the rock and at your corn.
func at_leisure() -> bool:
	return health.portal_open and health.player > 0 and health.level in Health.ARENAS

# --- Popcorn ---

# What E does: in a secret room it may pull a lever, everywhere else you throw a kernel.
func reach_out() -> void:
	if charms.roll():
		return
	if health.player > 0 and den() and health.portal_open:
		if not den().use():
			foley.play("deny")
		display_health()
		update_tally()
		return
	throw_corn()

# The sign for a key: on a keyboard its letter, on a gamepad the button that does the same.
func button(key: Key) -> String:
	return {KEY_E:"X"}.get(key,"A") if pad_id >= 0 else Keys.cap(key)

# A kernel flies to where you look and lies there. It needs your sun to pop.
func throw_corn() -> void:
	if health.player == 0 or health.level not in Health.ARENAS+[Health.ECLIPSE] and not boss() or health.depleted() and not at_leisure() or not health.lose(Items.KERNEL):
		foley.play("deny")
		return
	var grain := Kernel.new()
	add_child(grain)
	grains.append(grain)
	grain.made.connect(foley.play)
	grain.popped.connect(bang)
	grain.setup(hand,where_it_lands(),health.bang_reach())
	update_tally()

# Where you look, but not further than you can throw, and never outside of the room or inside of the rock.
func where_it_lands() -> Vector3:
	var ray := camera.project_ray_normal(sight.mouse_at if pad_id >= 0 else get_viewport().get_visible_rect().get_center())
	var way := Vector2(ray.x,ray.z).normalized()
	var far := clampf(-camera.position.y*Vector2(ray.x,ray.z).length()/minf(ray.y,-.001),1.6,6.4)
	var spot := Vector2(camera.position.x,camera.position.z)+way*far
	return Vector3(clampf(spot.x,-2.9,2.9),0.,clampf(spot.y,-.3,rock.HOME.z-1.35))

# It pops, and everybody close to it feels it.
func bang(at: Vector3) -> void:
	sight.hit_left = .15
	var many := 0
	for i in cast.size():
		if health.depleted():
			break
		var girth := girth_of(i)
		if left_in(i) == 0 or girth == Vector3.ZERO:
			continue
		var to := center_of(i)-(at+Vector3.UP*.5)
		if to.length()-maxf(girth.x,girth.z) > health.bang_reach():
			continue
		if boss():
			chief().hit_on(0)
		flinch(i)
		many += 1
		honours.add("movies",int(many == 4))
		health.wound(health.bang(),i)
		if health.count(Items.SALT) and left_in(i) > 0:
			charms.knock_out(i,2.*health.count(Items.SALT)*(.4 if boss() else 1.))
		var impact := bell if left_in(i) == 0 else jelly_hit_sound
		impact.pitch_scale = .80
		impact.play()
	if rock.visible and rock.radii() != Vector3.ZERO and rock.center().distance_to(at) < health.bang_reach()+.9:
		split_rock()

# Every rock has something in it. One of them has a whole room.
func split_rock() -> void:
	if not health.blow_rock():
		return
	rock.blow()
	foley.play("rock_break")
	if health.found() and health.level == health.hidden:
		foley.play("secret",1.,.5)
		feedback = "A secret room!"
		feedback_left = 1.6
		open_hole()
	else:
		for i in 1+2*health.count(Items.MAP):
			make_pickup(Items.COIN,rock.center(),Vector3((i%3-1)*.72+.2*sin(i*2.4),0.,9.35-.34*floorf(i/3.)))
	update_tally()

# What you walk on, as the number of a room: snow on Midwinter Square until the grass shows, water in the well as soon as the frogs give some.
func underfoot() -> int:
	match health.place():
		28: return 28 if chief().daylight() < .68 else Health.SECRET
		38: return Health.TEMPLE if chief().daylight() > .3 else health.level
	return health.place() if health.level in [Health.ECLIPSE,Health.SECRET,Health.SHOP] else health.level+(100*health.world if health.level in Health.ARENAS else 0)

func open_hole() -> void:
	var there := health.place(Health.SECRET)
	hole.open_at(rock.HOME-Vector3(0,0,.72),Health.SECRET,there,true,Places.sign_of(there),true)

# What your sun can hit besides the monsters: first the rock, then the corn.
func strike_thing(k: int) -> void:
	sight.hit_left = .15
	if k > 0:
		grains[k-1].heat()
		return
	rock.knock()
	honours.add("knocked",int(not rock.hollow))
	foley.play("rock_hollow" if rock.hollow else "rock_solid")
	feedback = "It sounds hollow" if rock.hollow else "Solid rock"
	feedback_left = 1.2

func tend_corn(dt: float) -> void:
	for grain in grains.duplicate():
		if grain.advance(dt) and not in_the_air():
			grains.erase(grain)
			grain.queue_free()

# What lies around unpopped goes back into your pocket.
func gather_corn() -> void:
	for grain in grains:
		if grain.waiting():
			health.own(Items.KERNEL)
		grain.queue_free()
	grains.clear()

func on_boop(returning: bool, i := 0, nova := false, share := Vector2.ZERO) -> void:
	if i >= seats():
		strike_thing(i-seats())
		return
	if boss() and i == 1:
		# Straight into its open mouth.
		feed()
		return
	if boss() and i > 1 and not chief().part(i-2):
		chief().knock(i-2)
		honours.add("parried")
		sight.hit_left = .15
		feedback = chief().parry()
		feedback_left = .7
		return
	if boss() and not nova and not health.depleted() and chief().catches():
		chief().keep()
		sight.hit_left = .15
		feedback = "Caught!"
		feedback_left = .7
		return
	if boss() and not nova and not health.depleted():
		chief().hit_on(maxi(0,i-1))
		i = 0
	if i >= cast.size():
		var thrower := beast((i-cast.size())/LOOSE)
		thrower.knock((i-cast.size())%LOOSE)
		honours.add("parried")
		foley.play("parry")
		sight.hit_left = .15
		feedback = thrower.parry()
		feedback_left = .7
		return
	if health.depleted() or left_in(i) == 0:
		return
	flinch(i,returning)
	homeward = returning
	var had := left_in(i)
	if not nova and not struck.has(i):
		struck[i] = true
		honours.add("lined",int(struck.size() == 4))
	if armed == Heroes.ECHO and sun.streak >= 32:
		honours.earn("flow")
	health.hit_foe(i,returning,nova,share,0. if nova else charms.sharpen(i))
	homeward = false
	if health.mod("share",0.) and not nova:
		# They are all connected, so all of them feel it.
		for j in cast.size():
			if j != i and left_in(j) > 0 and not health.depleted():
				spark.jump(center_of(i),center_of(j))
				flinch(j)
				health.wound(had-left_in(i),j)
	var impact := bell if left_in(i) == 0 else jelly_hit_sound
	impact.pitch_scale = 1.26 if returning else .92
	impact.play()
	sight.hit_left = .15
	if not nova:
		var weight := 1. if share == Vector2.ZERO else share.x+share.y
		charms.landed(i,weight)
		aftermath(i,weight)

# Its own fire has come back to it.
func on_backfire(creature: Creature) -> void:
	var i := foes.find(creature)
	if i < 0 or health.depleted() or left_in(i) == 0:
		return
	flinch(i)
	health.wound(health.times(2.),i)
	var impact := bell if left_in(i) == 0 else jelly_hit_sound
	impact.pitch_scale = .84
	impact.play()

# What it cost, in numbers.
func on_wounded(seat: int, hurt: int) -> void:
	if hurt >= 500:
		honours.earn("huge")
	var much := hurt/float(maxi(1,health.damage(false)))
	numbers.pop(center_of(seat)+Vector3.UP*.25,hurt,numbers.BIG if much > 2.4 else numbers.BACK if homeward else numbers.OUT,.8+.16*much,seat)

func flinch(i: int, returning := false) -> void:
	var foe := beast(i)
	if foe:
		foe.strike()
	else:
		jellies[i].boop(returning)
		# It waits for your first throw. But a Baby Sun or a Toy Train wakes it, too.
		brains[i].begin(camera.position)

# What your items add to a hit. A small hit gets less of it.
func aftermath(i: int, weight := 1.) -> void:
	# The light jumps from the one you hit to the nearest others.
	var others := range(cast.size()).filter(func(j: int) -> bool: return j != i and left_in(j) > 0)
	others.sort_custom(func(a: int, b: int) -> bool: return center_of(a).distance_to(center_of(i)) < center_of(b).distance_to(center_of(i)))
	for j in others.slice(0,health.count(Items.PRISM)+int(health.mod("jumps",0.))):
		spark.jump(center_of(i),center_of(j))
		foley.play("prism")
		flinch(j)
		health.wound(health.times(.7*weight),j)
	var stars := health.light_fuse(weight)
	if stars > 0:
		fireworks.open(center_of(i))
		foley.play("firework")
		for j in cast.size():
			if left_in(j) > 0 and not health.depleted():
				flinch(j)
				health.wound(stars,j)
	if left_in(i) == 0 or health.depleted():
		return
	if health.count(Items.HONEY):
		if sticky[i] <= 0.:
			foley.play("honey")
		sticky[i] = 2.*health.count(Items.HONEY)
	if health.count(Items.CHILI) and burn[i] <= 0.:
		burn[i] = BURN
		foley.play("ignite")
	if health.count(Items.ICE) and not iced.has(i):
		iced[i] = true
		chill[i] = 2.*health.count(Items.ICE)
		spark.freeze(i,center_of(i))
		foley.play("freeze")
		if beast(i):
			foley.hush(beast(i).cues)

# One of your baby suns has thrown itself at somebody.
func on_baby(i: int, hurt: int) -> void:
	if health.depleted() or left_in(i) == 0:
		return
	if boss():
		chief().hit_on(0)
	flinch(i)
	health.wound(health.times(hurt),i)
	if left_in(i) == 0:
		bell.pitch_scale = 1.3
		bell.play()

# Out of the egg, and everybody is so surprised that they stand still for a moment.
func on_risen() -> void:
	honours.add("born")
	foley.play("phoenix")
	fireworks.open(camera.to_global(Vector3(0,-.4,-2.6)))
	health.freeze = maxf(health.freeze,1.6)
	feedback = "Back again!"
	feedback_left = 1.2
	update_tally()

# Something that keeps the blow away from you: first your charms, then the umbrella, then a shield. `by` is whoever it came from.
func guarded(by := -1) -> bool:
	if charms.ward(by):
		return true
	if health.shelter():
		foley.play("umbrella")
	elif health.lose(Items.SHIELD):
		foley.play("block")
	else:
		return false
	update_tally()
	feedback = "Blocked!"
	feedback_left = .7
	return true

# You are hit. The snow globe falls, and time stops.
func suffer() -> void:
	duel.hurt += 1
	health.hit_player()
	if health.player > 0 and not health.depleted():
		charms.suffered()
	if health.player == 0 or health.depleted() or not health.count(Items.GLOBE):
		return
	health.freeze = maxf(health.freeze,2.*health.count(Items.GLOBE))
	foley.play("globe")
	for creature in everybody():
		foley.hush(creature.cues)
	update_tally()

# The ice breaks.
func thaw(i: int) -> void:
	if chill[i] > 0.:
		foley.play("thaw")
	chill[i] = 0.
	spark.melt(i)

# Straight into the open mouth, or into the full throat.
func feed() -> void:
	if health.depleted() or not chief().swallow():
		return
	chief().strike()
	# The sun stays in there, so it costs much more than a touch.
	health.wound(health.times(FEAST))
	honours.add("fed")
	bell.pitch_scale = .8
	bell.play()
	sight.hit_left = .15
	feedback = chief().CRY
	feedback_left = .9

# A sun out of its crown, two feathers of his tail or one of his horns has come loose.
func on_shed(at: Vector3) -> void:
	make_pickup(Items.HEART if health.player < health.most() else Items.COIN,at,Vector3(-.9 if chief().stage == 1 else .9,0.,5.0))

func on_catch() -> void:
	first = false
	glove.set_flight(false)
	catch_sound.play()

func on_warning(i := 0) -> void:
	warning_motion = brains[i]
	lane.aim_at(warning_motion.landing,warning_motion.destination,Motion.HALF_WIDTH)

func on_attack(connected: bool, creature: Creature) -> void:
	on_lunge(connected,foes.find(creature))

func on_lunge(connected: bool, i := 0) -> void:
	if beast(i) == null:
		lane.hide()
	# Now it is somebody else's turn, after a breath. Two jellies keep out of each other's way by themselves.
	patience[i] = 0.
	var beasts := foes.filter(func(foe: Creature) -> bool: return foe != null).size()
	if cast.size() >= CROWD:
		breath = maxf(breath,Health.breath(.40))
	elif beasts:
		breath = maxf(breath,Health.breath(1.16 if beasts == 2 else .45))
	if health.shut and health.hold_out() and not health.depleted():
		open_back()
	if health.depleted() or left_in(i) == 0:
		return
	charms.attacked(i,connected)
	if health.depleted():
		return
	var foe := beast(i)
	if connected and health.mod("ghost",0.):
		feedback = "Right through you!"
		feedback_left = .8
		nerves_of(i).seethe(.9)
		return
	if connected:
		if health.count(Items.CACTUS):
			spark.prick(center_of(i))
			foley.play("prick",1.3)
			flinch(i)
			health.wound(health.times(2.*health.count(Items.CACTUS)),i)
			if health.depleted():
				return
		if guarded(i):
			nerves_of(i).seethe(.8)
			return
		suffer()
		if foe == null or foe.shoves:
			footwork.bump((camera.position.x-(foe.center() if foe else brains[i].landing).x)*.2)
		glove.bump()
		var impact := bump_sound if health.player == 0 else player_hit_sound
		impact.play()
		if feedback_left <= 0. or feedback != "Back again!":
			feedback = "Hit!" if foe else "Bumped!"
		nerves_of(i).gloat(1.1)
	else:
		feedback = "Dodged!"
		honours.add("dodged")
		nerves_of(i).seethe(.7)
		# Fire, water and bubbles make their own noise when they miss.
		if foe == null or foe == chief():
			foley.play("dodge")
	feedback_left = .66

# What the trap of this room did to you, or tried to.
func on_trap(connected: bool) -> void:
	if health.player == 0 or health.depleted() and health.level != 4:
		return
	if not connected or health.mod("ghost",0.):
		feedback = "Right through you!" if connected else "Dodged!"
		feedback_left = .66
		foley.play("dodge")
		for i in cast.size():
			if left_in(i) > 0:
				nerves_of(i).seethe(.7)
		return
	if health.level == 4 and health.count(Items.GARDEN_GLOVES):
		feedback = "Good gloves"
		feedback_left = .66
		return
	if health.level == 4:
		# The thorns throw you out on the nearer side.
		footwork.bump(0.,trap.pushed)
	if guarded():
		return
	if health.level != 4:
		suffer()
	elif not health.prick():
		glove.bump()
		bump_sound.play()
		feedback = "Bumped!"
		feedback_left = .66
		return
	glove.bump()
	(bump_sound if health.player == 0 else player_hit_sound).play()
	if feedback_left <= 0. or feedback != "Back again!":
		feedback = "Hit!"
	feedback_left = .66
	# There is nothing they like better.
	for i in cast.size():
		if left_in(i) > 0:
			nerves_of(i).gloat(1.3)

# Something in a secret room has hurt you. It never takes your last heart, and it pushes you away.
func hurt_by(words: String) -> void:
	footwork.bump(0.,1.)
	if guarded():
		return
	var hurt := health.prick()
	glove.bump()
	(player_hit_sound if hurt else bump_sound).play()
	feedback = words if hurt else "Bumped!"
	feedback_left = .9
	display_health()

func nerves_of(i := 0) -> RefCounted:
	var foe := beast(i)
	return foe.nerves if foe else jellies[i].nerves

# They smell the last heart, and they all laugh when you fall.
func set_mood(frozen: bool) -> void:
	for i in cast.size():
		var nerves := nerves_of(i)
		nerves.hunger = 1. if health.player == 1 else 0.
		if health.player == 0:
			nerves.gloat(.3)
		if cast[i] == Health.JELLY:
			jellies[i].held = frozen or chill[i] > 0. or charms.daze[i] > 0.

func _physics_process(dt: float) -> void:
	advance(dt)

# Where you are walking, seen from where you look.
func heading() -> Vector2:
	var way := Input.get_vector("walk_left","walk_right","walk_forward","walk_back")
	if pad_id >= 0:
		var stick := Vector2(Input.get_joy_axis(pad_id,JOY_AXIS_LEFT_X),Input.get_joy_axis(pad_id,JOY_AXIS_LEFT_Y))
		if stick.length() > .18:
			way = stick
	return Vector2(-way.x,way.y) if health.mod("mirror",0.) else way

# Do you hold the button you jump with?
func holding_on() -> bool:
	return Input.is_physical_key_pressed(KEY_SPACE) or pad_id >= 0 and Input.is_joy_button_pressed(pad_id,JOY_BUTTON_B)

func move_player(dt: float) -> void:
	footwork.glide = 1.3*health.count(Items.FEATHER)*float(health.count(Items.FEATHER) > 0 and holding_on())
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
	var pace := WALK_SPEED*health.speed()
	if health.player > 0 and not health.portal_open:
		for foe: Creature in foes:
			if foe:
				pace *= foe.mire(camera.position)
		if foes.any(func(foe: Creature) -> bool: return foe != null and foe.twist()) and health.freeze <= 0.:
			direction.x = -direction.x
	if health.mod("mirror",0.):
		direction.x = -direction.x
	var travel := direction.rotated(-yaw)*pace*dt + footwork.advance(dt)
	if health.player > 0 and health.freeze <= 0. and not health.portal_open:
		# Somebody breathes in, and you slide toward them.
		for foe: Creature in foes:
			if foe:
				travel += foe.tug()*dt*charms.grip()
	var next := camera.position
	var branching := at_leisure()
	next.x = clampf(next.x+travel.x,-2.14 if branching else spawn.x-SIDE_LIMIT,2.14 if branching else spawn.x+SIDE_LIMIT)
	var near := NEAR_DISTANCE
	if health.portal_open:
		near = -1.52 if health.level in [3,4] else .99
		if health.level == 3 and (not health.rewarded() or treasure() and not treasure().ready_to_take()):
			# The chest is in your way until you have seen what is in it.
			near = 2.92
		var shut := locked_gate()
		if shut and next.x*signf(shut.position.x) > .78:
			near = 2.
		if den():
			near = den().near(next.x)
		elif health.level == Health.SECRET and next.x > -.92:
			# The big bag of popcorn stands in your way.
			near = 2.45
	elif back_gate.visible and sun.ready_():
		near -= 1.28*smoothstep(1.03,1.42,spawn.x-next.x)
	var far := spawn.z+FAR_DISTANCE
	if hole.visible and health.portal_open:
		# Between the pieces of the rock you can go on.
		far = lerpf(rock.HOME.z,far,smoothstep(.62,1.05,absf(next.x)))
	next.z = clampf(next.z+travel.y,spawn.z+near,maxf(far,spawn.z+FAR_DISTANCE))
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

# What you carry can be an achievement too.
func take_stock() -> void:
	if health.coins >= 200:
		honours.earn("rich")
	if health.damage(false) >= 100:
		honours.earn("strong")
	var own := health.bag.keys().filter(func(item: int) -> bool: return item in Items.TREASURES)
	if own.size() >= 25:
		honours.earn("bag")
	if own.any(func(item: int) -> bool: return health.count(item) >= 10):
		honours.earn("same")

# The corner of the screen with your hearts, your coins and everything you carry.
func belongings() -> Rect2:
	var corner := player_hearts.get_rect().merge(tally.get_rect())
	return corner.merge(bonus_label.get_rect()) if bonus_label.visible else corner

func update_tally() -> void:
	if not honours.asleep:
		take_stock()
	var harm := Heroes.harm(health.who,health.damage(false),health.damage(true))
	tally.refresh(health.coins,health.xp,harm[0],harm[-1],Heroes.unit(health.who))
	chart.refresh(health)
	bonus_label.depth = chart.position.y-bonus_label.position.y-8.
	bonus_label.refresh(health)
	shop.count()
	sun.set_powered(health.count(Items.FLARE) > 0)
	babies.gather(health.count(Items.BABY))
	footwork.springs = health.count(Items.SPRING)
	footwork.hold = charms.grip()

# Everything you beat drops a coin and a heart. In a crowd only the first two have a heart. The boss drops a hoard and a treasure.
func spoils(at: Vector3, i: int) -> void:
	var lucky := health.count(Items.CLOVER)
	if boss():
		var kinds := [Items.COIN,Items.HEART,Items.COIN,health.amends() if cast[0] == Health.PENKO else health.gifts[4],Items.COIN,Items.KERNEL,Items.COIN]
		for k in kinds.size():
			make_pickup(kinds[k],at,Vector3((k-3)*.50,0.,spawn.z+3.05+.10*absf(k-3)))
		for k in lucky:
			make_pickup(Items.COIN,at,Vector3(1.5*sin(k*2.4),0.,spawn.z+3.6))
		for k in health.count(Items.COB):
			make_pickup(Items.KERNEL,at,Vector3(1.4*cos(k*2.4),0.,spawn.z+4.0))
		var more := health.extras(7500,health.count(Items.RIBBON))
		for k in more.size():
			make_pickup(more[k],at,Vector3((1. if k%2 else -1.)*(.55+.4*(k/2)),0.,spawn.z+4.25))
		if not Health.small:
			make_pickup(Items.PILL,at,Vector3(0.,0.,spawn.z+3.75),false,randi()%Pills.ALL.size())
		return
	var side := -1. if SEATS[cast.size()-1][i].x < 0. else 1.
	var coin := -.58
	var heart := .58
	if cast.size() == 2:
		coin = side*1.27
		heart = side*.46
	elif cast.size() >= CROWD:
		coin = SEATS[cast.size()-1][i].x*(.60 if i > 1 else .80)
		heart = side*.40
	if health.leaves(false):
		make_pickup(Items.COIN,at,Vector3(coin,0.,spawn.z+2.99))
	if standing() == 0 and health.finds_pill():
		make_pickup(Items.PILL,at,Vector3(-heart*1.4,0.,spawn.z+3.45),false,randi()%Pills.ALL.size())
	if standing() == 0:
		for k in int(health.level in health.corn)+health.count(Items.COB):
			make_pickup(Items.KERNEL,at,Vector3(-.5*coin+.30*sin(k*2.4),0.,spawn.z+3.55+.30*(1.-cos(k*2.4))*float(k > 0)))
	# One heart in a room, and not in every room.
	if (i < 2 if Health.small else standing() == 0) and health.leaves(true):
		make_pickup(Items.HEART,at,Vector3(heart,0.,spawn.z+(2.99 if cast.size() < CROWD else 2.45)))
	for k in lucky+int(health.mod("coins",0.)):
		make_pickup(Items.COIN,at,Vector3(coin+.34*cos(k*2.4),0.,spawn.z+3.25+.30*sin(k*2.4)))

func make_pickup(kind: int, at: Vector3, landing: Vector3, on_show := false, pill := health.substance) -> void:
	var pick := Drop.new()
	add_child(pick)
	loot.append(pick)
	pick.setup(health.level,kind,at,landing,pill,on_show)

# What floats over the open chest and waits for you. If there are several, the one you are closest to.
func treasure() -> Drop:
	var best: Drop = null
	for pick in loot:
		if pick.on_show and pick.trip == health.level and (best == null or pick.landing.distance_squared_to(camera.position) < best.landing.distance_squared_to(camera.position)):
			best = pick
	return best

# You have found out what a secret room is about.
func uncover() -> bool:
	if not health.claim():
		return false
	honours.add("secrets")
	return true

func reward() -> void:
	if den():
		den().reach()
		return
	if not (uncover() if health.level == Health.SECRET else health.claim()):
		return
	foley.play({3:"chest",4:"crystal",Health.SECRET:"popcorn"}[health.level])
	honours.add("crystals",int(health.level == 4))
	if trap:
		trap.retire()
		foley.hush(trap.cues)
	var start := HOARD+Vector3.UP*1.42
	if health.level == 3:
		# The treasure rises out of the chest and shows itself. The small things fall down on both sides.
		var choice := [health.gifts[0]]+health.extras(7000,mini(3,health.count(Items.WISHBONE)))
		for i in choice.size():
			var x := (i-(choice.size()-1)*.5)*(1.15 if choice.size() < 4 else .85)
			make_pickup(choice[i],HOARD+Vector3(x*.4,.62,0.),HOARD+Vector3(x,0.,.16*absf(x)),true)
		var small := [Items.COIN,Items.COIN,Items.COIN,Items.HEART,health.prize,Items.KERNEL]
		for i in small.size():
			make_pickup(small[i],start,[Vector3(-1.42,0.,2.30),Vector3(1.42,0.,2.30),Vector3(-1.62,0.,1.62),Vector3(1.62,0.,1.62),Vector3(-.98,0.,1.78),Vector3(.98,0.,1.78)][i])
	elif health.level == Health.SECRET:
		make_pickup(health.gifts[5],HOARD+Vector3.UP*.62,HOARD,true)
		var small := [Items.KERNEL,Items.KERNEL,Items.KERNEL,Items.COIN,Items.COIN,Items.HEART]
		for i in small.size():
			make_pickup(small[i],start,[Vector3(-1.38,0.,2.62),Vector3(1.34,0.,2.62),Vector3(1.02,0.,3.05),Vector3(-1.02,0.,2.05),Vector3(1.56,0.,3.20),Vector3(-1.58,0.,3.30)][i])
	else:
		for i in 5:
			make_pickup(Items.COIN,start,Vector3((i-2)*.49,0.,1.60+.12*absf(i-2)))
	update_tally()

func pickups(dt: float, walked: bool) -> void:
	for i in range(loot.size()-1,-1,-1):
		var pick := loot[i]
		if not pick.visible:
			continue
		var hidden := pick.age < Drop.RELEASE
		# A magnet pulls in whatever you have use for.
		var pull := 0.
		if health.count(Items.MAGNET) and not pick.on_show and (pick.kind != Items.HEART or health.player < health.most()):
			pull = 1.3+1.1*health.count(Items.MAGNET)
		var reached := pick.advance(dt,camera.position,walked,pull)
		pick.quiet_name(camera,treasure() != null,trophy.card.area())
		if hidden and pick.age >= Drop.RELEASE:
			foley.play("reveal" if pick.on_show else "appear")
		if reached and (not pick.on_show or pick == treasure()) and health.take(pick.kind,pick.pill):
			foley.take(pick.kind)
			if Items.is_item(pick.kind):
				honours.collect("found",pick.kind)
				trophy.present(pick.kind,health.count(pick.kind),pick.item.global_position if pick.on_show else Vector3.INF)
			display_health()
			update_tally()
			loot.remove_at(i)
			pick.queue_free()
			if pick.on_show and den():
				den().taken(pick.kind)
			elif pick.on_show and health.level == 3:
				# You only get one wish.
				for rest in loot:
					if rest.on_show and rest.trip == 3:
						rest.part_ways()
		elif pick.going > .7:
			loot.remove_at(i)
			pick.queue_free()

# Straight ahead leads on, left leads back, and on the right is whatever hangs on this room.
# The first room has nothing behind it, so its left side can hold a second door.
func open_paths() -> void:
	# In a room that was already cleared they stand open when you walk in.
	if arrival.is_empty() and respawn_age > .1:
		foley.play("portal")
	first_health.hide()
	second_health.hide()
	if health.level in [3,4]:
		portal.open_at(Vector3(0,0,-1.68),health.back(),health.place(health.back()),false,name_of(health.back()))
	elif health.level in [Health.SHOP,Health.SECRET]:
		lead(portal,-1.54,health.back())
		if boss():
			make_up()
	elif health.level == Health.ECLIPSE:
		var next := health.tomorrow()
		var dawn: int = next.order[0]
		var other: bool = next.world != health.world
		portal.open_at(Vector3(0,0,spawn.z),dawn,Health.place_in(next,dawn),false,Health.WORLDS[next.world].name if other and next.world else "Next morning")
		if cast[0] == Health.BLACK_SUN:
			portal.shine()
	else:
		lead(portal,0.,health.onward())
		if health.back():
			lead(left_gate,-1.54,health.back())
		var sides := health.side_doors()
		for i in sides.size():
			lead(right_gate if i == sides.size()-1 else left_gate,1.54 if i == sides.size()-1 else -1.54,sides[i])
		if health.found() and health.level == health.hidden and not hole.visible:
			open_hole()
	for i in jellies.size():
		for item in [jellies[i],jellies[i].burst,shades[i]]:
			item.hide()
	for creature in everybody():
		creature.leave()

# Bai Penko is himself again. He sits down and sells you everything for half.
func make_up() -> void:
	lair(Health.PENKO).calm(true)
	shop.enter(true,health,true)

func lead(gate: Node3D, x: float, to: int) -> void:
	var words := Places.sign_of(health.place(to))
	if to == 4 and not health.claimed&8 and not health.count(Items.GARDEN_GLOVES):
		words += "  −1 HP"
	gate.open_at(Vector3(x,0,spawn.z),to,health.place(to),true,words)

func name_of(room: int) -> String:
	return Places.ALL[health.place(room)].name

func travel(dt: float, walked: bool) -> void:
	if not portal.visible:
		open_paths()
	for gate in [portal,left_gate,right_gate,hole]:
		if not gate.visible:
			continue
		if gate.advance(dt,camera.position) and walked and not on_its_way():
			var hearts := health.player
			if health.level == Health.SHOP and health.sold.is_empty() and health.coins >= 100:
				honours.earn("window")
			if boss() and cast[0] == Health.BLACK_SUN and get_tree().current_scene == self:
				finish()
				return
			health.enter_portal(gate.destination)
			if health.player < hearts:
				foley.play("prick",1.,.12)
			return

# The name over the long bar.
func called() -> String:
	return "Shadow of "+chief().TITLE.replace("The ","the ") if health.haunted() else str(chief().TITLE)

# Behind the last boss of all there is no ordinary morning. Whether the run goes on after that is up to you.
func finish() -> void:
	if ending.visible:
		return
	sight.leave()
	honours.save()
	ending.open(health.tell())

# In the browser the next dimension may still be loading when you want to go there.
func on_its_way() -> bool:
	return health.level == Health.ECLIPSE and not Packs.here(health.tomorrow().world)

# The cursed room takes a heart, and it won't take your last one.
func locked_gate() -> Node3D:
	if health.player <= 1 and (health.claimed&8) == 0 and not health.count(Items.GARDEN_GLOVES):
		for gate in [left_gate,right_gate]:
			if gate.visible and gate.destination == 4:
				return gate
	return null

func start_round(fresh_run: bool) -> void:
	duel = {"hurt":0,"clock":0.}
	if fresh_run:
		if health.day >= 10:
			honours.earn("ten" if health.day < 20 else "twenty")
		honours.save()
		member(health.cast_in(Health.ECLIPSE)[0])
	if in_the_air():
		drop_suns()
	arm()
	gather_corn()
	numbers.clear()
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
	hole.hide()
	vault.hide()
	cinema.hide()
	for other: Node3D in dens.values():
		other.leave()
	shop.enter(health.level == Health.SHOP and not health.sorry(),health)
	seat_them()
	if boss():
		var most := Health.full(cast[0],1,health.day)
		chief().most = most
		chief().feel(health.jelly)
		chief().haunt(health.haunted())
		bar.setup(health.jelly,most,called())
	bar.visible = boss() and health.jelly > 0
	for device: Trap in traps.values():
		device.leave()
		foley.hush(device.cues)
	trap = traps[health.level] if health.level in health.traps else null
	if health.level in [3,4]:
		vault.enter(health.level == 4,health.rewarded(),treasure() == null)
	elif den():
		den().enter()
	elif health.level == Health.SECRET:
		cinema.enter(health.rewarded(),treasure() == null)
	rock.visible = health.level in Health.ARENAS
	if rock.visible:
		rock.wear(health.place(),health.level == health.hidden,health.level in health.broken)
		if health.found() and health.level == health.hidden:
			open_hole()
	var scene := stage()
	if scene:
		scene.wear(health.looks[health.level])
	elif health.level == 1:
		garden.wear(health.looks[1])
	elif health.level == 2:
		court.wear(health.looks[2])
	elif health.level == Health.FORGE:
		forge.wear(health.looks[Health.FORGE])
	elif health.level == Health.TEMPLE:
		temple.wear(health.looks[Health.TEMPLE])
	garden.visible = health.level == 1 and scene == null
	court.visible = health.level == 2 and scene == null
	forge.visible = health.level == Health.FORGE and scene == null
	temple.visible = health.level == Health.TEMPLE and scene == null
	for other: Node3D in stages.values():
		other.visible = other == scene
	for who in lairs:
		lairs[who].visible = boss() and cast[0] == who
	if boss() and cast[0] == Health.PENKO:
		lair(Health.PENKO).calm(health.portal_open)
	if trap:
		trap.arm(health.looks.get(health.level,0),health.trapped(),cast.size() > 1)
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
	babies.come(camera)
	footwork.reset()
	release_forward = not fresh_run or health.day > 1
	move_player(0.)
	open_back()
	first_health.visible = cast.size() in [1,2] and not boss()
	second_health.visible = cast.size() == 2
	for i in mini(2,cast.size()):
		name_tag(first_health if i == 0 else second_health,i)
	display_health()
	for i in cast.size():
		if cast[i] == Health.JELLY:
			jellies[i].advance(0.,hand,brains[i])
	lane.hide()
	trophy.put_away()
	feedback_left = 0.
	warning_motion = motion
	respawn_age = 0.
	title.arrive(health.place(),greeting(),health.map_flags() & (1<<(health.level-1)) != 0,trap.card if trap and trap.armed else "")
	first = true
	charms.arrive()
	Packs.want(Health.world_of(health.day+1))
	if fresh_run and health.world != been:
		forget()
	if fresh_run and get_tree().current_scene == self:
		health.remember()

# In the middle of a fight you can leave the way you came, unless you have done that before (hold_out in health.gd).
func open_back() -> void:
	if health.level not in Health.ARENAS or not health.back() or health.portal_open or health.shut:
		return
	back_gate.open_at(spawn,health.back(),health.place(health.back()))
	back_gate.position = spawn + Vector3(-1.91,-.28,1.58)
	back_gate.rotation.y = .57
	back_gate.width = .65

# In a new dimension everybody who has stayed behind goes, and their places go with them. All four at once are too much for the memory of a small
# graphics card. If you ever come back, they are made again.
func forget() -> void:
	been = health.world
	var here := [Health.BOSSES[health.looks[Health.ECLIPSE]]]
	for home: Dictionary in Health.WORLDS[been].homes.values():
		for fight: int in home:
			here.append_array(Health.POOL[fight])
	for who: int in packs.keys():
		if who not in here:
			for creature: Creature in packs[who]:
				creature.queue_free()
			packs.erase(who)
	for who: int in lairs.keys():
		if who not in here:
			lairs[who].queue_free()
			lairs.erase(who)
	for key: int in stages.keys():
		if key/100 != been:
			stages[key].queue_free()
			stages.erase(key)
	for kind: int in dens.keys():
		dens[kind].queue_free()
		dens.erase(kind)

# Everybody takes a seat, small ones when there are many.
func seat_them() -> void:
	cast = health.cast_in(health.level)
	var many := cast.size()
	breath = 0.
	last_down = -1
	calm = health.level == health.order[0]
	iced.clear()
	spark.clear()
	for creature in everybody():
		creature.leave()
		foley.hush(creature.cues)
	for who in Health.CHIEFS:
		if packs.has(who):
			packs[who][0].stage = 0
	foes.clear()
	while jellies.size() < many:
		hatch()
	for i in jellies.size():
		jellies[i].end_death()
		jellies[i].respawn(1.)
		jellies[i].hide()
		shades[i].hide()
		brains[i].setup(spawn)
	var twins := cast.count(Health.JELLY) > 1
	for i in many:
		chill[i] = 0.
		burn[i] = 0.
		sticky[i] = 0.
		fallen_for[i] = 2.
		patience[i] = many-i
		var spot: Vector2 = SEATS[many-1][i]
		var living := left_in(i) > 0
		var copy := cast.slice(0,i).count(cast[i])
		if cast[i] != Health.JELLY:
			var foe := member(cast[i],copy)
			foes.append(foe)
			foe.size = SIZES[many-1]
			foe.wear(health.looks.get(health.level,0))
			# Whoever sits behind the others flies above their heads.
			foe.enter(Vector3(spot.x,1.94 if i < 2 else 2.42,spawn.z+spot.y),living,many == 1)
			continue
		foes.append(null)
		var actor := jellies[i]
		var brain := brains[i]
		actor.scale = Vector3.ONE*SIZES[many-1]
		actor.become(Jelly.native(health.place(),copy+1 if twins else 0))
		actor.visible = living
		shades[i].visible = living
		if many == 2:
			spot.x *= 1.12
		brain.setup(spawn+Vector3(spot.x,0. if i < 2 else .30,spot.y),0. if many == 1 else (signf(spot.x) if spot.x else .3))
		actor.position = brain.home
		actor.since_boop = 1.

# A new run, from the pause menu. A sun that is still flying is back in your hand at once.
func restart(wish := "", hero := health.who) -> void:
	drop_suns()
	health.start_over(wish,hero)
	advance(0.)
	choose()

func drop_suns() -> void:
	for flying in [sun]+wings:
		flying.stop()
	glove.set_flight(false)

# What the title card says over the name of the room.
func greeting() -> String:
	var at := health.order.find(health.level)
	if at < 0:
		return Places.SIGNS[health.level]
	if at == 0 and health.day > 1:
		return "Day %d" % health.day+("   ·   "+Health.WORLDS[health.world].name if health.world else "")
	return "Trip "+["one","two","three","four"][at]

# Two jellies go by their colours. Everybody else goes by what they are.
func name_tag(meter: HealthBar, i: int) -> void:
	var who: int = cast[i]
	meter.refit(jellies[i].kind if who == Health.JELLY and cast.count(who) > 1 else NAMES.get(who,""),Health.full(who,cast.size(),health.day),ink_of(i))

func ink_of(i: int) -> Color:
	return Color(Jelly.KINDS[jellies[i].kind].name) if cast[i] == Health.JELLY else INKS.get(cast[i],Color.WHITE)

# Each room has its own ambient colour, haze and grade, so no two trips share a mood.
func set_air() -> void:
	var air := camera.environment
	var mood: Dictionary = Places.ALL[health.place()].air
	if health.level in [3,4]:
		air.sky = vault.sky
	elif health.level == Health.SECRET:
		air.sky = den().sky if den() else cinema.sky
	elif health.level == Health.SHOP and not boss():
		air.sky = shop.sky
	elif stage():
		air.sky = stage().sky
	else:
		air.sky = lair(cast[0]).sky if boss() else {1:morning,2:court.sky,Health.FORGE:forge.sky,Health.TEMPLE:temple.sky}[health.level]
	air.ambient_light_color = Color(mood.ambient)
	air.ambient_light_energy = mood.light
	air.fog_light_color = Color(mood.haze)
	air.fog_density = mood.fog
	air.fog_sky_affect = HAZY
	darkness = 0.
	temple.shade(0.,Vector3.ZERO,Vector3.ZERO)
	air.tonemap_exposure = mood.exposure
	air.adjustment_enabled = true
	air.adjustment_contrast = mood.contrast
	air.adjustment_saturation = mood.colour
	if boss():
		lair(cast[0]).follow(chief(),air)
		haunt_air(air)

# Where a shadow lives there is little colour left.
func haunt_air(air: Environment) -> void:
	if health.haunted():
		air.adjustment_saturation *= .62
		air.tonemap_exposure *= .80

# An anglerfish puts out the light. What shines by itself you still see.
func darken() -> void:
	var dark := 0.
	for foe: Creature in foes:
		if foe:
			dark = maxf(dark,foe.gloom())
	if is_zero_approx(dark) and is_zero_approx(darkness):
		return
	darkness = dark
	var air := camera.environment
	var mood: Dictionary = Places.ALL[health.place()].air
	air.fog_light_color = Color(mood.haze).lerp(Color.BLACK,dark)
	air.fog_density = lerpf(mood.fog,.60,dark*dark)
	air.fog_sky_affect = lerpf(HAZY,1.,dark)
	# Two things still light the floor: its lantern, and your sun.
	var lantern := Vector3(0,-9,0)
	for foe: Creature in foes:
		if foe and foe.gloom() > 0.:
			lantern = foe.loose_at(0)
	temple.shade(dark,lantern,sun.position)

func show_respawn() -> void:
	var t := minf(1.,respawn_age/.72)
	glove.revive = t
	if respawn_age <= .8 or jellies.any(func(actor: Jelly) -> bool: return actor.sparks[0].visible):
		for i in cast.size():
			if cast[i] == Health.JELLY:
				jellies[i].respawn(t if left_in(i) > 0 else 1.)
		player_hearts.refill(t)
	title.play(respawn_age)
	var fade := 1.-smoothstep(.0,.32,respawn_age)
	var tint := passage
	if health.player == 0:
		fade = smoothstep(.82,.99,death_progress)
		tint = MORNING
	else:
		for gate in [portal,left_gate,right_gate,back_gate]+([hole] if health.portal_open else []):
			if gate.visible and absf(camera.position.x-gate.position.x) < gate.width and gate != locked_gate():
				var close := 1.-smoothstep(.55,1.22,gate.gap(camera.position))
				if close > fade:
					fade = close
					tint = passage_to(gate.place)
	vignette.set_shader_parameter("gate",fade)
	vignette.set_shader_parameter("gate_tint",Vector3(tint.r,tint.g,tint.b))

# The light you walk through is the light of the room on the other side.
func passage_to(place: int) -> Color:
	return (Places.ALL[place].ink as Color).lerp(Color.WHITE,.18)

func lose_jelly(i: int) -> void:
	var actor := jellies[i]
	beaten(i)
	spoils(actor.body_center(),i)
	actor.begin_death()
	if brains[i] == warning_motion:
		lane.hide()
	brains[i].enter(Motion.Phase.IDLE,1.)
	fallen_for[i] = 0.
	if not health.depleted():
		jelly_death_sound.pitch_scale = 1.
		jelly_death_sound.play()

func animate_enemy(i: int) -> void:
	var actor := jellies[i]
	var disk := shades[i]
	if not actor.visible:
		return
	var dead := left_in(i) == 0
	if dead:
		if health.depleted() and last_down == i:
			actor.play_death(minf(.78,death_progress))
		elif fallen_for[i] >= .93:
			actor.hide()
			actor.burst.hide()
			disk.hide()
			return
		else:
			actor.play_death(minf(.78,fallen_for[i]/Health.EMPTY_SECONDS))
	actor.sidelight(sun.position,sun.active)
	var anchor: Vector3 = actor.model.global_position if dead else actor.position
	var height: float = actor.body_center().y-brains[i].home.y
	disk.position = Vector3(anchor.x,.049,anchor.z)
	disk.scale = Vector3.ONE*(1.+height*.32)*(1.-brains[i].dash*.2)*actor.scale.x
	var weight: float = actor.burst.shadow_weight if dead else 1.
	disk.material_override.set_shader_parameter("strength",clampf(.66-.37*height,.14,.78)*weight)

# Whom the baby suns can reach, by seat.
func prey() -> Dictionary:
	var aims := {}
	for i in cast.size():
		if left_in(i) > 0 and girth_of(i) != Vector3.ZERO:
			aims[i] = center_of(i)
	return aims

# Is an attack from this seat on its way?
func striking(i: int) -> bool:
	if left_in(i) == 0:
		return false
	var foe := beast(i)
	if foe:
		return foe.busy()
	return brains[i].charging() or brains[i].phase == Motion.Phase.RECOVER

# Is it ready to attack, if only the others would let it?
func eager(i: int) -> bool:
	if left_in(i) == 0 or chill[i] > 0. or charms.daze[i] > 0.:
		return false
	var foe := beast(i)
	return foe.eager() if foe else brains[i].phase == Motion.Phase.SETTLE

# Only one of them attacks at a time: of those who are ready, whoever has waited longest.
# When it is the trap's turn, everybody waits for it.
func may_strike(i: int) -> bool:
	if calm or breath > 0. or health.mod("love",0.) or trap and (trap.busy() or trap.due()):
		return false
	for j in cast.size():
		if j != i and (striking(j) or eager(j) and patience[j] > patience[i]):
			return false
	return true

# Ice melts, and fire bites.
func smoulder(dt: float) -> void:
	for i in cast.size():
		if chill[i] > dt:
			chill[i] -= dt
		elif chill[i] > 0.:
			thaw(i)
		if burn[i] > dt:
			burn[i] -= dt
		elif burn[i] > 0.:
			burn[i] = 0.
			if left_in(i) > 0 and not health.depleted():
				flinch(i)
				foley.play("scorch",1.2)
				health.wound(health.times(health.count(Items.CHILI)),i)

func direct(dt: float, frozen: bool) -> void:
	if not frozen:
		breath = maxf(0.,breath-dt/health.mod("breath")/charms.patience())
		smoulder(dt)
	for i in cast.size():
		if not frozen:
			patience[i] += dt
		var stiff := frozen or chill[i] > 0. or charms.daze[i] > 0.
		var foe := beast(i)
		var rush := health.tempo()*health.mod("tempo")*(HASTY if health.haunted() else 1.)
		if sticky[i] > 0. and not stiff:
			# Honey: for this one, time runs slower.
			sticky[i] = maxf(0.,sticky[i]-dt)
			rush *= SLOW_BOSS if boss() else SLOW
		var own := dt*rush
		if not boss():
			# Shrooms: small, or huge.
			var girth: float = SIZES[cast.size()-1]*health.mod("size")
			if foe:
				foe.size = girth
			elif not is_equal_approx(jellies[i].scale.x,girth):
				jellies[i].scale = Vector3.ONE*girth
		if foe:
			if foe.alive:
				if health.player == 0:
					foe.linger(dt,camera.position)
				elif not stiff:
					foe.rush = rush
					foe.hurry(own*maxf(0.,health.haste()/health.mod("breath")/charms.patience()-1.))
					foe.advance(own,camera.position,footwork.height,may_strike(i))
			elif foe.visible:
				foe.fallen = death_progress if health.depleted() and last_down == i else minf(1.,foe.fallen+dt/Health.EMPTY_SECONDS)
				foe.perish(foe.fallen)
				foe.visible = foe.fallen < 1.
		elif left_in(i) > 0 and not stiff and not health.depleted():
			if brains[i].phase != Motion.Phase.SETTLE or may_strike(i):
				# A jelly hops faster when it is in a hurry, but its warning takes as long as ever.
				brains[i].advance(own*(1. if brains[i].charging() else sqrt(health.haste()/charms.patience())),camera.position,footwork.height)
	if trap:
		trap.halt(frozen)
	if trap and not frozen:
		trap.advance(dt,camera.position,footwork.height,not calm and breath <= 0. and not health.mod("love",0.) and not range(cast.size()).any(striking))
		if trap.busy():
			# Afterwards the monsters give you a moment, and then it is their turn again.
			breath = Health.breath(.8)

# Behind everybody's seats come the things they have thrown that you can hit back. A boss has a second target, like its open mouth,
# and after it comes whatever he sends your way.
# At the very end come the rock and the corn that lies around.
func targets() -> Array:
	return range(seats()+1+grains.size())

func seats() -> int:
	return 2+chief().loose() if boss() else cast.size()*(1+LOOSE) if foes.any(func(foe: Creature) -> bool: return foe != null and foe.loose() > 0) else cast.size()

func center_of(i: int) -> Vector3:
	if i >= seats():
		return rock.center() if i == seats() else grains[i-seats()-1].position
	if boss() and i > 0:
		return chief().mouth() if i == 1 else chief().loose_at(i-2)
	if i >= cast.size():
		var thrower := beast((i-cast.size())/LOOSE)
		return thrower.loose_at((i-cast.size())%LOOSE) if thrower else Vector3.ZERO
	var foe := beast(i)
	return foe.center() if foe else jellies[i].body_center()

func girth_of(i: int) -> Vector3:
	if i >= seats():
		return rock.radii() if i == seats() else grains[i-seats()-1].girth()
	if boss() and i > 0:
		return chief().loose_size(i-2) if i > 1 else (chief().GULLET if chief().gaping() else Vector3.ZERO)
	if i >= cast.size():
		var thrower := beast((i-cast.size())/LOOSE)
		var k := (i-cast.size())%LOOSE
		return thrower.loose_size(k) if thrower and k < thrower.loose() else Vector3.ZERO
	if left_in(i) == 0:
		return Vector3.ZERO
	var foe := beast(i)
	return foe.radii() if foe else jellies[i].body_radii()*jellies[i].scale

# What a pill does by itself: it says when something changes, strikes with lightning, and MDMA brings its own music.
func come_and_go(dt: float, fighting: bool) -> void:
	var now := health.trip()
	if now != felt:
		felt = now
		if now:
			feedback = "Comedown" if health.low > 0. else str(now.line)
			feedback_left = 1.1
			foley.play("sober" if health.low > 0. else "browse")
		update_tally()
	if health.active_effect < 0 or not fighting or health.freeze > 0.:
		return
	if health.active_effect >= Pills.MDMA and health.low <= 0.:
		rave -= dt
		if rave <= 0.:
			rave += RAVE
			foley.play("rave")
	if now.has("bolt"):
		bolt_in -= dt
		var living := range(cast.size()).filter(func(i: int) -> bool: return left_in(i) > 0)
		if bolt_in <= 0. and living:
			bolt_in = now.bolt
			strike_down(living.pick_random())

# Lightning, right out of the ceiling.
func strike_down(i: int, much := 1.2) -> void:
	var at := center_of(i)
	spark.jump(at+Vector3(randf_range(-.6,.6),3.4,0.),at)
	foley.play("zap")
	if boss():
		chief().hit_on(0)
	flinch(i)
	health.wound(health.times(much),i)
	if left_in(i) == 0:
		bell.play()

func step(dt: float) -> void:
	foley.advance(dt)
	played += dt
	if played >= 1.:
		played -= 1.
		health.tale.seconds += 1
	if arrival:
		foley.arrive(health.place(),title.quiet,arrival == "morning")
		arrival = ""
	var seconds := ceili(health.freeze)
	var frozen := health.freeze > 0.
	health.freeze = maxf(0.,health.freeze-dt)
	health.blast = maxf(0.,health.blast-dt)
	if frozen and seconds != ceili(health.freeze):
		foley.play("second" if health.freeze > 0. else "thaw")
	var fighting := not calm and not cast.is_empty() and not health.depleted()
	if health.tick_bonus(dt,fighting) or seconds != ceili(health.freeze):
		update_tally()
	come_and_go(dt,fighting)
	charms.advance(dt,fighting,frozen)
	duel.clock += dt*float(fighting)
	respawn_age += dt
	for i in cast.size():
		fallen_for[i] += dt
	feedback_left = maxf(.0,feedback_left-dt)
	var before := targets().map(center_of)
	var previous := camera.position
	move_player(dt)
	var walked := previous.x != camera.position.x or previous.z != camera.position.z
	if not walked:
		foley.stand()
	elif not footwork.airborne and footwork.push_time >= Footwork.BUMP_DURATION:
		foley.walk(Vector2(camera.position.x-previous.x,camera.position.z-previous.z).length(),underfoot())
	if health.level in [3,4]:
		if walked and camera.position.z <= 4.12 and absf(camera.position.x)<1.12:
			reward()
		vault.animate(dt,health.rewarded(),treasure() == null)
	elif health.level == Health.SECRET:
		if walked and camera.position.z <= 4.12 and absf(camera.position.x)<1.12:
			reward()
		if den():
			den().animate(dt)
		else:
			cinema.animate(dt,health.rewarded(),treasure() == null)
	if rock.visible:
		rock.advance(dt)
	pickups(dt,walked and footwork.push_time >= Footwork.BUMP_DURATION)
	if treasure() and treasure().age > 1.35:
		trophy.offer_up(treasure().kind,health.count(treasure().kind)+1)
	trophy.advance(dt)
	direct(dt,frozen)
	for i in cast.size():
		if cast[i] == Health.JELLY:
			jellies[i].position = brains[i].position
	set_mood(frozen)
	glove.revive = minf(1.,respawn_age/.72)
	glove.advance(dt,false)
	for i in cast.size():
		if cast[i] == Health.JELLY:
			jellies[i].advance(dt,sun.position if sun.active else hand,brains[i])
	for flying in [sun]+wings:
		flying.idle(dt,not calm and not health.depleted())
	keep_firing()
	if armed == Heroes.YANA and in_the_air():
		var way := aim_for(sight.mouse_at if pad_id >= 0 else get_viewport().get_visible_rect().get_center())
		sun.steer(way[0])
		for i in wings.size():
			wings[i].steer(charms.stray_at() if charms.stray >= 0 and i == charms.wing else way[0]+beside(i,wings.size(),way[1]))
	if in_the_air():
		var after := targets().map(center_of)
		var sizes := targets().map(girth_of)
		for flying in wings+[sun]:
			if flying.active:
				flying.advance(dt,hand,before,after,sizes)
				if not flying.active:
					flying.trail.clear_surfaces()
	spark.advance(dt)
	for i in cast.size():
		spark.hold(i,center_of(i),girth_of(i),chill[i],burn[i] > 0. and left_in(i) > 0,sticky[i] if left_in(i) > 0 else 0.)
	fireworks.advance(dt)
	babies.advance(dt,camera,prey() if not calm and not health.depleted() else {},frozen)
	if boss():
		if cast[0] == Health.UMBRA:
			chief().inside = sun.active and ((sun.position-chief().center())/chief().SKULL).length() < 1.
		bar.advance(dt,smoothstep(2.1,3.1,chief().age),chief().nerves.rage)
	health.advance(dt,in_the_air())
	tend_corn(dt)
	if hole.visible and not health.portal_open:
		hole.advance(dt,camera.position)
	if back_gate.visible:
		back_gate.advance(dt,camera.position)
		back_gate.scale *= .45
		if health.depleted():
			back_gate.hide()
		elif sun.ready_() and walked and camera.position.x < spawn.x-1.36 and camera.position.z < spawn.z+2.55:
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
	for flying in [sun]+wings:
		if flying.active:
			flying.draw_tail()
	if not sun.active:
		sun.position = hand
	if lens.visible and health.active_effect < 0 and arrival.is_empty() and respawn_age > .1:
		foley.play("sober")
	lens.visible = health.active_effect >= 0
	if lens.visible:
		haze += dt
		effect.set_shader_parameter("strength",smoothstep(0.,.39,haze))
		effect.set_shader_parameter("clock",haze)
		effect.set_shader_parameter("kind",7 if health.low > 0. else mini(health.active_effect,Pills.MDMA))
		effect.set_shader_parameter("blend",health.mix_seed)
		effect.set_shader_parameter("dark",0. if health.good or health.active_effect == 4 else 1.)
		var tint := Goods.cap(health.active_effect)
		effect.set_shader_parameter("hue",Vector3(tint.r,tint.g,tint.b))
	else:
		haze = 0.
	show_respawn()
	for gate in [portal,left_gate,right_gate,hole]:
		gate.place_caption(camera,belongings())
		if title.covers(gate.caption.get_rect()) or hint.visible and hint.at_top and hint.get_rect().grow(8.).intersects(gate.caption.get_rect()):
			gate.caption.hide()
	for i in cast.size():
		if cast[i] == Health.JELLY:
			animate_enemy(i)
	glove.set_fall(death_progress if health.player == 0 else 0.)
	vignette.set_shader_parameter("hit",glove.hit_weight if health.player > 0 else 0.)
	vignette.set_shader_parameter("fall", glove.fall)
	vignette.set_shader_parameter("stare",trap.glare() if trap and trap.visible else 0.)
	sight.visible = not health.depleted() or at_leisure()
	focus.dof_blur_far_distance = camera.position.z+(6.5 if boss() else 1.25)
	darken()
	if boss():
		# Where a boss lives the light follows him.
		lair(cast[0]).follow(chief(),camera.environment)
		haunt_air(camera.environment)
	if lane.visible:
		lane.timing(warning_motion.progress() if warning_motion.phase==Motion.Phase.WARNING else 1.)
	var alarm := warning_motion.progress() if warning_motion.phase == Motion.Phase.WARNING else -1.
	var alarmed := brains.find(warning_motion)
	var marker := jellies[alarmed].target.to_global(Vector3(0,1.28,0)) as Vector3
	var wave := -1.
	var runner := "Wave"
	for i in cast.size():
		var foe := beast(i)
		if foe and foe.alive:
			if foe.warning() >= 0. and not (boss() and foe.gaping()):
				alarm = foe.warning()
				marker = foe.crest()
				alarmed = i
			if foe.wave_eta(camera.position) >= 0.:
				wave = foe.wave_eta(camera.position)
				runner = foe.runner()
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
	sight.wave_countdown(wave if not health.depleted() else -1.,"Creeper" if trap and trap.busy() else (chief().WAVE if boss() else runner))
	var bait: bool = boss() and chief().gaping() and not health.depleted()
	sight.bait(bait,camera.unproject_position(chief().mouth()) if bait else Vector2.ZERO,chief().breath_drawn() if bait else 0.)
	sight.show_power(health.freeze)
	sight.arrows.clear()
	if boss() and not health.depleted():
		for point in chief().points(camera.position):
			var off := ((point[0] as Vector3)-camera.position).rotated(Vector3.UP,-yaw)
			sight.arrows.append([atan2(off.x,-off.z),Vector2(off.x,off.z).length(),point[1]])
	miracle.play(health.freeze,health.blast)
	sight.advance(dt,not health.depleted() and alarm >= 0.,head,maxf(0.,alarm),sun.ready_())
	if armed == Heroes.ECHO:
		sight.beat(sun.phase(),sun.flow,not health.depleted())
	elif sight.pulse >= 0.:
		sight.beat(0.,0,false)
	count_heads(alarmed if alarm >= 0. else -1)
	numbers.advance(dt,camera)
	update_hint()

# In a crowd everybody carries their hearts over their head, but not while the warning sign is there.
func count_heads(alarmed: int) -> void:
	var tags := []
	var view := get_viewport().get_visible_rect().grow(16.)
	if cast.size() >= CROWD and respawn_age > .5:
		for i in cast.size():
			if left_in(i) == 0 or i == alarmed:
				continue
			var top := beast(i).crest() if beast(i) else jellies[i].target.to_global(Vector3(0,1.02,0)) as Vector3
			var spot := camera.unproject_position(top)
			# Whoever is out of sight has no hearts at the edge of the screen either.
			if not camera.is_position_behind(top) and view.has_point(spot):
				tags.append({"at":spot,"left":left_in(i),"most":Health.full(cast[i],cast.size(),health.day),"ink":ink_of(i)})
	pips.show_all(tags)

# In front of a door the hint says where it goes. From further away it names the one that leads on.
func way_out() -> String:
	if health.level == Health.ECLIPSE:
		return Health.WORLDS[health.tomorrow().world].name+" is on its way" if on_its_way() else "Walk into the light" if cast[0] == Health.BLACK_SUN else "Walk into the next morning"
	if health.level == Health.SHOP:
		return "Left portal   ·   "+name_of(health.back())
	if den() and den().words():
		return den().words()
	if health.level == Health.SECRET:
		if den() == null and not health.rewarded():
			return "Walk to the popcorn"
		if treasure():
			return offer_words()
		return "Left portal   ·   "+name_of(health.back())
	if rock.visible and absf(wrapf(yaw-PI,-PI,PI)) < .75:
		return behind_you()
	if health.level in [3,4]:
		if not health.rewarded():
			return "Walk to the chest" if health.level == 3 else "Walk to the crystal"
		if treasure():
			return offer_words()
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

# In front of a treasure. With dice you can ask for another one.
func offer_words() -> String:
	if not treasure().ready_to_take():
		return ""
	return "Walk on to take it"+("   ·   %s rolls again" % button(KEY_E) if charms.can_roll() else "")

# What the hint says when you turn around and stand in front of the rock.
func behind_you() -> String:
	if grains.any(func(grain: Kernel) -> bool: return grain.waiting()):
		return "Hit the kernel with your sun"
	if health.level in health.broken:
		return Places.sign_of(Health.SECRET)+" room" if hole.visible else "Nothing left of it"
	var words := ("X" if pad_id >= 0 else Keys.cap(KEY_E))+"   Throw a corn kernel" if health.count(Items.KERNEL) else "Popcorn could break it"
	return ("There is light in the crack   ·   " if rock.hollow else "")+words

# Which monster is attacking right now, apart from the jellies.
func attacker() -> int:
	for i in cast.size():
		if beast(i) and striking(i):
			return i
	return -1

func update_hint() -> void:
	var state := "again"
	if health.portal_open:
		state = feedback if feedback_left > 0. and (at_leisure() or den()) else way_out()
		# The thorns have something to say in a room without a fight.
		if trap and trap.armed and trap.words(camera.position):
			state = "!"+trap.words(camera.position)
	elif health.depleted():
		state = "flight"
	elif feedback_left > 0. and feedback in NEWS:
		state = feedback
	elif trap and trap.busy() and not trap.struck and trap.words(camera.position):
		state = ("" if trap.held else "!")+trap.words(camera.position)
	elif warning_motion.phase == Motion.Phase.WARNING:
		state = "warning"
	elif warning_motion.phase == Motion.Phase.LUNGE:
		state = "flight"
	elif attacker() >= 0:
		state = foes[attacker()].instruction(camera.position)
	elif feedback_left>.0:
		state = feedback
	elif calm:
		state = "start"
	elif standing() >= CROWD:
		state = "The sun flies through   ·   Line them up"
	elif foes.any(func(foe: Creature) -> bool: return foe != null and foe.alive):
		state = foes.filter(func(foe: Creature) -> bool: return foe != null and foe.alive)[0].instruction(camera.position)
	elif sun.active:
		state = "return" if armed == Heroes.SUNNY and first and sun.elapsed>.35 and sun.elapsed<1.53 else "flight"
	elif back_gate.visible and first:
		state = "Aim and throw   ·   Left portal returns to "+name_of(back_gate.destination)
	elif first:
		state = "start"
	elif not sun.out_hit and not sun.back_hit and not Heroes.ALL[armed].holds:
		state = "miss"
	state = Heroes.put(state,armed)
	var text := state+input_word
	if last_message != text:
		hint.present(state,input_word)
		last_message = text
