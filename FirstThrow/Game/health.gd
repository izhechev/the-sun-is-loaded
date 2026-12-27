extends RefCounted

signal changed(player: int, jelly: int)
signal entered(fresh_run: bool)

const DURATION := 120.
const MIN_COMBAT := 5.
const FORGE := 5
const SHOP := 6
const TEMPLE := 7
const ECLIPSE := 8
const PLAYER_MAX := 3
const JELLY_MAX := 5
const BOSS_MAX := 30
const EMPTY_SECONDS := 1.25
const BOSS_SECONDS := 3.6
const KILL_XP := 10
# Where the portals of each room lead. The first one is the way back.
const WAYS := {1:[2,3,4],2:[1,FORGE,SHOP],3:[1],4:[1],FORGE:[2,TEMPLE],SHOP:[2],TEMPLE:[FORGE,ECLIPSE],ECLIPSE:[1]}

# Who you can meet. A fight has one monster or two; they stand on the left and on the right.
enum { NOBODY, JELLY, MOTH, CRAB, SQUID, UMBRA }
const POOL := [[JELLY,NOBODY],[MOTH,NOBODY],[CRAB,NOBODY],[SQUID,NOBODY],
	[JELLY,JELLY],[CRAB,SQUID],[JELLY,MOTH],[JELLY,SQUID],[CRAB,JELLY],[CRAB,MOTH],[MOTH,SQUID]]
const LONE := 4                      # the first four fights have one monster
const ARENAS := [1,2,FORGE,TEMPLE]   # the rooms that draw a fight from the pool
# Who lives where, by number in the pool, and how often you find it there. What is not listed never happens:
# the crab and the squid stay by the water, the moth goes to flowers, lanterns and fire. A jelly turns into whatever its room is made of.
const HOMES := {
	1: {0:1,1:1},
	2: {0:2,1:2,2:1,3:3,4:3,5:1,6:3,7:4,8:1,9:1,10:4},
	FORGE: {0:2,1:3,4:2,6:3},
	TEMPLE: {0:1,2:5,3:3,5:6,7:2,8:5}}
const CLASSIC := [0,4,1,5]           # what stood in them before there was a pool
static var rigged: Array = []        # the tests put four fights here to get the same ones every time
var fights: Array = []
var day := 1

var player := PLAYER_MAX
var jelly := 0       # hearts of the first monster in this room
var twin := 0        # and of the second
var level := 1
const FLARE := 2
const SHIELD := 3
const PILL := 4
enum Power { NONE, ECLIPSE, NOVA, TRIPLE }
var power := Power.NONE
var spent := false
var freeze := 0.
var blast := 0.

func power_text() -> String:
	match power:
		Power.TRIPLE:
			return "Triple Sun  ·  Passive"
		Power.ECLIPSE:
			if freeze > 0.:
				return "Frozen  ·  %ds" % ceili(freeze)
			return "Eclipse  ·  Used" if spent else "R   Solar Eclipse\nFreeze for 3s"
		Power.NOVA:
			return "Supernova  ·  Used" if spent else "R   Supernova\n2 damage to all"
	return ""

func activate() -> bool:
	if depleted() or spent or power not in [Power.ECLIPSE,Power.NOVA]:
		return false
	spent = true
	if power == Power.ECLIPSE:
		freeze = 3.
	else:
		blast = .55
	return true

const NAMES := ["LSD","Shrooms","Ketamine","Cocaine","Pink cocaine","Weed"]
const FEEL := ["Color shift","Moving patterns","Double vision","Racing pulse","Unstable mix","Green haze"]
var substance := randi_range(0,NAMES.size()-1)
var pocket := -1
var active_effect := -1
var mix_seed := 0.
var prize := randi_range(FLARE,PILL)
var bonus := 0
var trip_seconds := 0.
var effect_age := 0.
var combat_time := 0.
var clear_met := false
var good := false
var claimed := 0
var coins := 0
var xp := 0
var portal_open := false
var _empty_left := 0.
var _waiting_for_catch := false
var _rooms: Array[Vector2i] = []

