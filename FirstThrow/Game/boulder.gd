extends Node3D
# The rock behind you. There is one in every room you fight in, and on every floor one of the four is hollow: light flickers in its crack,
# and it sounds different when your sun hits it. Popcorn breaks any of them. They are sculpted in Sculpt/rock.py.
const Decor := preload("res://decor.gd")
const HOME := Vector3(0.,0.,11.6)
const GIRTH := Vector3(1.06,1.02,.86)
const PIECES := 16
# The colour of the stone in every look of every room, and of what grows on it.
const STONE := {1:"f6dcb0",11:"5a86d8",21:"cfe4ff",2:"9a86f4",12:"b8424e",22:"ffd6e0",5:"8440b4",15:"3a6cf0",25:"6a5a94",7:"ffc8a4",17:"3a44c4",27:"b8a850",
	101:"ff9ad0",111:"b8f04a",102:"ffd890",112:"8ab4ff",105:"b86a5a",115:"8a6a4a",107:"b0a4ff",117:"6a4af0",
	201:"b87a8a",211:"3a7aa8",202:"9a86c4",212:"d4dcff",205:"6a7ad0",215:"d8c8f0",207:"6a50d8",217:"ffd8e8",
	301:"a894f0",311:"5a78c8",302:"9c90ec",312:"e07a4c",305:"6a78e0",315:"c4e2ff",307:"c4c0f8",317:"7a58d0"}
const GROWTH := {1:"ffffff",11:"4a9cff",21:"f4faff",2:"d88cff",12:"ff5a5a",22:"ffb8d4",5:"ffffff",15:"5ac8ff",25:"9cff3a",7:"ffffff",17:"5a78ff",27:"ffd24a",
	101:"ffffff",111:"ffffff",102:"ffffff",112:"ffffff",105:"ffffff",115:"ffffff",107:"ffffff",117:"ffffff",
	201:"ffffff",211:"5affd0",202:"ffffff",212:"ffffff",205:"8affc0",215:"ffffff",207:"ffffff",217:"ffffff",
	301:"ffffff",311:"8ac0ff",302:"ffffff",312:"ff9a5a",305:"ffffff",315:"ffffff",307:"ffffff",317:"d07aff"}
const PLANTS := {"Garden":[1,11,21,2,12,22,201,211,205,215],"Sea":[7,17,27],"Coal":[5,15,25]}   # what grows on it, and in which places
var model: Node3D = preload("res://art/rock.glb").instantiate()
var parts := {}
var stone := Decor.finish("Stone",{"gleam":.10,"rough":.62})
var growth := {"Leaf":Decor.finish("Leaf",{"sway":0.}),"Petal":Decor.finish("Petal"),"Skin":Decor.finish("Skin"),"Glow":Decor.finish("Glow",{"power":1.6})}
var glow := Decor.finish("Glow",{"power":2.})
var lamp := OmniLight3D.new()
var shade := MeshInstance3D.new()
var chunks := MultiMeshInstance3D.new()
var dust: Array[MeshInstance3D] = []
var steps := Node3D.new()      # stones to walk on, where there is lava
var room := 1
var hollow := false
var broken := false
var age := 0.
var knocked := 9.
var burst := 9.
var rng := RandomNumberGenerator.new()
var ways: Array[Vector3] = []

func _ready() -> void:
	add_child(model)
	model.rotation.y = PI
	for name in ["Whole","Hollow","Light","Rubble","Chunk","Garden","Sea","Coal"]:
		parts[name] = model.find_child(name,true,false)
		for mesh: MeshInstance3D in parts[name].find_children("*","MeshInstance3D",true,false):
			var kind: String = mesh.mesh.surface_get_material(0).resource_name
			mesh.material_override = glow if name == "Light" else (stone if kind == "Stone" else growth[kind])
			if kind == "Glow":
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var piece: MeshInstance3D = parts["Chunk"].find_children("*","MeshInstance3D",true,false)[0]
	parts["Chunk"].hide()
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = piece.mesh
	many.instance_count = PIECES
	chunks.multimesh = many
	chunks.material_override = stone
	chunks.custom_aabb = AABB(Vector3(-8,-1,-9),Vector3(16,9,14))
	add_child(chunks)
	chunks.hide()
	rng.seed = 7
	for i in PIECES:
		var a := i*2.39996
		ways.append(Vector3(cos(a)*rng.randf_range(1.3,3.6),rng.randf_range(2.6,5.8),-absf(sin(a))*rng.randf_range(.6,3.4)+.5))
	for i in 4:
		var flat := MeshInstance3D.new()
		flat.mesh = piece.mesh
		flat.material_override = stone
		steps.add_child(flat)
		flat.position = Vector3([-.16,.20,-.12,.10][i],.03,-2.45+.62*i)
		flat.scale = Vector3(1.05,.30,.80)
		flat.rotation.y = i*1.3
	add_child(steps)
	var card := QuadMesh.new()
	for i in 7:
		var puff := MeshInstance3D.new()
		puff.mesh = card
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://smoke.gdshader")
		paint.set_shader_parameter("seed",i*1.3)
		puff.material_override = paint
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(puff)
		puff.hide()
		dust.append(puff)
	var disc := PlaneMesh.new()
	disc.size = Vector2(3.4,2.9)
	shade.mesh = disc
	var contact := ShaderMaterial.new()
	contact.shader = preload("res://shade.gdshader")
	contact.set_shader_parameter("strength",.55)
	shade.material_override = contact
	shade.position.y = .03
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shade)
	lamp.light_color = Color("dfe8ff")
	lamp.omni_range = 2.6
	lamp.position = Vector3(0,1.,-1.25)
	add_child(lamp)
	position = HOME
	hide()

