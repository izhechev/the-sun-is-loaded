extends RefCounted

signal changed(player: int, jelly: int)
signal entered(fresh_run: bool)

const FORGE := 5
const PLAYER_MAX := 3
const JELLY_MAX := 5
const EMPTY_SECONDS := 1.25
const KILL_XP := 10

var player := PLAYER_MAX
var jelly := JELLY_MAX
var twin := 0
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

const NAMES := ["LSD","Shrooms","Ketamine","Cocaine","Pink cocaine"]
const FEEL := ["Color shift","Moving patterns","Double vision","Racing pulse","Unstable mix"]
var substance := randi_range(0,4)
var mix_seed := 0.
var prize := randi_range(FLARE,PILL)
var bonus := 0
var trip_seconds := 0.
var good := false
var claimed := 0
var coins := 0
var xp := 0
var portal_open := false
var _empty_left := 0.
var _waiting_for_catch := false
var _rooms := [Vector2i(JELLY_MAX,0), Vector2i(JELLY_MAX,JELLY_MAX), Vector2i.ZERO, Vector2i.ZERO, Vector2i(JELLY_MAX,0)]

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
	if depleted() or (twin if second else jelly) == 0:
		return
	var damage := 2 if nova or (returning and bonus == FLARE) else 1
	if second:
		twin = maxi(0,twin-damage)
	else:
		jelly = maxi(0,jelly-damage)
	if (twin if second else jelly) == 0:
		xp += KILL_XP
	_after_hit()

func take(kind: int) -> bool:
	if kind < FLARE:
		return collect(kind == 1)
	if player == 0 or bonus != 0:
		return false
	bonus = kind
	return true

func use_pill() -> void:
	if bonus != PILL or player == 0:
		return
	bonus = 0
	mix_seed = randf()
	good = randf() < .5
	trip_seconds = 10.

func speed() -> float:
	if trip_seconds <= 0.:
		return 1.
	return 1.35 if good else .7

func tick_bonus(dt: float) -> bool:
	var old := ceili(trip_seconds)
	trip_seconds = maxf(0.,trip_seconds-dt)
	return old != ceili(trip_seconds)

func bonus_text() -> String:
	if trip_seconds > 0.:
		var effect := "Good trip  +35%" if good else "Bad trip  −30%"
		return "%s   %ds\n%s\n%s" % [NAMES[substance],ceili(trip_seconds),FEEL[substance],effect]
	match bonus:
		FLARE: return "Twinflare\n2 on return"
		SHIELD: return "Shield  ·  1 hit"
		PILL: return "Q  ·  " + NAMES[substance]
	return ""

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
		_empty_left = EMPTY_SECONDS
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
	claimed = 0
	power = Power.NONE
	spent = false
	bonus = 0
	trip_seconds = 0.
	prize = randi_range(FLARE,PILL)
	substance = randi_range(0,NAMES.size()-1)
	coins = 0
	xp = 0
	_rooms = [Vector2i(JELLY_MAX,0), Vector2i(JELLY_MAX,JELLY_MAX), Vector2i.ZERO, Vector2i.ZERO, Vector2i(JELLY_MAX,0)]
	_arrive(1,true)

func map_flags() -> int:
	var flags := claimed
	for i in [0,1,FORGE-1]:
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
		power = randi_range(Power.ECLIPSE,Power.TRIPLE) as Power
	if level == 4:
		xp += 20
	return true

func enter_portal(destination := 0) -> void:
	if not portal_open and (level not in [2,FORGE] or depleted()):
		return
	if destination == 0:
		destination = 2 if level in [1,FORGE] else 1
	if level == 1 and destination not in [2,3,4]:
		return
	if level == 2 and destination != 1 and (destination != FORGE or not portal_open):
		return
	if level == FORGE and destination != 2:
		return
	if level in [3,4] and destination != 1:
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
	level = destination
	jelly = _rooms[level-1].x
	twin = _rooms[level-1].y
	portal_open = depleted()
	entered.emit(fresh_run)
	changed.emit(player, jelly)
