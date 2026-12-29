extends RefCounted

signal changed
signal entered(fresh_run: bool)
signal risen                        # out of the egg

const DURATION := 120.
const MIN_COMBAT := 5.
const FORGE := 5
const SHOP := 6
const TEMPLE := 7
const ECLIPSE := 8
const SECRET := 9
const PLAYER_MAX := 3
const HEARTS := [5,5,3,2]   # how many each monster has when there are one, two, three or four of them
const BOSS_MAX := 30
const BOSS_MORE := 10       # and so many more for the boss on every later day
const EMPTY_SECONDS := 1.25
const BOSS_SECONDS := 3.6
const KILL_XP := 10
const BITE := 4             # a fang heals a heart after this many monsters, two fangs after half as many
const Seed := preload("res://seed.gd")
const Items := preload("res://items.gd")

# Who you can meet, and every fight there is. Between one and four monsters stand in a room (SEATS in first_throw.gd).
enum { NOBODY, JELLY, MOTH, CRAB, SQUID, UMBRA, TOAD, BAT, PUFFER, CINDER, KUKURIGU, BABUGER, LAMYA, SNAIL, HARE, KETTLE, ANGLER,
	GUMMY, FLOSS, NUTCRACKER, JACK, PONY, BALLOON, PLUSH, HAT, MIRROR, DISCO, BIG_TOP, PUPPETEER,
	SHROOM, MOLE, MANDRAKE, KARAKONDZHUL, TALASAM, OWL, HEDGEHOG, MARTENITSA, SMOK, GEODE, TORBALAN, BABA_MARTA }
