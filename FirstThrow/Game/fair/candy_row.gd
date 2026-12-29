extends "res://stage.gd"
# The street of sweets: stalls, lollipops as tall as trees, and hills of ice cream. Its other side is sour, and there is slime on everything.

func looks() -> Array:
	var sour := hue(96.,1.05,.92)
	return [{},{
		"Sky": {"horizon":Vector3(.92,1.05,.22),"dusk":Vector3(.10,.62,.52),"zenith":Vector3(.015,.16,.36),"starlight":.25,
			"orb":Vector3(1.25,1.65,.30),"crater":Vector3(.45,1.05,.10),"halo":Vector3(.20,.34,.02),"cloud_top":Vector3(.55,1.,.62),"cloud_foot":Vector3(.10,.52,.46)},
		"Floor": {"one":Vector3(.30,.85,.05),"two":Vector3(.92,1.,.55),"three":Vector3(.14,.60,.50),"five":Vector3(.02,.20,.24),"groove":Vector3(.02,.18,.14),"spill":1.},
		"Gloss": {"dye":sour},"Cloth": {"dye":sour},"Skin": {"dye":sour},"Wood": {"dye":hue(80.,.9,.9)},
		"Distant": {"dye":hue(112.,1.,.95)},
		"Glow": {"tint":Vector3(.80,1.10,.55)},
		"Key": {"light_color":Color("f4ffb8"),"light_energy":1.35},
		"Fill": {"light_color":Color("5ad8e0"),"light_energy":.75},
		"Lamps": {"turn":hue(70.,1.,1.)},
		"Sugar": {"tint":Vector3(.75,1.25,.35)},
	}]

func build() -> void:
	heaven({"horizon":Vector3(1.05,.30,.66),"dusk":Vector3(.40,.11,.62),"zenith":Vector3(.075,.030,.30),"orb":Vector3(1.75,.62,1.05),"crater":Vector3(1.75,1.45,1.35),"halo":Vector3(.40,.12,.30),
		"cloud_top":Vector3(1.05,.52,.98),"cloud_foot":Vector3(.45,.16,.62),"orb_swirl":1.,"orb_size":1.15})
	bring("fair/candy_row",{"Glow":{"power":1.5,"flicker":.05},"Skin":{"velvet":.6,"rough":.55},"Slime":{"power":1.}})
	ground(0,{})
	light("ffe0f0",1.35,Vector3(3.0,8.,-6.),"a89aff",.75,Vector3(-3.,6.,10.))
	glows([[Vector3(-4.7,2.2,-1.4),"ffb0d8",2.2,5.],[Vector3(4.7,2.2,-1.6),"ffc890",2.2,5.],[Vector3(-5.6,2.2,3.2),"ffd080",2.2,5.],[Vector3(5.6,2.2,3.0),"ffb0c8",2.2,5.],[Vector3(0,3.0,12.8),"ffc0e0",2.4,6.]])
	things["Sugar"] = flakes(60,.055,{"wind":Vector3(.05,-.10,.03),"stray":Vector3(.4,.2,.4),"power":2.0,"tint":Vector3(1.2,.80,1.15),"least":.4,"facing":true}).material_override
