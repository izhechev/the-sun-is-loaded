extends RefCounted
# Everything you can carry, as real objects. Used by the drops on the floor and by the tray in the shop.
const Decor := preload("res://decor.gd")
const NAMES := ["Coin","Heart","Flare","Shield","Pill"]
const HUES := [Color("ffc94a"),Color("ff5a5a"),Color("ffa030"),Color("4fd0ff"),Color("ff7ac2")]
# The mystery capsule first, then one colour for each entry of Health.NAMES.
const CAPS := [Color("b7c0d8"),Color("7a5cff"),Color("d9803a"),Color("4fd6e8"),Color("f4f6ff"),Color("ff7ac2"),Color("6fcf4a")]

static func make(kind: int, pill := 0) -> Node3D:
	var paints := {}
	var holder := Node3D.new()
	var tray := Decor.place(holder,preload("res://art/pickups.glb"),paints,{"Glow":{"power":1.7,"tint":Vector3(1.,.60,.16)} if kind == 2 else {"power":.92},"Gilt":{"rough":.26,"glow":.26},"Gloss":{"rough":.10,"velvet":.35,"glow":.24}})
	for name in NAMES:
		tray.find_child(name,true,false).visible = name == NAMES[kind]
	var cap := ShaderMaterial.new()
	cap.shader = preload("res://capsule.gdshader")
	# Passed as a Color so the engine converts it; a plain vector would come out washed out.
	cap.set_shader_parameter("hue",CAPS[clampi(pill,0,CAPS.size()-1)])
	for part in tray.find_children("*","MeshInstance3D",true,false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if part.mesh.surface_get_material(0).resource_name == "Tint":
			part.material_override = cap
	return holder