const POOL := [
	[JELLY],[MOTH],[CRAB],[SQUID],                                                                  # 0
	[JELLY,JELLY],[CRAB,SQUID],[JELLY,MOTH],[JELLY,SQUID],[CRAB,JELLY],[CRAB,MOTH],[MOTH,SQUID],    # 4
	[TOAD],[BAT],[PUFFER],[CINDER],                                                                 # 11
	[TOAD,MOTH],[TOAD,JELLY],[BAT,BAT],[BAT,JELLY],[CRAB,PUFFER],[PUFFER,SQUID],[CINDER,CINDER],[CINDER,MOTH],   # 15
	[JELLY,JELLY,MOTH],[TOAD,TOAD,MOTH],[TOAD,JELLY,MOTH],                                          # 23
	[BAT,BAT,BAT],[JELLY,JELLY,BAT],[MOTH,SQUID,BAT],                                               # 26
	[CINDER,CINDER,CINDER],[CINDER,CINDER,MOTH],[CINDER,JELLY,MOTH],                                # 29
	[CRAB,CRAB,SQUID],[CRAB,PUFFER,SQUID],[CRAB,JELLY,PUFFER],                                      # 32
	[TOAD,TOAD,MOTH,MOTH],[JELLY,TOAD,MOTH,MOTH],                                                   # 35
	[BAT,BAT,BAT,BAT],[JELLY,JELLY,BAT,BAT],                                                        # 37
	[CINDER,CINDER,MOTH,CINDER],[CINDER,JELLY,MOTH,MOTH],                                           # 39
	[CRAB,CRAB,SQUID,PUFFER],[CRAB,JELLY,PUFFER,PUFFER],                                            # 41
	[SNAIL],[HARE],[KETTLE],[ANGLER],                                                               # 43
	[SNAIL,MOTH],[SNAIL,TOAD],[HARE,BAT],[HARE,JELLY],[KETTLE,CINDER],[KETTLE,MOTH],[CRAB,ANGLER],[ANGLER,SQUID],   # 47
	[SNAIL,TOAD,MOTH],[SNAIL,SNAIL,MOTH],[HARE,HARE,BAT],[HARE,JELLY,BAT],                          # 55
	[KETTLE,CINDER,MOTH],[KETTLE,KETTLE,CINDER],[CRAB,ANGLER,SQUID],[ANGLER,PUFFER,PUFFER],         # 59
	[SNAIL,TOAD,MOTH,MOTH],[HARE,HARE,BAT,BAT],[KETTLE,CINDER,MOTH,CINDER],[CRAB,ANGLER,SQUID,PUFFER],   # 63
	# The Night Fair
	[GUMMY],[FLOSS],[NUTCRACKER],[JACK],[PONY],[BALLOON],[PLUSH],[HAT],[MIRROR],[DISCO],            # 67
	[GUMMY,FLOSS],[GUMMY,GUMMY],[NUTCRACKER,FLOSS],[GUMMY,BALLOON],                                 # 77
	[PONY,BALLOON],[PLUSH,FLOSS],[PONY,PLUSH],[BALLOON,BALLOON],                                    # 81
	[JACK,HAT],[NUTCRACKER,JACK],[PLUSH,JACK],[NUTCRACKER,NUTCRACKER],                              # 85
	[MIRROR,DISCO],[HAT,MIRROR],[HAT,DISCO],[MIRROR,MIRROR],                                        # 89
	[GUMMY,FLOSS,BALLOON],[GUMMY,NUTCRACKER,BALLOON],[FLOSS,FLOSS,BALLOON],                         # 93
	[PONY,PLUSH,BALLOON],[PLUSH,FLOSS,DISCO],[PONY,FLOSS,DISCO],                                    # 96
	[NUTCRACKER,JACK,DISCO],[JACK,PLUSH,HAT],[NUTCRACKER,NUTCRACKER,HAT],                           # 99
	[MIRROR,HAT,DISCO],[MIRROR,MIRROR,DISCO],[HAT,JACK,DISCO],                                      # 102
	[GUMMY,GUMMY,FLOSS,BALLOON],[NUTCRACKER,GUMMY,FLOSS,FLOSS],[PONY,PLUSH,BALLOON,BALLOON],        # 105
	[PLUSH,PLUSH,DISCO,FLOSS],[NUTCRACKER,NUTCRACKER,JACK,HAT],[JACK,HAT,PLUSH,DISCO],              # 108
	[MIRROR,MIRROR,HAT,DISCO],[HAT,HAT,DISCO,MIRROR],                                               # 111
	# The Lower World
	[SHROOM],[MOLE],[MANDRAKE],[KARAKONDZHUL],[TALASAM],[OWL],[HEDGEHOG],[MARTENITSA],[SMOK],[GEODE],     # 113
	[SHROOM,SHROOM],[SHROOM,MANDRAKE],[MOLE,SHROOM],[MANDRAKE,HEDGEHOG],                            # 123
	[KARAKONDZHUL,OWL],[TALASAM,OWL],[KARAKONDZHUL,TALASAM],[KARAKONDZHUL,KARAKONDZHUL],            # 127
	[HEDGEHOG,MARTENITSA],[OWL,HEDGEHOG],[MARTENITSA,MANDRAKE],[HEDGEHOG,HEDGEHOG],                 # 131
	[GEODE,MOLE],[SMOK,GEODE],[MOLE,TALASAM],[GEODE,GEODE],                                         # 135
	[SHROOM,MOLE,MANDRAKE],[SHROOM,SHROOM,HEDGEHOG],[HEDGEHOG,SHROOM,MANDRAKE],                     # 139
	[KARAKONDZHUL,OWL,TALASAM],[KARAKONDZHUL,KARAKONDZHUL,OWL],[OWL,OWL,TALASAM],                   # 142
	[HEDGEHOG,MANDRAKE,MARTENITSA],[HEDGEHOG,HEDGEHOG,OWL],[OWL,HEDGEHOG,MARTENITSA],               # 145
	[GEODE,MOLE,SMOK],[MOLE,GEODE,TALASAM],[GEODE,GEODE,SMOK],                                      # 148
	[SHROOM,MOLE,MANDRAKE,HEDGEHOG],[SHROOM,SHROOM,MANDRAKE,MANDRAKE],                              # 151
	[KARAKONDZHUL,KARAKONDZHUL,OWL,TALASAM],[OWL,KARAKONDZHUL,TALASAM,TALASAM],                     # 153
	[HEDGEHOG,HEDGEHOG,MANDRAKE,OWL],[HEDGEHOG,MANDRAKE,MARTENITSA,OWL],                            # 155
	[GEODE,MOLE,SMOK,TALASAM],[MOLE,MOLE,GEODE,GEODE]]                                              # 157
