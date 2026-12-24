extends Node3D
# A stone dais on a still lake. The set is modelled in Sculpt/court.py; the lake, the sky and everything in the air are shaders.
const Decor := preload("res://decor.gd")
var sky := Sky.new()

func _ready() -> void:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://moonrise.gdshader")
	sky.sky_material = paint
	var set_piece := Decor.place(self,preload("res://art/moon_court.glb"),{},{"Glow":{"power":1.55,"flicker":.10},"Stone":{"velvet":.30},"Petal":{"glow":.34}})
	set_piece.name = "Set"
	sheet(Vector2(9.,20.),Vector3(0,.0,7.4),"res://moon_tiles.gdshader")
	var lake := sheet(Vector2(220.,220.),Vector3(0,-.32,0),"res://lake.gdshader")
	# Lanterns to mirror in the water: where their flames stand, and how bright.
	var flames := PackedVector4Array()
	for at in [Vector3(4.16,1.49,2.8),Vector3(4.28,1.49,.38),Vector3(4.82,2.76,-2.04),Vector3(5.36,2.76,-4.46),Vector3(5.4,3.63,-13.),Vector3(8.5,2.32,-16.),Vector3(11.6,5.53,-19.),Vector3(14.7,2.18,-13.),Vector3(8.4,2.18,8.2),Vector3(13.5,2.88,11.),Vector3(17.,3.28,4.)]:
		for side in [-1.,1.]:
			flames.append(Vector4(at.x*side,at.y,at.z,1.))
	for at in [Vector3(2.95,3.35,14.9),Vector3(-2.95,3.35,14.9),Vector3(13.,1.3,1.2),Vector3(-14.6,1.2,5.2)]:
		flames.append(Vector4(at.x,at.y,at.z,1.6))
	lake.material_override.set_shader_parameter("lamps",flames)
	lake.material_override.set_shader_parameter("lit",flames.size())
	var moon := DirectionalLight3D.new()
	moon.light_color = Color("c9c4ff")
	moon.light_energy = 1.15
	add_child(moon)
	moon.look_at_from_position(Vector3(1.2,7.,-10.),Vector3.ZERO)
	var fill := DirectionalLight3D.new()
	fill.light_color = Color("7f86e6")
	fill.light_energy = .62
	add_child(fill)
	fill.look_at_from_position(Vector3(-3.,6.,9.),Vector3.ZERO)
	for side in [-1.,1.]:
		Decor.lamp(self,Vector3(side*3.95,1.75,3.1),"ff9a48",1.7,3.6)
		Decor.lamp(self,Vector3(side*4.5,2.9,-1.9),"ff9a48",1.8,4.6)
		Decor.lamp(self,Vector3(side*2.9,3.0,13.9),"ff9a48",3.2,7.)
	Decor.lamp(self,Vector3(-8.4,1.4,1.7),"ff86b4",2.4,5.5)
	Decor.lamp(self,Vector3(13.,1.5,3.4),"ffa050",2.4,6.)
	var lantern: Mesh = mesh_in(preload("res://art/sky_lantern.glb"))
	Decor.drift(self,lantern,46,Vector3(-21,1.4,-27),Vector3(42,10.5,22),{"wind":Vector3(.10,.10,.02),"stray":Vector3(.25,.14,.2),"upright":true,"power":2.6,"least":1.0})
	Decor.drift(self,lantern,26,Vector3(-24,2.2,14),Vector3(48,10.,22),{"wind":Vector3(-.08,.10,.0),"stray":Vector3(.25,.14,.2),"upright":true,"power":2.2,"least":1.})
	var petal := QuadMesh.new()
	petal.size = Vector2(.055,.040)
	Decor.drift(self,petal,150,Vector3(-9,-.3,-5),Vector3(18,6.,15),{"wind":Vector3(.42,-.33,.10),"stray":Vector3(.30,.06,.30),"spin":.8,"petal":true,"power":.85,"tint":Vector3(1.,.40,.60)})
	var spark := QuadMesh.new()
	spark.size = Vector2(.030,.030)
	Decor.drift(self,spark,60,Vector3(-9,-.2,-6),Vector3(18,2.4,18),{"wind":Vector3(.05,.04,.03),"stray":Vector3(.6,.25,.6),"power":3.2,"tint":Vector3(.9,1.,.35),"least":.4,"facing":true})
	hide()

func sheet(size: Vector2, at: Vector3, shader: String) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = size
	var part := MeshInstance3D.new()
	part.mesh = plane
	var paint := ShaderMaterial.new()
	paint.shader = load(shader)
	part.material_override = paint
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	part.position = at
	return part

func mesh_in(scene: PackedScene) -> Mesh:
	var model := scene.instantiate()
	var part: MeshInstance3D = model.find_children("*Glow*","MeshInstance3D",true,false)[0]
	var found := part.mesh
	model.free()
	return found
