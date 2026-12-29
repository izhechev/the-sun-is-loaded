extends "res://stage.gd"
# Toy Planets: somebody has hung them up so that they turn above a bed. The red ones nobody has hung up.
var balls: Array[Node3D] = []
var big: Node3D
var red: Node3D
var age := 0.

func looks() -> Array:
	var rust := cast(Vector3(1.75,.72,.50),.80)
	return [{},{
		"Sky": {"horizon":Vector3(1.35,.52,.26),"dusk":Vector3(.72,.16,.20),"zenith":Vector3(.16,.03,.14),"starlight":.5,"orb":Vector3(1.6,1.1,.80),"crater":Vector3(1.2,.72,.52),"halo":Vector3(.40,.14,.08),"cloud_top":Vector3(1.15,.50,.34),"cloud_foot":Vector3(.52,.14,.18)},
		"Floor": {"one":Vector3(.86,.30,.17),"two":Vector3(1.0,.80,.56),"three":Vector3(.95,.42,.12),"four":Vector3(1.,.68,.16),"five":Vector3(.42,.09,.16),"groove":Vector3(.28,.05,.06)},
		"Stone": {"dye":cast(Vector3(1.50,.52,.34),.86)},"Distant": {"dye":rust},"Wood": {"dye":rust},
		"Key": {"light_color":Color("ffe0c0"),"light_energy":1.35},
		"Fill": {"light_color":Color("ff6a8a"),"light_energy":.75},
		"Lamps": {"turn":cast(Vector3(1.4,.7,.5),.8),"power":1.},
		"Dust": {"tint":Vector3(1.3,.62,.36),"power":1.2,"wind":Vector3(.75,.02,.30)},
	}]

func build() -> void:
	heaven({"horizon":Vector3(.42,.40,1.05),"dusk":Vector3(.17,.13,.66),"zenith":Vector3(.030,.022,.26),"starlight":1.,"orb":Vector3(1.05,1.25,1.65),"crater":Vector3(.70,.88,1.35),"halo":Vector3(.14,.18,.40),"cloud_top":Vector3(.45,.40,.98),"cloud_foot":Vector3(.17,.13,.56),"orb_size":.55})
	bring("sky/planets",{"Glow":{"power":1.6,"flicker":.06},"Skin":{"glow":.10}})
	things["Floor"] = Decor.plane(self,Vector2(60,60),Vector3(0,0,3.8),preload("res://sky_floor.gdshader"),{"pattern":1,"one":Vector3(.42,.36,.92),"two":Vector3(1.,.62,.78),"three":Vector3(.20,.80,.85),"four":Vector3(1.,.70,.16),"five":Vector3(.17,.11,.52),"groove":Vector3(.08,.05,.34),"polish":.7})
	light("f4ecff",1.30,Vector3(-3.4,7.5,7.5),"7a8cff",.80,Vector3(3.4,6.,-6.))
	glows([[Vector3(.3,3.6,-6.8),"ffc890",3.0,7.],[Vector3(-4.6,2.4,-3.2),"8ac8ff",2.0,5.],[Vector3(4.6,2.8,-3.6),"ff9ad0",2.0,5.],[Vector3(-5.6,2.6,3.),"ffd070",1.8,5.],[Vector3(5.8,2.6,3.4),"b49aff",1.8,5.],[Vector3(0,3.4,11.5),"a0c0ff",1.8,6.]])
	things["Dust"] = flakes(70,.050,{"wind":Vector3(.05,.03,.03),"stray":Vector3(.6,.4,.6),"power":2.0,"tint":Vector3(.85,.95,1.4),"least":.35,"facing":true}).material_override
	for i in 6:
		balls.append(set_piece.find_child("Ball%d" % i,true,false))
	big = set_piece.find_child("Big",true,false)
	red = set_piece.find_child("Red",true,false)

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	for i in balls.size():
		balls[i].rotation.y += dt*(.16+.05*i)*(1. if i%2 else -1.)
		balls[i].rotation.z = .035*sin(age*.5+i*1.7)
	big.rotation.y += dt*.05
	red.rotation.y -= dt*.04
