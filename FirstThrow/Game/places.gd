extends RefCounted
# Every place there is: its name, the colour of its signs, the light of its portal, the mood of its air and its picture.
# A place is numbered by its room. A fight room can have a second look, 10 higher, and a third, 20 higher.
const ALL := {
	1: {"name":"Glasshouse","ink":Color("7df0b8"),"glow":Color("4df0a8"),"view":preload("res://art/views/1.webp"),
		"air":{"ambient":"f2f2ff","light":.80,"haze":"b0dfdc","fog":.0006,"exposure":.64,"contrast":1.04,"colour":1.30}},
	11: {"name":"Night Garden","ink":Color("8affdc"),"glow":Color("28e8c4"),"view":preload("res://art/views/11.webp"),
		"air":{"ambient":"6a8ce0","light":.52,"haze":"123048","fog":.002,"exposure":.86,"contrast":1.04,"colour":1.18}},
	21: {"name":"Frost House","ink":Color("cdeeff"),"glow":Color("9cd8ff"),"view":preload("res://art/views/21.webp"),
		"air":{"ambient":"cfe2ff","light":.60,"haze":"bcd8ff","fog":.0008,"exposure":.66,"contrast":1.05,"colour":1.30}},
	2: {"name":"Moon Court","ink":Color("8accff"),"glow":Color("5ab8ff"),"view":preload("res://art/views/2.webp"),
		"air":{"ambient":"a8a0ff","light":.56,"haze":"3a2a66","fog":0.,"exposure":.80,"contrast":1.04,"colour":1.18}},
	12: {"name":"Blood Moon","ink":Color("ff6a5a"),"glow":Color("ff3222"),"view":preload("res://art/views/12.webp"),
		"air":{"ambient":"ff9aa0","light":.50,"haze":"3a0a10","fog":0.,"exposure":.80,"contrast":1.05,"colour":1.15}},
	22: {"name":"Blossom Court","ink":Color("ffb8d2"),"glow":Color("ff9cc4"),"view":preload("res://art/views/22.webp"),
		"air":{"ambient":"e6ecff","light":.58,"haze":"ffdfe0","fog":.0004,"exposure":.62,"contrast":1.05,"colour":1.34}},
	3: {"name":"Sun Vault","ink":Color("ffcb57"),"glow":Color("ffc23a"),"view":preload("res://art/views/3.webp"),
		"air":{"ambient":"ffeeda","light":.60,"haze":"ffd9a0","fog":.0008,"exposure":.66,"contrast":1.04,"colour":1.24}},
	4: {"name":"Thorn Vault","ink":Color("ee8bff"),"glow":Color("e548ff"),"view":preload("res://art/views/4.webp"),
		"air":{"ambient":"a890ff","light":.60,"haze":"4a1666","fog":.006,"exposure":.82,"contrast":1.04,"colour":1.16}},
	5: {"name":"Ember Forge","ink":Color("ff9450"),"glow":Color("ff7424"),"view":preload("res://art/views/5.webp"),
		"air":{"ambient":"b8a0ff","light":.55,"haze":"4a1420","fog":.003,"exposure":.80,"contrast":1.04,"colour":1.16}},
	15: {"name":"Ghost Forge","ink":Color("7cc8ff"),"glow":Color("3c9cff"),"view":preload("res://art/views/15.webp"),
		"air":{"ambient":"9cb4ff","light":.55,"haze":"0c2050","fog":.003,"exposure":.80,"contrast":1.04,"colour":1.14}},
	25: {"name":"Poison Forge","ink":Color("b6f24a"),"glow":Color("8cf01c"),"view":preload("res://art/views/25.webp"),
		"air":{"ambient":"c0a4ff","light":.55,"haze":"2a1048","fog":.003,"exposure":.80,"contrast":1.04,"colour":1.16}},
	6: {"name":"The Green Room","ink":Color("bdf36c"),"glow":Color("a4ec3a"),"view":preload("res://art/views/6.webp"),
		"air":{"ambient":"f0fff0","light":.62,"haze":"2f5a40","fog":.0,"exposure":.70,"contrast":1.04,"colour":1.20}},
	7: {"name":"Sunken Temple","ink":Color("6ff2ee"),"glow":Color("36e4e0"),"view":preload("res://art/views/7.webp"),
		"air":{"ambient":"c4ecff","light":.58,"haze":"1c78b0","fog":.012,"exposure":.64,"contrast":1.04,"colour":1.24}},
	17: {"name":"Black Abyss","ink":Color("8fa4ff"),"glow":Color("5a5cff"),"view":preload("res://art/views/17.webp"),
		"air":{"ambient":"8aa4ff","light":.62,"haze":"0a1038","fog":.020,"exposure":.88,"contrast":1.04,"colour":1.18}},
	27: {"name":"Kelp Forest","ink":Color("e8d06a"),"glow":Color("e0b428"),"view":preload("res://art/views/27.webp"),
		"air":{"ambient":"f4f0b0","light":.55,"haze":"5a7a1c","fog":.014,"exposure":.70,"contrast":1.05,"colour":1.18}},
	8: {"name":"Eclipse Hall","ink":Color("ff5668"),"glow":Color("ff2038"),"view":preload("res://art/views/8.webp"),
		"air":{"ambient":"ffe0bd","light":.34,"haze":"ffbf88","fog":.002,"exposure":.88,"contrast":1.03,"colour":1.05}},
	18: {"name":"Daybreak Roof","ink":Color("ffb868"),"glow":Color("ff7a3c"),"view":preload("res://art/views/18.webp"),
		"air":{"ambient":"ffe6dc","light":.60,"haze":"ffc8a0","fog":.0012,"exposure":.68,"contrast":1.04,"colour":1.26}},
	28: {"name":"Midwinter Square","ink":Color("a8ccff"),"glow":Color("6ea2ff"),"view":preload("res://art/views/28.webp"),
		"air":{"ambient":"7c86ff","light":.46,"haze":"3a3ea8","fog":.006,"exposure":.82,"contrast":1.05,"colour":1.16}},
	38: {"name":"The Thirsty Well","ink":Color("6fe8d0"),"glow":Color("2ed8b0"),"view":preload("res://art/views/38.webp"),
		"air":{"ambient":"8f86ff","light":.42,"haze":"22145e","fog":.012,"exposure":.80,"contrast":1.05,"colour":1.18}},
	9: {"name":"Popcorn Palace","ink":Color("ffe9b0"),"glow":Color("e6ecff"),"view":preload("res://art/views/9.webp"),
		"air":{"ambient":"c89aff","light":.46,"haze":"3a1040","fog":.002,"exposure":.80,"contrast":1.05,"colour":1.18}},
}
# What stands on the sign over the portal of a room that isn't there for a fight.
const SIGNS := {3:"Treasure",4:"Cursed",6:"Shop",8:"Boss",18:"Boss",28:"Boss",38:"Boss",9:"Secret"}

static func sign_of(place: int) -> String:
	return SIGNS.get(place,ALL[place].name)