func _init() -> void:
	roll()
	fill()
	jelly = _rooms[0].x
	twin = _rooms[0].y

static func full(who: int) -> int:
	return 0 if who == NOBODY else (BOSS_MAX if who == UMBRA else JELLY_MAX)

func cast_in(room: int) -> Array:
	if room == ECLIPSE:
		return [UMBRA,NOBODY]
	var place := ARENAS.find(room)
	return [NOBODY,NOBODY] if place < 0 else POOL[fights[place]]

# Every morning draws four fights. The first is a single monster, and not the one you started with last time.
# After it come one more single and two pairs, in any order, and never the same fight twice.
func roll() -> void:
	if not rigged.is_empty():
		fights = rigged.duplicate()
		return
	var hand := {1:draw(1,false,fights.slice(0,1))}
	var quiet: int = [2,FORGE,TEMPLE].pick_random()
	for room in [FORGE,TEMPLE,2]:
		hand[room] = draw(room,room != quiet,hand.values())
	fights = ARENAS.map(func(room: int) -> int: return hand[room])

# One fight that belongs in this room.
func draw(room: int, pair: bool, taken: Array) -> int:
	var hat := []
	for fight in HOMES[room]:
		if (fight >= LONE) == pair and fight not in taken:
			for i in HOMES[room][fight]:
				hat.append(fight)
	return hat.pick_random()

# Put everybody back on their feet.
func fill() -> void:
	_rooms.clear()
	for room in range(1,ECLIPSE+1):
		var cast := cast_in(room)
		_rooms.append(Vector2i(full(cast[0]),full(cast[1])))

# Start over with a chosen set of fights.
func deal(hand: Array) -> void:
	fights = hand.duplicate()
	fill()
	_arrive(1,true)

func depleted() -> bool:
	return player == 0 or (jelly == 0 and twin == 0)

func time_until_refill(flight_left: float) -> float:
	return maxf(_empty_left, flight_left if _waiting_for_catch else 0.)

func hit_player() -> void:
	if depleted():
		return
	player -= 1
	_after_hit()

func hit_jelly(second := false, returning := false, nova := false) -> void:
	wound(2 if nova or (returning and bonus == FLARE) else 1,second)

func wound(damage: int, second := false) -> void:
	if depleted() or (twin if second else jelly) == 0:
		return
	if second:
		twin = maxi(0,twin-damage)
	else:
		jelly = maxi(0,jelly-damage)
	if (twin if second else jelly) == 0:
		xp += KILL_XP*(5 if level == ECLIPSE else 1)
		if active_effect >= 0 and depleted():
			if combat_time >= MIN_COMBAT:
				clear_met = true
				if trip_seconds <= 0.:
					active_effect = -1
	_after_hit()

func take(kind: int) -> bool:
	if kind < FLARE:
		return collect(kind == 1)
	if kind == PILL:
		if player == 0 or pocket != -1:
			return false
		pocket = substance
		return true
	if player == 0 or bonus != 0:
		return false
	bonus = kind
	return true

func use_pill() -> bool:
	if pocket < 0 or player == 0 or active_effect >= 0:
		return false
	active_effect = pocket
	pocket = -1
	mix_seed = randf()
	good = randf() < .5
	trip_seconds = DURATION
	clear_met = false
	combat_time = 0.
	effect_age = 0.
	return true

func speed() -> float:
	if active_effect < 0:
		return 1.
	return 1.35 if good else .7

func tick_bonus(dt: float, fighting := false) -> bool:
	if active_effect < 0:
		return false
	var old := ceili(trip_seconds)
	var before := floori(combat_time)
	effect_age += dt
	if fighting and not depleted() and not clear_met:
		combat_time = minf(MIN_COMBAT,combat_time+dt)
		if MIN_COMBAT-combat_time < .00001:
			combat_time = MIN_COMBAT
	trip_seconds = maxf(0.,trip_seconds-dt)
	if trip_seconds < .00001:
		trip_seconds = 0.
		if clear_met:
			active_effect = -1
	return old != ceili(trip_seconds) or before != floori(combat_time)

