extends Node
signal heard(sound: String)
# Everything you hear besides throws, hits and deaths: what you find, open, buy, use and walk on, and what the monsters throw at you.
# The files come from the scripts in Audio. Each has its loudness here, so that a chest is an event and a step is hardly there.
# For each sound: volume in dB, how far its pitch may wander in semitones, how many versions of it there are, and its file if that has another name.
const SOUNDS := {
	"coin":[-8.,.15,5], "heart":[-6.7,.2,1], "flare":[-11.8,.2,1], "shield":[-9.4,.2,1], "pill":[-15.,.4,1], "appear":[-25.,.8,1],
	"chest":[-6.9,0.,1], "crystal":[-7.2,0.,1], "pulse":[-9.4,.2,1], "reveal":[-13.9,0.,1], "treasure":[-8.4,0.,1],
	"prism":[-17.,.6,1], "ignite":[-16.7,.5,1], "freeze":[-7.5,.3,1],
	"portal":[-20.,.3,1], "gate":[-19.,.5,1], "prick":[-12.,.4,1], "morning":[-13.5,0.,1],
	"room_1":[-20.,0.,1], "room_2":[-16.6,0.,1], "room_3":[-18.,0.,1], "room_4":[-17.4,0.,1],
	"room_5":[-9.,0.,1], "room_6":[-17.8,0.,1], "room_7":[-11.4,0.,1], "room_8":[-12.6,0.,1], "room_18":[-15.1,0.,1], "room_28":[-17.,0.,1], "room_38":[-14.4,0.,1],
	"room_101":[-16.5,0.,1], "room_102":[-17.1,0.,1], "room_105":[-6.5,0.,1], "room_58":[-16.2,0.,1], "room_48":[-14.6,0.,1], "room_107":[-17.1,0.,1],
	"eclipse":[-9.,0.,1], "second":[-13.4,.2,1], "thaw":[-19.,.2,1], "nova":[-4.8,0.,1], "deny":[-13.,.2,1],
	"trip_good":[-13.3,.2,1], "trip_bad":[-12.7,.2,1], "sober":[-17.7,0.,1], "block":[-1.3,.3,1], "dodge":[-24.,1.,1],
	"kindle":[-17.3,.4,1], "fireball":[-20.,.6,1], "scorch":[-10.4,.6,1], "fizzle":[-18.,.8,1,"scorch"],
	"blow":[-20.,.4,1], "bubble":[-16.6,.6,1], "pop":[-6.7,1.,1],
	"claws":[-11.,.6,1], "smash":[-10.,.4,1], "splash":[-15.5,.6,1],
	"toad_fill":[-13.2,.5,1], "toad_leap":[-11.8,.5,1], "toad_fall":[-14.9,.4,1], "toad_land":[-2.,.5,1], "toad_hop":[-15.2,1.5,1],
	"bat_scream":[-17.2,.4,1], "bat_dive":[-12.8,.5,1], "bat_flap":[-11.1,.6,1],
	"puffer_fill":[-12.2,.4,1], "puffer_burst":[-8.7,.4,1], "puffer_deflate":[-13.6,.6,1],
	"cinder_wind":[-14.5,.4,1], "cinder_lob":[-15.4,.6,1], "cinder_flare":[-12.6,.5,1], "cinder_burst":[-5.8,.7,1], "parry":[-8.1,.3,1],
	"snail_wind":[-11.7,.4,1], "snail_roll":[-7.7,.4,1], "snail_flip":[-4.4,.4,1], "snail_hop":[-14.6,.8,1], "snail_land":[-7.1,.6,1], "hare_hop":[-16.7,1.2,1], "hare_wind":[-15.1,.4,1], "hare_fly":[-10.4,.3,1], "hare_catch":[-3.4,.5,1],
	"kettle_whistle":[-13.4,.3,1], "kettle_steam":[-13.6,.4,1], "kettle_lid":[-7.4,.5,1], "angler_dim":[-10.4,.2,1], "angler_blink":[-7.9,.1,1], "angler_lunge":[-11.3,.4,1], "angler_snap":[-.2,.4,1], "angler_ow":[-9.1,.3,1],
	"kernel":[-8.0,.3,1], "kernel_throw":[-19.3,.6,1], "kernel_land":[-8.0,.6,1], "kernel_heat":[-15.5,.3,1], "corn_pop":[-.5,.4,1], "rock_solid":[-2.1,.5,1], "rock_hollow":[-8.1,.2,1], "rock_break":[-3.9,.3,1], "secret":[-8.9,0.,1], "popcorn":[-2.2,0.,1], "room_9":[-12.0,0.,1],
	"balloon_fill":[-17.0,.3,1], "balloon_squeak":[-12.1,.3,1], "balloon_whiz":[-12.4,.3,1], "balloon_zoom":[-6.5,.3,1], "disco_beat":[-7.0,.3,1], "disco_rise":[-15.9,.3,1], "floss_spin":[-15.8,.3,1], "floss_splat":[-11.0,.3,1], "floss_throw":[-15.3,.3,1], "gummy_bite":[-6.9,.3,1], "gummy_coil":[-16.3,.3,1], "gummy_whip":[-11.4,.3,1], "hat_bang":[-6.7,.3,1], "hat_star":[-17.2,.3,1], "hat_swap":[-16.4,.3,1], "jack_pop":[-8.1,.3,1], "jack_stop":[-5.5,.3,1], "jack_tune":[-12.9,.3,1], "mirror_beam":[-10.2,.3,1], "mirror_hum":[-16.6,.3,1], "nut_drum":[-9.2,.3,1], "nut_shot":[-1.0,.3,1], "plush_growl":[-11.1,.3,1], "plush_hug":[-6.3,.3,1], "pony_gallop":[-5.3,.3,1], "pony_neigh":[-9.0,.3,1],
	"top_land":[-3.5,0.,1], "top_wake":[-6.3,0.,1], "top_step":[-15.7,.8,1], "top_roll":[-14.7,0.,1], "top_crash":[-4.8,.3,1], "top_whistle":[-19.1,.2,1], "top_toss":[-18.1,.4,1], "top_club":[-5.5,.4,1], "top_boom":[-6.6,.4,1], "top_bounce":[-5.3,.4,1], "top_rope":[-15.4,.4,1], "top_open":[-11.0,.2,1], "top_honk":[-10.9,.3,1], "top_car":[-10.3,.5,1], "top_choke":[-7.0,.2,1], "top_roar":[-6.0,0.,1],
	"pup_wake":[-7.9,0.,1], "pup_hands":[-16.9,.4,1], "pup_clap":[-3.8,.4,1], "pup_strum":[-13.0,.2,1], "pup_low":[-10.1,0.,1], "pup_high":[-13.6,0.,1], "pup_pull":[-11.2,.2,1], "pup_door":[-1.7,.3,1], "pup_snap":[-7.4,.2,1], "pup_march":[-6.0,0.,1], "pup_slash":[-8.4,.4,1], "pup_tok":[-1.4,.5,1], "pup_clatter":[-7.5,.3,1], "pup_laugh":[-7.8,0.,1], "pup_house":[-14.2,.3,1], "pup_thump":[-3.3,.2,1], "pup_fall_house":[-12.3,.3,1], "pup_crash":[-0.6,.3,1], "pup_choke":[-7.0,.2,1], "pup_roar":[-4.0,0.,1],
	"shroom_pop":[-12.,.6,4], "shroom_stamp":[-11.5,.3,1], "shroom_burst":[-10.1,.4,1], "mole_dig":[-14.2,.3,1], "mole_lamp":[-8.5,.1,1], "mole_burst":[-8.3,.3,1], "mandrake_breath":[-15.9,.2,1], "mandrake_scream":[-11.5,.2,1], "mandrake_choke":[-8.1,.3,1], "kara_growl":[-12.5,.4,1], "kara_leap":[-15.6,.4,1], "kara_land":[-7.2,.4,1], "kara_pounce":[-10.2,.3,1], "kara_yelp":[-7.1,.4,1], "tal_whisper":[-13.1,.3,1], "tal_step":[-14.3,.5,1], "tal_touch":[-9.7,.3,1], "owl_hoot":[-14.9,.3,1], "owl_feather":[-17.4,.6,1], "owl_turn":[-9.1,.2,1], "owl_seen":[-9.8,.3,1], "hedge_curl":[-10.9,.3,1], "hedge_spin":[-13.8,.2,1], "hedge_prick":[-7.1,.4,1], "mart_jingle":[-15.4,.2,1], "mart_throw":[-13.2,.4,1], "mart_cut":[-6.7,.3,1], "smok_hiss":[-17.3,.3,1], "smok_slide":[-14.4,.3,1], "smok_crush":[-5.5,.3,1], "geode_grow":[-14.2,.2,1], "geode_crack":[-8.0,.3,1], "geode_gather":[-14.6,.1,1], "geode_flash":[-6.9,.2,1],
	"room_201":[-16.0,0.,1], "room_202":[-11.2,0.,1], "room_205":[-17.4,0.,1], "room_207":[-12.4,0.,1],
	"torb_wake":[-10.5,0.0,1], "torb_swing":[-14.0,0.3,1], "torb_slam":[-7.1,0.3,1], "torb_drag":[-13.9,0.3,1], "torb_rattle":[-14.5,0.2,1], "torb_marble":[-10.1,0.4,1], "torb_jump":[-12.5,0.2,1], "torb_spring":[-14.7,0.6,1], "torb_boing":[-8.1,0.6,1], "torb_land":[-5.8,0.2,1], "torb_dark":[-12.8,0.0,1], "torb_reach":[-15.4,0.2,1], "torb_grab":[-6.3,0.3,1], "torb_ow":[-7.4,0.3,1], "torb_blink":[-12.4,0.8,1], "torb_suck":[-12.5,0.0,1], "torb_snap":[-5.2,0.3,1], "torb_spit":[-11.5,0.8,1], "torb_choke":[-9.5,0.2,1], "torb_roar":[-6.1,0.0,1], "room_68":[-15.4,0.,1],
	"marta_wake":[-10.0,0.0,1], "marta_turn":[-15.5,0.3,1], "marta_hum":[-16.5,0.2,1], "marta_sweep":[-15.3,0.5,1], "marta_loop":[-14.8,0.4,1], "marta_pull":[-10.2,0.4,1], "marta_frost":[-16.9,0.3,1], "marta_ice":[-4.9,0.3,1], "marta_spindle":[-8.0,0.8,1], "marta_snap":[-6.8,0.2,1], "marta_breath":[-13.8,0.0,1], "marta_storm":[-9.5,0.0,1], "marta_frozen":[-8.5,0.4,1], "marta_choke":[-8.6,0.2,1], "marta_roar":[-7.7,0.0,1], "room_78":[-16.0,0.,1],
	"baby_fly":[-21.5,.8,1], "baby_hit":[-7.5,.5,1], "phoenix":[-4.9,0.,1], "umbrella":[-7.1,.3,1], "globe":[-10.9,.2,1], "honey":[-13.0,.6,1], "firework":[-2.1,.4,1],
	"kuku_creak":[-17.8,0.,1], "kuku_wake":[-8.7,0.,1], "kuku_cluck":[-11.3,.4,1], "kuku_leap":[-11.8,.4,1], "kuku_peck":[-0.6,.4,1],
	"kuku_stuck":[-11.3,.3,1], "kuku_free":[-8.2,.4,1], "kuku_breath":[-11.4,0.,1], "kuku_ku":[-7.6,.3,1], "kuku_ri":[-7.8,.2,1], "kuku_gu":[-9.2,0.,1],
	"kuku_pop":[-2.5,0.,1], "kuku_pluck":[-15.3,.3,1], "kuku_dart":[-10.8,.8,1], "kuku_vane":[-13.8,0.,1], "kuku_swing":[-11.7,.3,1], "kuku_roar":[-8.,0.,1],
	"bab_land":[-4.8,0.,1], "bab_wake":[-5.2,0.,1], "bab_hup":[-10.7,.5,1], "bab_stomp":[-6.0,.4,1], "bab_toll":[-11.8,.2,1], "bab_ding":[-9.3,.15,1],
	"bab_dong":[-2.6,0.,1], "bab_leap":[-11.6,.4,1], "bab_slam":[-2.2,.3,1], "bab_bounce":[-5.9,.3,1], "bab_scrape":[-13.3,.4,1], "bab_run":[-5.8,.3,1],
	"bab_brake":[-11.2,.4,1], "bab_scoop":[-12.3,.5,1], "bab_roll":[-9.3,.6,1], "bab_melt":[-11.1,.5,1], "bab_puff":[-4.5,.5,1], "bab_roar":[-1.3,0.,1],
	"lam_rise":[-15.7,0.,1], "lam_wake":[-7.1,0.,1], "lam_hiss":[-15.6,.4,1], "lam_tick":[-4.9,.2,1], "lam_snap":[-0.3,.5,1], "lam_drink":[-10.4,0.,1], "lam_choke":[-12.0,.2,1],
	"lam_gurgle":[-11.4,.3,1], "lam_spit":[-12.9,.6,1], "lam_scorch":[-10.2,.5,1], "lam_tail":[-11.6,.2,1], "lam_sweep":[-11.0,.3,1], "lam_pop":[-3.2,0.,1], "lam_roar":[-6.4,0.,1],
	"comet":[-6.4,.6,1], "impact":[-11.,.8,1,"comet"], "bite":[-3.3,.4,1],
	"blade_wake":[-15.9,.3,1], "blade_aim":[-13.5,.2,1], "blade_fly":[-14.,.4,1], "blade_bed":[-10.9,.3,1],
	"fire_hiss":[-20.7,.4,1], "fire_burst":[-7.2,.5,1], "eye_wake":[-14.9,.4,1], "eye_stare":[-12.2,0.,1], "eye_shut":[-14.1,.3,1],
	"creeper_rise":[-14.6,.4,1], "creeper_slam":[-4.9,.4,1], "creeper_sweep":[-16.5,.4,1], "creeper_sink":[-16.8,.4,1],
	"thorns_stir":[-14.9,.5,1], "thorns_up":[-13.,.7,1], "thorns_down":[-21.2,.5,1],
	"step_marble":[-14.2,.7,4], "step_wood":[-15.9,.7,4], "step_wet":[-14.6,.7,4], "step_soft":[-13.,.7,4], "step_snow":[-20.9,.7,4], "step_crisp":[-15.,.7,4], "step_earth":[-20.5,.7,4], "step_glass":[-18.,.7,4],
	"moon_out":[-18.2,.5,1], "bell_out":[-15.0,.5,1], "bell_ring":[-5.9,.4,1], "bell_echo":[-11.2,.3,1], "corn_shot":[-6.2,.6,1],
	"mic_beat":[-14.6,0.,1], "mic_clap":[-20.2,0.,1], "mic_note":[-15.6,.6,1], "mic_loud":[-9.7,0.,1], "yoyo_out":[-16.3,.5,1], "yoyo_spin":[-17.9,.6,1], "yoyo_home":[-14.4,.5,1],
	"honour":[-14.1,0.,1], "unlock":[-6.9,0.,1],
	"room_19":[-13.3,0.,1], "room_29":[-16.9,0.,1], "room_39":[-16.4,0.,1], "room_49":[-12.0,0.,1], "room_59":[-16.8,0.,1], "room_69":[-17.4,0.,1],
	"slot_pull":[-8.7,.2,1], "slot_tick":[-13.9,.6,1], "slot_stop":[-9.7,.3,1], "slot_miss":[-17.3,.2,1], "slot_win":[-10.7,.2,1], "slot_bite":[-2.7,.3,1], "slot_broke":[-10.8,.2,1],
	"penko_wake":[-7.1,0.,1], "penko_roar":[-5.6,0.,1], "penko_grunt":[-6.1,.6,1], "penko_ow":[-4.2,.5,1], "penko_choke":[-9.0,.2,1], "penko_tear":[-15.1,.4,1], "penko_roll":[-9.9,.4,1], "penko_sale":[-11.9,0.,1], "penko_swap":[-7.0,.2,1],
	"penko_crash":[-3.4,.3,1], "penko_crank":[-9.2,.2,1], "penko_drawer":[-5.1,.2,1], "penko_throw":[-13.1,.6,1], "penko_whizz":[-14.7,.8,1], "penko_inhale":[-15.8,0.,1], "penko_blow":[-11.9,.2,1], "penko_fan":[-14.4,0.,1], "penko_cough":[-5.1,.4,1], "room_16":[-9.8,0.,1],
	"stars_go":[-13.0,.2,1], "mirror_take":[-11.4,.2,1], "spring_drink":[-9.6,.2,1], "dragon_wake":[-6.4,.2,1], "dragon_snore":[-14.7,.3,1], "dragon_fire":[-6.2,.2,1], "step_coins":[-14.7,.7,4],
	"helmet":[-7.7,.2,1], "unwrap":[-7.5,.2,1], "dart":[-10.4,.6,1], "jackpot":[-14.5,.3,1], "coin_cat":[-15.5,.4,1], "knock_out":[-3.9,.4,1], "snuff":[-15.1,.3,1], "domino":[-7.8,.3,1],
	"pillow":[-7.9,.4,1], "mirror_back":[-13.5,.3,1], "moon_block":[-6.8,.2,1], "moon_back":[-19.9,.2,1], "hug":[-10.8,.2,1], "gong":[-8.0,.2,1], "snap":[-4.,.3,1], "skate":[-14.6,.4,1],
	"drum":[-6.7,.3,1], "dice":[-7.9,.4,1], "garlic":[-12.1,.3,1], "cuckoo":[-13.8,.2,1], "train":[-11.9,.2,1], "solar":[-20.2,.2,1],
	"rave":[-16.7,0.,1], "zap":[-5.5,.6,1],
	"choose":[-9.9,.4,1], "begin":[-8.3,0.,1],
	"browse":[-13.,.3,3], "buy":[-9.,.2,1],
	"pause":[-20.6,0.,1], "resume":[-21.7,0.,1], "hover":[-19.,.5,1], "press":[-13.3,.3,1]}
