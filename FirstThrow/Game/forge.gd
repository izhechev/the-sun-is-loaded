extends Node3D
# The place where suns are hammered. The set is modelled in Sculpt/smithy.py; lava, fire and smoke are shaders.
const Decor := preload("res://decor.gd")
var sky := Sky.new()
var gears: Array[Node3D] = []
var speeds: Array[float] = []
var pot: Node3D
var pour: MeshInstance3D
var age := 0.

func _ready() -> void:
	var smoke := ShaderMaterial.new()
	smoke.shader = preload("res://smoke_sky.gdshader")
	sky.sky_material = smoke
	var set_piece := Decor.place(self,preload("res://art/ember_forge.glb"),{},{"Glow":{"power":2.0,"flicker":.07},"Iron":{"rough":.50,"grain":.42},"Gilt":{"rough":.32}})
	for entry in [["GearA",.16],["GearB",-.267],["GearC",-.40],["GearD",-.267],["GearE",.13],["GearF",-.15]]:
		gears.append(set_piece.find_child(entry[0],true,false))
		speeds.append(entry[1])
	pot = set_piece.find_child("Crucible",true,false)
	var ground := PlaneMesh.new()
	ground.size = Vector2(70,70)
	card(ground,Vector3(0,.0,4.35),"res://forge_floor.gdshader")
	var mouth := QuadMesh.new()
	mouth.size = Vector2(4.6,4.6)
	card(mouth,Vector3(0,2.55,-7.25),"res://furnace_fire.gdshader")
	var stream := CylinderMesh.new()
	stream.top_radius = .15
	stream.bottom_radius = .10
	stream.height = 3.66
	stream.radial_segments = 12
	stream.rings = 14
	pour = card(stream,Vector3(-4.24,2.36,-4.4),"res://pour.gdshader")
	# Lava falls between the cliffs.
	for spot in [Vector3(-9.55,3.4,-.6),Vector3(9.55,3.9,.4),Vector3(-9.6,3.0,10.8),Vector3(9.6,3.4,11.4)]:
		var fall := CylinderMesh.new()
		fall.top_radius = .42
		fall.bottom_radius = .62
		fall.height = spot.y*2.
		fall.radial_segments = 14
		fall.rings = 18
		var sheet := card(fall,spot,"res://pour.gdshader")
		sheet.scale.x = .45
		Decor.lamp(self,spot*Vector3(.93,.35,1.),"ff5a1a",3.2,5.5)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38,-40,0)
	key.light_color = Color("ffe0c8")
	key.light_energy = 1.25
	key.shadow_enabled = true
	key.shadow_blur = 1.6
	key.directional_shadow_max_distance = 16.
	key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-18,145,0)
	rim.light_color = Color("ff6f36")
	rim.light_energy = 2.0
	add_child(rim)
	# A little cold light from the smoke hole keeps the iron from turning orange all over.
	var cold := DirectionalLight3D.new()
	cold.rotation_degrees = Vector3(-80,30,0)
	cold.light_color = Color("7f8cff")
	cold.light_energy = .42
	add_child(cold)
	Decor.lamp(self,Vector3(0,2.5,-5.0),"ff6420",5.0,8.5)
	Decor.lamp(self,Vector3(-4.3,2.6,-3.4),"ff8a30",3.4,6.)
	for side in [-1.,1.]:
		Decor.lamp(self,Vector3(side*6.0,.7,-1.6),"ff4c14",3.0,6.)
		Decor.lamp(self,Vector3(side*6.0,.7,10.6),"ff4c14",3.0,6.5)
	Decor.lamp(self,Vector3(7.2,2.0,3.7),"ff8230",2.6,4.5)
	Decor.lamp(self,Vector3(-7.4,3.0,5.0),"ffa040",3.4,5.)
	Decor.lamp(self,Vector3(0,3.6,11.4),"ff8a3c",2.6,7.)
	var spark := QuadMesh.new()
	spark.size = Vector2(.024,.050)
	Decor.drift(self,spark,170,Vector3(-9,-.1,-7),Vector3(18,8.,21),{"wind":Vector3(.10,.80,.04),"stray":Vector3(.35,.2,.35),"facing":true,"power":3.4,"tint":Vector3(1.,.36,.06),"least":.3})
	hide()

func card(shape: Mesh, at: Vector3, shader: String) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = shape
	var paint := ShaderMaterial.new()
	paint.shader = load(shader)
	part.material_override = paint
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	part.position = at
	return part

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	for i in gears.size():
		gears[i].rotation.z += dt*speeds[i]
	pot.rotation.z = -.45+.012*sin(age*.8)
