extends Control
# The way through the run, in the corner where it covers nothing you need to see.
const Trim := preload("res://trim.gd")
const SIZE := Vector2(212,132)
const NODES := [Vector2(81,76),Vector2(81,30),Vector2(31,76),Vector2(131,76),Vector2(131,30),Vector2(31,30),Vector2(181,30),Vector2(181,76)]
const LINKS := [[0,1,1],[0,2,1],[0,3,1],[1,4,2],[1,5,2],[4,6,16],[6,7,64]]
const INK := Color("0b1b2d")
var current := 1
var cleared := 0
var day := 1

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = SIZE
	get_viewport().size_changed.connect(place)
	place()

func place() -> void:
	position = Vector2(26.,get_viewport().get_visible_rect().size.y-SIZE.y-26.)

func refresh(room: int, flags: int, morning := 1) -> void:
	if current != room or cleared != flags or day != morning:
		current = room
		cleared = flags
		day = morning
		accessibility_name = "Map. You are in %s, day %d" % [Trim.ROOM_NAMES[room],day]
		queue_redraw()

func _draw() -> void:
	Trim.panel(self,Rect2(Vector2.ZERO,size),16)
	for link in LINKS:
		var a: Vector2 = NODES[link[0]]
		var b: Vector2 = NODES[link[1]]
		if cleared & link[2]:
			draw_line(a,b,Color(Trim.GOLD,.95),2.6,true)
		else:
			draw_dashed_line(a,b,Color(Trim.MIST,.42),2.,5.,true,true)
	for i in NODES.size():
		var at: Vector2 = NODES[i]
		var hue: Color = Trim.ROOMS[i+1]
		var here := i == current-1
		if here:
			for ring in 4:
				draw_circle(at,16.+ring*2.6,Color(hue,.17-.035*ring),true,-1.,true)
		draw_circle(at,16.,INK,true,-1.,true)
		draw_circle(at,16.,hue if here else Color(hue,.62),false,2.6 if here else 1.5,true)
		icon(i,at,hue if here or cleared & (1<<i) else Color(hue,.80))
		if cleared & (1<<i):
			var badge := at+Vector2(12,11)
			draw_circle(badge,6.6,INK,true,-1.,true)
			draw_circle(badge,5.4,Trim.GOOD,true,-1.,true)
			draw_polyline(PackedVector2Array([badge+Vector2(-2.6,.1),badge+Vector2(-.7,2.1),badge+Vector2(2.8,-2.1)]),INK,1.7,true)
	var words: String = Trim.ROOM_NAMES[current]
	if day > 1:
		words += "  ·  Day %d" % day
	draw_string(Trim.NAME,Vector2(0,118),words,HORIZONTAL_ALIGNMENT_CENTER,size.x,17 if day == 1 else 14,(Trim.ROOMS[current] as Color).lerp(Color.WHITE,.35))

func icon(i: int, at: Vector2, tint: Color) -> void:
	draw_set_transform(at,0.,Vector2.ONE*.84)
	var o := Vector2.ZERO
	match i:
		0:
			draw_polyline(PackedVector2Array([o+Vector2(-9,8),o+Vector2(-9,-2),o+Vector2(0,-10),o+Vector2(9,-2),o+Vector2(9,8),o+Vector2(-9,8)]),tint,2.4,true)
			draw_line(o+Vector2(0,-9),o+Vector2(0,8),tint,2.,true)
			draw_line(o+Vector2(-9,1),o+Vector2(9,1),tint,1.6,true)
		1:
			draw_circle(o,10.,tint,true,-1.,true)
			draw_circle(o+Vector2(5,-4),8.8,INK,true,-1.,true)
		2:
			Trim.sun(self,o,12.,tint,tint.lightened(.35),12)
		3:
			draw_colored_polygon(PackedVector2Array([o+Vector2(0,-12),o+Vector2(8,-2),o+Vector2(5,9),o+Vector2(0,13),o+Vector2(-5,9),o+Vector2(-8,-2)]),tint)
			draw_polyline(PackedVector2Array([o+Vector2(-8,-2),o+Vector2(0,2),o+Vector2(8,-2)]),INK,1.4,true)
			draw_line(o+Vector2(0,2),o+Vector2(0,12),INK,1.4,true)
		4:
			draw_colored_polygon(PackedVector2Array([o+Vector2(0,-13),o+Vector2(4,-6),o+Vector2(3,-3),o+Vector2(7,-5),o+Vector2(9,3),o+Vector2(6,9),o+Vector2(0,12),o+Vector2(-6,9),o+Vector2(-9,3),o+Vector2(-6,-4),o+Vector2(-3,-1),o+Vector2(-3,-7)]),tint)
			draw_circle(o+Vector2(0,5),3.6,INK,true,-1.,true)
		5:
			for k in 7:
				var a := -PI*.5+(k-3)*.47
				var way := Vector2.from_angle(a)
				var side := way.orthogonal()
				var long := 15.-1.9*absf(k-3)
				draw_colored_polygon(PackedVector2Array([o+Vector2(0,5),o+Vector2(0,5)+way*long*.5+side*2.1,o+Vector2(0,5)+way*long,o+Vector2(0,5)+way*long*.5-side*2.1]),tint)
			draw_line(o+Vector2(0,5),o+Vector2(0,12),tint,1.8,true)
		6:
			for x in [-7,0,7]:
				draw_line(o+Vector2(x,-5),o+Vector2(x,7),tint,2.)
			draw_colored_polygon(PackedVector2Array([o+Vector2(-11,-5),o+Vector2(0,-12),o+Vector2(11,-5)]),tint)
			draw_line(o+Vector2(-11,9),o+Vector2(11,9),tint,2.4,true)
		7:
			# A covered sun with two slanted eyes.
			draw_colored_polygon(Trim.ring_points(o,12,14.,9.5),tint)
			draw_circle(o,9.2,INK,true,-1.,true)
			for side in [-1.,1.]:
				draw_colored_polygon(PackedVector2Array([o+Vector2(side*1.4,-.6),o+Vector2(side*6.8,-4.4),o+Vector2(side*5.6,.8)]),tint)
			draw_colored_polygon(PackedVector2Array([o+Vector2(-5.6,2.6),o+Vector2(-3.4,5.4),o+Vector2(-1.7,3.2),o+Vector2(0,6.2),o+Vector2(1.7,3.2),o+Vector2(3.4,5.4),o+Vector2(5.6,2.6)]),tint)
	draw_set_transform(Vector2.ZERO)
