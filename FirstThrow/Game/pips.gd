extends Control
# In a crowd every monster carries its hearts over its head, so you can see who is nearly done.
const Trim := preload("res://trim.gd")
const R := 7.2
const STEP := 17.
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
		# With many hearts, one and a number.
		var many: bool = tag.most > 6
		var words := str(tag.left)
		var wide: float = (R*2.+Trim.wide(Trim.BOLD,words,18)+22. if many else tag.most*STEP+13.)
		var at: Vector2 = (tag.at-Vector2(wide*.5,26.)).clamp(Vector2(6.,6.),size-Vector2(wide+6.,40.))
		Trim.panel(self,Rect2(at,Vector2(wide,26.)),13,tag.ink)
		if many:
			Trim.heart(self,at+Vector2(15.,13.5),R)
			Trim.say(self,Trim.BOLD,at+Vector2(27.,19.),words,18,Trim.CREAM)
			continue
		for i in tag.most:
			Trim.heart(self,at+Vector2(6.5+STEP*(i+.5),13.5),R,Trim.RED if i < tag.left else Color("5a4bb0"))
