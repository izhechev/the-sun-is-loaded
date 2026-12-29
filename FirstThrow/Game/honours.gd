extends RefCounted
# What you have done, in all your runs together. It stays when you fall. Some of it brings somebody new to the shelf where you choose who you are.
# first_throw.gd says what happens, this keeps count, and honours_page.gd shows it.
signal earned(id: String)
signal closer(id: String)    # a boss is down, and you are one step closer to this
const Heroes := preload("res://heroes.gd")
const PATH := "user://honours.json"
# `of` is how many it takes, `counts` what is counted, and `hero` who comes along. A secret one only says what it was when you have it.
const ALL := {
	"boss": {"name":"Good morning","does":"Beat 25 bosses","icon":"sun","counts":"bosses","of":25,"hero":Heroes.LUNA},
	"secret": {"name":"Behind the rock","does":"Find 30 secret rooms","icon":"corn","counts":"secrets","of":30,"hero":Heroes.POPPY},
	"fair": {"name":"Step right up","does":"Beat the bosses of the Night Fair 25 times","icon":"boss","counts":"fair","of":25,"hero":Heroes.YANA},
	"babuger": {"name":"Winter is over","does":"Beat Babuger 50 times","icon":"boss","counts":"babuger","of":50,"hero":Heroes.ZVANKO},
	"lower": {"name":"All the way down","does":"Beat the bosses of the Lower World 50 times","icon":"boss","counts":"lower","of":50,"hero":Heroes.ECHO},
	"umbra": {"name":"Lights out","does":"Beat Umbra 50 times","icon":"boss","counts":"umbra","of":50},
	"kukurigu": {"name":"Five more minutes","does":"Beat Kukurigu 50 times","icon":"boss","counts":"kukurigu","of":50},
	"lamya": {"name":"Three against one","does":"Beat Lamya 50 times","icon":"boss","counts":"lamya","of":50},
	"big_top": {"name":"The show is over","does":"Beat the Big Top 50 times","icon":"boss","counts":"big_top","of":50},
	"puppeteer": {"name":"No strings attached","does":"Beat the Puppeteer 50 times","icon":"boss","counts":"puppeteer","of":50},
	"torbalan": {"name":"Not under my bed","does":"Beat Torbalan 50 times","icon":"boss","counts":"torbalan","of":50},
	"marta": {"name":"Happy spring","does":"Beat Baba Marta 50 times","icon":"boss","counts":"marta","of":50},
	"penko": {"name":"The customer is king","does":"Beat Bai Penko 25 times","icon":"coin","counts":"penko","of":25},
	"sun": {"name":"The sun is loaded","does":"Beat the Black Sun","icon":"sun","counts":"black_sun","of":1},
	"suns": {"name":"Every single morning","does":"Beat the Black Sun 25 times","icon":"sun","counts":"black_sun","of":25},
	"home": {"name":"Everybody came home","does":"Beat the Black Sun with all six characters","icon":"star","counts":"home","of":6},
	"shadows": {"name":"Shadow boxing","does":"Beat 25 shadows in the Last Sky","icon":"boss","counts":"shadows","of":25},
	"everyone": {"name":"Nobody left to beat","does":"Beat 500 bosses","icon":"boss","counts":"bosses","of":500},
	"arm": {"name":"Good arm","does":"Beat 1,000 monsters","icon":"sun","counts":"beaten","of":1000},
	"strong_arm": {"name":"Strong arm","does":"Beat 10,000 monsters","icon":"sun","counts":"beaten","of":10000},
	"kinds": {"name":"Zoologist","does":"Beat all 42 kinds of monsters","icon":"sun","counts":"kinds","of":42},
	"ten": {"name":"One more morning","does":"Reach day 10","icon":"star"},
	"twenty": {"name":"Endless summer","does":"Reach day 20","icon":"star"},
	"clean": {"name":"Not a scratch","does":"Get through a whole day without being hit","icon":"heart"},
	"dance": {"name":"Dancer","does":"Beat 10 bosses without being hit","icon":"heart","counts":"danced","of":10},
	"nerve": {"name":"Nerves of steel","does":"Beat 10 bosses with your last heart","icon":"heart","counts":"nerves","of":10},
	"quick": {"name":"In a hurry","does":"Beat a boss in less than 20 seconds","icon":"star"},
	"poor": {"name":"Empty hands","does":"Beat the boss of day 2 without a single treasure","icon":"heart"},
	"line": {"name":"Line them up","does":"Hit four monsters with one throw, 50 times","icon":"sun","counts":"lined","of":50},
	"movie": {"name":"Movie night","does":"Hit four monsters with one popcorn, 25 times","icon":"corn","counts":"movies","of":25},
	"wide": {"name":"Open wide","does":"Throw into 250 open mouths","icon":"boss","counts":"fed","of":250},
	"sender": {"name":"Return to sender","does":"Hit back 500 things they throw","icon":"star","counts":"parried","of":500},
	"slip": {"name":"Slippery","does":"Dodge 5,000 attacks","icon":"star","counts":"dodged","of":5000},
	"crystal": {"name":"Worth it","does":"Take the crystal out of the thorns 50 times","icon":"heart","counts":"crystals","of":50},
	"born": {"name":"Twice born","does":"Get up from a Phoenix Egg 10 times","icon":"heart","counts":"born","of":10},
	"rich": {"name":"Heavy pockets","does":"Carry 200 coins","icon":"coin"},
	"customer": {"name":"Best customer","does":"Spend 2,500 coins in the shop","icon":"coin","counts":"spent","of":2500},
	"bag": {"name":"Nothing stays here","does":"Carry 25 different treasures","icon":"coin"},
	"same": {"name":"Too much of a good thing","does":"Carry ten of the same treasure","icon":"coin"},
	"museum": {"name":"The whole collection","does":"Find all 77 treasures","icon":"coin","counts":"found","of":77},
	"strong": {"name":"Heavy hand","does":"Get to 100 damage","icon":"sun"},
	"huge": {"name":"That hurt","does":"Do 500 damage with one hit","icon":"sun"},
	"pill": {"name":"What was that?","does":"Take 100 pills","icon":"pill","counts":"pills","of":100},
	"stamps": {"name":"Stamp collection","does":"Take MDMA with all six stamps in one run","icon":"pill"},
	"cast": {"name":"The whole cast","does":"Beat Baba Marta with all six characters","icon":"boss","counts":"cast","of":6},
	"everybody": {"name":"Everybody is here","does":"Unlock all six characters","icon":"star"},
	"falls": {"name":"Tomorrow is another day","does":"Fall 100 times","icon":"heart","counts":"falls","of":100,"secret":true},
	"knock": {"name":"Is anybody in there?","does":"Knock on solid rock 200 times","icon":"corn","counts":"knocked","of":200,"secret":true},
	"window": {"name":"Just looking","does":"Leave the shop with 100 coins and buy nothing","icon":"coin","secret":true},
	"never": {"name":"Never again","does":"Beat five bosses during a comedown","icon":"pill","counts":"never","of":5,"secret":true},
	"wrong": {"name":"Wrong one","does":"Have 50 bad trips","icon":"pill","counts":"bad","of":50,"secret":true},
	"eclipse": {"name":"Total eclipse","does":"Beat the Black Sun without being hit","icon":"heart","secret":true},
	"flow": {"name":"In the flow","does":"Hit 32 beats in a row as MC Echo","icon":"star","secret":true},
}
const BOSSES := ["umbra","kukurigu","babuger","lamya","big_top","puppeteer","torbalan","marta","black_sun","penko"]   # in the order of CHIEFS in health.gd
const LISTS := ["kinds","cast","found","home"]      # of these every one counts once
var path := PATH
var asleep := true          # in a practice run and in the tests nobody keeps count
var got := []               # in the order in which you got them
var counts := {}            # how many of what
var seen := {}              # and which ones, for the lists
var fresh := []             # whoever has come to the shelf and hasn't been looked at yet
var stale := false

