extends Node3D
# A greenhouse made of balloons over a pond (Sculpt/glasshouse.py). It has three looks: a summer morning,
# a garden that glows at night, and deep winter (Sculpt/glass_looks.py).
const Decor := preload("res://decor.gd")
const COLD := Basis(Vector3(.94,.12,.14),Vector3(-.11,.76,.85),Vector3(.18,.20,.70))
const FROST := Basis(Vector3(.93,-.07,-.51),Vector3(.29,1.12,1.23),Vector3(0,.01,1.86))
const DARK := Basis(Vector3(.12,.09,.24),Vector3(.05,.30,.34),Vector3(.05,.12,.44))
const NEON := Basis(Vector3(.80,.10,.62),Vector3(.10,.52,.34),Vector3(.20,.34,.80))
const LOOKS := [{},{
	"Sky": {"night":1.},
	"Gloss": {"dye":DARK,"gleam":.30},"Stone": {"dye":DARK},"Bark": {"dye":DARK},"Cloth": {"dye":DARK},
	"Gilt": {"dye":Basis(Vector3(.20,.18,.40),Vector3(.10,.30,.34),Vector3(.05,.12,.44))},
	"Leaf": {"dye":DARK,"velvet":2.4,"gleam":.12},
	"Petal": {"dye":NEON,"glow":.75},"Skin": {"dye":NEON,"glow":.85},
	"Distant": {"dye":Basis(Vector3(.030,.045,.10),Vector3(.026,.10,.15),Vector3(.022,.055,.17))},
	"Pond": {"dye":Basis(Vector3(.16,.22,.45),Vector3(.06,.34,.42),Vector3(.05,.18,.46))},
	"Floor": {"dye":DARK},
	"Key": {"light_color":Color("8fb4ff"),"light_energy":1.05},
	"Fill": {"light_color":Color("4ad8d0"),"light_energy":.46},
	"Beams": {"tint":Vector3(.30,.62,1.),"power":.020},
	"Butterflies": {"dye":Basis(Vector3(.05,.20,.35),Vector3(.05,.30,.28),Vector3(.08,.22,.50)),"glow":.7},
	"Dust": {"tint":Vector3(.62,1.,.16)},
},{
	"Sky": {"dye":Basis(Vector3(.95,.30,.28),Vector3(.18,.70,.30),Vector3(.05,.10,.80))},
	"Gloss": {"dye":COLD,"snow":1.},"Stone": {"dye":COLD,"snow":1.},"Bark": {"dye":COLD,"snow":.8},"Cloth": {"snow":1.},
	"Gilt": {"snow":.9},"Leaf": {"dye":FROST,"snow":.85},"Petal": {"snow":.5},"Skin": {"snow":.8},
	"Distant": {"dye":Basis(Vector3(1.25,.24,-1.05),Vector3(.35,1.,1.57),Vector3(-.11,-.21,.32)),"snow":.62,"dusk":Vector3(.66,.88,1.42)},
	"Pond": {"ice":1.,"dye":Basis(Vector3(.52,0,0),Vector3(0,.92,0),Vector3(0,0,1.35))},
	"Floor": {"dye":Basis(Vector3(1.28,.79,-.77),Vector3(-2.24,-.41,3.72),Vector3(2.74,1.08,-2.20)),"snow":.12},
	"Key": {"light_color":Color("eef4ff"),"light_energy":1.35},
	"Fill": {"light_color":Color("a8d0ff"),"light_energy":.50},
	"Glow": {"power":2.0},
	"Beams": {"tint":Vector3(.80,.86,1.),"power":.012},
}]
var things := {}         # finishes, lights and sky by name
var groups := {}         # materials that always change together
var only := [[],[],[]]   # what you see in one look only
var worn := 0

func setup() -> void:
	Decor.place(self,preload("res://art/glasshouse.glb"),things,{"Glow":{"power":1.25},"Gloss":{"glow":.18}})
	things["Floor"] = Decor.plane(self,Vector2(7.2,13.8),Vector3(0,0,4.0),preload("res://house_floor.gdshader"))
	things["Pond"] = Decor.plane(self,Vector2(26.,24.),Vector3(0,-.155,0),preload("res://pond.gdshader"))
	add_pollen()
	var key := DirectionalLight3D.new()
	key.name = "LGT_Key_Morning"
	key.rotation_degrees = Vector3(-46,-144,0)
	key.light_color = Color("fff0cc")
	key.light_energy = 1.30
	key.shadow_enabled = true
	key.shadow_bias = .04
	key.shadow_normal_bias = 1.0
	key.directional_shadow_max_distance = 21.
	key.shadow_blur = 3.2
	key.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(key)
	things["Key"] = key
	var fill := DirectionalLight3D.new()
	fill.name = "LGT_Fill_Pond"
	fill.rotation_degrees = Vector3(-28,33,0)
	fill.light_color = Color("ccf6ff")
	fill.light_energy = .48
	add_child(fill)
	things["Fill"] = fill
	groups["Beams"] = []
	groups["Butterflies"] = []
	# Morning light through the roof, and something alive in it.
	for spot in [Vector3(-3.4,0,-1.8),Vector3(5.6,0,.6),Vector3(-1.2,0,8.4)]:
		groups["Beams"].append(Decor.beam(self,spot+Vector3(-3.6,9.4,-5.6),spot,.5,1.1,Vector3(1.,.86,.60),.018).material_override)
	var wings: Mesh
	var model := preload("res://art/butterfly.glb").instantiate()
	for part in model.find_children("*","MeshInstance3D",true,false):
		wings = part.mesh
	model.free()
	for box in [AABB(Vector3(-8.5,.5,-6.5),Vector3(17,2.6,6.)),AABB(Vector3(-9,.6,2.),Vector3(18,2.4,16.))]:
		var flock := MultiMesh.new()
		flock.transform_format = MultiMesh.TRANSFORM_3D
		flock.mesh = wings
		flock.instance_count = 7
		for i in 7:
			flock.set_instance_transform(i,Transform3D.IDENTITY)
		var cloud := MultiMeshInstance3D.new()
		cloud.multimesh = flock
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://butterfly.gdshader")
		paint.set_shader_parameter("span",box.size)
		paint.set_shader_parameter("size",Vector2(2.2,3.2))
		cloud.material_override = paint
		groups["Butterflies"].append(paint)
		cloud.custom_aabb = AABB(Vector3.ZERO,box.size)
		add_child(cloud)
		only[0].append(cloud)
		only[1].append(cloud)
		cloud.position = box.position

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

func daybreak() -> Environment:
	var env := Environment.new()
	var atmosphere := Sky.new()
	var sky_paint := ShaderMaterial.new()
	sky_paint.shader = preload("res://daybreak.gdshader")
	things["Sky"] = sky_paint
	atmosphere.sky_material = sky_paint
	env.sky = atmosphere
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bce3ff")
	env.ambient_light_energy = .62
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = .90
	env.tonemap_white = 4.
	env.ssao_enabled = RenderingServer.get_current_rendering_method() == "forward_plus"
	env.ssao_radius = .57
	env.ssao_intensity = 1.3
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
	var glowing := {"Glow":{"power":1.5},"Crystal":{"glow":.55,"beat":.14,"velvet":1.0},"Skin":{"glow":.35,"velvet":.9}}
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
