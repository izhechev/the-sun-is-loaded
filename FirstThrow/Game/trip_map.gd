extends Control

const NODES := [Vector2(94,87),Vector2(94,33),Vector2(32,87),Vector2(156,87),Vector2(156,33),Vector2(32,33),Vector2(216,33)]
const COLORS := [Color("81edbb"),Color("88d9ff"),Color("ffcc5e"),Color("e898ff"),Color("ff9250"),Color("bbf574"),Color("7dfffc")]
const INK := Color("08202b")
var current := 1
var cleared := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(26,151)
	size = Vector2(246,151)

func refresh(room: int, flags: int) -> void:
	if current != room or cleared != flags:
		current = room
		cleared = flags
		queue_redraw()

func _draw() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("071f2bee")
	box.set_corner_radius_all(17)
	box.set_border_width_all(1)
	box.border_color = Color("d59e5c")
	draw_style_box(box,Rect2(Vector2.ZERO,size))
	for i in [1,2,3]:
		draw_line(NODES[0],NODES[i],Color("c39357") if cleared&1 else Color("476069"),4.,true)
	draw_line(NODES[1],NODES[4],Color("ff9250") if cleared&2 else Color("476069"),4.,true)
	draw_line(NODES[1],NODES[5],Color("bbf574") if cleared&2 else Color("476069"),4.,true)
	draw_line(NODES[4],NODES[6],Color("7dfffc") if cleared&16 else Color("476069"),4.,true)
	for i in NODES.size():
		var at: Vector2 = NODES[i]
		var color: Color = COLORS[i]
		if i == current-1:
			draw_circle(at,24.,Color("fff6cd"),false,3.,true)
			draw_colored_polygon(PackedVector2Array([at+Vector2(-5,-31),at+Vector2(5,-31),at+Vector2(0,-25)]),Color.WHITE)
		draw_circle(at,19.,INK,true,-1.,true)
		draw_circle(at,18.,color,false,2.,true)
		match i:
			0:
				draw_polyline(PackedVector2Array([at+Vector2(-9,8),at+Vector2(-9,-2),at+Vector2(0,-10),at+Vector2(9,-2),at+Vector2(9,8),at+Vector2(-9,8)]),color,2.4,true)
				draw_line(at+Vector2(0,-9),at+Vector2(0,8),color,2.,true)
			1:
				draw_circle(at,10.,color,true,-1.,true)
				draw_circle(at+Vector2(5,-4),8.8,INK,true,-1.,true)
			2:
				draw_rect(Rect2(at-Vector2(10,7),Vector2(20,15)),color)
				draw_line(at-Vector2(10,1),at+Vector2(10,-1),INK,2.)
				draw_rect(Rect2(at-Vector2(2,2),Vector2(4,5)),INK)
			3:
				draw_colored_polygon(PackedVector2Array([at+Vector2(0,-12),at+Vector2(9,0),at+Vector2(0,12),at+Vector2(-9,0)]),color)
				draw_circle(at,3.,INK)
			4:
				for side in [-1,1]:
					draw_colored_polygon(PackedVector2Array([at,at+Vector2(11*side,-9),at+Vector2(8*side,2),at+Vector2(4*side,8)]),color)
				draw_line(at-Vector2(0,5),at+Vector2(0,7),color,3.)
			5:
				draw_rect(Rect2(at-Vector2(8,3),Vector2(16,12)),color,false,2.)
				draw_rect(Rect2(at-Vector2(10,9),Vector2(20,6)),color)
				draw_rect(Rect2(at-Vector2(2,0),Vector2(4,9)),color)
			6:
				for x in [-7,0,7]:
					draw_line(at+Vector2(x,-5),at+Vector2(x,7),color,2.)
				draw_polyline(PackedVector2Array([at+Vector2(-11,-5),at+Vector2(0,-11),at+Vector2(11,-5),at+Vector2(-11,-5)]),color,2.)
				draw_line(at+Vector2(-10,8),at+Vector2(10,8),color,2.)
		if cleared & (1<<i):
			var badge := at+Vector2(14,13)
			draw_circle(badge,8.,Color("94ffb6"),true,-1.,true)
			draw_polyline(PackedVector2Array([badge+Vector2(-4,0),badge+Vector2(-1,3),badge+Vector2(4,-3)]),INK,2.3,true)
	draw_string(ThemeDB.fallback_font,Vector2(0,137),["Glasshouse","Moon Court","Treasure","Cursed","Ember Forge","Shop","Sunken Temple"][current-1],HORIZONTAL_ALIGNMENT_CENTER,size.x,18,COLORS[current-1])
