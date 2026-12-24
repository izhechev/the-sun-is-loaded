extends Control
# The name over a portal, with what it costs underneath.
const Trim := preload("res://trim.gd")
var text := ""
var name_text := ""
var note := ""
var hue := Color.WHITE

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func label(words: String, tint: Color) -> void:
	text = words
	hue = tint
	var parts := words.split("  ",false)
	name_text = parts[0] if parts.size() else ""
	note = "Costs 1 heart" if parts.size() > 1 else ""
	var wide := maxf(Trim.wide(Trim.NAME,name_text,20),Trim.wide(Trim.BOLD,note,14))
	size = Vector2(wide+30.,51. if note else 34.)
	queue_redraw()

func _draw() -> void:
	if name_text.is_empty():
		return
	Trim.panel(self,Rect2(Vector2.ZERO,size),14,hue)
	draw_string(Trim.NAME,Vector2(0,24),name_text,HORIZONTAL_ALIGNMENT_CENTER,size.x,20,hue.lerp(Color.WHITE,.45))
	if note:
		draw_string(Trim.BOLD,Vector2(0,42),note,HORIZONTAL_ALIGNMENT_CENTER,size.x,14,Trim.BAD)