func has(id: String) -> bool:
	return id in got

func earn(id: String) -> void:
	if asleep or has(id) or not ALL.has(id):
		return
	got.append(id)
	stale = true
	if ALL[id].has("hero"):
		fresh.append(ALL[id].hero)
	earned.emit(id)
	if Heroes.ALL.size() == range(Heroes.ALL.size()).filter(open_to).size():
		earn("everybody")
	save()

# So much more of something. Whatever has enough of it is earned.
func add(what: String, many := 1) -> void:
	if asleep or many <= 0:
		return
	counts[what] = mini(1000000,counts.get(what,0)+many)
	stale = true
	settle(what)

# One more kind of something, if it is a new one.
func collect(what: String, which: int) -> void:
	if asleep or which in seen.get(what,[]):
		return
	seen[what] = seen.get(what,[])+[which]
	stale = true
	settle(what)

# A boss is beaten. Afterwards you see how far you are with what matters most: somebody who could still join you, or else this boss.
func fell(chief: int, who: int) -> void:
	if asleep:
		return
	var name: String = BOSSES[chief]
	var before := got.size()
	add(name)
	add("bosses")
	if name in ["big_top","puppeteer"]:
		add("fair")
	elif name in ["torbalan","marta"]:
		add("lower")
	if name == "marta":
		collect("cast",who)
	if name == "black_sun":
		collect("home",who)
	if got.size() == before:
		var near := ALL.keys().filter(func(id: String) -> bool: return not has(id) and ALL[id].get("counts","") in [name,"bosses","fair" if name in ["big_top","puppeteer"] else name,"lower" if name in ["torbalan","marta"] else name] and id != "everyone")
		near.sort_custom(func(a: String, b: String) -> bool: return int(ALL[a].has("hero"))*2+int(ALL[a].counts != "bosses") > int(ALL[b].has("hero"))*2+int(ALL[b].counts != "bosses"))
		for id in near.slice(0,2):
			closer.emit(id)
	save()

