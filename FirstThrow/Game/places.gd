extends RefCounted
# Every place there is: its name, the colour of its signs, the light of its portal, the mood of its air and its picture.
# A place is numbered by its room. A fight room can have a second look, 10 higher, and a third, 20 higher.
const ALL := {
	1: {"name":"Glasshouse","ink":Color("7df0b8"),"glow":Color("4df0a8"),"view":preload("res://art/views/1.webp"),
		"air":{"ambient":"bce3ff","light":.41,"haze":"b0dfdc","fog":.0012,"exposure":.90,"contrast":1.,"colour":1.}},
	2: {"name":"Moon Court","ink":Color("8accff"),"glow":Color("5ab8ff"),"view":preload("res://art/views/2.webp"),
		"air":{"ambient":"b6b8ff","light":.42,"haze":"3a2a66","fog":0.,"exposure":.94,"contrast":1.03,"colour":1.05}},
	3: {"name":"Sun Vault","ink":Color("ffcb57"),"glow":Color("ffc23a"),"view":preload("res://art/views/3.webp"),
		"air":{"ambient":"ffdcae","light":.40,"haze":"ffd9a0","fog":.0008,"exposure":.90,"contrast":1.07,"colour":1.08}},
	4: {"name":"Thorn Vault","ink":Color("ee8bff"),"glow":Color("e548ff"),"view":preload("res://art/views/4.webp"),
		"air":{"ambient":"8a6bff","light":.42,"haze":"3a0f4a","fog":.022,"exposure":.95,"contrast":1.06,"colour":1.08}},
	5: {"name":"Ember Forge","ink":Color("ff9450"),"glow":Color("ff7424"),"view":preload("res://art/views/5.webp"),
		"air":{"ambient":"a99cff","light":.30,"haze":"4a1420","fog":.006,"exposure":.95,"contrast":1.04,"colour":1.04}},
	6: {"name":"The Green Room","ink":Color("bdf36c"),"glow":Color("a4ec3a"),"view":preload("res://art/views/6.webp"),
		"air":{"ambient":"a8e0b4","light":.34,"haze":"2f5a40","fog":.0,"exposure":.95,"contrast":1.05,"colour":1.06}},
	7: {"name":"Sunken Temple","ink":Color("6ff2ee"),"glow":Color("36e4e0"),"view":preload("res://art/views/7.webp"),
		"air":{"ambient":"9fd4ff","light":.40,"haze":"0d3f6c","fog":.030,"exposure":.94,"contrast":1.05,"colour":1.08}},
	8: {"name":"Eclipse Hall","ink":Color("ff5668"),"glow":Color("ff2038"),"view":preload("res://art/views/8.webp"),
		"air":{"ambient":"ffe0bd","light":.34,"haze":"ffbf88","fog":.002,"exposure":.88,"contrast":1.03,"colour":1.05}},
}
# What stands on the sign over the portal of a room that isn't there for a fight.
const SIGNS := {3:"Treasure",4:"Cursed",6:"Shop",8:"Boss"}

static func sign_of(place: int) -> String:
	return SIGNS.get(place,ALL[place].name)
