extends Node3D

const House := preload("res://art/glasshouse.glb")
const Glaze := preload("res://enamel.gdshader")
const SkyArt := preload("res://daybreak.gdshader")
const Water := preload("res://pond.gdshader")
const Decor := preload("res://decor.gd")
var materials := {}

func setup() -> void:
	install(House)
	install(preload("res://art/scenery.glb"))
	install(preload("res://art/botanical.glb"))
	close_the_back()
	Decor.place(self,preload("res://art/orangery.glb"),{},{"Stone":{"rough":.8}})
	var water := MeshInstance3D.new()
	water.name = "Lily pond"
	var surface := PlaneMesh.new()
	surface.size = Vector2(26., 24.)
	water.mesh = surface
	water.position = Vector3(0,-.155,.0)
	var ripples := ShaderMaterial.new()
	ripples.shader = Water
	water.material_override = ripples
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	add_pollen()
	var key := DirectionalLight3D.new()
	key.name = "LGT_Key_Morning"
	key.rotation_degrees = Vector3(-42,-144,0)
	key.light_color = Color("ffdfa4")
	key.light_energy = 2.10
	key.shadow_enabled = true
	key.shadow_bias = .04
	key.shadow_normal_bias = 1.0
	key.directional_shadow_max_distance = 21.
	key.shadow_blur = 2.26
	key.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	key.light_angular_distance = .0
	add_child(key)
	var fill := DirectionalLight3D.new()
	fill.name = "LGT_Fill_Pond"
	fill.rotation_degrees = Vector3(-28,33,0)
	fill.light_color = Color("ccf6ff")
	fill.light_energy = .42
	add_child(fill)
	# Morning light through the roof, and something alive in it.
	for spot in [Vector3(-3.4,0,-1.8),Vector3(1.9,0,-3.6),Vector3(5.6,0,.6),Vector3(-1.2,0,8.4)]:
		Decor.beam(self,spot+Vector3(-3.6,9.4,-5.6),spot,.42,.95,Vector3(1.,.80,.46),.030)
	var wings: Mesh
	var model := preload("res://art/butterfly.glb").instantiate()
	for part in model.find_children("*","MeshInstance3D",true,false):
		wings = part.mesh
	model.free()
	for box in [AABB(Vector3(-8.5,.5,-6.5),Vector3(17,2.6,6.)),AABB(Vector3(-9,.6,2.),Vector3(18,2.4,16.))]:
		var flock := MultiMesh.new()
		flock.transform_format = MultiMesh.TRANSFORM_3D
		flock.mesh = wings
		flock.instance_count = 9
		for i in 9:
			flock.set_instance_transform(i,Transform3D.IDENTITY)
		var cloud := MultiMeshInstance3D.new()
		cloud.multimesh = flock
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://butterfly.gdshader")
		paint.set_shader_parameter("span",box.size)
		cloud.material_override = paint
		cloud.custom_aabb = AABB(Vector3.ZERO,box.size)
		add_child(cloud)
		cloud.position = box.position

# The model only covered what you see facing forward. The same walls, planting and hills, turned around, finish the room.
func close_the_back() -> void:
	var back := Transform3D(Basis(Vector3.UP,PI),Vector3(0,0,3.65))
	var parts := find_children("*","MeshInstance3D",true,false)
	for part in parts:
		var id := String(part.name)
		if id.begins_with("GrandWindow"):
			# The big arch becomes an open doorway: nothing across it below head height.
			copy(part,back,Vector3(-5,-1,10.5),Vector3(5,7.6,12.2),3.3)
		elif id.begins_with("SideSideFan") or id in ["Pier_001","Pier_002","Pier_003","Pier_004"]:
			copy(part,back)
		elif id in ["Blossoms","Branch","Climbing vines","Foliage","Lanceolate leaves","Garden bronzes"]:
			copy(part,back,Vector3(-12,-1,6.4),Vector3(12,7.2,12.4),3.8)
			if id in ["Climbing vines","Foliage"]:
				continue
			var top := 7.2 if id == "Garden bronzes" else 2.5
			copy(part,Transform3D(Basis(Vector3.UP,PI*.5),Vector3(0,0,2.)),Vector3(-12.4,-1,-4.),Vector3(-7.3,top,8.8))
			copy(part,Transform3D(Basis(Vector3.UP,-PI*.5),Vector3(0,0,1.)),Vector3(7.3,-1,-4.),Vector3(12.4,top,8.8))
		elif id.begins_with("High country") or id.begins_with("Orchard") or id.begins_with("Treetops"):
			if not id.ends_with("3"):
				copy(part,Transform3D(Basis(Vector3.UP,PI)*Basis.from_scale(Vector3(-1,1,1)),Vector3(0,0,14.)))
			copy(part,Transform3D(Basis(Vector3.UP,PI*.5)*Basis.from_scale(Vector3(-1,1,1)),Vector3(-4.2,0,2.)))
			copy(part,Transform3D(Basis(Vector3.UP,-PI*.5),Vector3(4.2,0,1.)))