func settle(what: String) -> void:
	for id in ALL:
		if ALL[id].get("counts","") == what and so_far(id) >= ALL[id].of:
			earn(id)

func so_far(id: String) -> int:
	var what: String = ALL[id].get("counts","")
	return mini(ALL[id].get("of",1),seen.get(what,[]).size() if what in LISTS else counts.get(what,0))

# Sunny is always there. Everybody else comes with something you have done.
func open_to(who: int) -> bool:
	return who == Heroes.SUNNY or key_to(who) in got

# What brings somebody to the shelf.
static func key_to(who: int) -> String:
	for id in ALL:
		if ALL[id].get("hero",-1) == who:
			return id
	return ""

# --- On paper ---

func save() -> void:
	if asleep or not stale:
		return
	var file := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not file:
		return
	file.store_string(JSON.stringify({"version":1,"got":got,"counts":counts,"seen":seen,"fresh":fresh}))
	file.close()
	if DirAccess.rename_absolute(path+".tmp",path) == OK:
		stale = false

# Whatever makes no sense in the file is left out, and the rest still counts.
func recall() -> void:
	got = []
	counts = {}
	seen = {}
	fresh = []
	stale = false
	if not FileAccess.file_exists(path):
		return
	var file := FileAccess.open(path,FileAccess.READ)
	if not file or file.get_length() > 65536:
		return
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK or not json.data is Dictionary:
		return
	var d: Dictionary = json.data
	if d.get("got") is Array:
		for id in d.got:
			if id is String and ALL.has(id) and id not in got:
				got.append(id)
	if d.get("counts") is Dictionary:
		for what in d.counts:
			if what is String and whole(d.counts[what],1000000):
				counts[what] = int(d.counts[what])
	if d.get("seen") is Dictionary:
		for what in LISTS:
			if d.seen.get(what) is Array:
				var list := []
				for which in d.seen[what]:
					if whole(which,1000) and int(which) not in list:
						list.append(int(which))
				seen[what] = list
	if d.get("fresh") is Array:
		for who in d.fresh:
			if whole(who,Heroes.ALL.size()-1) and open_to(int(who)) and int(who) not in fresh:
				fresh.append(int(who))

static func whole(value: Variant, most: int) -> bool:
	return (value is float or value is int) and value >= 0 and value <= most and value == floor(value)
