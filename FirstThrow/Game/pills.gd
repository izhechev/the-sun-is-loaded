extends RefCounted
# Everything you can swallow. What was grown or cooked can go either way, and you find out when it works. MDMA comes with a stamp:
# it always begins well, and it always ends with a comedown. The seconds only run while you fight.
# health.gd looks up what is in here with mod(): speed (yours), might (your damage), pace (what you throw), tempo (theirs), breath (between two attacks),
# size (theirs), wings (more with every throw), jumps (from one to the next), and some that are only there or not. `brief` is the line for the corner
# of the screen when the long one doesn't fit there. The stamps are in Sculpt/pills.py.
const MDMA := 6
const DOWN := 12.
const COMEDOWN := {"line":"Comedown: slow and weak","speed":.70,"might":.6}
const MIX_EVERY := 8.
const ALL := [
	{"name":"LSD","hue":Color("7a5cff"),"seconds":45.,"feel":"Fractals or a mirror",
		"good":{"line":"Two more with every throw, and every hit jumps","brief":"Three at once, hits jump","wings":2,"jumps":1},
		"bad":{"line":"Left is right, and right is left","brief":"Left is right","mirror":1}},
	{"name":"Shrooms","hue":Color("d9803a"),"seconds":45.,"feel":"Tiny or huge",
		"good":{"line":"They are tiny, and it hurts them twice as much","brief":"Tiny, twice the damage","size":.62,"might":2.},
		"bad":{"line":"They are huge","size":1.36,"might":.75}},
	{"name":"Ketamine","hue":Color("4fd6e8"),"seconds":45.,"feel":"Someone gets slow",
		"good":{"line":"They walk through syrup","tempo":.5},
		"bad":{"line":"You walk through syrup","speed":.52,"pace":.75}},
	{"name":"Cocaine","hue":Color("f4f6ff"),"seconds":40.,"feel":"Someone gets fast",
		"good":{"line":"You are half again as fast, and so is your throw","brief":"Half again as fast","speed":1.5,"pace":1.5,"might":1.25},
		"bad":{"line":"You are fast. They are faster","brief":"Fast, but they are faster","speed":1.25,"tempo":1.35}},
	{"name":"Pink cocaine","hue":Color("ff7ac2"),"seconds":48.,"feel":"New every 8 seconds","good":{},"bad":{}},
	{"name":"Weed","hue":Color("6fcf4a"),"seconds":50.,"feel":"A break, or munchies",
		"good":{"line":"Nobody is in a hurry, and a heart comes back","brief":"Nobody is in a hurry","heal":1,"breath":2.6,"tempo":.85},
		"bad":{"line":"Munchies! Snacks for 6 coins","brief":"Munchies! You are slow","eat":6,"speed":.75}},
	{"name":"MDMA","stamp":"The Networker","model":"Networker","hue":Color("5ea4f6"),"seconds":40.,"feel":"They are connected",
		"good":{"line":"What one of them feels, all of them feel","brief":"One hit hurts all of them","share":1,"might":1.25}},
	{"name":"MDMA","stamp":"The Volt","model":"Volt","hue":Color("e4eaf6"),"seconds":40.,"feel":"The battery is full",
		"good":{"line":"You are fast, and lightning strikes them","brief":"Fast, and lightning strikes","speed":1.4,"pace":1.25,"bolt":1.6}},
	{"name":"MDMA","stamp":"The Heart","model":"Love","hue":Color("ff7ab4"),"seconds":14.,"feel":"Everybody loves you",
		"good":{"line":"They love you. Nobody attacks","brief":"Nobody attacks","love":1,"might":1.2}},
	{"name":"MDMA","stamp":"The Ghost","model":"Ghost","hue":Color("d8d0ff"),"seconds":16.,"feel":"You are hardly there",
		"good":{"line":"Everything goes right through you","brief":"Nothing touches you","ghost":1,"speed":1.2}},
	{"name":"MDMA","stamp":"The Crown","model":"Crown","hue":Color("ffcf4a"),"seconds":45.,"feel":"You are on the list",
		"good":{"line":"Three more coins from everybody, and half price in the shop","brief":"More coins, half price","coins":3,"half":1,"might":1.2}},
	{"name":"MDMA","stamp":"The Diamond","model":"Diamond","hue":Color("5ae4ff"),"seconds":35.,"feel":"You scratch everything",
		"good":{"line":"Twice the damage","might":2.}},
]
# What pink cocaine goes through, in an order that depends on the pill.
const MIX := [
	{"line":"Fast!","speed":1.5,"pace":1.5},
	{"line":"Mirror!","mirror":1,"might":1.5},
	{"line":"Tiny!","size":.62,"might":2.},
	{"line":"Syrup!","tempo":.5},
	{"line":"Huge!","size":1.36},
	{"line":"Fractals!","wings":2,"jumps":1},
	{"line":"Lightning!","bolt":1.4},
	{"line":"They hurry!","tempo":1.3,"might":1.3},
]

static func title(pill: int) -> String:
	return ALL[pill].name+("   ·   "+ALL[pill].stamp if pill >= MDMA else "")

# The name on the floor and in a list.
static func short(pill: int) -> String:
	return ALL[pill].stamp if pill >= MDMA else ALL[pill].name

static func feel(pill: int, good: bool, mix: float, age: float) -> Dictionary:
	if pill == 4:
		return MIX[(int(mix*MIX.size())+int(age/MIX_EVERY)*3)%MIX.size()]
	return ALL[pill].good if good else ALL[pill].bad
