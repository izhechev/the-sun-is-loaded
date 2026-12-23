extends RefCounted

signal changed(player: int, jelly: int)
signal entered(fresh_run: bool)

const DURATION := 120.
const MIN_COMBAT := 5.
const FORGE := 5
const SHOP := 6
const TEMPLE := 7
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
var finish_pending := false
var good := false
var claimed := 0
var coins := 0
var xp := 0
var portal_open := false
var _empty_left := 0.
var _waiting_for_catch := false
var _rooms := [Vector2i(JELLY_MAX,0), Vector2i(JELLY_MAX,JELLY_MAX), Vector2i.ZERO, Vector2i.ZERO, Vector2i(JELLY_MAX,0), Vector2i.ZERO, Vector2i(JELLY_MAX,JELLY_MAX)]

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
	# Only the last surviving temple guardian needs the five-second finish rule.
	var last := (jelly == 0 if second else twin == 0)
	if level == TEMPLE and last and active_effect >= 0 and not clear_met and combat_time < MIN_COMBAT and jelly+twin <= damage:
		if second:
			twin = 1
		else:
			jelly = 1
		finish_pending = true
		changed.emit(player,jelly)
		return
	if second:
		twin = maxi(0,twin-damage)
	else:
		jelly = maxi(0,jelly-damage)
	if (twin if second else jelly) == 0:
		xp += KILL_XP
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

func all_clear() -> bool:
	const FIGHTS := 1 | 2 | (1 << (FORGE-1)) | (1 << (TEMPLE-1))
	return (map_flags() & FIGHTS) == FIGHTS

func use_pill() -> void:
	if pocket < 0 or player == 0 or active_effect >= 0 or all_clear():
		return
	active_effect = pocket
	pocket = -1
	mix_seed = randf()
	good = randf() < .5
	trip_seconds = DURATION
	clear_met = false
	combat_time = 0.
	effect_age = 0.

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
			if finish_pending:
				finish_pending = false
				hit_jelly(jelly == 0)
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
		if finish_pending:
			lines.append("Survive %ds to win" % ceili(MIN_COMBAT-combat_time))
		elif not clear_met:
			lines.append("Win this fight" if combat_time >= MIN_COMBAT else "Fight %d/5s + win" % floori(combat_time))
	if pocket >= 0:
		lines.append(("Held  ·  " if active_effect >= 0 or all_clear() else "Q  ·  ")+NAMES[pocket])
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
	clear_met = false
	effect_age = 0.
	pocket = -1
	active_effect = -1
	power = Power.NONE
	spent = false
	bonus = 0
	trip_seconds = 0.
	prize = randi_range(FLARE,PILL)
	substance = randi_range(0,NAMES.size()-1)
	coins = 0
	xp = 0
	_rooms = [Vector2i(JELLY_MAX,0), Vector2i(JELLY_MAX,JELLY_MAX), Vector2i.ZERO, Vector2i.ZERO, Vector2i(JELLY_MAX,0), Vector2i.ZERO, Vector2i(JELLY_MAX,JELLY_MAX)]
	_arrive(1,true)

func map_flags() -> int:
	var flags := claimed
	for i in [0,1,FORGE-1,TEMPLE-1]:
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
	if not portal_open and (level not in [2,FORGE,TEMPLE] or depleted()):
		return
	if destination == 0:
		destination = FORGE if level == TEMPLE else (2 if level in [1,FORGE,SHOP] else 1)
	if level == 1 and destination not in [2,3,4]:
		return
	if level == 2 and destination != 1 and (destination not in [FORGE,SHOP] or not portal_open):
		return
	if level == FORGE and destination != 2 and (destination != TEMPLE or not portal_open):
		return
	if level == TEMPLE and destination != FORGE:
		return
	if level == SHOP and destination != 2:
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
	finish_pending = false
	combat_time = 0.
	level = destination
	jelly = _rooms[level-1].x
	twin = _rooms[level-1].y
	portal_open = depleted()
	entered.emit(fresh_run)
	changed.emit(player, jelly)
