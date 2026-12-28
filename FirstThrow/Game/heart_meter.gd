extends PanelContainer

const FULL := preload("res://art/heart.svg")
const EMPTY := preload("res://art/heart_empty.svg")
const INSET := 26
const Trim := preload("res://trim.gd")

const ROW := 10      # so many monster hearts side by side
const YOURS := 6     # yours stay clear of the boss's health bar
const MANY := 18     # and beyond this, one heart and a number say it better
var hearts: Array[TextureRect] = []
var most := 0
var row_size := ROW
var count := Label.new()
var owner_name: String
var caption: Label
var slots: GridContainer
var mirrored := false

func setup(title: String, maximum: int, on_right: bool) -> void:
	owner_name = title
	name = title + " Health"
	# A throw should still start when the cursor is over a heart or its label.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	var plate := Trim.plate(18)
	plate.content_margin_left = 17
	plate.content_margin_right = 17
	plate.content_margin_top = 7
	plate.content_margin_bottom = 8
	add_theme_stylebox_override("panel", plate)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 13)
	add_child(row)
	var label := Label.new()
	caption = label
	label.text = title
	label.add_theme_font_override("font",Trim.NAME)
	label.add_theme_font_size_override("font_size", 21)
	label.add_theme_color_override("font_color", Trim.CREAM)
	row.add_child(label)

	slots = GridContainer.new()
	slots.add_theme_constant_override("h_separation", 3)
	slots.add_theme_constant_override("v_separation", 3)
	row.add_child(slots)
	count.add_theme_font_override("font",Trim.BOLD)
	count.add_theme_font_size_override("font_size", 21)
	count.add_theme_color_override("font_color", Trim.CREAM)
	row.add_child(count)
	mirrored = on_right
	row_size = ROW if on_right else YOURS
	refit(title,maximum)
	if on_right:
		row.move_child(label, 2)
		grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var corner := Control.PRESET_TOP_RIGHT if on_right else Control.PRESET_TOP_LEFT
	set_anchors_and_offsets_preset(corner, Control.PRESET_MODE_MINSIZE, INSET)

# Somebody else, or room for more hearts.
func refit(title: String, maximum: int) -> void:
	owner_name = title
	caption.text = title
	most = maximum
	count.visible = maximum > MANY
	for heart in hearts:
		slots.remove_child(heart)
		heart.queue_free()
	hearts.clear()
	slots.columns = clampi(maximum,1,row_size)
	for i in 1 if count.visible else maximum:
		var heart := TextureRect.new()
		heart.custom_minimum_size = Vector2(30, 30)
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		slots.add_child(heart)
		hearts.append(heart)
	if mirrored:
		hearts.reverse()
		# It hangs on the right edge of the window, so it has to grow to the left.
		var high := position.y
		set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT,Control.PRESET_MODE_MINSIZE,INSET)
		position.y = high
	else:
		reset_size()

# How far the hearts reach down when there is more than one row of them.
func deep() -> float:
	return 33.*ceilf(hearts.size()/float(row_size))-33.

func refill(t: float) -> void:
	for i in hearts.size():
		var heart := hearts[i]
		var wave := sin(PI*clampf((t-.093*i)/.54,0.,1.))
		heart.pivot_offset = heart.size*.5
		heart.scale = Vector2.ONE*(1.+.29*wave)
		heart.modulate = Color.WHITE.lerp(Color(1.7,1.9,1.5),wave)

func display(current: int) -> void:
	accessibility_name = "%s, %d of %d hearts" % [owner_name, current, most]
	count.text = "%d / %d" % [current, most]
	for i in hearts.size():
		hearts[i].texture = FULL if i < current else EMPTY
