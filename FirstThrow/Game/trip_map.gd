extends Control
# The floor, in the corner where it covers nothing you need to see: the four fights in a row, the boss at the end,
# and above and below them the doors you have found so far. A fight you know nothing about yet is a question mark.
const Trim := preload("res://trim.gd")
const Places := preload("res://places.gd")
const Health := preload("res://health.gd")
const SIZE := Vector2(212,144)
const ROW := 62.
const REACH := 37.
const R := 13.5
const INK := Color("0b1b2d")
var health: Health
var current := 1
var cleared := 0
var day := 1
var shown := []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = SIZE
	get_viewport().size_changed.connect(place)
	place()

func place() -> void:
	position = Vector2(26.,get_viewport().get_visible_rect().size.y-SIZE.y-26.)

func refresh(h: Health) -> void:
	var state := [h.level,h.map_flags(),h.day,h.order,h.doors,h.looks]
	if state == shown:
		return
	shown = state.duplicate(true)
	health = h
	current = h.level
	cleared = h.map_flags()
	day = h.day
	accessibility_name = "Map. You are in %s, day %d. Fights before the boss: %d" % [Places.ALL[h.place()].name,day,h.order.filter(func(room: int) -> bool: return not done(room)).size()]
	queue_redraw()

func done(room: int) -> bool:
	return cleared & (1<<(room-1)) != 0

# You know the room you are in, everything you have cleared, and what their doors lead to.
func met(room: int) -> bool:
	return room in [current,Health.ECLIPSE,health.order[0]] or done(room) or done(health.back(room))

func spot(room: int) -> Vector2:
	if room in Health.SIDES:
		return spot(health.back(room))+Vector2(0,REACH if room == 4 else -REACH)
	var at: int = health.order.size() if room == Health.ECLIPSE else health.order.find(room)
	return Vector2(26.+at*40.,ROW)

func _draw() -> void:
	if health == null:
		return
	Trim.panel(self,Rect2(Vector2.ZERO,size),16)
	var rooms: Array = health.order+[Health.ECLIPSE]
	for i in rooms.size()-1:
		link(spot(rooms[i]),spot(rooms[i+1]),done(rooms[i]))
	for side in Health.SIDES:
		if met(side):
			link(spot(side),spot(health.back(side)),true)
			rooms.append(side)
	for room in rooms:
		var at := spot(room)
		var hue: Color = Places.ALL[health.place(room)].ink
		if not met(room):
			draw_circle(at,R,INK,true,-1.,true)
			draw_circle(at,R,Color(Trim.MIST,.45),false,1.5,true)
			draw_string(Trim.BOLD,at+Vector2(-R,6.),"?",HORIZONTAL_ALIGNMENT_CENTER,R*2.,17,Color(Trim.MIST,.80))
			continue
		var here: bool = room == current
		if here:
			for ring in 4:
				draw_circle(at,R+ring*2.6,Color(hue,.17-.035*ring),true,-1.,true)
		draw_circle(at,R,INK,true,-1.,true)
		draw_circle(at,R,hue if here else Color(hue,.62),false,2.6 if here else 1.5,true)
		icon(room-1,at,hue if here or done(room) else Color(hue,.80))
		if done(room):
			var badge := at+Vector2(10.5,9.5)
			draw_circle(badge,6.2,INK,true,-1.,true)
			draw_circle(badge,5.,Trim.GOOD,true,-1.,true)
			draw_polyline(PackedVector2Array([badge+Vector2(-2.4,.1),badge+Vector2(-.6,1.9),badge+Vector2(2.6,-1.9)]),INK,1.6,true)
	var words: String = Places.ALL[health.place()].name
	if day > 1:
		words += "  ·  Day %d" % day
	draw_string(Trim.NAME,Vector2(0,132),words,HORIZONTAL_ALIGNMENT_CENTER,size.x,17 if day == 1 else 14,(Places.ALL[health.place()].ink as Color).lerp(Color.WHITE,.35))

func link(a: Vector2, b: Vector2, walked: bool) -> void:
	if walked:
		draw_line(a,b,Color(Trim.GOLD,.95),2.6,true)
	else:
		draw_dashed_line(a,b,Color(Trim.MIST,.42),2.,4.,true,true)

func icon(i: int, at: Vector2, tint: Color) -> void:
	draw_set_transform(at,0.,Vector2.ONE*.71)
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
