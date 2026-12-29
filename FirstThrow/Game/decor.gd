extends RefCounted
# Brings a Blender set into a room and finishes each surface by the name of its material.
const Ornament := preload("res://ornament.gdshader")
const Ember := preload("res://ember.gdshader")
const SPECIAL := {
	"Glow": Ember,
	"Stained": preload("res://stained.gdshader"),
	"Night": preload("res://nightglass.gdshader"),
	"Glass": preload("res://glass.gdshader"),
	"Ice": preload("res://ice.gdshader"),
	"Slime": preload("res://slime.gdshader"),
	"Broth": preload("res://broth.gdshader"),
	"Ghost": preload("res://ghost.gdshader"),
	"Medusa": preload("res://medusa.gdshader"),
	"Distant": preload("res://valley.gdshader"),
}
const LOOKS := {
	"Gilt": {"metal":1.,"rough":.30,"shine":.6,"gleam":.55},
	"Iron": {"metal":.45,"rough":.36,"shine":.5,"gleam":.35},
	"Stone": {"rough":.75,"shine":.25},
	"Gloss": {"rough":.30,"shine":.5,"gleam":.50,"velvet":.20},
	"Wood": {"rough":.50,"shine":.35,"gleam":.16},
	"Bark": {"rough":.60,"shine":.30,"gleam":.12,"velvet":.4},
	"Cloth": {"rough":.95,"shine":.08,"velvet":.5},
	"Skin": {"rough":.36,"shine":.45,"gleam":.40,"velvet":.30},
	"Leaf": {"rough":.46,"shine":.36,"gleam":.22,"velvet":.35,"sway":1.,"through":.5},
	"Petal": {"rough":.50,"shine":.30,"gleam":.22,"velvet":.45,"through":.6,"glow":.06},
	"Crystal": {"rough":.18,"shine":.6,"gleam":.7,"glow":.42,"beat":.30,"velvet":1.6},
	"Shade": {"rough":.24,"shine":.5,"gleam":.4,"glow":.55,"through":1.},
	"Hoard": {"metal":1.,"rough":.28,"shine":.6,"gleam":.5,"glow":.40},
	"Lining": {"rough":.95,"shine":.06,"velvet":.45,"glow":.02},
	"Bone": {"rough":.42,"shine":.4,"gleam":.3,"velvet":.25,"glow":.05},
	"Snow": {"rough":.90,"shine":.12,"velvet":.45,"glow":.06},
	"Creeper": {"rough":.36,"shine":.45,"gleam":.45,"velvet":.35,"through":.15},
	"Void": {"rough":.95,"shine":0.},
}

static func finish(name: String, extra := {}) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	if SPECIAL.has(name):
		paint.shader = SPECIAL[name]
		# A drink is behind its glass.
		paint.render_priority = -1 if name == "Broth" else 0
	else:
		paint.shader = Ornament
		var look: Dictionary = LOOKS.get(name,{})
		for key in look:
			paint.set_shader_parameter(key,look[key])
	for key in extra:
		paint.set_shader_parameter(key,extra[key])
	return paint

# `paints` collects one material per finish so a room can change its mood in one place.
static func place(parent: Node, set_piece: PackedScene, paints := {}, extra := {}) -> Node3D:
	var model: Node3D = set_piece.instantiate()
	parent.add_child(model)
	furnish(model,paints,extra)
	return model

static func furnish(model: Node, paints := {}, extra := {}) -> void:
	for part in model.find_children("*","MeshInstance3D",true,false):
		var name: String = part.mesh.surface_get_material(0).resource_name
		if not paints.has(name):
			paints[name] = finish(name,extra.get(name,{}))
		part.material_override = paints[name]
		if SPECIAL.has(name) or name in ["Void","Shade"]:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# The hide of a sculpted monster: two textures from art/hides and a few numbers. See Sculpt/clay.py.
static func hide(name: String, looks := {}) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://hide.gdshader")
	paint.set_shader_parameter("tone",load("res://art/hides/%s_tone.webp" % name))
	paint.set_shader_parameter("relief",load("res://art/hides/%s_relief.webp" % name))
	for key in looks:
		paint.set_shader_parameter(key,looks[key])
	return paint

# The smooth, shiny skin of the smaller monsters. Colour and shade were baked in Blender, see Sculpt/bubble.py.
static func skin(name: String, looks := {}, shader: Shader = preload("res://bubble.gdshader")) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = shader
	# Whoever comes from another dimension keeps his skin there: "fair/gummy".
	var file := "res://art/"+(name if "/" in name else "hides/"+name)
	paint.set_shader_parameter("tone",load(file+"_tone.webp"))
	paint.set_shader_parameter("shade",load(file+"_shade.webp"))
	for key in looks:
		paint.set_shader_parameter(key,looks[key])
	return paint

# Give every part of a model the hide its Blender material is named after.
static func dress(model: Node3D, hides: Dictionary) -> void:
	for part in model.find_children("*","MeshInstance3D",true,false):
		var paint: Material = part.mesh.surface_get_material(0)
		if paint and hides.has(paint.resource_name):
			part.material_override = hides[paint.resource_name]

# Something flat with a surface of its own: floors, water, sand.
static func plane(parent: Node, size: Vector2, at: Vector3, shader: Shader, looks := {}) -> ShaderMaterial:
	var sheet := PlaneMesh.new()
	sheet.size = size
	var part := MeshInstance3D.new()
	part.mesh = sheet
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint := ShaderMaterial.new()
	paint.shader = shader
	for key in looks:
		paint.set_shader_parameter(key,looks[key])
	part.material_override = paint
	parent.add_child(part)
	part.position = at
	return paint