func copy(part: MeshInstance3D, turn: Transform3D, from := Vector3.ZERO, to := Vector3.ZERO, path := 0.) -> void:
	var twin := MeshInstance3D.new()
	twin.mesh = part.mesh
	twin.material_override = part.material_override
	twin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(twin)
	twin.transform = turn*(global_transform.affine_inverse()*part.global_transform if is_inside_tree() else part.transform)
	if to == from:
		return
	var paint: ShaderMaterial = part.material_override.duplicate()
	paint.set_shader_parameter("plot_from",from)
	paint.set_shader_parameter("plot_to",to)
	paint.set_shader_parameter("path",path)
	twin.material_override = paint
	# Only drawn while its own corner of the room is in view.
	twin.custom_aabb = twin.transform.affine_inverse()*AABB(from,to-from)

# A single mesh carries the motes beside the arches, clear of the main throw.
func add_pollen() -> void:
	var points := ImmediateMesh.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	points.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 106:
		var side := -1. if i%2 else 1.
		var p := Vector3(side*rng.randf_range(1.81,5.75),rng.randf_range(.27,4.2),rng.randf_range(-4.8,1.08))
		var r := rng.randf_range(.018,.062)
		var timing := Color(rng.randf(),rng.randf(),0.)
		for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ONE,Vector2.DOWN,Vector2.ZERO]:
			points.surface_set_uv(uv)
			points.surface_set_color(timing)
			points.surface_add_vertex(p + Vector3(uv.x*2.-1.,uv.y*2.-1.,0)*r)
	points.surface_end()
	var specks := MeshInstance3D.new()
	specks.name = "Morning dust"
	specks.mesh = points
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://pollen.gdshader")
	specks.material_override = mat
	specks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(specks)

func install(scene: PackedScene) -> void:
	var model := scene.instantiate()
	add_child(model)
	for part in model.find_children("*","MeshInstance3D",true,false):
		var surface: Material = part.mesh.surface_get_material(0)
		var family := surface.resource_name
		if not materials.has(family):
			var mat := ShaderMaterial.new()
			mat.shader = Glaze
			mat.set_shader_parameter("brass",1. if family == "Metal" else 0.)
			mat.set_shader_parameter("stone",1. if family == "Porcelain" else 0.)
			mat.set_shader_parameter("plant",1. if family == "Leaf" else 0.)
			mat.set_shader_parameter("glow",2.1 if family == "Light" else .168 if family == "Petal" else 0.)
			if family == "Distant":
				mat.shader = preload("res://valley.gdshader")
			materials[family] = mat
		if family in ["Distant","Light","Petal"]:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.material_override = materials[family]

func daybreak() -> Environment:
	var env := Environment.new()
	var atmosphere := Sky.new()
	var sky_paint := ShaderMaterial.new()
	sky_paint.shader = SkyArt
	atmosphere.sky_material = sky_paint
	env.sky = atmosphere
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bce3ff")
	env.ambient_light_energy = .41
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = .90
	env.tonemap_white = 4.
	env.ssao_enabled = RenderingServer.get_current_rendering_method() == "forward_plus"
	env.ssao_radius = .57
	env.ssao_intensity = 2.45
	env.ssao_power = 1.54
	env.glow_enabled = true
	env.glow_hdr_threshold = 1.02
	env.glow_bloom = 0.
	env.glow_intensity = .36
	env.glow_strength = .96
	env.fog_enabled = true
	env.fog_light_color = Color("b0dfdc")
	env.fog_density = .0012
	env.fog_sky_affect = .06
	return env

