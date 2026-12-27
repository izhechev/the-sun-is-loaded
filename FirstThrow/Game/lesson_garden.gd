extends Node3D
# A conservatory over a lily pond. The set is modelled in Blender; the sky, the water and everything in the air are shaders.
# It has three looks: a summer morning, a garden that glows at night, and deep winter (Sculpt/glass_looks.py).
const House := preload("res://art/glasshouse.glb")
const Glaze := preload("res://enamel.gdshader")
const SkyArt := preload("res://daybreak.gdshader")
const Water := preload("res://pond.gdshader")
const Decor := preload("res://decor.gd")
const COLD := Basis(Vector3(.607,.173,.198),Vector3(.308,.791,.389),Vector3(.057,.064,.523))
const DARK := Basis(Vector3(.10,.10,.16),Vector3(.05,.24,.26),Vector3(.05,.12,.34))
const NIGHT_LEAF := {"dye":DARK,"aura":1.}
const LOOKS := [{},{
	"Sky": {"night":1.},
	"Metal": {"dye":DARK},"Porcelain": {"dye":Basis(Vector3(.12,.12,.22),Vector3(.06,.24,.30),Vector3(.06,.14,.36))},"Glaze": {"dye":DARK},
	"Leaf": NIGHT_LEAF,
	"Petal": {"dye":Basis(Vector3(.72,.08,.80),Vector3(.02,.42,.30),Vector3(.14,.36,.80)),"glow":.85},
	"Distant": {"dye":Basis(Vector3(.022,.030,.060),Vector3(.016,.055,.080),Vector3(.016,.040,.110))},
	"Pond": {"dye":Basis(Vector3(.16,.22,.45),Vector3(.06,.42,.45),Vector3(.05,.30,.60))},
	"Pots Stone": {"dye":DARK},"Pots Gilt": {"dye":Basis(Vector3(.22,.20,.26),Vector3(.10,.22,.24),Vector3(.05,.12,.30))},"Pots Gloss": {"dye":DARK},"Pots Wood": {"dye":DARK},"Pots Bark": {"dye":DARK},
	"Pots Leaf": {"dye":DARK,"velvet":2.2},"Pots Petal": {"dye":Basis(Vector3(.72,.08,.80),Vector3(.02,.42,.30),Vector3(.14,.36,.80)),"glow":.85},"Pots Skin": {"dye":Basis(Vector3(.35,.9,.7),Vector3(.1,.6,.4),Vector3(.1,.3,.8)),"glow":.9},
	"Key": {"light_color":Color("8fb4ff"),"light_energy":.95},
	"Fill": {"light_color":Color("4ad8d0"),"light_energy":.42},
	"Beams": {"tint":Vector3(.30,.62,1.),"power":.024},
	"Butterflies": {"dye":Basis(Vector3(.05,.20,.35),Vector3(.05,.30,.28),Vector3(.08,.22,.50)),"glow":.7},
	"Dust": {"tint":Vector3(.62,1.,.16)},
},{
	"Sky": {"dye":Basis(Vector3(.50,.22,.22),Vector3(.09,.22,.24),Vector3(.09,.13,.40))},
	"Metal": {"dye":COLD,"snow":1.},"Porcelain": {"dye":COLD,"snow":.62},"Glaze": {"dye":COLD,"snow":1.},
	"Leaf": {"dye":COLD,"snow":1.},"Petal": {"dye":COLD,"snow":.7},
	"Distant": {"dye":COLD,"snow":.90,"dusk":Vector3(.50,.54,.84)},
	"Pond": {"ice":1.,"dye":Basis(Vector3(.52,0,0),Vector3(0,.66,0),Vector3(0,0,.92))},
	"Pots Stone": {"dye":COLD,"snow":1.},"Pots Gilt": {"snow":.8},"Pots Gloss": {"dye":COLD,"snow":1.},"Pots Wood": {"dye":COLD,"snow":1.},"Pots Bark": {"dye":COLD,"snow":1.},
	"Pots Leaf": {"dye":COLD,"snow":1.},"Pots Petal": {"dye":COLD,"snow":.8},"Pots Skin": {"snow":.6},
	"Key": {"light_color":Color("b4caff"),"light_energy":1.35},
	"Fill": {"light_color":Color("ff9c74"),"light_energy":.42},
	"Light": {"glow":3.2},
	"Beams": {"tint":Vector3(.80,.86,1.),"power":.016},
}]
var materials := {}
var things := {}         # lights, sky and finishes that exist once
var groups := {}         # materials that always change together, by name
var only := [[],[],[]]   # what you see in one look only
var worn := 0

