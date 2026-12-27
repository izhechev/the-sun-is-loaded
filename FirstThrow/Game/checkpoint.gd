extends RefCounted
# One saved run. Version 5 remembers how the floor was dealt: the order of the rooms, their doors, their looks and the seed.
# Version 6 also knows which rooms hold a trap.
const Health = preload("res://health.gd")
const Seed = preload("res://seed.gd")
const VERSION := 6
const LIMITS := {
	"level":[1,8], "player":[1,3], "coins":[0,9999], "xp":[0,99999],
	"power":[0,3], "prize":[2,4], "bonus":[0,3], "claimed":[0,12],
	"substance":[0,5], "pocket":[-1,5], "active_effect":[-1,5], "day":[1,9999]
}
var path := "user://first_throw_run.json"

func snapshot(game) -> Dictionary:
	var h: Health = game.health
	var data := {"version":VERSION,"clear_met":h.clear_met,"combat_time":h.combat_time,"spent":h.spent,"good":h.good,"freeze":h.freeze,
		"trip_seconds":h.trip_seconds,"mix_seed":h.mix_seed,"rooms":[],"loot":[],
		"seed":h.seed_text,"order":h.order.duplicate(),"fights":h.fights.duplicate(),"gifts":h.gifts.duplicate(),"traps":h.traps.duplicate(),
		"doors":Health.SIDES.map(func(side: int) -> int: return h.doors[side]),"looks":Health.ARENAS.map(func(room: int) -> int: return h.looks[room])}
	for key in LIMITS:
		data[key] = h.get(key)
	for i in h._rooms.size():
		var pair: Vector2i = Vector2i(h.jelly,h.twin) if i+1 == h.level else h._rooms[i]
		data.rooms.append([pair.x,pair.y])
	for pick in game.loot:
		data.loot.append([pick.trip,pick.kind,pick.landing.x,pick.landing.z])
	return data

func number(value: Variant, low: float, high: float, whole := true) -> bool:
	return (value is float or value is int) and value >= low and value <= high and (not whole or value == floor(value))

# The floor a saved run was dealt, or nothing if it can't be one. Before floors were random there was only the classic one,
# and before the pool of fights everybody met the same monsters on it.
func floor_of(d: Dictionary) -> Dictionary:
	var plan := Health.CLASSIC.duplicate(true)
	if d.version >= 4:
		plan.fights = Health.numbers(d.get("fights"))
		if not deck(plan.fights,range(Health.POOL.size()),Health.ARENAS.size()):
			return {}
	if d.version >= 5:
		plan.order = Health.numbers(d.get("order"))
		plan.gifts = Health.numbers(d.get("gifts"))
		var doors := Health.numbers(d.get("doors"))
		var looks := Health.numbers(d.get("looks"))
		if not deck(plan.order,Health.ARENAS,Health.ARENAS.size()) or not deck(plan.gifts,Health.GIFTS,Health.GIFTS.size()):
			return {}
		if doors.size() != Health.SIDES.size() or looks.size() != Health.ARENAS.size():
			return {}
		for i in looks.size():
			if looks[i] < 0 or looks[i] >= Health.LOOKS[Health.ARENAS[i]]:
				return {}
			plan.looks[Health.ARENAS[i]] = looks[i]
		for i in doors.size():
			# One door hangs on each room, and two on the first.
			if doors[i] not in plan.order or doors.count(doors[i]) > (2 if doors[i] == plan.order[0] else 1):
				return {}
			plan.doors[Health.SIDES[i]] = doors[i]
	if d.version >= 6:
		var traps: Variant = d.get("traps")
		plan.traps = Health.numbers(traps)
		# A run that began before there were traps has none.
		if not traps is Array or plan.traps.size() != traps.size() or traps and not deck(plan.traps,plan.order.slice(1)+[4],Health.RIGGED):
			return {}
	return plan

# So many different cards, all from the right pack.
func deck(cards: Array, pack: Array, count: int) -> bool:
	return cards.size() == count and cards.all(func(card: int) -> bool: return card in pack and cards.count(card) == 1)

