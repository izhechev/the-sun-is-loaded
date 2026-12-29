extends RefCounted
# One saved run: what you carry, how the floor was dealt, who is left in each room and what lies around.
# Runs from versions 5 and 6, when you could carry one item and rooms had two monsters at most, are brought up to date when they load,
# and so are those from version 7, which knew fewer fights, from version 8, before there was a secret room, from version 9, before there were dimensions,
# from version 10, when everybody was Sunny and monsters had a few hearts, from version 11, when popcorn was the only secret, from version 12,
# when there were 27 treasures, and from version 13, which didn't know that you had run away.
const Health = preload("res://health.gd")
const Items = preload("res://items.gd")
const Heroes := preload("res://heroes.gd")
const Pills := preload("res://pills.gd")
const Seed = preload("res://seed.gd")
const Drop = preload("res://drop.gd")
const Shop = preload("res://shop.gd")
const VERSION := 14
const DEBT := 10*1000      # nobody can owe him more than that
const OLD_CROWDS := [11,17]   # in version 7 the fights from here on had three and four monsters
const MANY := 1000000000   # nothing in a run has a limit, so this only keeps nonsense out
const LOOSE := 20000      # so many things can lie around. With enough clovers every monster leaves a heap of coins
const LONGEST := 4194304
const LIMITS := {
	"level":[1,Health.SECRET], "player":[1,MANY], "coins":[-DEBT,MANY], "xp":[0,MANY], "prize":[Items.SHIELD,Items.PILL], "claimed":[0,12+256],
	"substance":[0,5], "active_effect":[-1,11], "day":[1,MANY], "bitten":[0,MANY], "stopped":[0,MANY], "fuse":[0,4], "who":[0,Heroes.YANA], "pulls":[0,10], "grown":[0,MANY], "fled":[0,(1<<Health.SECRET+1)-1]
}
var path := "user://first_throw_run.json"

func snapshot(game) -> Dictionary:
	var h: Health = game.health
	var data := {"version":VERSION,"low":h.low,"tale":h.tale.duplicate(),"good":h.good,"for_fun":h.for_fun,"effect_age":h.effect_age,"freeze":h.freeze,
		"trip_seconds":h.trip_seconds,"mix_seed":h.mix_seed,"rooms":h._rooms.duplicate(true),"loot":[],
		"bag":pairs_of(h.bag),"used":pairs_of(h.used),"pocket":h.pocket.duplicate(),"sold":h.sold.duplicate(),
		"seed":h.seed_text,"order":h.order.duplicate(),"fights":h.fights.duplicate(),"gifts":h.gifts.duplicate(),"traps":h.traps.duplicate(),
		"world":h.world,"hidden":h.hidden,"broken":h.broken.duplicate(),"corn":h.corn.duplicate(),
		"doors":Health.SIDES.map(func(side: int) -> int: return h.doors[side]),"looks":Health.LOOKS.keys().map(func(room: int) -> int: return h.looks.get(room,0))}
	for key in LIMITS:
		data[key] = floori(h.get(key))
	data.rooms[h.level-1] = h.foes.duplicate()
	# The corn that lies around unpopped is in your pocket again.
	var bag: Dictionary = h.bag.duplicate()
	for grain in game.grains:
		if grain.waiting():
			bag[Items.KERNEL] = bag.get(Items.KERNEL,0)+1
	data.bag = pairs_of(bag)
	for pick in game.loot:
		if pick.going >= 0.:
			continue
		data.loot.append([pick.trip,pick.kind,pick.landing.x,pick.landing.z,int(pick.on_show),pick.pill])
	return data

# JSON turns numbers into words when they are keys, so a bag is saved as a list of [item, how many].
func pairs_of(counts: Dictionary) -> Array:
	return counts.keys().map(func(item: int) -> Array: return [item,counts[item]])

func number(value: Variant, low: float, high: float, whole := true) -> bool:
	return (value is float or value is int) and value >= low and value <= high and (not whole or value == floor(value))