func setup() -> void:
	install(House)
	install(preload("res://art/scenery.glb"))
	install(preload("res://art/botanical.glb"))
	close_the_back()
	var pots := {}
	Decor.place(self,preload("res://art/orangery.glb"),pots,{"Stone":{"rough":.8}})
	for name in pots:
		things["Pots "+name] = pots[name]
	var water := MeshInstance3D.new()
	water.name = "Lily pond"
	var surface := PlaneMesh.new()
	surface.size = Vector2(26., 24.)
	water.mesh = surface
	water.position = Vector3(0,-.155,.0)
	var ripples := ShaderMaterial.new()
	ripples.shader = Water
	water.material_override = ripples
	things["Pond"] = ripples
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
	things["Key"] = key
	var fill := DirectionalLight3D.new()
	fill.name = "LGT_Fill_Pond"
	fill.rotation_degrees = Vector3(-28,33,0)
	fill.light_color = Color("ccf6ff")
	fill.light_energy = .42
	add_child(fill)
	things["Fill"] = fill
	groups["Beams"] = []
	groups["Butterflies"] = []
	# Morning light through the roof, and something alive in it.
	for spot in [Vector3(-3.4,0,-1.8),Vector3(1.9,0,-3.6),Vector3(5.6,0,.6),Vector3(-1.2,0,8.4)]:
		groups["Beams"].append(Decor.beam(self,spot+Vector3(-3.6,9.4,-5.6),spot,.42,.95,Vector3(1.,.80,.46),.030).material_override)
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
		groups["Butterflies"].append(paint)
		cloud.custom_aabb = AABB(Vector3.ZERO,box.size)
		add_child(cloud)
		only[0].append(cloud)
		only[1].append(cloud)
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
	for family in materials:
		if materials[family] == part.material_override:
			groups[family].append(paint)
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
	things["Dust"] = mat
	only[0].append(specks)
	only[1].append(specks)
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
			groups[family] = [mat]
		if family in ["Distant","Light","Petal"]:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.material_override = materials[family]

func daybreak() -> Environment:
	var env := Environment.new()
	var atmosphere := Sky.new()
	var sky_paint := ShaderMaterial.new()
	sky_paint.shader = SkyArt
	things["Sky"] = sky_paint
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

# Put on one of the three looks. What only that look needs is built the first time you see it.
func wear(look: int) -> void:
	if look == 1 and only[1].size() == 3:
		night_garden()
	elif look == 2 and only[2].is_empty():
		frost()
	worn = look
	Decor.wear(things,LOOKS,look)
	for name in groups:
		for paint in groups[name]:
			Decor.wear({name:paint},LOOKS,look)
	for i in only.size():
		for part in only[i]:
			part.visible = part in only[look]

