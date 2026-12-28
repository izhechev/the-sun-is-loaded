extends RefCounted
# Everything you can pick up, by number. Items have no limit: two of a kind do twice as much as one, and ten do ten times as much.
# This is only the list. health.gd counts damage and hearts with it, and first_throw.gd does everything else.
enum { COIN, HEART, FLARE, SHIELD, PILL, FREEZE, NOVA, TRIPLE, FAT, COFFEE, LENS, CORE, MAGNET, CLOVER, SPRING, SHOES, ICE, FANG, CACTUS, PRISM, CHILI, KERNEL,
	BABY, BUTTER, COB, MAP, PIGGY, EGG, UMBRELLA, GLOBE, HONEY, FIREWORK }
# What it is called, what it does, what the shop asks for it, and the colour of its light. The models are in Sculpt/items.py, under the same names.
const ALL := {
	FLARE: {"name":"Twinflare","does":"+1 damage on the way back","price":6,"hue":Color("ffa030")},
	SHIELD: {"name":"Shield","does":"Blocks one hit","price":3,"hue":Color("4fd0ff")},
	FREEZE: {"name":"Solar Eclipse","does":"Stops time for 3 seconds, once a day","price":6,"hue":Color("8fe4ff")},
	NOVA: {"name":"Supernova","does":"Hits everybody for 2, once a day","price":6,"hue":Color("ff7a2a")},
	TRIPLE: {"name":"Triple Sun","does":"Two more suns with every throw","price":9,"hue":Color("ffc94a")},
	FAT: {"name":"Fat Sun","does":"A bigger sun hits more","price":6,"hue":Color("ffb02e")},
	COFFEE: {"name":"Espresso","does":"Your sun flies faster","price":6,"hue":Color("e0a070")},
	LENS: {"name":"Magnifying Glass","does":"+1 damage on the way out","price":8,"hue":Color("9fe0ff")},
	CORE: {"name":"Big Heart","does":"Room for one more heart","price":7,"hue":Color("ff5a6e")},
	MAGNET: {"name":"Magnet","does":"Loot comes to you","price":3,"hue":Color("ff5a5a")},
	CLOVER: {"name":"Lucky Clover","does":"One more coin from every monster","price":5,"hue":Color("6fe87a")},
	SPRING: {"name":"Springs","does":"One more jump in the air","price":3,"hue":Color("5ae0e0")},
	SHOES: {"name":"Sneakers","does":"You walk faster","price":4,"hue":Color("ff8ac0")},
	ICE: {"name":"Ice Cube","does":"Your first hit freezes a monster","price":5,"hue":Color("a8ecff")},
	FANG: {"name":"Vampire Fang","does":"Every fourth monster you beat heals you","price":6,"hue":Color("ff4a6a")},
	CACTUS: {"name":"Cactus","does":"Whoever hits you loses 2 hearts","price":4,"hue":Color("7ae070")},
	PRISM: {"name":"Prism","does":"Every hit jumps to one more monster","price":6,"hue":Color("d8a0ff")},
	CHILI: {"name":"Chili","does":"Whatever you hit burns for 1 more","price":6,"hue":Color("ff5030")},
	KERNEL: {"name":"Corn Kernel","does":"Throw it, then hit it with your sun","price":2,"hue":Color("ffd24a")},
	BABY: {"name":"Baby Sun","does":"Hits somebody every 4 seconds","price":8,"hue":Color("ffc83a")},
	BUTTER: {"name":"Butter","does":"Popcorn hits wider and for 2 more","price":5,"hue":Color("ffe27a")},
	COB: {"name":"Corn Cob","does":"Every fight you win leaves a kernel","price":6,"hue":Color("ffd24a")},
	MAP: {"name":"Treasure Map","does":"Shows every room. More coins in rocks","price":4,"hue":Color("f0c080")},
	PIGGY: {"name":"Piggy Bank","does":"+1 damage for every 20 coins you carry","price":7,"hue":Color("ff9ac0")},
	EGG: {"name":"Phoenix Egg","does":"You fall, and get up again. Once","price":9,"hue":Color("ff8a3a")},
	UMBRELLA: {"name":"Umbrella","does":"Blocks the first hit in every room","price":8,"hue":Color("6ac8ff")},
	GLOBE: {"name":"Snow Globe","does":"Time stops for 2 seconds when you get hit","price":6,"hue":Color("bfe6ff")},
	HONEY: {"name":"Honey","does":"Whatever you hit is slow for 2 seconds","price":6,"hue":Color("ffb030")},
	FIREWORK: {"name":"Firework","does":"Every fifth hit explodes for 2","price":7,"hue":Color("ff7ad8")},
}
# What the chest, the shop, the boss and the secret room can hold. A shield is gone after one hit and a kernel after one bang, so they are no treasures.
const TREASURES := [FLARE,FREEZE,NOVA,TRIPLE,FAT,COFFEE,LENS,CORE,MAGNET,CLOVER,SPRING,SHOES,ICE,FANG,CACTUS,PRISM,CHILI,
	BABY,BUTTER,COB,MAP,PIGGY,EGG,UMBRELLA,GLOBE,HONEY,FIREWORK]

const LAST := FIREWORK

static func is_item(kind: int) -> bool:
	return ALL.has(kind)