# The floor a saved run was dealt, or nothing if it can't be one.
func floor_of(d: Dictionary) -> Dictionary:
	if not number(d.get("world"),0,Health.WORLDS.size()-1):
		return {}
	var here: Dictionary = Health.WORLDS[int(d.world)]
	var plan := {"world":int(d.world),"order":Health.numbers(d.get("order")),"fights":Health.numbers(d.get("fights")),"gifts":Health.numbers(d.get("gifts")),
		"traps":Health.numbers(d.get("traps")),"looks":{},"doors":{}}
	var doors := Health.numbers(d.get("doors"))
	var looks := Health.numbers(d.get("looks"))
	if not deck(plan.fights,range(Health.POOL.size()),Health.ARENAS.size()) or not deck(plan.order,Health.ARENAS,Health.ARENAS.size()) or not deck(plan.gifts,Items.TREASURES,Health.GIFTS):
		return {}
	if doors.size() != Health.SIDES.size() or looks.size() != Health.LOOKS.size():
		return {}
	for i in looks.size():
		var room: int = Health.LOOKS.keys()[i]
		if looks[i] < 0 or looks[i] >= (Health.BOSSES.size() if room == Health.ECLIPSE else Health.LOOKS[room] if room in [Health.SECRET,Health.SHOP] else here.looks[room]):
			return {}
		plan.looks[room] = looks[i]
	for i in doors.size():
		# One door hangs on each room, and two on the first.
		if doors[i] not in plan.order or doors.count(doors[i]) > (2 if doors[i] == plan.order[0] else 1):
			return {}
		plan.doors[Health.SIDES[i]] = doors[i]
	# A run that began before there were traps has none. Away from home there are only the thorns.
	var home: bool = plan.world == 0
	if not d.get("traps") is Array or plan.traps.size() != d.traps.size() or d.traps and not deck(plan.traps,(plan.order.slice(1) if home else [])+[4],Health.RIGGED if home else 1):
		return {}
	# The hollow rock is in one of the four rooms you fight in, and so are the broken ones and the corn. The old floor has no secret.
	var rocks := Health.numbers(d.get("broken"))
	var corn := Health.numbers(d.get("corn"))
	if not number(d.get("hidden"),0,Health.ECLIPSE) or int(d.hidden) not in [0]+Health.ARENAS or not d.get("broken") is Array or not deck(rocks,Health.ARENAS,d.broken.size()) or not d.get("corn") is Array or not deck(corn,Health.ARENAS,d.corn.size()):
		return {}
	plan.hidden = int(d.hidden)
	plan.corn = corn
	return plan

# So many different cards, all from the right pack.
func deck(cards: Array, pack: Array, count: int) -> bool:
	return cards.size() == count and cards.all(func(card: int) -> bool: return card in pack and cards.count(card) == 1)

# A list of whole numbers in a range, as many as there are.
func row(value: Variant, low: int, high: int) -> bool:
	return value is Array and value.size() <= MANY and value.all(func(one: Variant) -> bool: return number(one,low,high))

# [item, how many] for things that exist, none of them twice.
func counted(value: Variant) -> bool:
	if not value is Array:
		return false
	var seen := []
	for pair in value:
		if not pair is Array or pair.size() != 2 or not number(pair[0],0,MANY) or not Items.is_item(int(pair[0])) or not number(pair[1],1,MANY) or int(pair[0]) in seen:
			return false
		seen.append(int(pair[0]))
	return true

func bag_of(pairs: Array) -> Dictionary:
	var bag := {}
	for pair in pairs:
		bag[int(pair[0])] = int(pair[1])
	return bag

