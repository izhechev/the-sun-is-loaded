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
const Seed := preload("res://seed.gd")

# Who you can meet. A fight has one monster or two; they stand on the left and on the right.
enum { NOBODY, JELLY, MOTH, CRAB, SQUID, UMBRA }
const POOL := [[JELLY,NOBODY],[MOTH,NOBODY],[CRAB,NOBODY],[SQUID,NOBODY],
	[JELLY,JELLY],[CRAB,SQUID],[JELLY,MOTH],[JELLY,SQUID],[CRAB,JELLY],[CRAB,MOTH],[MOTH,SQUID]]
const LONE := 4                      # the first four fights have one monster
const ARENAS := [1,2,FORGE,TEMPLE]   # the rooms you fight in
const SIDES := [3,4,SHOP]            # what hangs on them: the chest, the cursed room and the shop
const LOOKS := {1:3,2:3,FORGE:3,TEMPLE:3}   # in how many ways each of them can look
const RIGGED := 2                    # so many rooms of a floor hold a trap. Never the first one, the chest, the shop or the boss
# Who lives where, by number in the pool, and how often you find it there. What is not listed never happens:
# the crab and the squid stay by the water, the moth goes to flowers, lanterns and fire. A jelly turns into whatever its room is made of.
const HOMES := {
	1: {0:1,1:1,4:2,6:3},
	2: {0:2,1:2,2:1,3:3,4:3,5:1,6:3,7:4,8:1,9:1,10:4},
	FORGE: {0:2,1:3,4:2,6:3},
	TEMPLE: {0:1,2:5,3:3,5:6,7:2,8:5}}
# The floor every run had before floors were random. Saved runs from then still use it.
const CLASSIC := {"order":[1,2,FORGE,TEMPLE],"doors":{3:1,4:1,SHOP:2},"looks":{1:0,2:0,FORGE:0,TEMPLE:0},"fights":[0,4,1,5]}
const MEMORY := "user://last_floor.json"
static var rigged := {}              # the tests put a floor here to get the same one every time
var seed_text := ""
var order: Array = []                # the four fight rooms, in the order you meet them; after them comes the boss
var doors := {}                      # which fight room the chest, the cursed room and the shop hang on
var looks := {}                      # how each fight room looks today
var fights: Array = []               # who waits in them, in the order of ARENAS
var traps: Array = []                # the rooms that hold a trap
var day := 1
var _tomorrow := {}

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
const GIFTS := [Power.ECLIPSE,Power.NOVA,Power.TRIPLE]
var gifts: Array = []                # what the chest holds. You get the first one that you don't have yet
var substance := 0                   # which pill lies on this floor
var pocket := -1
var active_effect := -1
var mix_seed := 0.
var prize := FLARE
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
	new_seed()
	level = order[0]
	jelly = _rooms[level-1].x
	twin = _rooms[level-1].y

static func full(who: int) -> int:
	return 0 if who == NOBODY else (BOSS_MAX if who == UMBRA else JELLY_MAX)

func cast_in(room: int) -> Array:
	if room == ECLIPSE:
		return [UMBRA,NOBODY]
	var place := ARENAS.find(room)
	return [NOBODY,NOBODY] if place < 0 else POOL[fights[place]]

# --- The floor ---

# A room and its look in one number: 2 is Moon Court, 12 the same court in its second look, 22 in its third.
func place(room := level) -> int:
	return room+10*int(looks.get(room,0))

# Where you came from. The first room of a floor has nothing behind it.
func back(room := level) -> int:
	if room in SIDES:
		return doors[room]
	var at := order.find(room)
	return order[at-1] if at > 0 else 0

func onward(room := level) -> int:
	if room == ECLIPSE:
		return tomorrow().order[0]
	var at := order.find(room)
	if at < 0:
		return 0
	return order[at+1] if at+1 < order.size() else ECLIPSE

func side_doors(room := level) -> Array:
	return SIDES.filter(func(side: int) -> bool: return doors[side] == room)

# Every door out of a room. The first one is the way back, or on if there is no way back.
func ways(room := level) -> Array:
	return ([back(room),onward(room)]+side_doors(room)).filter(func(to: int) -> bool: return to > 0)

# A new run. It throws seeds away until one builds a floor that shares nothing with the last you saw:
# no room in the same place or in the same look, and another first monster. A seed you typed in is taken as it is.
func new_seed(wish := "") -> void:
	var before := recall() if order.is_empty() else today()
	var plan := {}
	for i in 900:
		seed_text = wish if wish else Seed.fresh()
		plan = lay_out(seed_text,1)
		if wish or not rigged.is_empty() or unlike(plan,before):
			break
	settle(plan)

# What the seed deals for one day. A second day never repeats the first either.
static func lay_out(text: String, morning: int, before := {}) -> Dictionary:
	if not rigged.is_empty():
		return rigged.duplicate(true)
	var dice := Seed.dice(text,morning)
	var plan := {}
	for i in 900:
		plan = one_floor(dice)
		if unlike(plan,before):
			break
	return plan