const ARENAS := [1,2,FORGE,TEMPLE]   # the rooms you fight in
const SIDES := [3,4,SHOP]            # what hangs on them: the chest, the cursed room and the shop
const LOOKS := {1:3,2:3,FORGE:3,TEMPLE:3,ECLIPSE:8}   # in how many ways each of them can look, and how many places the boss can wait in
const BOSSES := [UMBRA,KUKURIGU,BABUGER,LAMYA,BIG_TOP,PUPPETEER,TORBALAN,BABA_MARTA]     # who waits there. They take turns, day by day
const RIGGED := 2                    # so many rooms of a floor hold a trap. Never the first one, the chest, the shop or the boss
# Who lives where, by number in the pool, and how often you find it there. What is not listed never happens:
# the toad sits by the pond in the glasshouse, bats hang around the moon, cinders fall out of the furnace, and the crab, the squid and the
# puffer stay by the water. The moth goes to flowers, lanterns and fire. A jelly turns into whatever its room is made of. The snail eats what
# grows in the glasshouse, the hare lives on the moon, the kettle was forgotten on the furnace, and the anglerfish swims where it is dark.
const HOMES := {
	1: {0:1,1:1,11:3,4:1,6:2,15:3,16:3,23:2,24:3,25:4,35:3,36:3, 43:4,47:3,48:4,55:4,56:3,63:4},
	2: {0:1,1:1,2:1,3:2,12:4,4:2,5:1,6:1,7:2,9:1,10:3,17:4,18:3,26:5,27:3,28:3,37:4,38:3, 44:4,49:4,50:3,57:4,58:3,64:4},
	FORGE: {0:1,1:1,14:4,4:1,6:1,21:4,22:4,29:4,30:4,31:3,39:4,40:3, 45:4,51:4,52:3,59:4,60:3,65:4},
	TEMPLE: {0:1,2:3,3:2,13:4,5:3,7:1,8:3,19:4,20:3,32:3,33:4,34:3,41:4,42:3, 46:4,53:4,54:3,61:4,62:3,66:4}}
# Every two days you come into another dimension. The rooms keep their numbers, but the places behind them are others, and so is everybody in them.
# A dimension has its own fights, looks for its four rooms, and bosses, by their number in BOSSES. After the last one it starts again with the first.
# In the Night Fair the sweets have their stalls, the horse and the prizes stand at the carousel, the toys act in the theatre, and what glitters
# hangs in the hall of mirrors. In the Lower World the mushroom, the mandrake and the mole live between the roots, the karakondzhul and the talasam haunt the
# mill, the hedgehog and the two dolls wait in the meadow, the smok guards the crystals, and the geode is one of them.
const SPAN := 2
const WORLDS := [
	{"name":"","homes":HOMES,"looks":{1:3,2:3,FORGE:3,TEMPLE:3},"bosses":[0,1,2,3]},
	{"name":"The Night Fair","looks":{1:2,2:2,FORGE:2,TEMPLE:2},"bosses":[4,5],"homes":{
		1: {67:4,68:4,69:2, 77:3,78:2,79:3,80:2, 93:3,94:3,95:2, 105:3,106:3},
		2: {71:5,73:3,72:3, 81:3,82:3,83:3,84:1, 96:3,97:3,98:3, 107:3,108:3},
		FORGE: {70:5,69:3,74:2, 85:3,86:3,87:3,88:1, 99:3,100:3,101:2, 109:3,110:3},
		TEMPLE: {75:5,76:5,74:2, 89:4,90:3,91:3,92:1, 102:4,103:2,104:3, 111:3,112:3}}},
	{"name":"The Lower World","looks":{1:2,2:2,FORGE:2,TEMPLE:2},"bosses":[6,7],"homes":{
		1: {113:5,115:4,114:3, 123:2,124:3,125:3,126:3, 139:3,140:3,141:3, 151:3,152:2},
		2: {116:5,117:4,118:3, 127:3,128:3,129:3,130:1, 142:4,143:3,144:2, 153:3,154:3},
		FORGE: {119:4,120:5,118:2, 131:4,132:3,133:3,134:1, 145:4,146:2,147:3, 155:3,156:3},
		TEMPLE: {122:5,121:5,114:2, 135:3,136:4,137:3,138:1, 148:4,149:3,150:2, 157:4,158:2}}}]
