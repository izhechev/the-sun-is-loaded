extends "res://stage.gd"
# The meadow of the samodivas: they have hung up their shirts and will be back at midnight. In spring it is an orchard, and people tie a red and a white
# thread to every tree that is in bloom.

func looks() -> Array:
	return [{},{
		"Sky": {"horizon":Vector3(1.25,.72,.62),"dusk":Vector3(.72,.52,.95),"zenith":Vector3(.18,.34,.92),"starlight":0.,"orb":Vector3(1.8,1.55,1.0),"crater":Vector3(1.8,1.55,1.0),"halo":Vector3(.50,.30,.20),"cloud_top":Vector3(1.35,1.05,1.15),"cloud_foot":Vector3(.85,.52,.85)},
		"Floor": {"one":Vector3(.34,.72,.16),"two":Vector3(1.05,.95,.98),"three":Vector3(.88,.62,.34),"four":Vector3(1.,.62,.08),"five":Vector3(1.,.30,.52),"groove":Vector3(.10,.32,.10)},
		"Leaf": {"dye":hue(-22.,1.05,1.25)},"Stone": {"dye":cast(Vector3(1.2,1.0,1.1),.4)},
		"Distant": {"dye":hue(-34.,.95,1.45)},
		"Key": {"light_color":Color("fff0d8"),"light_energy":1.55},
		"Fill": {"light_color":Color("ffb0d8"),"light_energy":.85},
		"Lamps": {"turn":cast(Vector3(1.2,.8,.9),.8),"power":.35},
		"Flies": {"tint":Vector3(1.35,.90,1.10),"power":1.0,"wind":Vector3(.16,-.30,.08)},
	}]

func build() -> void:
	heaven({"horizon":Vector3(.20,.85,.82),"dusk":Vector3(.07,.30,.62),"zenith":Vector3(.018,.050,.30),"orb":Vector3(1.35,1.6,1.25),"crater":Vector3(.85,1.25,1.05),"halo":Vector3(.12,.34,.34),"cloud_top":Vector3(.45,.85,1.0),"cloud_foot":Vector3(.10,.28,.58),"orb_size":1.2})
	bring("lower/meadow",{"Glow":{"power":1.6,"flicker":.10},"Cloth":{"velvet":.8,"through":.35,"glow":.10}})
	things["Floor"] = Decor.plane(self,Vector2(60,60),Vector3(0,0,3.8),preload("res://lower_floor.gdshader"),{"pattern":2,"one":Vector3(.05,.40,.28),"two":Vector3(.85,.95,1.05),"three":Vector3(.34,.52,.42),"four":Vector3(1.,.72,.20),"five":Vector3(.62,.42,1.05),"groove":Vector3(.01,.13,.16),"polish":.65})
	light("d8f4ff",1.25,Vector3(3.0,8.,-6.),"7a9cff",.80,Vector3(-3.,6.,10.))
	glows([[Vector3(0,2.2,-5.2),"ffc46a",3.0,5.4],[Vector3(2.3,3.9,-4.4),"ffc46a",1.8,4.4],[Vector3(-5.2,1.6,1.2),"7ad8ff",1.8,4.],[Vector3(-5.6,3.9,-5.2),"ffc46a",1.8,4.4],[Vector3(5.7,4.0,-5.2),"ffc46a",1.8,4.4],[Vector3(0,2.6,12.),"8ae0ff",1.8,6.]])
	things["Flies"] = flakes(70,.060,{"wind":Vector3(.03,.04,.02),"stray":Vector3(.7,.35,.7),"power":2.4,"tint":Vector3(1.0,1.35,.45),"least":.35,"facing":true}).material_override

func second() -> void:
	# Blossoms come down.
	only[1].append(flakes(60,.11,{"petal":true,"wind":Vector3(.18,-.34,.08),"stray":Vector3(.5,.2,.5),"power":1.0,"tint":Vector3(1.15,.72,.88),"least":.6}))