func valid(d: Variant) -> bool:
	if not d is Dictionary or not number(d.get("version"),VERSION,VERSION):
		return false
	for key in LIMITS:
		if not number(d.get(key),LIMITS[key][0],LIMITS[key][1]):
			return false
	if not d.get("tale") is Dictionary or d.tale.keys().any(func(key: Variant) -> bool: return not Health.BLANK.has(key) or not number(d.tale[key],0,MANY)):
		return false
	if not d.get("good") is bool or not d.get("for_fun") is bool:
		return false
	if not number(d.get("freeze"),0,MANY,false) or not number(d.get("mix_seed"),0,1,false) or not number(d.get("effect_age"),0,MANY,false) or not number(d.get("low"),0,Pills.DOWN,false):
		return false
	if not number(d.get("trip_seconds"),0,Pills.ALL[int(d.active_effect)].seconds if d.active_effect >= 0 else 0.,false) or d.low > 0 and d.active_effect < Pills.MDMA or d.active_effect >= 0 and d.trip_seconds == 0 and d.low == 0:
		return false
	if not d.get("seed") is String or d.seed != "" and Seed.tidy(d.seed) != d.seed:
		return false
	if not counted(d.get("bag")) or not counted(d.get("used")) or not row(d.get("pocket"),0,Pills.ALL.size()-1) or not row(d.get("sold"),0,Shop.ROWS-1):
		return false
	var bag := bag_of(d.bag)
	if d.coins < -10*bag.get(Items.CREDIT_CARD,0) or d.grown > Health.THREADS*bag.get(Items.THREAD,0):
		return false
	if d.player > maxi(1,Heroes.ALL[int(d.who)].hearts+bag.get(Items.CORE,0)+int(d.grown)-bag.get(Items.CONTRACT,0)) or d.used.any(func(pair: Array) -> bool: return pair[1] > bag.get(int(pair[0]),0)):
		return false
	var plan := floor_of(d)
	if plan.is_empty() or d.level == Health.SECRET and d.hidden not in d.broken or not d.get("rooms") is Array or d.rooms.size() != Health.SECRET or not d.get("loot") is Array or d.loot.size() > LOOSE:
		return false
	var rules := Health.new()
	rules.fights = plan.fights
	rules.looks = plan.looks
	for i in d.rooms.size():
		var hearts: Variant = d.rooms[i]
		var cast := rules.cast_in(i+1)
		if not hearts is Array or hearts.size() != cast.size():
			return false
		for k in cast.size():
			if not number(hearts[k],0,Health.full(cast[k],cast.size(),int(d.day))):
				return false
	for drop in d.loot:
		if not drop is Array or drop.size() != 6 or not number(drop[5],0,Pills.ALL.size()-1) or not number(drop[0],1,Health.SECRET) or not number(drop[1],Items.COIN,Items.LAST) or not number(drop[4],0,1):
			return false
		if not number(drop[2],-5,5,false) or not number(drop[3],-5,10,false):
			return false
	return true

# Bring an older run up to date. Whatever makes no sense in it is caught by valid() afterward.
func renew(d: Variant) -> Variant:
	var now: Variant = older(d)
	if now is Dictionary and number(now.get("version"),10,VERSION-1):
		now = now.duplicate(true)
		if now.version < 13:
			now.grown = 0
		now.fled = 0
		now.for_fun = false
		var looks := Health.numbers(now.get("looks"))
		while looks.size() >= 5 and looks.size() < Health.LOOKS.size():
			looks.append(0)
		now.looks = looks
		if now.version < 12:
			now.pulls = 0
		if now.version == 10:
			now = toughen(now)
		now.version = VERSION
	return now