# The website draws the map of any seed with a copy of this in docs/site.js. Change both together.
static func one_floor(dice: RandomNumberGenerator) -> Dictionary:
	var path := Seed.shuffle(dice,ARENAS)
	# The first room has space for two doors at its sides, the others for one. The shop waits until you have earned something.
	var hooks := {SHOP:Seed.pick(dice,path.slice(1))}
	var free: Array = Seed.shuffle(dice,([path[0]]+path).filter(func(room: int) -> bool: return room != hooks[SHOP]))
	hooks[3] = free[0]
	hooks[4] = free[1]
	var faces := {}
	for room in ARENAS:
		faces[room] = dice.randi_range(0,LOOKS[room]-1)
	# The first fight is a single monster. After it come one more single and two pairs, in any order, and never the same fight twice.
	var hand := {path[0]:draw(dice,path[0],false,[])}
	var quiet: int = Seed.pick(dice,path.slice(1))
	for room in [1,FORGE,TEMPLE,2]:
		if room != path[0]:
			hand[room] = draw(dice,room,room != quiet,hand.values())
	return {"order":path,"doors":hooks,"looks":faces,"fights":ARENAS.map(func(room: int) -> int: return hand[room]),
		"prize":dice.randi_range(FLARE,PILL),"pill":dice.randi_range(0,NAMES.size()-1),"gifts":Seed.shuffle(dice,GIFTS),
		"traps":Seed.shuffle(dice,path.slice(1)+[4]).slice(0,RIGGED)}

# One fight that belongs in this room.
static func draw(dice: RandomNumberGenerator, room: int, pair: bool, taken: Array) -> int:
	var hat := []
	for fight in HOMES[room]:
		if (fight >= LONE) == pair and fight not in taken:
			for i in HOMES[room][fight]:
				hat.append(fight)
	return Seed.pick(dice,hat)

static func unlike(plan: Dictionary, before: Dictionary) -> bool:
	if before.is_empty():
		return true
	for i in ARENAS.size():
		var room: int = ARENAS[i]
		if plan.order[i] == before.order[i] or LOOKS[room] > 1 and plan.looks[room] == before.looks[room]:
			return false
	return opener(plan) != opener(before)

static func opener(plan: Dictionary) -> int:
	return plan.fights[ARENAS.find(plan.order[0])]

func settle(plan: Dictionary) -> void:
	order = plan.order
	doors = plan.doors
	looks = plan.looks
	fights = plan.fights
	traps = plan.get("traps",[])
	prize = plan.get("prize",randi_range(FLARE,PILL))
	substance = plan.get("pill",randi_range(0,NAMES.size()-1))
	gifts = plan.get("gifts",[])
	if gifts.is_empty():
		gifts = GIFTS.duplicate()
		gifts.shuffle()
	_tomorrow = {}
	fill()

func today() -> Dictionary:
	return {"order":order,"doors":doors,"looks":looks,"fights":fights}

# The boss's portal already shows where the next day begins.
func tomorrow() -> Dictionary:
	if _tomorrow.is_empty():
		if seed_text.is_empty():
			seed_text = Seed.fresh()
		_tomorrow = lay_out(seed_text,day+1,today())
	return _tomorrow

# The last floor is written down, so even a game you start tomorrow begins somewhere else.
func remember() -> void:
	if not rigged.is_empty():
		return
	var note := FileAccess.open(MEMORY,FileAccess.WRITE)
	if note:
		note.store_string(JSON.stringify([order,ARENAS.map(func(room: int) -> int: return looks[room]),fights]))

static func recall() -> Dictionary:
	if not FileAccess.file_exists(MEMORY):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(MEMORY)) != OK or not json.data is Array or json.data.size() != 3:
		return {}
	var lists: Array = json.data.map(numbers)
	if lists.any(func(list: Array) -> bool: return list.size() != ARENAS.size()) or not ARENAS.has(lists[0][0]):
		return {}
	var faces := {}
	for i in ARENAS.size():
		faces[ARENAS[i]] = lists[1][i]
	return {"order":lists[0],"looks":faces,"fights":lists[2]}

# JSON only knows fractions. A list that holds anything but whole numbers comes back empty.
static func numbers(list: Variant) -> Array:
	var whole := []
	if list is Array:
		for item in list:
			if not (item is float or item is int) or item != floor(item):
				return []
			whole.append(int(item))
	return whole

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
	_arrive(order[0],true)

# The old floor with four chosen fights, for the tests.
static func rig(hand: Array) -> void:
	rigged = CLASSIC.duplicate(true)
	rigged.fights = hand.duplicate()

func depleted() -> bool:
	return player == 0 or (jelly == 0 and twin == 0)

# A trap works until its room is cleared, and in the cursed room until you have the crystal.
func trapped(room := level) -> bool:
	if room not in traps:
		return false
	return claimed&8 == 0 if room == 4 else not (depleted() if room == level else _rooms[room-1] == Vector2i.ZERO)

func time_until_refill(flight_left: float) -> float:
	return maxf(_empty_left, flight_left if _waiting_for_catch else 0.)

func hit_player() -> void:
	if depleted():
		return
	player -= 1
	_after_hit()

# The cursed room never takes your last heart, not at its door and not with its thorns.
func prick() -> bool:
	if player <= 1:
		return false
	player -= 1
	changed.emit(player,jelly)
	return true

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
	start_over()

# From nothing: after a fall, or because you asked for a new run.
func start_over(wish := "") -> void:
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
	new_seed(wish)
	new_morning()

# Umbra is gone and the sun is up. You keep what you carry, and the rooms are dealt again.
func sunrise() -> void:
	var plan := tomorrow()
	day += 1
	settle(plan)
	new_morning()

func new_morning() -> void:
	claimed = 0
	spent = false
	_arrive(order[0],true)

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
		power = gifts.filter(func(gift: int) -> bool: return gift != power)[0] as Power
	if level == 4:
		xp += 20
	return true

func enter_portal(destination := 0) -> void:
	var out := ways()
	if destination == 0:
		destination = out[0]
	if destination not in out:
		return
	# In the middle of a fight only the way back is open, and Umbra's door is shut.
	if not portal_open and (depleted() or level not in ARENAS or destination != back()):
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
