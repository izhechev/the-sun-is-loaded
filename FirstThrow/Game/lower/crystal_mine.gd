extends "res://stage.gd"
# A mine that has gone too deep. Whatever grows here has a light in it. Below it there is only salt.

func looks() -> Array:
	var white := cast(Vector3(1.35,1.02,1.18),.74)
	return [{},{
		"Sky": {"warm":Vector3(1.5,1.0,.9),"cool":Vector3(.26,.16,.24)},
		"Floor": {"one":Vector3(.78,.52,.66),"two":Vector3(1.05,.98,1.0),"three":Vector3(.95,.56,.70),"four":Vector3(1.,.60,.42),"five":Vector3(.62,.34,.52),"groove":Vector3(.30,.12,.24),"lines":0.},
		"Stone": {"dye":white},"Wood": {"dye":cast(Vector3(1.1,.80,.72),.45)},"Crystal": {"dye":cast(Vector3(1.4,1.1,1.2),.7),"glow":.30},
		"Glow": {"tint":Vector3(1.05,.92,.88),"power":1.3},
		"Key": {"light_color":Color("fff0ea"),"light_energy":1.30},
		"Fill": {"light_color":Color("ff9ab8"),"light_energy":.60},
		"Lamps": {"turn":cast(Vector3(1.2,.86,.80),.85),"power":1.},
		"Sparks": {"tint":Vector3(1.25,1.05,1.10)},
	}]

func build() -> void:
	ceiling(Vector3(1.5,.75,1.5),Vector3(.06,.05,.22))
	bring("lower/crystal_mine",{"Glow":{"power":1.5,"flicker":.07},"Crystal":{"glow":.55,"beat":.25}})
	things["Floor"] = Decor.plane(self,Vector2(20,30),Vector3(0,0,5.8),preload("res://lower_floor.gdshader"),{"pattern":3,"one":Vector3(.15,.12,.48),"two":Vector3(1.05,.42,1.05),"three":Vector3(.28,.45,1.15),"four":Vector3(1.,.52,.08),"five":Vector3(.075,.05,.28),"groove":Vector3(.03,.02,.14),"polish":.40,"lines":.35,"neon":Vector3(.95,.25,1.25)})
	light("f0e0ff",1.15,Vector3(2.8,8.2,8.),"6a8aff",.72,Vector3(-3.4,6.,-5.))
	glows([[Vector3(0,2.5,-3.7),"ff8af0",3.4,6.],[Vector3(-3.3,3.4,-2.8),"ffc070",2.0,4.6],[Vector3(3.3,3.4,-2.8),"ffc070",2.0,4.6],[Vector3(-3.7,3.6,2.9),"ffc070",2.2,5.2],[Vector3(3.7,3.6,2.9),"ffc070",2.2,5.2],[Vector3(-3.7,3.6,8.9),"ffc070",2.0,5.],[Vector3(3.7,3.6,8.9),"ffc070",2.0,5.]])
	things["Sparks"] = flakes(56,.045,{"wind":Vector3(.02,.07,.02),"stray":Vector3(.4,.3,.4),"power":2.2,"tint":Vector3(1.2,.70,1.45),"least":.35,"facing":true}).material_override