# The floor every run had before floors were random. Saved runs from then still use it.
const CLASSIC := {"world":0,"order":[1,2,FORGE,TEMPLE],"doors":{3:1,4:1,SHOP:2},"looks":{1:0,2:0,FORGE:0,TEMPLE:0},"fights":[0,4,1,5]}
const MEMORY := "user://last_floor.json"
static var rigged := {}              # the tests put a floor here to get the same one every time
var seed_text := ""
var world := 0                       # the dimension this day is in
var order: Array = []                # the four fight rooms, in the order you meet them; after them comes the boss
var doors := {}                      # which fight room the chest, the cursed room and the shop hang on
var looks := {}                      # how each fight room looks today
var fights: Array = []               # who waits in them, in the order of ARENAS
var traps: Array = []                # the rooms that hold a trap
var hidden := 0                      # the fight room whose rock is hollow. The secret room is behind it
var broken: Array = []               # the rooms whose rock you have blown up
var corn: Array = []                 # the rooms where the last monster leaves a corn kernel
var day := 1
var _tomorrow := {}

var player := PLAYER_MAX
var foes: Array = []   # hearts left of everybody in this room, by seat
var jelly: int:        # and of the first two by name
	get:
		return foes[0] if foes else 0
	set(left):
		foes[0] = left
var twin: int:
	get:
		return foes[1] if foes.size() > 1 else 0
	set(left):
		foes[1] = left
var level := 1
var bag := {}          # how many you own of each item (items.gd). There is no limit
var used := {}         # how often you have used each power today
var freeze := 0.
var blast := 0.
var bitten := 0        # what your fangs have collected since they last healed you
var stopped := 0       # how many hits your umbrellas have stopped in this room
var fuse := 0          # how many hits since the last firework

func count(item: int) -> int:
	return bag.get(item,0)

func own(item: int, many := 1) -> void:
	bag[item] = count(item)+many
	if item == Items.CORE and player > 0:
		player = mini(most(),player+many)

# An item is used up, like a shield that took a hit.
func lose(item: int) -> bool:
	if count(item) == 0:
		return false
	bag[item] -= 1
	if bag[item] == 0:
		bag.erase(item)
	return true

# How many hearts you can have.
func most() -> int:
	return PLAYER_MAX+count(Items.CORE)

# What a touch of the sun costs, on its way out and on its way back.
func damage(returning: bool) -> int:
	return 1+count(Items.FLARE if returning else Items.LENS)+count(Items.PIGGY)*floori(coins/20.)

# What a popcorn does to everybody around it, and how far that is.
func bang() -> int:
	return BANG+2*count(Items.BUTTER)

func bang_reach() -> float:
	return 2.1+.4*count(Items.BUTTER)

# An umbrella stops one hit in every room.
func shelter() -> bool:
	if stopped >= count(Items.UMBRELLA):
		return false
	stopped += 1
	return true

# Every fifth hit sets off your fireworks. This is what they do to everybody.
func light_fuse() -> int:
	if count(Items.FIREWORK) == 0:
		return 0
	fuse = (fuse+1)%5
	return 2*count(Items.FIREWORK) if fuse == 0 else 0

# You can use a power once a day for each one you own.
func charges(power: int) -> int:
	return count(power)-used.get(power,0)

func activate(power: int) -> bool:
	if depleted() or charges(power) <= 0 or power == Items.FREEZE and freeze > 0.:
		return false
	used[power] = used.get(power,0)+1
	if power == Items.FREEZE:
		freeze = 3.
	else:
		blast = .55
	return true