func night_garden() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var tall := []
	var small := []
	for at in [[Vector3(-4.75,-.16,-1.5),1.05],[Vector3(4.85,-.16,-2.1),1.15],[Vector3(-6.3,-.16,1.9),1.1],[Vector3(6.4,-.16,1.4),1.],[Vector3(-3.0,-.16,-5.0),.95],[Vector3(3.3,-.16,-5.6),1.05],[Vector3(-8.6,-.16,-3.6),1.5],[Vector3(8.8,-.16,-3.2),1.45],[Vector3(-5.1,-.16,7.2),1.],[Vector3(5.2,-.16,7.9),1.05]]:
		tall.append(Decor.spot(at[0],rng.randf()*TAU,at[1]))
		only[1].append(Decor.lamp(self,at[0]+Vector3(0,1.5,.5),"3ce8d8",2.4,4.2))
	for at in [Vector3(-3.95,-.12,.6),Vector3(4.0,-.12,.2),Vector3(-4.1,-.12,3.4),Vector3(4.2,-.12,3.7),Vector3(-1.4,-.14,-3.4),Vector3(1.6,-.14,-3.5),Vector3(-6.0,-.14,-3.4),Vector3(6.2,-.14,-3.8),Vector3(-4.0,-.12,9.4),Vector3(4.1,-.12,9.8),Vector3(-.2,-.14,-5.8)]:
		small.append(Decor.spot(at,rng.randf()*TAU,rng.randf_range(.75,1.15)))
		only[1].append(Decor.lamp(self,at+Vector3(0,.8,.3),"ff5ce0",1.3,2.8))
	var glowing := {"Glow":{"power":2.0},"Crystal":{"glow":.95,"beat":.18,"velvet":1.9,"rough":.35},"Skin":{"glow":.35,"velvet":.9}}
	only[1].append(Decor.scatter(self,preload("res://art/mushrooms.glb"),tall,glowing))
	only[1].append(Decor.scatter(self,preload("res://art/mushrooms_pink.glb"),small,glowing))
	var vines := []
	for at in [Vector3(-3.6,6.2,-3.0),Vector3(3.8,6.1,-3.3),Vector3(-5.0,6.0,-.8),Vector3(5.2,6.0,-1.0),Vector3(-2.2,6.6,-6.6),Vector3(2.4,6.7,-6.8),Vector3(-4.3,5.6,2.6),Vector3(4.5,5.6,2.4),Vector3(-6.4,5.4,-4.),Vector3(6.6,5.4,-4.),Vector3(0.,7.0,-7.),Vector3(-4.6,5.8,7.6),Vector3(4.6,5.8,8.)]:
		vines.append(Decor.spot(at,rng.randf()*TAU,rng.randf_range(1.15,1.7)))
	only[1].append(Decor.scatter(self,preload("res://art/night_bells.glb"),vines,{"Petal":{"glow":.85,"sway":1.6},"Leaf":{"sway":1.6},"Glow":{"power":2.4}}))
	var spark := QuadMesh.new()
	spark.size = Vector2(.056,.056)
	only[1].append(Decor.drift(self,spark,150,Vector3(-9,.1,-7),Vector3(18,4.2,18),{"wind":Vector3(.05,.05,.04),"stray":Vector3(.9,.45,.9),"facing":true,"power":3.4,"tint":Vector3(.72,1.,.20),"least":.35}))

func frost() -> void:
	only[2].append(Decor.place(self,preload("res://art/frost_house.glb")))
	var fringes := []
	# Along the big arch, under the smaller ones, and from the beam above them all.
	for i in 11:
		var a := deg_to_rad(18.+14.4*i)
		fringes.append(Decor.spot(Vector3(3.72*cos(a),2.22+3.72*sin(a),-7.30),0.,.72))
	for x in [-9.9,-8.8,-6.2,-5.0,5.0,6.2,8.8,9.9]:
		fringes.append(Decor.spot(Vector3(x,4.18,-7.30),0.,.92))
	for i in 15:
		fringes.append(Decor.spot(Vector3(-10.5+1.5*i,7.05,-7.25),0.,1.1))
	for z in [-5.6,-1.9,1.9,5.6,9.4]:
		for side in [-1.,1.]:
			fringes.append(Decor.spot(Vector3(side*10.9,4.18,z),PI*.5,1.3))
	only[2].append(Decor.scatter(self,preload("res://art/icicles.glb"),fringes))
	var man := Decor.place(self,preload("res://art/snowman.glb"),{},{"Glow":{"power":3.},"Skin":{"glow":.10}})
	man.position = Vector3(2.30,.0,-2.45)
	man.rotation.y = -.30
	man.scale = Vector3.ONE*1.12
	only[2].append(man)
	# It is almost dark, and the lamps are the only warm thing left.
	for at in [Vector3(-4.6,3.0,-4.0),Vector3(4.7,3.0,-4.0),Vector3(-6.0,2.7,3.0),Vector3(6.0,2.7,3.0),Vector3(0,3.4,10.)]:
		only[2].append(Decor.lamp(self,at,"ff9a48",3.4,6.2))
	only[2].append(Decor.lamp(self,Vector3(-3.4,.7,-3.4),"58c8ff",1.6,4.))
	only[2].append(Decor.lamp(self,Vector3(4.4,.7,-3.6),"58c8ff",1.6,4.))
	var flake := QuadMesh.new()
	flake.size = Vector2(.062,.062)
	only[2].append(Decor.drift(self,flake,520,Vector3(-9,-.1,-7),Vector3(18,7.4,19),{"wind":Vector3(.10,-.52,.06),"stray":Vector3(.34,.06,.34),"facing":true,"power":1.05,"tint":Vector3(1.,1.02,1.08),"least":.35}))
