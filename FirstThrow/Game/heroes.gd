extends RefCounted
# Everybody you can play: what they throw, what they carry when a run begins, and how they get about.
# The weapons are scripts in heroes/ (and sun.gd), the hands are in art/heroes, and the figures come from Sculpt/heroes.py.
const Items := preload("res://items.gd")
enum { SUNNY, LUNA, ZVANKO, POPPY, ECHO, YANA }
# `thing` is what the hints call the weapon, `cry` what they tell you to do with it. `holds` means that it stays in the hand.
# `shot` is the sound of a throw, and `skill` says what you have to be good at.
const ALL := [
	{"name":"Sunny","weapon":"The sun","does":"Flies out and comes home, and hits on both ways","skill":"Step aside before it comes back, and it hits somebody else",
		"thing":"sun","cry":"Throw the sun","script":"res://sun.gd","hand":"res://art/glove.glb","holds":false,"shot":"","hearts":3,"speed":1.,"bag":{Items.KERNEL:1},"coins":0,
		"gift":"One corn kernel","hue":Color("ffc23c")},
	{"name":"Luna","weapon":"The moon","does":"Flies a wide round and hits everybody in front of you","skill":"The more of them, the better","thing":"moon","cry":"Throw the moon",
		"script":"res://heroes/crescent.gd","hand":"res://art/heroes/moon.glb","holds":false,"shot":"moon_out","hearts":3,"speed":1.,"bag":{Items.KERNEL:1,Items.SPRING:1},"coins":0,
		"gift":"Springs: jumps twice","hue":Color("9fbcff")},
	{"name":"Zvanko","weapon":"The bell","does":"Lands, rings, and hits everybody close by. Then comes the echo","skill":"Throw it between two of them","thing":"bell","cry":"Throw the bell",
		"script":"res://heroes/bell.gd","hand":"res://art/heroes/bell.glb","holds":false,"shot":"bell_out","hearts":4,"speed":.88,"bag":{Items.KERNEL:1,Items.SHIELD:1},"coins":0,
		"gift":"Four hearts and a shield, but slow","hue":Color("ffa24a")},
	{"name":"Poppy","weapon":"Popcorn","does":"Eight at once. They spread, so go close","skill":"Everything hits when you stand right in front of them","thing":"popcorn","cry":"Shoot popcorn",
		"script":"res://heroes/popper.gd","hand":"res://art/heroes/corn.glb","holds":true,"shot":"corn_shot","hearts":3,"speed":1.05,"bag":{Items.KERNEL:4},"coins":0,
		"gift":"Four corn kernels","hue":Color("ff6a70")},
	{"name":"MC Echo","weapon":"The microphone","does":"Notes on the beat hit much harder","skill":"Stay on the beat, and the flow makes you stronger","thing":"song","cry":"Sing",
		"script":"res://heroes/mic.gd","hand":"res://art/heroes/mic.glb","holds":true,"shot":"mic_note","hearts":2,"speed":1.15,"bag":{Items.KERNEL:1},"coins":10,
		"gift":"Ten coins and quick feet, but two hearts","hue":Color("b48aff")},
	{"name":"Yana","weapon":"The yo-yo","does":"Hold the button, and it stays out and grinds","skill":"It follows your eyes. Let go, and it comes home","thing":"yo-yo","cry":"Throw the yo-yo",
		"script":"res://heroes/yoyo.gd","hand":"res://art/heroes/yoyo.glb","holds":false,"shot":"yoyo_out","hearts":3,"speed":1.,"bag":{Items.KERNEL:1,Items.MAGNET:1},"coins":0,
		"gift":"A magnet: loot comes to her","hue":Color("ff8ab8")},
]

static func weapon(who: int) -> Node3D:
	return load(ALL[who].script).new()

# The hints were written for the sun. This says the same about somebody else's weapon.
static func put(words: String, who: int) -> String:
	if who == SUNNY or "in the sun" in words or "ray of" in words:
		return words
	var thing: String = ALL[who].thing
	return words.replace("Throw the sun",ALL[who].cry).replace("your sun","your "+thing).replace("The sun","The "+thing).replace("the sun","the "+thing)

# What one hit costs, the way it stands next to your coins: on the way out, and on the way back if that is something else.
static func harm(who: int, out: int, back: int) -> Array:
	match who:
		LUNA: return [roundi(.85*(out+back))]
		ZVANKO: return [roundi(.88*out),roundi(.62*back)]
		POPPY: return [maxi(1,roundi(.10*(out+back)))]
		ECHO: return [roundi(.09*(out+back)),roundi(.24*(out+back))]
		YANA: return [roundi(.27*out),roundi(.50*back)]
	return [out,back]

# And a word for it: a handful of popcorn is eight times as much.
static func unit(who: int) -> String:
	return "× 8 DMG" if who == POPPY else "DMG"