func older(d: Variant) -> Variant:
	if d is Dictionary and number(d.get("version"),9,9):
		return place_(d)
	if d is Dictionary and number(d.get("version"),8,8):
		return hollow_out(d)
	if d is Dictionary and number(d.get("version"),7,7):
		return hollow_out(regroup(d))
	if not d is Dictionary or not number(d.get("version"),5,6):
		return d
	var fresh: Dictionary = d.duplicate(true)
	fresh.version = 10
	fresh.bag = []
	fresh.used = []
	if number(d.get("power"),1,3):
		fresh.bag.append([[Items.FREEZE,Items.NOVA,Items.TRIPLE][int(d.power)-1],1])
		if d.get("spent") == true and d.power < 3:
			fresh.used = [fresh.bag[0].duplicate()]
	if number(d.get("bonus"),Items.FLARE,Items.SHIELD):
		fresh.bag.append([int(d.bonus),1])
	fresh.pocket = [int(d.pocket)] if number(d.get("pocket"),0,5) else []
	fresh.sold = []
	fresh.bitten = 0
	fresh.traps = d.get("traps",[])
	if number(d.get("prize"),Items.FLARE,Items.FLARE):
		fresh.prize = Items.SHIELD
	var words: String = d.seed if d.get("seed") is String else ""
	fresh.gifts = Seed.shuffle(Seed.dice(words,1),Items.TREASURES).slice(0,Health.GIFTS)
	var looks := Health.numbers(d.get("looks"))
	while looks.size() < Health.LOOKS.size():
		looks.append(0)
	fresh.looks = looks
	var fights := Health.numbers(d.get("fights"))
	if not deck(fights,range(Health.POOL.size()),Health.ARENAS.size()) or not d.get("rooms") is Array or not d.get("loot") is Array:
		return d
	var rules := Health.new()
	rules.fights = fights
	rules.looks = {}
	for i in d.rooms.size():
		if d.rooms[i] is Array:
			fresh.rooms[i] = d.rooms[i].slice(0,rules.cast_in(i+1).size())
	fresh.loot = d.loot.map(func(drop: Variant) -> Variant: return drop+[0] if drop is Array else drop)
	return hollow_out(fresh)

# Before version 10 every day was in the first dimension.
func place_(d: Dictionary) -> Dictionary:
	var fresh: Dictionary = d.duplicate(true)
	fresh.version = 10
	fresh.world = 0
	return fresh

# Before version 9 no rock was hollow, the shop had no corn and a floor had one treasure less.
func hollow_out(d: Variant) -> Variant:
	if not d is Dictionary:
		return d
	var fresh: Dictionary = place_(d)
	var words: String = d.seed if d.get("seed") is String else ""
	var dice := Seed.dice(words,1)
	fresh.hidden = Seed.pick(dice,Health.ARENAS)
	fresh.broken = []
	fresh.stopped = 0
	fresh.fuse = 0
	fresh.corn = Seed.shuffle(dice,Health.ARENAS).slice(0,Health.CORN)
	if d.get("rooms") is Array and d.rooms.size() < Health.SECRET:
		fresh.rooms.append([])
	var gifts := Health.numbers(d.get("gifts"))
	for item in Seed.shuffle(dice,Items.TREASURES):
		if gifts.size() < Health.GIFTS and item not in gifts:
			gifts.append(item)
	fresh.gifts = gifts
	# The corn stands in the third row of the shop's list, and everything after it has moved down.
	fresh.sold = Health.numbers(d.get("sold")).map(func(row_: int) -> int: return row_+int(row_ > 1))
	if d.get("bag") is Array and not d.bag.any(func(pair: Variant) -> bool: return pair is Array and pair and number(pair[0],Items.KERNEL,Items.KERNEL)):
		fresh.bag.append([Items.KERNEL,1])
	return fresh

# The fights with three and four monsters were dealt from another list. Now somebody else is there, but as many and with the same hearts.
func regroup(d: Dictionary) -> Variant:
	var fights := Health.numbers(d.get("fights"))
	if fights.size() != Health.ARENAS.size():
		return d
	var fresh: Dictionary = d.duplicate(true)
	fresh.version = 10
	for i in fights.size():
		if fights[i] < OLD_CROWDS[0]:
			continue
		var many := 3 if fights[i] < OLD_CROWDS[1] else 4
		for fight in Health.HOMES[Health.ARENAS[i]]:
			if Health.POOL[fight].size() == many and fight not in fights:
				fights[i] = fight
				break
	fresh.fights = fights
	# In those days Umbra was the only boss.
	var looks := Health.numbers(d.get("looks"))
	while looks.size() < Health.LOOKS.size():
		looks.append(0)
	fresh.looks = looks
	return fresh