func valid(d: Variant) -> bool:
	if not d is Dictionary or not number(d.get("version"),1,VERSION):
		return false
	for key in LIMITS:
		if not number(d.get(key,1 if key == "day" and d.version < 4 else null),LIMITS[key][0],LIMITS[key][1]):
			return false
	if not d.get("spent") is bool or not d.get("good") is bool:
		return false
	if not number(d.get("freeze"),0,3,false) or not number(d.get("mix_seed"),0,1,false):
		return false
	if d.version >= 2:
		if not d.get("clear_met") is bool or not number(d.get("combat_time"),0,Health.MIN_COMBAT,false):
			return false
	if not number(d.get("trip_seconds"),0,10 if d.version == 1 else Health.DURATION,false) or (d.trip_seconds > 0 and d.active_effect < 0):
		return false
	var plan := floor_of(d)
	if plan.is_empty():
		return false
	if d.version >= 5 and (not d.get("seed") is String or d.seed != "" and Seed.tidy(d.seed) != d.seed):
		return false
	if not d.get("rooms") is Array or d.rooms.size() != [6,6,7,8,8,8][int(d.version)-1] or not d.get("loot") is Array or d.loot.size() > 48:
		return false
	if d.level > d.rooms.size():
		return false
	var rules := Health.new()
	rules.fights = plan.fights
	for i in d.rooms.size():
		var pair: Variant = d.rooms[i]
		var cast := rules.cast_in(i+1)
		if not pair is Array or pair.size() != 2 or not number(pair[0],0,Health.full(cast[0])) or not number(pair[1],0,Health.full(cast[1])):
			return false
	for drop in d.loot:
		if not drop is Array or drop.size()!=4 or not number(drop[0],1,d.rooms.size()) or not number(drop[1],0,4):
			return false
		if not number(drop[2],-5,5,false) or not number(drop[3],-5,10,false):
			return false
	return true

func read_slot(file: String) -> Variant:
	if not FileAccess.file_exists(file):
		return null
	var stream := FileAccess.open(file,FileAccess.READ)
	if not stream or stream.get_length()>65536:
		return null
	var json := JSON.new()
	if json.parse(stream.get_as_text()) != OK or not valid(json.data):
		return null
	return json.data

func save(game) -> bool:
	if game.health.player <= 0:
		return false
	var temp := path+".tmp"
	var stream := FileAccess.open(temp,FileAccess.WRITE)
	if not stream:
		return false
	stream.store_string(JSON.stringify(snapshot(game)))
	stream.close()
	if read_slot(temp) == null:
		return false
	if FileAccess.file_exists(path):
		if read_slot(path) == null or DirAccess.rename_absolute(path,path+".bak") != OK:
			return false
	return DirAccess.rename_absolute(temp,path) == OK

func resume(game) -> bool:
	var d: Variant = read_slot(path)
	var backup := d == null
	if backup:
		d = read_slot(path+".bak")
	if d == null:
		return false
	var h: Health = game.health
	h.settle(floor_of(d))
	h.seed_text = d.get("seed","")
	for key in LIMITS:
		h.set(key,int(d.get(key,1)))
	for i in d.rooms.size():
		h._rooms[i] = Vector2i(int(d.rooms[i][0]),int(d.rooms[i][1]))
	h.spent = d.spent
	h.good = d.good
	h.trip_seconds = d.trip_seconds
	h.mix_seed = d.mix_seed
	h._arrive(h.level,false)
	h.freeze = d.freeze
	if d.version == 1:
		if h.trip_seconds > 0.:
			h.trip_seconds += Health.DURATION-10.
		else:
			h.active_effect = -1
	else:
		h.combat_time = d.combat_time
		h.clear_met = d.clear_met
	h.effect_age = Health.DURATION-h.trip_seconds
	for drop in d.loot:
		var at := Vector3(drop[2],0.,drop[3])
		game.make_pickup(int(drop[1]),at,at)
		var pick = game.loot.back()
		pick.trip = int(drop[0])
		pick.visible = pick.trip == h.level
		pick.age = 1.1
	game.update_tally()
	game.title.welcome("Recovered backup" if backup else "Run resumed")
	if game.get_tree().current_scene == game:
		h.remember()
	# Consume the checkpoint so death cannot restore an older run.
	for file in [path+".bak",path]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	return true
