extends PanelContainer

const FULL := preload("res://art/heart.svg")
const EMPTY := preload("res://art/heart_empty.svg")
const INSET := 26

var hearts: Array[TextureRect] = []
var owner_name: String
var caption: Label

func setup(title: String, maximum: int, on_right: bool) -> void:
	owner_name = title
	name = title + " Health"
	# A throw should still start when the cursor is over a heart or its label.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	var plate := StyleBoxFlat.new()
	plate.bg_color = Color("08292cf8")
	plate.border_color = Color("e4b46d")
	plate.set_border_width_all(1)
	plate.set_corner_radius_all(17)
	plate.set_content_margin_all(10.)
	plate.content_margin_left = 16
	plate.content_margin_right = 16
	plate.shadow_color = Color("031b20a8")
	plate.shadow_offset = Vector2(0, 3)
	plate.shadow_size = 3
	add_theme_stylebox_override("panel", plate)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 13)
	add_child(row)
	var label := Label.new()
	caption = label
	label.text = title
	label.add_theme_font_size_override("font_size", 21)
	label.add_theme_color_override("font_color", Color("fff3d4"))
	row.add_child(label)

	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 3)
	row.add_child(slots)
	for i in maximum:
		var heart := TextureRect.new()
		heart.custom_minimum_size = Vector2(32, 32)
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		slots.add_child(heart)
		hearts.append(heart)
	if on_right:
		row.move_child(label, 1)
		hearts.reverse()
		grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var corner := Control.PRESET_TOP_RIGHT if on_right else Control.PRESET_TOP_LEFT
	set_anchors_and_offsets_preset(corner, Control.PRESET_MODE_MINSIZE, INSET)

func refill(t: float) -> void:
	for i in hearts.size():
		var heart := hearts[i]
		var wave := sin(PI*clampf((t-.093*i)/.54,0.,1.))
		heart.pivot_offset = heart.size*.5
		heart.scale = Vector2.ONE*(1.+.29*wave)
		heart.modulate = Color.WHITE.lerp(Color(1.7,1.9,1.5),wave)

func display(current: int) -> void:
	accessibility_name = "%s, %d of %d hearts" % [owner_name, current, hearts.size()]
	for i in hearts.size():
		hearts[i].texture = FULL if i < current else EMPTY
