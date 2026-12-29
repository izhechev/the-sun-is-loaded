extends Control
# In a crowd every monster carries its health over its head, so you can see who is nearly done.
const Trim := preload("res://trim.gd")
const HealthBar := preload("res://health_bar.gd")
const LONG := 62.
var tags := []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func show_all(all: Array) -> void:
	if all.is_empty() and tags.is_empty():
		return
	tags = all
	queue_redraw()

func _draw() -> void:
	for tag in tags:
		var words := str(tag.left)
		var number := Trim.wide(Trim.BOLD,words,17)
		var wide := 11.+number+7.+LONG+11.
		var at: Vector2 = (tag.at-Vector2(wide*.5,28.)).clamp(Vector2(6.,6.),size-Vector2(wide+6.,40.))
		Trim.panel(self,Rect2(at,Vector2(wide,27.)),13,tag.ink)
		Trim.say(self,Trim.BOLD,at+Vector2(11.,19.5),words,17,Trim.CREAM)
		HealthBar.stripe(self,Rect2(at+Vector2(18.+number,8.5),Vector2(LONG,10.)),tag.left/float(tag.most))