# What the last dimension sounds like. These files lie next to its pictures, and in a browser they come along with them.
const LAST := {
	"saucer_catch":[-9.8,0.2,1], "saucer_lift":[-14.2,0.2,1], "saucer_light":[-17.2,0.2,1],
	"astro_crouch":[-13.3,0.2,1], "astro_hop":[-13.1,0.4,1], "astro_land":[-6.0,0.4,1],
	"rocket_back":[-10.1,0.3,1], "rocket_count_1":[-16.5,0.0,1], "rocket_count_2":[-16.9,0.0,1], "rocket_count_3":[-17.0,0.0,1], "rocket_go":[-5.9,0.3,1],
	"comet_off":[-13.6,0.2,1], "comet_pass":[-9.8,0.4,1],
	"ringo_slide":[-14.1,0.2,1], "ringo_spin":[-13.0,0.2,1],
	"glorp_bite":[-5.2,0.2,1], "glorp_bubble":[-13.6,0.2,1], "glorp_dive":[-10.3,0.2,1], "glorp_spit":[-9.6,0.6,1], "glorp_splat":[-6.4,0.6,1],
	"star_burn":[-8.1,0.4,1], "star_lie":[-9.8,0.2,1], "star_spin":[-13.2,0.2,1],
	"nothing_gulp":[-8.9,0.2,1], "nothing_inhale":[-10.2,0.2,1], "nothing_junk":[-11.8,0.6,1],
	"robot_left":[-17.1,0.0,1], "robot_middle":[-17.5,0.0,1], "robot_on":[-10.8,0.2,1], "robot_right":[-18.3,0.0,1], "robot_shot":[-7.2,0.4,1],
	"sputnik_beep":[-17.8,0.0,1], "sputnik_boom":[-3.9,0.2,1], "sputnik_lap":[-14.5,0.2,1], "sputnik_mine":[-9.3,0.5,4], "sputnik_tick":[-15.0,0.0,1],
	"bsun_back":[-6.3,0.4,1], "bsun_beat":[-3.8,0.2,3], "bsun_breath":[-11.2,0.2,1], "bsun_burst":[-2.9,0.2,1], "bsun_catch":[-7.5,0.4,1], "bsun_choke":[-5.9,0.2,1], "bsun_glare":[-7.2,0.2,1], "bsun_heat":[-11.6,0.2,1], "bsun_moon":[-15.6,0.2,1], "bsun_nova":[-3.1,0.2,1], "bsun_out":[-11.4,0.2,1], "bsun_pulse":[-7.9,0.2,1], "bsun_rays":[-11.0,0.2,1], "bsun_roar":[-2.9,0.2,1], "bsun_spots":[-12.2,0.2,1], "bsun_stick":[-1.9,0.5,3], "bsun_twin":[-10.7,0.2,1], "bsun_up":[-6.6,0.2,1], "bsun_wake":[-3.7,0.0,1], "bsun_whistle":[-15.2,0.5,3],
	"room_301":[-14.2,0.0,1], "room_302":[-15.4,0.0,1], "room_305":[-14.0,0.0,1], "room_307":[-14.5,0.0,1], "room_88":[-11.2,0.0,1]}
