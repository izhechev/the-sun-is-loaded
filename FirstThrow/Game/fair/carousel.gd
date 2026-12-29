extends "res://stage.gd"
# You stand in the middle of a carousel, and the horses ride around you. At night nobody has switched it on, and it runs backwards.
var ring: Node3D
var wheel: Node3D
var gondolas: Array[Node3D] = []
var age := 0.

func looks() -> Array:
	var cold := cast(Vector3(.36,.86,1.55),.74)
	return [{},{
		"Sky": {"horizon":Vector3(.10,.42,.72),"dusk":Vector3(.035,.12,.38),"zenith":Vector3(.008,.020,.12),"starlight":.8,
			"orb":Vector3(.95,1.35,1.55),"crater":Vector3(.52,.88,1.15),"halo":Vector3(.06,.22,.34),"cloud_top":Vector3(.26,.52,.85),"cloud_foot":Vector3(.05,.14,.36)},
		"Floor": {"one":Vector3(.05,.22,.42),"two":Vector3(.42,.72,.92),"three":Vector3(.16,.27,.52),"four":Vector3(.45,.95,1.1),"five":Vector3(.03,.10,.26),"groove":Vector3(.01,.03,.12)},
		"Gloss": {"dye":cold},"Cloth": {"dye":cold},"Gilt": {"dye":cast(Vector3(.62,1.0,1.25),.80)},"Wood": {"dye":cold},
		"Distant": {"dye":cast(Vector3(.22,.55,1.3),.85)},
		"Glow": {"tint":Vector3(.34,.85,1.2),"power":1.25,"flicker":.35},
		"Key": {"light_color":Color("a8d8ff"),"light_energy":1.20},
		"Fill": {"light_color":Color("4a7aff"),"light_energy":.55},
		"Lamps": {"turn":cast(Vector3(.3,.9,1.5),.9),"power":.75},
		"Dust": {"tint":Vector3(.45,.95,1.3),"wind":Vector3(-.06,.10,.02)},
	}]

func build() -> void:
	heaven({"horizon":Vector3(1.15,.46,.40),"dusk":Vector3(.36,.12,.60),"zenith":Vector3(.045,.028,.26),"orb":Vector3(1.55,1.25,.80),"halo":Vector3(.34,.18,.24),
		"cloud_top":Vector3(.92,.48,.86),"cloud_foot":Vector3(.34,.14,.56),"orb_size":.80})
	bring("fair/carousel",{"Glow":{"power":1.6,"flicker":.05},"Cloth":{"through":.25},"Snow":{"glow":.5}})
	Decor.plane(self,Vector2(70,70),Vector3(0,-.38,5.2),preload("res://fair_floor.gdshader"),{"pattern":4,"five":Vector3(.13,.06,.36),"groove":Vector3(.04,.02,.16)})
	ground(1,{"one":Vector3(.80,.05,.12),"two":Vector3(1.,.76,.52),"three":Vector3(.50,.17,.09),"four":Vector3(1.,.50,.05),"groove":Vector3(.10,.025,.08)},Vector2(15,15),Vector3(0,0,5.2))
	light("ffe6cc",1.15,Vector3(3.2,8.4,-6.),"9a8aff",.70,Vector3(-3.,6.,12.))
	glows([[Vector3(0,3.9,5.0),"ffcf8a",3.0,8.],[Vector3(-5.2,2.9,.4),"ffb06a",2.2,5.4],[Vector3(5.2,2.9,.4),"ffb06a",2.2,5.4],[Vector3(-5.8,2.8,8.),"ff9ac0",2.,5.4],[Vector3(5.8,2.8,8.),"ff9ac0",2.,5.4],[Vector3(0,3.2,-2.6),"ffd08a",2.4,5.4]])
	things["Dust"] = flakes(50,.045,{"wind":Vector3(.05,.06,.03),"stray":Vector3(.4,.25,.4),"power":2.2,"tint":Vector3(1.3,.95,.45),"least":.4,"facing":true}).material_override
	ring = set_piece.find_child("Ring",true,false)
	wheel = set_piece.find_child("Wheel",true,false)
	for i in 12:
		gondolas.append(set_piece.find_child("Gondola%d" % i,true,false))

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	ring.rotation.y += dt*(.085 if worn == 0 else -.040)
	wheel.rotation.z += dt*.05
	for box: Node3D in gondolas:
		box.rotation.z = -wheel.rotation.z+.05*sin(age*.8)