const NAMES := ["LSD","Shrooms","Ketamine","Cocaine","Pink cocaine","Weed"]
const FEEL := ["Color shift","Moving patterns","Double vision","Racing pulse","Unstable mix","Green haze"]
const GIFTS := 6
const CORN := 2                      # so many rooms of a floor have a kernel in them
const BANG := 3                      # what a popcorn does
var gifts: Array = []                # the treasures of this day: one in the chest, three in the shop, one from the boss and one in the secret room
var sold: Array = []                 # what you have bought today, once for each time
var substance := 0                   # which pill lies on this floor
var pocket: Array = []               # the pills you carry. You take the first one
var active_effect := -1
var mix_seed := 0.
var prize := Items.SHIELD            # the small thing that lies next to the coins in the chest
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
var _rooms: Array = []               # the hearts of everybody in every room

func _init() -> void:
	new_seed()
	bag = {Items.KERNEL:1}
	level = order[0]
	foes = _rooms[level-1].duplicate()

# How many hearts a monster has. The more of them, the smaller they are. Every new day gives each of them one more.
static func full(who: int, many := 1, morning := 1) -> int:
	return BOSS_MAX+BOSS_MORE*(morning-1) if who in BOSSES else HEARTS[many-1]+morning-1

func cast_in(room: int) -> Array:
	if room == ECLIPSE:
		return [BOSSES[looks.get(ECLIPSE,0)]]
	var place := ARENAS.find(room)
	return [] if place < 0 else POOL[fights[place]]

static func empty(hearts: Array) -> bool:
	return hearts.all(func(left: int) -> bool: return left == 0)

# --- The floor ---

# A room, its look and its dimension in one number: 2 is Moon Court, 12 the same court in its second look, 22 in its third,
# and 102 is what stands there in the second dimension.
func place(room := level) -> int:
	return place_in(today(),room)

static func place_in(plan: Dictionary, room: int) -> int:
	return room+10*int(plan.looks.get(room,0))+(100*int(plan.get("world",0)) if room in ARENAS else 0)

static func world_of(morning: int) -> int:
	return ((morning-1)/SPAN)%WORLDS.size()

# Where you came from. The first room of a floor has nothing behind it.
func back(room := level) -> int:
	if room in SIDES:
		return doors[room]
	if room == SECRET:
		return hidden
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
	return ([back(room),onward(room)]+side_doors(room)+([SECRET] if room == hidden and found() else [])).filter(func(to: int) -> bool: return to > 0)

# Have you blown up the right rock?
func found() -> bool:
	return hidden in broken

func blow_rock() -> bool:
	if level not in ARENAS or level in broken:
		return false
	broken.append(level)
	return true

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
		plan = one_floor(dice,morning)
		plan.looks[ECLIPSE] = boss_of(text,morning)
		if unlike(plan,before):
			break
	return plan

# The first letter of the seed says which boss of a dimension comes first, and after that they take turns.
static func boss_of(text: String, morning: int) -> int:
	var here: Array = WORLDS[world_of(morning)].bosses
	return here[posmod(Seed.LETTERS.find(text.left(1))+morning,here.size())]

# The website draws the map of any seed with a copy of this in docs/site.js. Change both together.
static func one_floor(dice: RandomNumberGenerator, morning := 1) -> Dictionary:
	var here := world_of(morning)
	var path := Seed.shuffle(dice,ARENAS)
	# The first room has space for two doors at its sides, the others for one. The shop waits until you have earned something.
	var hooks := {SHOP:Seed.pick(dice,path.slice(1))}
	var free: Array = Seed.shuffle(dice,([path[0]]+path).filter(func(room: int) -> bool: return room != hooks[SHOP]))
	hooks[3] = free[0]
	hooks[4] = free[1]
	var faces := {}
	for room in ARENAS:
		faces[room] = dice.randi_range(0,WORLDS[here].looks[room]-1)
	# Never the same fight twice. The rooms with the fewest to choose from draw first.
	var many := crowds(dice,morning)
	var hand := {}
	for room in [1,FORGE,TEMPLE,2]:
		hand[room] = draw(dice,WORLDS[here].homes[room],many[path.find(room)],hand.values())
	return {"world":here,"order":path,"doors":hooks,"looks":faces,"fights":ARENAS.map(func(room: int) -> int: return hand[room]),
		"prize":dice.randi_range(Items.SHIELD,Items.PILL),"pill":dice.randi_range(0,NAMES.size()-1),
		"gifts":Seed.shuffle(dice,Items.TREASURES).slice(0,GIFTS),"traps":Seed.shuffle(dice,(path.slice(1) if here == 0 else [])+[4]).slice(0,RIGGED),
		# The secret hides in a room that has room for it on the map.
		"hidden":Seed.pick(dice,path.filter(func(room: int) -> bool: return hooks.values().count(room) < 2)),"corn":Seed.shuffle(dice,path).slice(0,CORN)}

