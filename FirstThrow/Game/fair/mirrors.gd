extends "res://stage.gd"
# A round hall full of mirrors, and in every one of them another hall. When the lights go out it is an arcade: machines, neon and a floor that glows.
# Where the mirrors stand: x, z, turn, width, height, and which outline. The same as PANES in Sculpt/fairground.py.
const PANES := [[0.,-4.3,0.,2.5,4.3,0],[-3.1,-3.6,.42,2.,3.6,1],[3.1,-3.6,-.42,2.,3.6,1],[-5.6,-1.5,.90,2.2,3.9,0],[5.6,-1.5,-.90,2.2,3.9,0],[-6.8,1.7,1.30,2.,3.5,2],[6.8,1.7,-1.30,2.,3.5,2],
	[-7.1,5.,1.57,2.2,3.9,0],[7.1,5.,-1.57,2.2,3.9,0],[-6.6,8.4,1.95,2.,3.5,1],[6.6,8.4,-1.95,2.,3.5,1],[-4.9,11.3,2.45,2.2,3.9,0],[4.9,11.3,-2.45,2.2,3.9,0],[-1.75,12.9,2.95,1.9,3.5,2],[1.75,12.9,-2.95,1.9,3.5,2]]
const HANDS := [[-3.9,.4,.7,1.25],[3.9,.2,-.7,1.35]]   # and the round ones on feet
var star: Node3D
var age := 0.

func looks() -> Array:
	return [{},{
		"Sky": {"warm":Vector3(1.4,.2,1.2),"cool":Vector3(.02,.03,.12)},
		"Floor": {"one":Vector3(.045,.018,.15),"two":Vector3(.075,.030,.24),"three":Vector3(.85,.05,.60),"four":Vector3(.05,.75,.85),"five":Vector3(.035,.012,.12),"groove":Vector3(.10,.9,.9),"polish":.22,"lines":1.},
		"Gloss": {"dye":cast(Vector3(.42,.22,1.05),.55)},"Gilt": {"dye":cast(Vector3(.40,.50,1.25),.85)},"Wood": {"dye":cast(Vector3(.4,.2,1.),.6)},
		"Crystal": {"dye":Basis.from_scale(Vector3(.6,.8,1.3))},
		"Glow": {"power":1.75},
		"Key": {"light_color":Color("b8a0ff"),"light_energy":.85},
		"Fill": {"light_color":Color("ff5ad8"),"light_energy":.50},
		"Lamps": {"turn":cast(Vector3(1.4,.35,1.7),.85),"power":1.1},
		"Dust": {"tint":Vector3(1.3,.35,1.4)},
	}]

func build() -> void:
	ceiling(Vector3(1.5,1.1,.9),Vector3(.10,.07,.20))
	bring("fair/mirrors",{"Glow":{"power":1.55,"flicker":.03}})
	ground(3,{"one":Vector3(.42,.30,1.),"two":Vector3(.95,.86,1.),"three":Vector3(.95,.27,.60),"four":Vector3(1.,.55,.10),"five":Vector3(.16,.07,.52),"groove":Vector3(.10,.04,.30),"polish":.24},Vector2(21,22.4),Vector3(0,0,4.6))
	light("fff0ff",1.25,Vector3(3.,8.,9.),"a8b4ff",.70,Vector3(-3.,6.,-6.))
	glows([[Vector3(0,4.0,4.6),"ffe0b8",2.8,8.],[Vector3(-4.4,2.8,-1.4),"d0b0ff",2.2,5.],[Vector3(4.4,2.8,-1.4),"ffb0e0",2.2,5.],[Vector3(-5.2,2.8,6.),"a8d8ff",2.,5.],[Vector3(5.2,2.8,6.),"d0b0ff",2.,5.],[Vector3(0,2.8,11.),"ffc8a0",2.,5.]])
	things["Dust"] = flakes(46,.05,{"wind":Vector3(.03,.05,.02),"stray":Vector3(.4,.3,.4),"power":2.0,"tint":Vector3(.95,.85,1.4),"least":.4,"facing":true}).material_override
	star = set_piece.find_child("Star",true,false)
	var hall := Node3D.new()
	add_child(hall)
	only[0].append(hall)
	for pane in PANES:
		glass(hall,Vector3(pane[0],.14+pane[4]*.5,pane[1]),pane[2],Vector2(pane[3],pane[4]),pane[5])
	for hand in HANDS:
		glass(hall,Vector3(hand[0],1.25*hand[3],hand[1]),hand[2],Vector2.ONE*1.04*hand[3],1)

func glass(parent: Node3D, at: Vector3, turn: float, wide: Vector2, kind: int) -> void:
	var sheet := QuadMesh.new()
	sheet.size = wide*1.03
	var pane := MeshInstance3D.new()
	pane.mesh = sheet
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://looking_hall.gdshader")
	paint.set_shader_parameter("size",wide)
	paint.set_shader_parameter("kind",kind)
	pane.material_override = paint
	parent.add_child(pane)
	pane.position = at
	pane.rotation.y = turn

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	star.rotation.y += dt*.25
	star.position.y = 4.7+.06*sin(age*.9)
