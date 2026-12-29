extends "res://stage.gd"
# A cellar between the roots of a tree that nobody has ever seen from above. Somebody has put jars away for the winter, a hundred winters ago.
# Its other side belongs to the mushrooms.

func looks() -> Array:
	var damp := cast(Vector3(.30,.80,1.35),.55)
	return [{},{
		"Sky": {"warm":Vector3(.25,1.3,1.1),"cool":Vector3(.05,.05,.22)},
		"Floor": {"one":Vector3(.07,.20,.30),"two":Vector3(.45,.95,.90),"three":Vector3(.03,.10,.22),"four":Vector3(.85,.35,1.1),"five":Vector3(.16,.20,.52),"groove":Vector3(.01,.03,.10),"lines":.55,"neon":Vector3(.10,1.1,.85)},
		"Stone": {"dye":damp},"Bark": {"dye":damp},
		"Glow": {"tint":Vector3(1.,1.,1.),"power":1.15,"flicker":.12},
		"Key": {"light_color":Color("9ae8ff"),"light_energy":.95},
		"Fill": {"light_color":Color("c06aff"),"light_energy":.80},
		"Lamps": {"turn":cast(Vector3(.25,1.05,.95),.92),"power":.95},
		"Dust": {"tint":Vector3(.45,1.5,1.2),"wind":Vector3(.02,.12,.02)},
	}]

func build() -> void:
	ceiling(Vector3(1.6,.80,.30),Vector3(.10,.05,.12))
	bring("lower/root_cellar",{"Glow":{"power":1.5,"flicker":.10},"Cloth":{"velvet":.6},"Stone":{"rough":.85}})
	things["Floor"] = Decor.plane(self,Vector2(20,30),Vector3(0,0,5.6),preload("res://lower_floor.gdshader"),{"pattern":0,"one":Vector3(.42,.17,.13),"two":Vector3(1.,.78,.52),"three":Vector3(.26,.085,.10),"four":Vector3(1.,.42,.12),"five":Vector3(.36,.26,.55),"groove":Vector3(.09,.03,.07),"polish":.7})
	light("ffe2b8",1.25,Vector3(2.8,8.2,8.),"b48aff",.62,Vector3(-3.4,6.,-5.))
	glows([[Vector3(-1.9,3.9,-2.9),"ffb45a",2.6,5.4],[Vector3(1.9,3.9,-2.9),"ffb45a",2.6,5.4],[Vector3(-4.6,3.5,3.0),"ffa850",2.4,5.2],[Vector3(4.6,3.5,3.2),"ffa850",2.4,5.2],[Vector3(-3.2,3.9,9.8),"ffb060",2.2,5.],[Vector3(3.2,3.9,9.8),"ffb060",2.2,5.],[Vector3(0,1.6,-5.9),"ff9a40",3.0,4.6]])
	things["Dust"] = flakes(44,.040,{"wind":Vector3(.03,.05,.02),"stray":Vector3(.4,.25,.4),"power":1.9,"tint":Vector3(1.3,.85,.40),"least":.4,"facing":true}).material_override