# How many monsters wait in each of the four rooms. On the first day in a dimension you meet one, then two and three in either order,
# and three or four in front of the boss. The second day begins with two or three, and so does every day once you have seen them all.
static func crowds(dice: RandomNumberGenerator, morning: int) -> Array:
	if morning%SPAN == 1 and morning <= SPAN*WORLDS.size():
		return [1]+Seed.shuffle(dice,[2,3])+[dice.randi_range(3,4)]
	return [dice.randi_range(2,3)]+Seed.shuffle(dice,[3,dice.randi_range(3,4)])+[4]

# One fight that belongs in a room, with so many monsters.
static func draw(dice: RandomNumberGenerator, homes: Dictionary, many: int, taken: Array) -> int:
	var hat := []
	for fight in homes:
		if POOL[fight].size() == many and fight not in taken:
			for i in homes[fight]:
				hat.append(fight)
	return Seed.pick(dice,hat)

static func unlike(plan: Dictionary, before: Dictionary) -> bool:
	if before.is_empty() or plan.get("world",0) != before.get("world",0):
		return true
	for i in ARENAS.size():
		var room: int = ARENAS[i]
		if plan.order[i] == before.order[i] or plan.looks[room] == before.looks[room]:
			return false
	return opener(plan) != opener(before) and plan.looks.get(ECLIPSE,0) != before.looks.get(ECLIPSE,0)

static func opener(plan: Dictionary) -> int:
	return plan.fights[ARENAS.find(plan.order[0])]

func settle(plan: Dictionary) -> void:
	world = plan.get("world",0)
	order = plan.order
	doors = plan.doors
	looks = plan.looks
	fights = plan.fights
	traps = plan.get("traps",[])
	hidden = plan.get("hidden",0)
	corn = plan.get("corn",[])
	broken = []
	prize = plan.get("prize",randi_range(Items.SHIELD,Items.PILL))
	substance = plan.get("pill",randi_range(0,NAMES.size()-1))
	gifts = plan.get("gifts",[])
	if gifts.is_empty():
		gifts = Items.TREASURES.duplicate()
		gifts.shuffle()
		gifts = gifts.slice(0,GIFTS)
	_tomorrow = {}
	fill()

func today() -> Dictionary:
	return {"world":world,"order":order,"doors":doors,"looks":looks,"fights":fights}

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
		note.store_string(JSON.stringify([order,ARENAS.map(func(room: int) -> int: return looks[room]),fights,[looks.get(ECLIPSE,0)]]))

static func recall() -> Dictionary:
	if not FileAccess.file_exists(MEMORY):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(MEMORY)) != OK or not json.data is Array or json.data.size() not in [3,4]:
		return {}
	var lists: Array = json.data.map(numbers)
	if lists.slice(0,3).any(func(list: Array) -> bool: return list.size() != ARENAS.size()) or not ARENAS.has(lists[0][0]):
		return {}
	var faces := {}
	for i in ARENAS.size():
		faces[ARENAS[i]] = lists[1][i]
	faces[ECLIPSE] = lists[3][0] if lists.size() > 3 and lists[3].size() == 1 else 0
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
	for room in range(1,SECRET+1):
		var cast := cast_in(room)
		_rooms.append(cast.map(func(who: int) -> int: return full(who,cast.size(),day)))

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
	return player == 0 or empty(foes)

# A trap works until its room is cleared, and in the cursed room until you have the crystal.
func trapped(room := level) -> bool:
	if room not in traps:
		return false
	return claimed&8 == 0 if room == 4 else not (depleted() if room == level else empty(_rooms[room-1]))

func time_until_refill(flight_left: float) -> float:
	return maxf(_empty_left, flight_left if _waiting_for_catch else 0.)

func hit_player() -> void:
	if depleted():
		return
	player -= 1
	if player == 0 and lose(Items.EGG):
		player = most()
		risen.emit()
	_after_hit()

