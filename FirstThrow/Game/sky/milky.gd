extends "res://stage.gd"
# The Milky Way, exactly as it sounds. It ends where everything ends.
var cow: Node3D
var halo: Node3D
var hole: Node3D
var age := 0.

func looks() -> Array:
	return [{},{
		"Sky": {"horizon":Vector3(.62,.16,.62),"dusk":Vector3(.20,.05,.40),"zenith":Vector3(.020,.008,.10),"starlight":1.,"orb":Vector3(.020,.010,.06),"crater":Vector3(.015,.008,.05),"halo":Vector3(.0,.0,.0),"cloud_top":Vector3(.52,.20,.72),"cloud_foot":Vector3(.16,.05,.34)},
		"Floor": {"one":Vector3(.30,.18,.62),"two":Vector3(1.05,.62,1.0),"three":Vector3(.95,.24,.62),"four":Vector3(1.,.55,.20),"five":Vector3(.16,.07,.40),"groove":Vector3(.03,.01,.10),"lines":.30,"neon":Vector3(1.1,.25,.95)},
		"Stone": {"dye":cast(Vector3(.95,.62,1.4),.55)},"Petal": {"dye":cast(Vector3(.80,.40,1.2),.75)},"Gloss": {"dye":cast(Vector3(1.15,.85,1.35),.35)},
		"Key": {"light_color":Color("ffd0c0"),"light_energy":1.0},
		"Fill": {"light_color":Color("b05aff"),"light_energy":.80},
		"Lamps": {"turn":cast(Vector3(1.4,.7,1.1),.6),"power":1.1},
		"Dust": {"tint":Vector3(1.4,.70,1.2),"power":2.4,"wind":Vector3(.0,.22,-1.5)},
	}]

func build() -> void:
	heaven({"horizon":Vector3(.46,.50,1.15),"dusk":Vector3(.17,.17,.72),"zenith":Vector3(.026,.030,.28),"starlight":1.,"orb":Vector3(1.5,1.35,.85),"halo":Vector3(.20,.20,.42),"cloud_top":Vector3(.72,.72,1.25),"cloud_foot":Vector3(.26,.24,.72),"orb_size":.45})
	bring("sky/milky",{"Glow":{"power":1.6,"flicker":.05},"Petal":{"glow":.10},"Gloss":{"glow":.05}})
	things["Floor"] = Decor.plane(self,Vector2(9.0,22.),Vector3(0,0,4.6),preload("res://sky_floor.gdshader"),{"pattern":3,"one":Vector3(.58,.56,.98),"two":Vector3(1.05,1.02,1.0),"three":Vector3(1.,.50,.72),"four":Vector3(1.,.74,.20),"five":Vector3(.36,.32,.82),"groove":Vector3(.12,.09,.40),"polish":.45})
	light("fff4e4",1.30,Vector3(3.2,8.,7.5),"8aa0ff",.80,Vector3(-3.4,6.,-5.))
	glows([[Vector3(0,3.2,-6.8),"d8e4ff",2.6,7.],[Vector3(4.2,4.6,-7.6),"ffd87a",2.6,6.],[Vector3(-3.9,2.6,-2.4),"ffe0a0",1.8,4.6],[Vector3(3.9,2.6,-2.4),"ffe0a0",1.8,4.6],[Vector3(-3.9,2.6,2.6),"ffe0a0",1.7,4.6],[Vector3(3.9,2.6,2.6),"ffe0a0",1.7,4.6],[Vector3(0,3.4,11.5),"c8d8ff",1.8,6.]])
	things["Dust"] = flakes(80,.055,{"wind":Vector3(.03,.05,.03),"stray":Vector3(.6,.4,.6),"power":2.1,"tint":Vector3(1.15,1.12,1.0),"least":.35,"facing":true}).material_override
	cow = set_piece.find_child("Cow",true,false)
	halo = set_piece.find_child("Halo",true,false)
	hole = set_piece.find_child("Hole",true,false)

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	cow.rotation.z = .10*sin(age*.6)
	cow.position.y = 6.1+.16*sin(age*.6+1.)
	halo.basis = Basis.from_euler(Vector3(.34,0.,.20+.03*sin(age*.4)))*Basis(Vector3.UP,-age*.5)
	hole.scale = Vector3.ONE*(1.+.012*sin(age*1.7))