# Before version 11 everybody was Sunny, and a monster had a few hearts. Whoever was hurt then has lost the same share of their health now.
func toughen(d: Dictionary) -> Dictionary:
	var fresh: Dictionary = d.duplicate(true)
	fresh.version = 11
	fresh.who = Heroes.SUNNY
	# A pill worked for two minutes, and until you had won a fight.
	fresh.low = 0.
	fresh.tale = {}
	fresh.effect_age = 0.
	fresh.fuse = 0
	if number(d.get("active_effect"),0,5) and number(d.get("trip_seconds"),0,120,false):
		fresh.trip_seconds = minf(d.trip_seconds,Pills.ALL[int(d.active_effect)].seconds)
		if fresh.trip_seconds == 0.:
			fresh.active_effect = -1
	if d.get("loot") is Array:
		fresh.loot = d.loot.map(func(drop: Variant) -> Variant: return drop+[d.get("substance",0)] if drop is Array else drop)
	fresh.sold = Health.numbers(d.get("sold")).filter(func(one: int) -> bool: return one < Shop.ROWS)
	var plan := floor_of(d)
	if plan.is_empty() or not d.get("rooms") is Array or not number(d.get("day"),1,MANY):
		return fresh
	var rules := Health.new()
	rules.fights = plan.fights
	rules.looks = plan.looks
	for i in mini(d.rooms.size(),Health.SECRET):
		var cast := rules.cast_in(i+1)
		if not d.rooms[i] is Array or d.rooms[i].size() != cast.size():
			continue
		for k in cast.size():
			var chief: bool = cast[k] in Health.CHIEFS
			var before: int = 30+10*(int(d.day)-1) if chief else [5,5,3,2][cast.size()-1]+int(d.day)-1
			if number(d.rooms[i][k],0,before):
				fresh.rooms[i][k] = ceili(Health.full(cast[k],cast.size(),int(d.day))*d.rooms[i][k]/float(before))
	return fresh

func read_slot(file: String) -> Variant:
	if not FileAccess.file_exists(file):
		return null
	var stream := FileAccess.open(file,FileAccess.READ)
	if not stream or stream.get_length() > LONGEST:
		return null
	var json := JSON.new()
	if json.parse(stream.get_as_text()) != OK:
		return null
	var run: Variant = renew(json.data)
	return run if valid(run) else null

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
		# A run that can't be read is put aside. It must not keep you from saving this one.
		if DirAccess.rename_absolute(path,path+(".bak" if read_slot(path) != null else ".broken")) != OK:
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
	h.day = int(d.day)
	h.settle(floor_of(d))
	h.broken = Health.numbers(d.broken)
	h.seed_text = d.seed
	h.bag = bag_of(d.bag)
	h.used = bag_of(d.used)
	h.pocket = Health.numbers(d.pocket)
	h.sold = Health.numbers(d.sold)
	for key in LIMITS:
		h.set(key,int(d[key]))
	h._rooms = d.rooms.map(Health.numbers)
	h.good = d.good
	h.for_fun = d.for_fun
	h.trip_seconds = d.trip_seconds
	h.mix_seed = d.mix_seed
	h._arrive(h.level,false)
	h.freeze = d.freeze
	h.stopped = int(d.stopped)
	h.low = d.low
	for key in d.tale:
		h.tale[key] = int(d.tale[key])
	h.effect_age = d.effect_age
	# A secret room has just put its things out again. They are in the list too.
	for pick in game.loot:
		pick.queue_free()
	game.loot.clear()
	for drop in d.loot:
		var at := Vector3(drop[2],0.,drop[3])
		game.make_pickup(int(drop[1]),at,at,drop[4] == 1,int(drop[5]))
		var pick = game.loot.back()
		pick.trip = int(drop[0])
		pick.visible = pick.trip == h.level
		pick.age = Drop.SHOWN
	if game.den():
		game.den().settle()
	if h.level == 3:
		game.vault.enter(false,h.rewarded(),game.treasure() == null)
	elif h.level == Health.SECRET and game.den() == null:
		game.cinema.enter(h.rewarded(),game.treasure() == null)
	game.display_health()
	game.update_tally()
	game.title.welcome("Recovered backup" if backup else "Run resumed")
	if game.get_tree().current_scene == game:
		h.remember()
	# Consume the checkpoint so death cannot restore an older run.
	for file in [path+".bak",path]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	return true