# The cursed room never takes your last heart, not at its door and not with its thorns.
func prick() -> bool:
	if player <= 1:
		return false
	player -= 1
	changed.emit()
	return true

func hit_foe(seat := 0, returning := false, nova := false) -> void:
	wound(2 if nova else damage(returning),seat)

func wound(hearts: int, seat := 0) -> void:
	if depleted() or seat >= foes.size() or foes[seat] == 0:
		return
	foes[seat] = maxi(0,foes[seat]-hearts)
	if foes[seat] == 0:
		xp += KILL_XP*(5 if level == ECLIPSE else 1)
		bitten += count(Items.FANG)
		while bitten >= BITE and player < most():
			bitten -= BITE
			player += 1
		# A fang that is full waits until you need it.
		bitten = mini(bitten,BITE)
		if active_effect >= 0 and depleted():
			if combat_time >= MIN_COMBAT:
				clear_met = true
				if trip_seconds <= 0.:
					active_effect = -1
	_after_hit()

func take(kind: int) -> bool:
	if player == 0:
		return false
	if kind in [Items.COIN,Items.HEART]:
		return collect(kind == Items.HEART)
	if kind == Items.PILL:
		pocket.append(substance)
	else:
		own(kind)
	return true

func use_pill() -> bool:
	if pocket.is_empty() or player == 0 or active_effect >= 0:
		return false
	active_effect = pocket.pop_front()
	mix_seed = randf()
	good = randf() < .5
	trip_seconds = DURATION
	clear_met = false
	combat_time = 0.
	effect_age = 0.
	return true

func speed() -> float:
	return (1.+.12*count(Items.SHOES))*(1. if active_effect < 0 else (1.35 if good else .7))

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

func collect(heart: bool) -> bool:
	if player == 0 or (heart and player >= most()):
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
	changed.emit()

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
	pocket = []
	active_effect = -1
	bag = {Items.KERNEL:1}
	bitten = 0
	fuse = 0
	trip_seconds = 0.
	coins = 0
	xp = 0
	new_seed(wish)
	new_morning()

# The boss is gone and the sun is up. You keep what you carry, and the rooms are dealt again.
func sunrise() -> void:
	var plan := tomorrow()
	day += 1
	settle(plan)
	new_morning()

func new_morning() -> void:
	claimed = 0
	used = {}
	sold = []
	_arrive(order[0],true)

func map_flags() -> int:
	var flags := claimed
	for i in [0,1,FORGE-1,TEMPLE-1,ECLIPSE-1]:
		if empty(foes if level == i+1 else _rooms[i]):
			flags |= 1<<i
	return flags

func rewarded() -> bool:
	return (claimed & (1<<(level-1))) != 0

func claim() -> bool:
	if level not in [3,4,SECRET] or rewarded():
		return false
	claimed |= 1<<(level-1)
	if level != 3:
		xp += 20
	return true

# Straight to a later day, with what the chests and the bosses before it would have given you.
func skip_to(morning: int) -> void:
	var plan := {}
	for one in range(1,morning+1):
		plan = lay_out(seed_text,one,plan)
		if one < morning:
			own(plan.gifts[0])
			own(plan.gifts[4])
			coins += 8
	day = morning
	settle(plan)
	player = most()
	new_morning()

func enter_portal(destination := 0) -> void:
	var out := ways()
	if destination == 0:
		destination = out[0]
	if destination not in out:
		return
	# In the middle of a fight only the way back is open, and the boss's door is shut.
	if not portal_open and (depleted() or level not in ARENAS or destination != back()):
		return
	if level == ECLIPSE:
		sunrise()
		return
	if destination == 4 and (claimed & 8) == 0:
		if player <= 1:
			return
		player -= 1
	_rooms[level-1] = foes.duplicate()
	_arrive(destination,false)

func _arrive(destination: int, fresh_run: bool) -> void:
	freeze = 0.
	blast = 0.
	stopped = 0
	combat_time = 0.
	level = destination
	foes = _rooms[level-1].duplicate()
	portal_open = depleted()
	entered.emit(fresh_run)
	changed.emit()