func wear(place: int, has_secret: bool, open: bool) -> void:
	room = place
	hollow = has_secret
	broken = open
	burst = 9.
	knocked = 9.
	stone.set_shader_parameter("dye",tint(STONE[place]))
	for name in growth:
		growth[name].set_shader_parameter("dye",tint(GROWTH[place]))
	if place not in [1,21]:
		# Moss in one clear colour.
		var c := Color(GROWTH[place]).srgb_to_linear()
		var one := Vector3(c.r,c.g,c.b)
		growth["Leaf"].set_shader_parameter("dye",Basis(one*.5,one*1.0,one*.3))
	growth["Leaf"].set_shader_parameter("snow",.95 if place == 21 else 0.)
	stone.set_shader_parameter("snow",.80 if place == 21 else 0.)
	chunks.hide()
	for puff in dust:
		puff.hide()
	dress()
	show()

static func tint(code: String) -> Basis:
	var c := Color(code).srgb_to_linear()
	return Basis.from_scale(Vector3(c.r,c.g,c.b)*1.08)

func dress() -> void:
	parts["Whole"].visible = not broken and not hollow
	parts["Hollow"].visible = not broken and hollow
	parts["Light"].visible = parts["Hollow"].visible
	parts["Rubble"].visible = broken
	for name in PLANTS:
		parts[name].visible = not broken and room in PLANTS[name]
	lamp.visible = parts["Hollow"].visible
	steps.visible = broken and hollow and room in PLANTS.Coal
	shade.scale = Vector3.ONE*(.85 if broken else 1.)

func center() -> Vector3:
	return position+Vector3(0.,.98,-.05)

func radii() -> Vector3:
	return GIRTH if visible and not broken else Vector3.ZERO

func knock() -> void:
	knocked = 0.

func blow() -> void:
	broken = true
	burst = 0.
	dress()
	chunks.show()

func advance(dt: float) -> void:
	age += dt
	knocked += dt
	burst += dt
	# It rocks a little when something hits it.
	var wobble := .035*sin(knocked*26.)*exp(-knocked*7.)
	model.rotation.z = wobble
	model.position.y = 0.
	if lamp.visible:
		# Somebody is showing a film in there.
		var film := .72+.16*sin(age*23.)+.12*sin(age*37.+1.)+.10*sin(age*5.1)
		var flare := 1.6*exp(-knocked*3.)
		glow.set_shader_parameter("power",1.9*film+2.*flare)
		glow.set_shader_parameter("tint",Vector3(.86,.92,1.))
		lamp.light_energy = .55*film+flare
	if burst > 3.:
		return
	chunks.visible = burst < 2.6
	for i in PIECES:
		var v := ways[i]
		var land := (v.y+sqrt(v.y*v.y+2.*11.*.8))/11.
		var t := minf(burst,land)
		var at := Vector3(0.,.9,-.1)+v*t-Vector3.UP*5.5*t*t
		var size := (.40+.36*fposmod(i*.37,1.))*(1.-smoothstep(1.7,2.5,burst))
		at.y = maxf(at.y,.10)
		var turn := Basis.from_euler(Vector3(i*1.1+t*(4.+i%5),i*2.3,t*(3.+i%4)))
		chunks.multimesh.set_instance_transform(i,Transform3D(turn.scaled(Vector3.ONE*maxf(.001,size)),at))
	for i in dust.size():
		var puff := dust[i]
		var t := burst/1.3
		puff.visible = t < 1.
		if puff.visible:
			var a := i*TAU/dust.size()
			puff.position = Vector3(cos(a)*(.4+1.3*sqrt(t)),.5+.4*(i%3)+.5*t,-.5+sin(a)*.6*sqrt(t))
			puff.scale = Vector3.ONE*lerpf(.7,2.1,sqrt(t))
			puff.material_override.set_shader_parameter("fade",.52*(1.-t))