const Items := preload("res://items.gd")
const ALWAYS := ["pause","resume","hover","press","deny","choose","begin","honour","unlock"]   # these play while the game stands still
const FLOORS := {6:"step_wood",7:"step_wet",9:"step_soft",28:"step_snow",101:"step_crisp",102:"step_wood",105:"step_wood",48:"step_soft",58:"step_wood",
	201:"step_earth",202:"step_wood",205:"step_soft",207:"step_glass",68:"step_wood",78:"step_snow",
	19:"step_glass",29:"step_soft",49:"step_coins",59:"step_wet"}   # every other room is paved with stone
const STRIDE := .72
const RUN := 1.1                                     # coins you take this close together climb
const GAP := .05                                     # the same sound twice within this time is one sound
const HEAP := 1.6                                    # and a heap of coins rings no longer than this

var players := {}
var wander := {}        # how far the pitch of each may wander
var latest := {}        # the version that played last, so it is not the next one again
var rest := {}          # seconds until a sound may play again
var waiting: Array[Dictionary] = []
var streak := 0
var since_coin := 9.
var next_coin := 0.
var stride := 0.
var rng := RandomNumberGenerator.new()   # its own dice, so a sound never changes what happens in the game

func _init() -> void:
	name = "Foley"
	rng.randomize()
	learn(SOUNDS,"res://art/foley/")

