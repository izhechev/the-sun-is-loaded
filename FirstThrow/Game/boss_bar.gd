extends Control
# The boss's name and health across the top. A pale trail shows what the last hits took off.
const Trim := preload("res://trim.gd")
const HIGH := 58.
const RED := Color("ff5668")
var title := "Umbra"
var most := 24
var left := 24
var shown := 24.
var trail := 24.
var linger := 0.
var knock := 0.
var fury := 0.

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(place)
	place()
	hide()

# In the middle, clear of your hearts on the left.
func place() -> void:
	var screen := get_viewport().get_visible_rect().size
	size = Vector2(clampf(screen.x-500.,250.,560.),HIGH)
	position = Vector2(roundf((screen.x-size.x)*.5),22.)
	queue_redraw()

func setup(current: int, maximum: int, who := "Umbra") -> void:
	title = who
	most = maximum
	left = current
	shown = 0.
	trail = 0.
	linger = 0.
	knock = 0.
	set_left(current)

func set_left(current: int) -> void:
	if current < left:
		knock = 1.
		linger = .45
	left = current
	accessibility_name = "%s, %d of %d health" % [title,left,most]

# `filled` is how far the bar has come up when the boss arrives, from 0 to 1.
func advance(dt: float, filled: float, anger: float) -> void:
	modulate.a = smoothstep(0.,.35,filled) if left > 0 else move_toward(modulate.a,0.,dt*.8)
	knock = maxf(0.,knock-dt*3.2)
	fury = anger
	var goal := left*smoothstep(.15,1.,filled)
	shown = goal if filled < 1. else move_toward(shown,goal,dt*26.)
	linger = maxf(0.,linger-dt)
	if trail < shown:
		trail = shown
	elif linger == 0.:
		trail = move_toward(trail,shown,dt*9.)
	queue_redraw()

func _draw() -> void:
	var middle := size.x*.5
	var wide := Trim.wide(Trim.TITLE,title,25)
	Trim.glow(self,Trim.TITLE,Vector2(middle-wide*.5,22.),title,25,Trim.CREAM)
	for side in [-1.,1.]:
		var from: float = middle+side*(wide*.5+14.)
		draw_polyline_colors(PackedVector2Array([Vector2(from,15.),Vector2(from+side*70.,15.)]),PackedColorArray([Color(RED,.95),Color(RED,0.)]),1.6,true)
	var track := Rect2(18.,32.,size.x-36.,19.)
	Trim.panel(self,track.grow(4.),14,Trim.EDGE.lerp(Color("ffb0a0"),knock))
	var inner := track.grow(-2.)
	var bar := func(amount: float, tint: Color, low: Color) -> void:
		var long: float = inner.size.x*clampf(amount/most,0.,1.)
		if long < 2.:
			return
		draw_style_box(Trim.box(low,9),Rect2(inner.position,Vector2(maxf(14.,long),inner.size.y)))
		draw_style_box(Trim.box(tint,8),Rect2(inner.position+Vector2(1.,1.),Vector2(maxf(12.,long-2.),inner.size.y*.56)))
	bar.call(trail,Color("fff0d0"),Color("f0c890"))
	bar.call(shown,Color("ff5a5e").lerp(Color("ff8a4a"),fury),Color("b3121f").lerp(Color("d23a10"),fury))
	var words := str(left)
	Trim.glow(self,Trim.BOLD,Vector2(middle-Trim.wide(Trim.BOLD,words,15)*.5,inner.position.y+12.5),words,15,Color(Trim.CREAM,smoothstep(.5,1.,shown/maxf(1.,left)) if left else 0.))
	# Each mark is what is lost there: a sun, two feathers, a horn, or a head for a stream of water.
	for i in 2:
		var x := inner.position.x+inner.size.x*(i+1)/3.
		draw_line(Vector2(x,inner.position.y),Vector2(x,inner.end.y),Color(.05,.03,.08,.85),2.4)
		var alive := left*3 > most*(i+1)
		match title:
			"Umbra":
				Trim.sun(self,Vector2(x,inner.end.y+3.),7.5,Trim.GOLD if alive else Color("4a4450"),Trim.PALE if alive else Color("6a6470"),10)
			"Kukurigu":
				for way in [-1.,1.]:
					Trim.feather(self,Vector2(x,inner.end.y+9.),way*.42,17.,Trim.GOLD if alive else Color("6a6470"))
			"Babuger":
				Trim.horn(self,Vector2(x,inner.end.y+9.),-1. if i == 1 else 1.,15.,Color("a98cff") if alive else Color("5a5464"),Trim.GOLD if alive else Color("6a6470"))
			"Lamya":
				Trim.drop(self,Vector2(x,inner.end.y+5.),7.5,Color("6a6470") if alive else Color("6fe0ff"))
	for side in [0,1]:
		var at := Vector2(track.position.x-2. if side == 0 else track.end.x+2.,track.get_center().y)
		match title:
			"Umbra":
				Trim.eclipse(self,at,14.)
			"Kukurigu":
				Trim.comb(self,at,14.)
			"Babuger":
				Trim.bell(self,at,14.)
			"Lamya":
				Trim.dragon(self,at,14.)
