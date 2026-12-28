extends RefCounted
# Everything you can carry, as real objects and as pictures: for the floor, the open chest, the tray in the shop and your satchel.
const Decor := preload("res://decor.gd")
const Items := preload("res://items.gd")
const SMALL := {Items.COIN:"Coin",Items.HEART:"Heart",Items.FLARE:"Flare",Items.SHIELD:"Shield",Items.PILL:"Pill",Items.KERNEL:"Kernel"}   # these are in pickups.glb, and the kernel is in popcorn.glb
# The mystery capsule first, then one colour for each entry of Health.NAMES.
const CAPS := [Color("b7c0d8"),Color("7a5cff"),Color("d9803a"),Color("4fd6e8"),Color("f4f6ff"),Color("ff7ac2"),Color("6fcf4a")]

static func hue(kind: int) -> Color:
	match kind:
		Items.COIN: return Color("ffc94a")
		Items.HEART: return Color("ff5a5a")
		Items.PILL: return Color("ff7ac2")
	return Items.ALL[kind].hue

static func model_name(kind: int) -> String:
	return SMALL[kind] if SMALL.has(kind) else Items.ALL[kind].name.replace(" ","")

# A small picture of an item, taken from its model by Sculpt/portraits.gd. They stay here, because a drawing does not hold on to what it shows.
static var pictures := {}

static func picture(kind: int) -> Texture2D:
	if not pictures.has(kind):
		pictures[kind] = load("res://art/items/%s.webp" % model_name(kind).to_snake_case())
	return pictures[kind]

static func make(kind: int, pill := 0) -> Node3D:
	var holder := Node3D.new()
	var tray: Node3D = (preload("res://art/popcorn.glb") if kind == Items.KERNEL else preload("res://art/pickups.glb") if SMALL.has(kind) else preload("res://art/items.glb")).instantiate()
	var thing: Node3D = tray.find_child(model_name(kind),true,false)
	thing.get_parent().remove_child(thing)
	thing.owner = null
	holder.add_child(thing)
	tray.free()
	Decor.furnish(holder,{},{"Glow":{"power":1.7,"tint":Vector3(1.,.60,.16)} if kind == Items.FLARE else {"power":.92},"Gilt":{"glow":.34},"Gloss":{"velvet":.35,"glow":.20},
		"Crystal":{"glow":.24,"beat":.12},"Leaf":{"sway":0.,"glow":.16},"Bone":{"glow":.16,"gleam":.45}})
	var cap := ShaderMaterial.new()
	cap.shader = preload("res://capsule.gdshader")
	# Passed as a Color so the engine converts it; a plain vector would come out washed out.
	cap.set_shader_parameter("hue",CAPS[clampi(pill,0,CAPS.size()-1)])
	for part in holder.find_children("*","MeshInstance3D",true,false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if part.mesh.surface_get_material(0).resource_name == "Tint":
			part.material_override = cap
	return holder