func learn(sounds: Dictionary, folder: String) -> void:
	for sound in sounds:
		var entry: Array = sounds[sound]
		var file: String = entry[3] if entry.size() > 3 else sound
		wander[sound] = entry[1]
		players[sound] = []
		for i in entry[2]:
			var player := AudioStreamPlayer.new()
			player.name = "%s %d" % [sound,i+1]
			player.stream = load(folder+"%s.wav" % (file if entry[2] == 1 else "%s_%d" % [file,i+1]))
			player.volume_db = entry[0]
			player.max_polyphony = 3
			if sound in ALWAYS:
				player.process_mode = Node.PROCESS_MODE_ALWAYS
			players[sound].append(player)
			add_child(player)

# Whether there is such a sound. The ones of the last dimension are fetched as soon as somebody asks for one of them.
func knows(sound: String) -> bool:
	if not players.has(sound) and LAST.has(sound):
		learn(LAST,"res://art/sky/foley/")
	return players.has(sound)

func play(sound: String, pitch := 1., wait := 0., version := -1) -> void:
	knows(sound)
	if wait > 0.:
		waiting.append({"sound":sound,"pitch":pitch,"left":wait,"version":version})
		return
	if version < 0:
		# While the game stands still nobody counts down, and a menu may click as fast as you do.
		if rest.get(sound,0.) > 0. and not (sound in ALWAYS and is_inside_tree() and get_tree().paused):
			return
		rest[sound] = GAP
		version = rng.randi_range(0,players[sound].size()-1)
		if version == latest.get(sound,-1):
			version = (version+1)%players[sound].size()
	latest[sound] = version
	var player: AudioStreamPlayer = players[sound][version]
	var wide: float = wander[sound]
	player.pitch_scale = pitch*pow(2.,rng.randf_range(-wide,wide)/12.)
	player.play()
	heard.emit(sound)

