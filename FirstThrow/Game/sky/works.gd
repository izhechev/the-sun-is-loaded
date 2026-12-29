extends "res://stage.gd"
# Comet Works: stars go in at the top, comets come out at the side. When the fire goes out it is the coldest place there is.
var gears: Array[Node3D] = []
var heart: Node3D
var cargo: Array[Node3D] = []
var age := 0.

func looks() -> Array:
	var ice := cast(Vector3(.80,1.05,1.40),.72)
	return [{},{
		"Sky": {"horizon":Vector3(.42,.85,1.05),"dusk":Vector3(.16,.36,.80),"zenith":Vector3(.030,.070,.34),"starlight":.9,"orb":Vector3(1.2,1.45,1.6),"crater":Vector3(.80,1.10,1.40),"halo":Vector3(.14,.28,.38),"cloud_top":Vector3(.62,.90,1.25),"cloud_foot":Vector3(.18,.32,.75)},
		"Floor": {"one":Vector3(.52,.72,.98),"two":Vector3(1.0,1.05,1.1),"three":Vector3(.92,.98,1.05),"four":Vector3(.45,.88,1.1),"five":Vector3(.34,.50,.88),"groove":Vector3(.10,.20,.46),"polish":.16,"frost_":.0},
		"Gloss": {"dye":ice},"Gilt": {"dye":cast(Vector3(.85,1.0,1.25),.65)},"Wood": {"dye":ice},"Petal": {"dye":ice},
		"Glow": {"tint":Vector3(.72,.98,1.15),"power":1.25},
		"Key": {"light_color":Color("e4f4ff"),"light_energy":1.35},
		"Fill": {"light_color":Color("6ab4ff"),"light_energy":.80},
		"Lamps": {"turn":cast(Vector3(.7,1.0,1.3),.85),"power":.8},
		"Sparks": {"tint":Vector3(1.0,1.12,1.25),"power":1.8,"wind":Vector3(.10,-.38,.06),"stray":Vector3(.6,.2,.6)},
	}]

func build() -> void:
	heaven({"horizon":Vector3(1.05,.48,.52),"dusk":Vector3(.36,.16,.62),"zenith":Vector3(.045,.030,.28),"starlight":1.,"orb":Vector3(1.5,1.35,.95),"halo":Vector3(.30,.20,.28),"cloud_top":Vector3(.82,.52,.95),"cloud_foot":Vector3(.32,.17,.58),"orb_size":.6})
	bring("sky/works",{"Glow":{"power":1.7,"flicker":.08},"Petal":{"glow":.08},"Snow":{"glow":.12}})
	things["Floor"] = Decor.plane(self,Vector2(16,24),Vector3(0,0,4.4),preload("res://sky_floor.gdshader"),{"pattern":2,"one":Vector3(.24,.30,.80),"two":Vector3(1.,.72,.20),"three":Vector3(1.,.62,.06),"four":Vector3(1.05,.66,.12),"five":Vector3(.17,.18,.58),"groove":Vector3(.04,.03,.22),"polish":.34})
	light("fff0e0",1.25,Vector3(3.0,8.,7.5),"8a8cff",.80,Vector3(-3.4,6.,-5.))
	glows([[Vector3(0,2.6,-4.2),"5ac0ff",4.2,8.],[Vector3(0,6.6,-5.6),"ffd070",2.2,5.],[Vector3(-4.6,3.2,-2.),"ffa060",1.8,5.],[Vector3(4.6,3.0,-2.),"ff9ad0",1.8,5.],[Vector3(-4.6,3.2,5.),"ffa060",1.8,5.5],[Vector3(4.6,3.2,5.),"6ae0d8",1.8,5.5],[Vector3(0,3.6,11.5),"ffb890",2.0,6.]])
	things["Sparks"] = flakes(80,.050,{"wind":Vector3(.03,.20,.05),"stray":Vector3(.5,.3,.5),"power":2.4,"tint":Vector3(.70,1.0,1.5),"least":.35,"facing":true}).material_override
	for name in ["GearA","GearB","GearC"]:
		gears.append(set_piece.find_child(name,true,false))
	heart = set_piece.find_child("Heart",true,false)
	var first: Node3D = set_piece.find_child("Cargo",true,false)
	for i in 12:
		var it: Node3D = first if i == 0 else first.duplicate()
		if i:
			first.get_parent().add_child(it)
		cargo.append(it)

func _process(dt: float) -> void:
	if not visible:
		return
	# Frozen, everything stands still, and the belt only jerks.
	var pace := 1. if worn == 0 else maxf(0.,sin(age*1.4)-.93)*2.2
	age += dt
	gears[0].rotation.z += dt*.55*pace
	gears[1].rotation.z -= dt*.55*pace*12./9.
	gears[2].rotation.z -= dt*.42*pace
	heart.scale = Vector3.ONE*(1.+.03*sin(age*2.3)*float(worn == 0))
	for i in cargo.size():
		var it := cargo[i]
		if not it.has_meta("z"):
			it.set_meta("z",-3.6+2.9*(i%6)+1.1*float(i > 5))
		var z: float = fposmod(it.get_meta("z")+3.9+dt*.55*pace,17.)-3.9
		it.set_meta("z",z)
		it.position = Vector3(-5.0 if i < 6 else 5.0,.02*sin(z*9.),z)
		it.rotation.y = .3*sin(i*2.4)
