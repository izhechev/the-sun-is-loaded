extends Control
# A monster's name and how much health it has left. A pale trail shows what the last hit took off.
const Trim := preload("res://trim.gd")
const HIGH := 44.
const BAR := 168.
const INSET := 26.
var title := ""
var tint := Trim.CREAM
var most := 1
var left := 1
var shown := 1.
var trail := 1.
var linger := 0.
var knock := 0.

func setup(words: String, maximum: int) -> void:
	name = words+" Health"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(place)
	refit(words,maximum)

# Somebody else sits there now.
func refit(words: String, maximum: int, colour := Trim.CREAM) -> void:
	title = words
	tint = colour
	most = maximum
	left = maximum
	shown = maximum
	trail = maximum
	knock = 0.
	size = Vector2(ceilf(34.+Trim.wide(Trim.NAME,title,21)+14.+BAR+10.+Trim.wide(Trim.BOLD,str(most),19)),HIGH)
	place()

func place() -> void:
	position.x = get_viewport().get_visible_rect().size.x-INSET-size.x if is_inside_tree() else 0.
	queue_redraw()

func display(current: int) -> void:
	accessibility_name = "%s, %d of %d health" % [title,current,most]
	if current < left:
		knock = 1.
		linger = .40
	elif current > left:
		shown = current
		trail = current
	left = current
	queue_redraw()

func _process(dt: float) -> void:
	if not visible or shown == left and trail == left and knock == 0.:
		return
	knock = maxf(0.,knock-dt*3.4)
	shown = move_toward(shown,left,dt*maxf(20.,most*3.))
	linger = maxf(0.,linger-dt)
	if trail < shown:
		trail = shown
	elif linger == 0.:
		trail = move_toward(trail,shown,dt*maxf(6.,most*.9))
	queue_redraw()

func _draw() -> void:
	Trim.panel(self,Rect2(Vector2.ZERO,size),18,Trim.EDGE.lerp(Color("ffb0a0"),knock))
	var number := str(left)
	Trim.say(self,Trim.BOLD,Vector2(17.,28.5),number,19,Trim.CREAM)
	var x := 17.+Trim.wide(Trim.BOLD,str(most),19)+10.
	stripe(self,Rect2(x,14.,BAR,16.),shown/most,trail/most)
	Trim.say(self,Trim.NAME,Vector2(x+BAR+14.,29.),title,21,tint)

# The bar itself, also for the small ones over their heads.
static func stripe(on: CanvasItem, rect: Rect2, full: float, pale := 0.) -> void:
	var round_ := int(rect.size.y*.5)
	on.draw_style_box(Trim.box(Color("17113c"),round_),rect.grow(2.))
	for layer in [[pale,Color("fff0d0"),Color("f0c890")],[full,Color("ff5a5e"),Color("b3121f")]]:
		var long: float = rect.size.x*clampf(layer[0],0.,1.)
		if long < 1.5:
			continue
		var wide := maxf(minf(rect.size.y,rect.size.x),long)
		on.draw_style_box(Trim.box(layer[2],round_),Rect2(rect.position,Vector2(wide,rect.size.y)))
		on.draw_style_box(Trim.box(layer[1],round_),Rect2(rect.position,Vector2(wide,rect.size.y*.66)))