# Many copies of one small model, each where `spots` puts it. One draw call for each of its finishes.
static func scatter(parent: Node, scene: PackedScene, spots: Array, extra := {}) -> Node3D:
	var crowd := Node3D.new()
	parent.add_child(crowd)
	var model := scene.instantiate()
	for part in model.find_children("*","MeshInstance3D",true,false):
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.mesh = part.mesh
		many.instance_count = spots.size()
		for i in spots.size():
			many.set_instance_transform(i,spots[i])
		var copies := MultiMeshInstance3D.new()
		var name: String = part.mesh.surface_get_material(0).resource_name
		copies.name = name
		copies.multimesh = many
		copies.material_override = finish(name,extra.get(name,{}))
		if SPECIAL.has(name) or name in ["Void","Shade"]:
			copies.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		crowd.add_child(copies)
	model.free()
	return crowd

# Standing at `at`, turned by `turn`, `size` times as big, leaning over by `lean`.
static func spot(at: Vector3, turn := 0., size := 1., lean := 0.) -> Transform3D:
	return Transform3D((Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,lean)).scaled(Vector3.ONE*size),at)

# Dress a room for one of its looks. `things` are its materials and lights by name, `looks` says what each look changes in them.
# Whatever a look leaves out goes back to how it was made, except what is in `leave`.
static func wear(things: Dictionary, looks: Array, look: int, leave := []) -> void:
	for name in things:
		var thing: Object = things[name]
		var plain: Dictionary = thing.get_meta("plain",{})
		for other in looks:
			for key in other.get(name,{}):
				if not plain.has(key):
					plain[key] = thing.get_shader_parameter(key) if thing is ShaderMaterial else thing.get(key)
		thing.set_meta("plain",plain)
		var wish: Dictionary = looks[look].get(name,{})
		for key in plain:
			if key in leave and not wish.has(key):
				continue
			if thing is ShaderMaterial:
				thing.set_shader_parameter(key,wish.get(key,plain[key]))
			else:
				thing.set(key,wish.get(key,plain[key]))

# A room in other colours: one matrix for everything in it, lights included. `keep` holds what belongs to one look only.
static func dye(room: Node, turn: Basis, keep := []) -> void:
	for part in room.get_children():
		if part in keep:
			continue
		if part is GeometryInstance3D and part.material_override is ShaderMaterial:
			part.material_override.set_shader_parameter("dye",turn)
		elif part is Light3D:
			if not part.has_meta("own"):
				part.set_meta("own",part.light_color)
			var c := (part.get_meta("own") as Color).srgb_to_linear()
			var v := (turn*Vector3(c.r,c.g,c.b)).max(Vector3.ZERO)
			part.light_color = Color(v.x,v.y,v.z).linear_to_srgb()
		dye(part,turn,keep)

# Several numbers of one material at once.
static func tune(paint: Material, looks: Dictionary) -> void:
	for key in looks:
		paint.set_shader_parameter(key,looks[key])

static func flame(parent: Node, at: Vector3, size: Vector2, hot := Vector3(2.6,1.7,.55), cool := Vector3(1.7,.28,.03)) -> MeshInstance3D:
	var card := QuadMesh.new()
	card.center_offset = Vector3(0,.5,0)
	var fire := MeshInstance3D.new()
	fire.mesh = card
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://flame.gdshader")
	paint.set_shader_parameter("hot",hot)
	paint.set_shader_parameter("cool",cool)
	paint.set_shader_parameter("seed",at.x*1.7+at.z*.9)
	fire.material_override = paint
	fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fire.extra_cull_margin = 2.
	parent.add_child(fire)
	fire.position = at
	fire.scale = Vector3(size.x,size.y,1.)
	return fire

static func beam(parent: Node, top: Vector3, foot: Vector3, r0: float, r1: float, tint: Vector3, power := .2) -> MeshInstance3D:
	var cone := CylinderMesh.new()
	cone.top_radius = r0
	cone.bottom_radius = r1
	cone.height = top.distance_to(foot)
	cone.cap_top = false
	cone.cap_bottom = false
	cone.radial_segments = 40
	cone.rings = 1
	var ray := MeshInstance3D.new()
	ray.mesh = cone
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://beam.gdshader")
	paint.set_shader_parameter("tint",tint)
	paint.set_shader_parameter("power",power)
	ray.material_override = paint
	ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(ray)
	var axis := (top-foot).normalized()
	ray.transform = Transform3D(Basis(Quaternion(Vector3.UP,axis)),(top+foot)*.5)
	return ray

static func lamp(parent: Node, at: Vector3, tint: String, energy: float, reach: float, shadows := false) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = Color(tint)
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = 1.15
	light.shadow_enabled = shadows
	parent.add_child(light)
	light.position = at
	return light

# A cloud of drifting copies in the box from `corner` to `corner + span`. See drift.gdshader.
static func drift(parent: Node, shape: Mesh, count: int, corner: Vector3, span: Vector3, looks := {}) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = shape
	many.instance_count = count
	for i in count:
		many.set_instance_transform(i,Transform3D.IDENTITY)
	var cloud := MultiMeshInstance3D.new()
	cloud.multimesh = many
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://drift.gdshader")
	paint.set_shader_parameter("span",span)
	for key in looks:
		paint.set_shader_parameter(key,looks[key])
	cloud.material_override = paint
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cloud.custom_aabb = AABB(-Vector3.ONE,span+Vector3.ONE*2.)
	parent.add_child(cloud)
	cloud.position = corner
	return cloud
