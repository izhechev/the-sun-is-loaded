extends Node3D
# A drowned sanctuary. The set is modelled in Sculpt/temple.py; the water, the floor and the fish are shaders.
const Shapes = preload("res://shapes.gd")
const Decor := preload("res://decor.gd")
var sky := Sky.new()

func _ready() -> void:
	var blue := ShaderMaterial.new()
	blue.shader = preload("res://depths.gdshader")
	sky.sky_material = blue
	Decor.place(self,preload("res://art/sunken_temple.glb"),{},{"Glow":{"power":2.0},"Skin":{"velvet":.55,"glow":.10},"Leaf":{"sway":2.2},"Stone":{"grain":.26}})
	for spot in [[Vector3(0,2.8,-5.),"ffe2ae",3.0,6.5],[Vector3(-4.4,1.4,.6),"58ffd0",2.2,4.],[Vector3(4.4,1.4,.6),"58ffd0",2.2,4.],[Vector3(-6.2,2.0,3.6),"ff8a6a",2.6,5.],[Vector3(6.4,2.0,5.4),"ffb45c",2.8,5.5],[Vector3(0,3.6,11.8),"ffe2ae",2.6,6.5]]:
		Decor.lamp(self,spot[0],spot[1],spot[2],spot[3])
	for spot in [[Vector3(-3.4,0,-3.2),1.1],[Vector3(3.0,0,-6.0),1.4],[Vector3(-6.6,0,3.8),1.2],[Vector3(7.0,0,4.4),1.3],[Vector3(.8,0,8.8),1.0]]:
		Decor.beam(self,spot[0]+Vector3(-2.6,11.,-4.4),spot[0],.30,spot[1],Vector3(.52,1.,.84),.050)
	var pearl := QuadMesh.new()
	pearl.size = Vector2(.075,.075)
	Decor.drift(self,pearl,110,Vector3(-9,-.1,-8),Vector3(18,8.,21),{"wind":Vector3(.02,.42,.0),"stray":Vector3(.16,.05,.16),"facing":true,"bubble":true,"power":1.7,"tint":Vector3(.62,1.,.95),"least":.22})
	var speck := QuadMesh.new()
	speck.size = Vector2(.016,.016)
	Decor.drift(self,speck,120,Vector3(-7,.0,-7),Vector3(14,5.,17),{"wind":Vector3(.03,-.03,.02),"stray":Vector3(.3,.2,.3),"facing":true,"power":1.2,"tint":Vector3(.6,1.,.85),"least":.4})
	for shoal in [[Vector3(-1.,4.4,-10.),Vector3(6.,1.2,3.),34,1.5],[Vector3(-8.5,3.4,3.),Vector3(2.6,1.0,4.5),22,1.2],[Vector3(8.8,3.0,3.6),Vector3(2.4,.9,4.),20,1.2],[Vector3(0.,4.6,12.5),Vector3(5.5,.9,3.),24,1.3]]:
		swim(preload("res://art/fish.glb"),shoal[2],shoal[0],shoal[1],shoal[3],0.)
	swim(preload("res://art/manta.glb"),1,Vector3(0,7.4,1.),Vector3(11.,1.2,11.),1.3,1.)
	var plane := PlaneMesh.new()
	plane.size = Vector2(60,60)
	var floor_mesh := Shapes.model(self,plane,Vector3(0,0,3.8),"21556a")
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://tide.gdshader")
	floor_mesh.material_override = paint
	for i in 2:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = Vector3(-42,-30,0) if i==0 else Vector3(-25,156,0)
		lamp.light_energy = 1.95 if i==0 else 2.1
		lamp.light_color = Color("fff3d8") if i==0 else Color("6ff0ff")
		lamp.shadow_enabled = i==0
		lamp.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		lamp.directional_shadow_max_distance = 20.
		add_child(lamp)
	hide()

# A shoal, or one slow ray, going round and round on its own.
func swim(scene: PackedScene, count: int, at: Vector3, reach: Vector3, size: float, wings: float) -> void:
	var model := scene.instantiate()
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = model.find_children("*","MeshInstance3D",true,false)[0].mesh
	model.free()
	many.instance_count = count
	for i in count:
		many.set_instance_transform(i,Transform3D.IDENTITY)
	var shoal := MultiMeshInstance3D.new()
	shoal.multimesh = many
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://shoal.gdshader")
	for entry in [["reach",reach],["size",size],["wings",wings],["seed",at.x+at.z*3.]]:
		paint.set_shader_parameter(entry[0],entry[1])
	shoal.material_override = paint
	shoal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shoal.custom_aabb = AABB(-reach-Vector3.ONE*2.,reach*2.+Vector3.ONE*4.)
	add_child(shoal)
	shoal.position = at
