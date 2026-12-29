extends "res://stage.gd"
# The mill at the river below. Nobody has brought any corn for a long time, and it grinds all the same. In the storm its sacks have burst.
var runner: Node3D
var gear: Node3D
var pinion: Node3D
var wheel: Node3D
var hook: Node3D
var age := 0.

func looks() -> Array:
	var pale := cast(Vector3(.80,.92,1.45),.62)
	return [{},{
		"Sky": {"horizon":Vector3(.62,.72,1.15),"dusk":Vector3(.24,.32,.72),"zenith":Vector3(.06,.10,.36),"starlight":.1,"orb":Vector3(1.2,1.3,1.6),"crater":Vector3(.8,.9,1.3),"halo":Vector3(.22,.26,.42),"cloud_top":Vector3(.85,.92,1.25),"cloud_foot":Vector3(.32,.38,.72)},
		"Floor": {"one":Vector3(.42,.48,.82),"two":Vector3(1.02,1.0,1.02),"three":Vector3(.34,.26,.42),"four":Vector3(.75,.70,.95),"five":Vector3(.26,.28,.58),"groove":Vector3(.10,.08,.24),"dust":.80},
		"River": {"horizon":Vector3(.62,.72,1.15),"dusk":Vector3(.24,.32,.72),"deep":Vector3(.10,.16,.42),"pale":Vector3(.32,.44,.85)},
		"Wood": {"dye":pale},"Cloth": {"dye":cast(Vector3(.95,.98,1.25),.45)},"Stone": {"dye":pale},
		"Distant": {"dye":cast(Vector3(.70,.85,1.5),.7)},
		"Glow": {"tint":Vector3(.80,.92,1.05),"power":1.2,"flicker":.35},
		"Key": {"light_color":Color("dce8ff"),"light_energy":1.35},
		"Fill": {"light_color":Color("7a9aff"),"light_energy":.70},
		"Lamps": {"turn":cast(Vector3(.75,.90,1.3),.75),"power":.8},
		"Meal": {"power":2.4,"wind":Vector3(1.5,-.45,.8),"tint":Vector3(1.05,1.05,1.12)},
	}]

func build() -> void:
	heaven({"horizon":Vector3(.95,.42,.62),"dusk":Vector3(.26,.12,.52),"zenith":Vector3(.030,.030,.24),"orb":Vector3(1.6,1.35,.95),"halo":Vector3(.32,.20,.26),"cloud_top":Vector3(.80,.45,.80),"cloud_foot":Vector3(.28,.14,.50),"orb_size":.85})
	bring("lower/old_mill",{"Glow":{"power":1.5,"flicker":.08},"Cloth":{"velvet":.6},"Snow":{"glow":.08}})
	things["Floor"] = Decor.plane(self,Vector2(15,20),Vector3(0,0,4.6),preload("res://lower_floor.gdshader"),{"pattern":1,"one":Vector3(.85,.16,.10),"two":Vector3(.72,.66,.90),"three":Vector3(.52,.21,.12),"four":Vector3(1.,.50,.08),"five":Vector3(.30,.20,.50),"groove":Vector3(.11,.035,.08),"polish":.5})
	things["River"] = Decor.plane(self,Vector2(90,40),Vector3(0,-.9,-26.0),preload("res://lake.gdshader"),{"horizon":Vector3(.95,.42,.62),"dusk":Vector3(.26,.12,.52),"zenith":Vector3(.030,.030,.24),"lit":0})
	light("ffe8cc",1.25,Vector3(3.0,8.,8.),"9a8cff",.66,Vector3(-3.,6.,-6.))
	glows([[Vector3(-6.2,3.0,.95),"ffb866",2.4,5.4],[Vector3(6.2,3.0,.95),"ffb866",2.4,5.4],[Vector3(-6.2,3.0,6.65),"ffb866",2.2,5.4],[Vector3(6.2,3.0,6.65),"ffb866",2.2,5.4],[Vector3(-3.6,3.0,-4.0),"ffc070",2.2,4.8],[Vector3(4.4,3.0,-3.9),"ffc070",2.2,4.8],[Vector3(0,3.6,12.),"ffb070",2.0,6.]])
	things["Meal"] = flakes(90,.050,{"wind":Vector3(.10,-.16,.05),"stray":Vector3(.4,.25,.4),"power":1.0,"tint":Vector3(1.1,1.0,.90),"least":.35,"facing":true}).material_override
	runner = set_piece.find_child("Runner",true,false)
	gear = set_piece.find_child("Gear",true,false)
	pinion = set_piece.find_child("Pinion",true,false)
	wheel = set_piece.find_child("Wheel",true,false)
	hook = set_piece.find_child("Hook",true,false)

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	# In the storm it runs away with itself.
	var pace := .32 if worn == 0 else .85
	runner.rotation.y += dt*pace*1.7
	gear.rotation.z += dt*pace
	pinion.rotation.z -= dt*pace*20./9.
	wheel.rotation.z -= dt*pace*.9
	hook.rotation = Vector3(.05*sin(age*.8),0.,(.05 if worn == 0 else .16)*sin(age*1.1))