func playing(sound: String) -> bool:
	return knows(sound) and players[sound].any(func(player: AudioStreamPlayer) -> bool: return player.playing)

# Its reason is gone, so it stops.
func hush(sounds: Array) -> void:
	for sound in sounds:
		for player in players.get(sound,[]):
			player.stop()
	waiting = waiting.filter(func(cue: Dictionary) -> bool: return not cue.sound in sounds)

func advance(dt: float) -> void:
	since_coin += dt
	next_coin = maxf(0.,next_coin-dt)
	for sound in rest:
		rest[sound] = maxf(0.,rest[sound]-dt)
	for cue in waiting.duplicate():
		cue.left -= dt
		if cue.left <= 0.:
			waiting.erase(cue)
			play(cue.sound,cue.pitch,0.,cue.version)

# Whatever you pick up, by number (items.gd).
func take(kind: int, wait := 0.) -> void:
	if kind == Items.COIN:
		coin()
	else:
		play({Items.HEART:"heart",Items.FLARE:"flare",Items.SHIELD:"shield",Items.PILL:"pill",Items.KERNEL:"kernel"}.get(kind,"treasure"),1.,wait)

# Several coins at once fall into your hand one after another, each a little higher than the last, and never in step.
func coin() -> void:
	streak = streak+1 if since_coin < RUN else 0
	since_coin = 0.
	if next_coin > HEAP:
		return
	play("coin",1.,next_coin,mini(streak,4))
	next_coin += rng.randf_range(.078,.130)

func walk(distance: float, room: int) -> void:
	stride += distance
	if stride >= STRIDE:
		stride = fmod(stride,STRIDE)
		play(FLOORS.get(room,"step_marble"))

# The first step after a stop comes early.
func stand() -> void:
	stride = STRIDE*.6

# Through the light, and a moment later the room says who it is: lower in its dark look, higher in its third. A room you know keeps quiet.
func arrive(place: int, known: bool, fresh: bool) -> void:
	stand()
	if fresh:
		play("morning")
		return
	play("gate")
	if not known:
		# Every boss lives in a place of his own, and so does every secret.
		if knows("room_%d" % place):
			play("room_%d" % place,1.,.26)
		else:
			play("room_%d" % (place-place%100+place%10),[1.,.749,1.122][place%100/10%3],.26)
