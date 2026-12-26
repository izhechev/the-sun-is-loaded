extends RefCounted
# One saved run. Version 4 also remembers which fight stands in which room, and what day it is.
const Health = preload("res://health.gd")
const VERSION := 4
const LIMITS := {
	"level":[1,8], "player":[1,3], "coins":[0,9999], "xp":[0,99999],
	"power":[0,3], "prize":[2,4], "bonus":[0,3], "claimed":[0,12],
	"substance":[0,5], "pocket":[-1,5], "active_effect":[-1,5], "day":[1,9999]
}
var path := "user://first_throw_run.json"

func snapshot(game) -> Dictionary:
	var h: Health = game.health
	var data := {"version":VERSION,"clear_met":h.clear_met,"combat_time":h.combat_time,"spent":h.spent,"good":h.good,"freeze":h.freeze,
		"trip_seconds":h.trip_seconds,"mix_seed":h.mix_seed,"fights":h.fights.duplicate(),"rooms":[],"loot":[]}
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

# The fights a saved run was dealt. Runs from before the pool all had the same four.
func hand(d: Dictionary) -> Array:
	if d.version < 4:
		return Health.CLASSIC.duplicate()
	var fights := []
	if d.get("fights") is Array:
		for id in d.fights:
			if number(id,0,Health.POOL.size()-1) and not int(id) in fights:
				fights.append(int(id))
	return fights if fights.size() == Health.ARENAS.size() else []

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
	var fights := hand(d)
	if fights.is_empty():
		return false
	if not d.get("rooms") is Array or d.rooms.size() != [6,6,7,8][int(d.version)-1] or not d.get("loot") is Array or d.loot.size() > 48:
		return false
	if d.level > d.rooms.size():
		return false
	var rules := Health.new()
	rules.fights = fights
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
	for key in LIMITS:
		h.set(key,int(d.get(key,1)))
	h.fights = hand(d)
	h.fill()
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
	# Consume the checkpoint so death cannot restore an older run.
	for file in [path+".bak",path]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	return true
