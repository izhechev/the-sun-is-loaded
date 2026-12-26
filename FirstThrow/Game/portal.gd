extends Node3D
# A carved ring you can look through. The frame is modelled in Sculpt/treasures.py, the pictures come from Sculpt/views.gd.
const Decor := preload("res://decor.gd")
const VIEWS := [null,preload("res://art/views/1.webp"),preload("res://art/views/2.webp"),preload("res://art/views/3.webp"),preload("res://art/views/4.webp"),preload("res://art/views/5.webp"),preload("res://art/views/6.webp"),preload("res://art/views/7.webp"),preload("res://art/views/8.webp")]
const HUES := [Color.WHITE,Color("4df0a8"),Color("5ab8ff"),Color("ffc23a"),Color("e548ff"),Color("ff7424"),Color("a4ec3a"),Color("36e4e0"),Color("ff2038")]
var paint := ShaderMaterial.new()
var gems := {}
var frame: Node3D
var horns: Node3D
var glow := OmniLight3D.new()
var stars: Array[MeshInstance3D]
var age := 0.
var destination := 2
var width := 1.03
var amplitude := 1.
var caption := preload("res://signpost.gd").new()

func _ready() -> void:
	var face := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(3.38,3.98)
	face.mesh = quad
	paint.shader = preload("res://portal.gdshader")
	face.material_override = paint
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(face)
	frame = Decor.place(self,preload("res://art/portal.glb"),gems,{"Glow":{"power":1.7},"Gilt":{"rough":.24,"glow":.10}})
	frame.position.z = .02
	horns = Decor.place(self,preload("res://art/horns.glb"),{},{"Gloss":{"rough":.24,"velvet":.10}})
	horns.position.z = .02
	glow.omni_range = 3.4
	glow.light_energy = 1.5
	glow.position = Vector3(0,-.3,.7)
	add_child(glow)
	caption.hide()
	stars = preload("res://shapes.gd").make_glints(self,12)
	hide()

func open_at(home: Vector3, to := 2, small := false, text := "") -> void:
	destination = to
	width = .76 if small else 1.03
	amplitude = .5 if small else 1.
	position = Vector3(home.x,1.58,home.z+.72)
	var hue: Color = HUES[to]
	caption.label(text,hue)
	paint.set_shader_parameter("view",VIEWS[to])
	var ink := hue.srgb_to_linear()
	paint.set_shader_parameter("hue",Vector3(ink.r,ink.g,ink.b))
	gems["Glow"].set_shader_parameter("tint",Vector3(ink.r,ink.g,ink.b))
	glow.light_color = hue
	for i in range(1,9):
		frame.find_child("Emblem%d" % i,true,false).visible = i == to
	# You can tell the boss's door from across the room.
	horns.visible = to == 8
	age = 0.
	show()

func advance(dt: float, viewer: Vector3) -> bool:
	age += dt
	paint.set_shader_parameter("age",age)
	scale = Vector3.ONE*amplitude*maxf(.001,smoothstep(.0,.39,age)+.075*sin(PI*smoothstep(.28,.65,age)))
	for i in stars.size():
		var a := i*2.4+age*.22
		var point := stars[i]
		var radius := 1.62+.10*sin(age*1.1+i)
		point.position = Vector3(radius*cos(a),1.17*radius*sin(a),.12)
		point.scale = Vector3.ONE*(.030+.026*sin(age*1.8+i*1.76))
		point.rotation.z = a
	return absf(viewer.x-position.x) < width and viewer.z-position.z <= .55

# `taken` is the part of the screen your items already use.
func place_caption(camera: Camera3D, taken := Rect2()) -> void:
	var crown := position+Vector3.UP*2.42*amplitude
	caption.visible = visible and not camera.is_position_behind(crown) and age>.27 and not caption.text.is_empty() and camera.position.z-position.z>1.82
	if not caption.visible:
		return
	var pixel := camera.unproject_position(crown)
	caption.position = Vector2(roundf(pixel.x-caption.size.x*.5),roundf(maxf(18.,pixel.y-caption.size.y)))
	if taken.has_area() and caption.get_rect().grow(6.).intersects(taken):
		caption.position.x = taken.end.x+8.
	caption.visible = pixel.y > 55. and pixel.x > 0. and pixel.x < camera.get_viewport().get_visible_rect().size.x