func bonus_text() -> String:
	var lines := PackedStringArray()
	if bonus == FLARE:
		lines.append("Twinflare\n2 on return")
	if bonus == SHIELD:
		lines.append("Shield  ·  1 hit")
	if active_effect >= 0:
		var effect := "Good trip  +35%" if good else "Bad trip  −30%"
		var seconds := ceili(trip_seconds)
		var time := "%d:%02d" % [floori(seconds/60.),seconds%60] if seconds else "Overtime"
		lines.append("%s   %s\n%s\n%s" % [NAMES[active_effect],time,FEEL[active_effect],effect])
		if not clear_met:
			lines.append("Win this fight" if combat_time >= MIN_COMBAT else "Fight %d/5s + win" % floori(combat_time))
	if pocket >= 0:
		lines.append(("Held  ·  " if active_effect >= 0 else "Q  ·  ")+NAMES[pocket])
	return "\n".join(lines)

func collect(heart: bool) -> bool:
	if player == 0 or (heart and player == PLAYER_MAX):
		return false
	if heart:
		player += 1
	else:
		coins += 1
	return true

func _after_hit() -> void:
	if depleted():
		_empty_left = BOSS_SECONDS if level == ECLIPSE and player > 0 else EMPTY_SECONDS
		_waiting_for_catch = true
	changed.emit(player, jelly)

func advance(dt: float, sun_away: bool) -> void:
	if not depleted() or portal_open:
		return
	_waiting_for_catch = _waiting_for_catch and sun_away
	_empty_left = maxf(0., _empty_left - dt)
	if _empty_left > 0. or _waiting_for_catch:
		return
	if player > 0:
		portal_open = true
		return
	player = PLAYER_MAX
	day = 1
	clear_met = false
	effect_age = 0.
	pocket = -1
	active_effect = -1
	power = Power.NONE
	bonus = 0
	trip_seconds = 0.
	coins = 0
	xp = 0
	new_morning()

# Umbra is gone and the sun is up. You keep what you carry; every room starts over.
func sunrise() -> void:
	day += 1
	new_morning()

func new_morning() -> void:
	claimed = 0
	spent = false
	prize = randi_range(FLARE,PILL)
	substance = randi_range(0,NAMES.size()-1)
	roll()
	fill()
	_arrive(1,true)

func map_flags() -> int:
	var flags := claimed
	for i in [0,1,FORGE-1,TEMPLE-1,ECLIPSE-1]:
		var pair: Vector2i = Vector2i(jelly,twin) if level == i+1 else _rooms[i]
		if pair == Vector2i.ZERO:
			flags |= 1<<i
	return flags

func rewarded() -> bool:
	return (claimed & (1<<(level-1))) != 0

func claim() -> bool:
	if level not in [3,4] or rewarded():
		return false
	claimed |= 1<<(level-1)
	if level == 3:
		# On a later day the chest never holds the power you already have.
		var old := power
		while power == old:
			power = randi_range(Power.ECLIPSE,Power.TRIPLE) as Power
	if level == 4:
		xp += 20
	return true

func enter_portal(destination := 0) -> void:
	var ways: Array = WAYS[level]
	if destination == 0:
		destination = ways[0]
	if destination not in ways:
		return
	# In the middle of a fight only the way back is open, and Umbra's door is shut.
	if not portal_open and (depleted() or level not in [2,FORGE,TEMPLE] or destination != ways[0]):
		return
	if level == ECLIPSE:
		sunrise()
		return
	if destination == 4 and (claimed & 8) == 0:
		if player <= 1:
			return
		player -= 1
	_rooms[level-1] = Vector2i(jelly,twin)
	_arrive(destination,false)

func _arrive(destination: int, fresh_run: bool) -> void:
	freeze = 0.
	blast = 0.
	combat_time = 0.
	level = destination
	jelly = _rooms[level-1].x
	twin = _rooms[level-1].y
	portal_open = depleted()
	entered.emit(fresh_run)
	changed.emit(player, jelly)
