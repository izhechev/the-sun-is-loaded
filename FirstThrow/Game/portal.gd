extends Node3D
var paint := ShaderMaterial.new()
var stars: Array[MeshInstance3D]
var age := 0.
var destination := 2
var width := 1.03
var amplitude := 1.
var caption := Label.new()

func _ready() -> void:
	var face := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(3.38,3.98)
	face.mesh = quad
	paint.shader = preload("res://portal.gdshader")
	face.material_override = paint
	add_child(face)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size",22)
	caption.add_theme_constant_override("outline_size",6)
	caption.add_theme_color_override("font_outline_color",Color("08182b"))
	caption.hide()
	stars = preload("res://shapes.gd").make_glints(self,18)
	hide()

func open_at(home: Vector3, to := 2, small := false, text := "") -> void:
	destination = to
	width = .76 if small else 1.03
	amplitude = .5 if small else 1.
	position = Vector3(home.x,1.58,home.z+.72)
	caption.text = text
	caption.reset_size()
	caption.modulate = [Color.WHITE,Color("98ffde"),Color("baeeff"),Color("ffdf80"),Color("ffa7f5"),Color("ffba6b"),Color("caff68"),Color("7dfffc")][to]
	paint.set_shader_parameter("tint",to)
	age = 0.
	show()

func advance(dt: float, viewer: Vector3) -> bool:
	age += dt
	paint.set_shader_parameter("age",age)
	scale = Vector3.ONE*amplitude*maxf(.001,smoothstep(.0,.39,age)+.075*sin(PI*smoothstep(.28,.65,age)))
	for i in stars.size():
		var a := i*2.4+age*.49
		var point := stars[i]
		var radius := 1.48+.17*sin(age*2.1+i)
		point.position = Vector3(radius*cos(a),1.16*radius*sin(a),.08)
		point.scale = Vector3.ONE*(.048+.036*sin(age*4.+i*1.76))
		point.rotation.z = a
	return absf(viewer.x-position.x) < width and viewer.z-position.z <= .55

func place_caption(camera: Camera3D) -> void:
	caption.visible = visible and not camera.is_position_behind(position+Vector3.UP*1.94*amplitude) and age>.27 and not caption.text.is_empty() and camera.position.z-position.z>1.82
	if not caption.visible:
		return
	var pixel := camera.unproject_position(position+Vector3.UP*1.94*amplitude)
	caption.position = Vector2(pixel.x-caption.size.x*.5,pixel.y-caption.size.y)
	caption.visible = pixel.y > 55. and pixel.x > 0. and pixel.x < 1200.
