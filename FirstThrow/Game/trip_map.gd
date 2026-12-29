extends Control
# The floor, in the corner where it covers nothing you need to see: the four fights in a row, the boss at the end,
# and above and below them the doors you have found so far. A fight you know nothing about yet is a question mark.
const Trim := preload("res://trim.gd")
const Places := preload("res://places.gd")
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const SIZE := Vector2(214,146)
const ROW := 62.
const REACH := 37.
const R := 13.5
const INK := Trim.NIGHT
const BOSSES := [7,8,9,10,16,17,22,23,34]   # the icon of each boss
const WORLDS := [0,12,18,30]             # and the first of the four icons of each dimension
const DENS := [11,24,25,26,27,28,29]     # and the icon of each secret room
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
	var state := [h.level,h.map_flags(),h.day,h.order,h.doors,h.looks,h.hidden,h.broken,h.count(Items.MAP) > 0]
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
	if room == Health.SECRET:
		return health.found() or health.hidden > 0 and health.count(Items.MAP) > 0
	if health.count(Items.MAP):
		return true
	return room in [current,Health.ECLIPSE,health.order[0]] or done(room) or done(health.back(room))

func spot(room: int) -> Vector2:
	if room == Health.SECRET:
		# On the side of its room where no other door is.
		var above: bool = [3,Health.SHOP].any(func(side: int) -> bool: return health.doors.get(side,0) == health.hidden)
		return spot(health.hidden)+Vector2(0,REACH if above else -REACH)
	if room in Health.SIDES:
		return spot(health.back(room))+Vector2(0,REACH if room == 4 else -REACH)
	var at: int = health.order.size() if room == Health.ECLIPSE else health.order.find(room)
	return Vector2(26.+at*40.,ROW)

# Every room is one round button in its own colour: full when you have cleared it, a ring when you haven't.
func _draw() -> void:
	if health == null:
		return
	Trim.panel(self,Rect2(Vector2.ZERO,size),22)
	var rooms: Array = health.order+[Health.ECLIPSE]
	for i in rooms.size()-1:
		link(spot(rooms[i]),spot(rooms[i+1]),done(rooms[i]))
	for side in Health.SIDES:
		if met(side):
			link(spot(side),spot(health.back(side)),true)
			rooms.append(side)
	if met(Health.SECRET):
		link(spot(Health.SECRET),spot(health.hidden),health.found())
		rooms.append(Health.SECRET)
	for room in rooms:
		var at := spot(room)
		var hue: Color = (Places.ALL[health.place(room)].glow as Color).lerp(Color.WHITE,.15)
		if not met(room):
			draw_circle(at,R-2.,Color("5546a8"),true,-1.,true)
			draw_string(Trim.NAME,at+Vector2(-R,6.),"?",HORIZONTAL_ALIGNMENT_CENTER,R*2.,17,Trim.MIST)
			continue
		if room == current:
			draw_circle(at,R+4.,Trim.CREAM,true,-1.,true)
		draw_circle(at,R,hue,true,-1.,true)
		if not done(room):
			draw_circle(at,R-3.4,INK,true,-1.,true)
		icon(emblem(room),at,INK if done(room) else hue,hue if done(room) else INK)
	var words: String = Places.ALL[health.place()].name
	if day > 1:
		words += "  ·  Day %d" % day
	draw_string(Trim.NAME,Vector2(0,134),words,HORIZONTAL_ALIGNMENT_CENTER,size.x,18 if day == 1 else 14,Trim.CREAM)

func link(a: Vector2, b: Vector2, walked: bool) -> void:
	if walked:
		draw_line(a,b,Trim.CREAM,5.,true)
		return
	for i in 3:
		draw_circle(a.lerp(b,.38+.12*i),2.2,Color("7a6cd8"),true,-1.,true)

# Which shape stands for a room today.
func emblem(room: int) -> int:
	if room == Health.SECRET:
		return DENS[health.looks.get(room,0)]
	if room == Health.ECLIPSE:
		return BOSSES[health.looks.get(room,0)]
	return WORLDS[health.world]+Health.ARENAS.find(room) if health.world and room in Health.ARENAS else room-1

# One flat shape for each room. `hole` is the colour behind it.
func icon(i: int, at: Vector2, tint: Color, hole: Color) -> void:
	draw_set_transform(at,0.,Vector2.ONE*.66)
	match i:
		0:
			# Glasshouse: an arched window.
			draw_circle(Vector2(0,-2),8.5,tint,true,-1.,true)
			draw_rect(Rect2(-8.5,-2,17,11),tint)
			draw_line(Vector2(0,-9),Vector2(0,9),hole,2.6)
			draw_line(Vector2(-8,1),Vector2(8,1),hole,2.6)
		1:
			draw_circle(Vector2.ZERO,10.,tint,true,-1.,true)
			draw_circle(Vector2(5,-4),8.6,hole,true,-1.,true)
		2:
			draw_circle(Vector2.ZERO,6.6,tint,true,-1.,true)
			for k in 8:
				draw_circle(Vector2.from_angle(TAU*k/8.)*10.4,2.2,tint,true,-1.,true)
		3:
			draw_colored_polygon(PackedVector2Array([Vector2(0,-12),Vector2(8,-2),Vector2(0,12),Vector2(-8,-2)]),tint)
		4:
			draw_circle(Vector2(0,3.5),7.6,tint,true,-1.,true)
			draw_colored_polygon(PackedVector2Array([Vector2(-7.2,1),Vector2(0,-13),Vector2(7.2,1)]),tint)
		5:
			for k in 5:
				var way := Vector2.from_angle(-PI*.5+(k-2)*.62)
				for u in 4:
					draw_circle(Vector2(0,6)+way*(3.+u*(3.6-.35*absf(k-2))),[2.2,3.0,2.7,1.5][u],tint,true,-1.,true)
			draw_line(Vector2(0,5),Vector2(0,12),tint,2.6,true)
		6:
			# Sunken Temple: a shell.
			for k in 5:
				var tip := Vector2(0,8)+Vector2.from_angle(-PI*.5+(k-2)*.46)*13.
				draw_line(Vector2(0,7),tip,tint,5.4,true)
				draw_circle(tip,3.1,tint,true,-1.,true)
			draw_circle(Vector2(0,8),3.4,tint,true,-1.,true)
		7:
			# The boss: two slanted eyes and a grin.
			for side in [-1.,1.]:
				draw_colored_polygon(PackedVector2Array([Vector2(side*1.6,-1),Vector2(side*9.5,-7),Vector2(side*7.6,1.6)]),tint)
			draw_colored_polygon(PackedVector2Array([Vector2(-8,4),Vector2(-4.6,9),Vector2(-2.3,5.4),Vector2(0,10),Vector2(2.3,5.4),Vector2(4.6,9),Vector2(8,4)]),tint)
		8:
			# The other boss: the head of a cock.
			draw_circle(Vector2(-2,2.5),7.,tint,true,-1.,true)
			draw_colored_polygon(PackedVector2Array([Vector2(3.4,-1.5),Vector2(12.,3.6),Vector2(3.6,6.2)]),tint)
			for k in 3:
				draw_circle(Vector2(-6.6+4.4*k,-6.4-(1.6 if k == 1 else 0.)),2.9,tint,true,-1.,true)
			draw_circle(Vector2(1.4,9.8),2.4,tint,true,-1.,true)
			draw_circle(Vector2(.2,1.2),1.9,hole,true,-1.,true)
		9:
			# Babuger: a shaggy head with two horns that curl back.
			for side in [-1.,1.]:
				draw_arc(Vector2(side*6.6,-3.),5.4,-PI*.5-side*2.5,-PI*.5+side*1.1,14,tint,3.6,true)
				draw_circle(Vector2(side*6.6,-3.)+Vector2.from_angle(-PI*.5+side*1.1)*5.4,1.8,tint,true,-1.,true)
			draw_colored_polygon(PackedVector2Array([Vector2(-6.4,2),Vector2(0,-10),Vector2(6.4,2),Vector2(7.4,11),Vector2(3.8,8.6),Vector2(0,12),Vector2(-3.8,8.6),Vector2(-7.4,11)]),tint)
			for side in [-1.,1.]:
				draw_colored_polygon(PackedVector2Array([Vector2(side*1.,2.6),Vector2(side*4.8,.2),Vector2(side*4.2,3.8)]),hole)
		10:
			# Lamya: three necks that grow out of one place.
			for k in 3:
				var tip := Vector2((k-1)*8.4,-9. if k == 1 else -4.6)
				draw_polyline(PackedVector2Array([Vector2(0,11),Vector2((k-1)*2.6,4.),Vector2((k-1)*6.4,0. if k != 1 else -2.),tip]),tint,3.8,true)
				draw_circle(tip,4.3,tint,true,-1.,true)
				draw_circle(tip+Vector2(-1.3,-.4),1.05,hole,true,-1.,true)
				draw_circle(tip+Vector2(1.3,-.4),1.05,hole,true,-1.,true)
		11:
			# The secret room: a bag of popcorn.
			for k in 5:
				draw_circle(Vector2(-6.4+3.2*k,-3.4-(3.6 if k%2 else 1.2)),3.9,tint,true,-1.,true)
			draw_colored_polygon(PackedVector2Array([Vector2(-8.4,-2.6),Vector2(8.4,-2.6),Vector2(5.8,11.6),Vector2(-5.8,11.6)]),tint)
			for k in 2:
				draw_line(Vector2(-3.+6.*k,.4),Vector2(-2.1+4.2*k,11.),hole,2.2,true)
		12:
			# Candy Row: a lollipop.
			draw_line(Vector2(0,4),Vector2(0,13),tint,2.8,true)
			draw_circle(Vector2(0,-2.6),8.8,tint,true,-1.,true)
			var turn := PackedVector2Array()
			for k in 26:
				turn.append(Vector2(0,-2.6)+Vector2.from_angle(k*.42)*(.4+k*.27))
			draw_polyline(turn,hole,2.,true)
		13:
			# The Carousel: a horse's head.
			draw_colored_polygon(PackedVector2Array([Vector2(8,12),Vector2(-3.4,12),Vector2(-2.6,4.4),Vector2(-5.6,4.2),Vector2(-10.6,3.4),Vector2(-10.8,-.6),Vector2(-3.6,-7.4),Vector2(-.6,-12),Vector2(2.6,-8.2),Vector2(7.4,-3.2),Vector2(9.2,4.4)]),tint)
			draw_circle(Vector2(-2.4,-2.6),1.7,hole,true,-1.,true)
		14:
			# The theatre: a mask.
			draw_colored_polygon(PackedVector2Array([Vector2(-10,-8.4),Vector2(0,-6.4),Vector2(10,-8.4),Vector2(9.4,2.),Vector2(5.4,9.),Vector2(0,11.4),Vector2(-5.4,9.),Vector2(-9.4,2.)]),tint)
			for side in [-1.,1.]:
				draw_colored_polygon(PackedVector2Array([Vector2(side*2.,-1.2),Vector2(side*7.2,-3.8),Vector2(side*6.4,.6)]),hole)
			draw_arc(Vector2(0,1.6),4.8,.35,PI-.35,12,hole,2.4,true)
		15:
			# The mirrors: an oval glass on a handle.
			draw_set_transform(at+Vector2(0,-2.4),0.,Vector2(.52,.66))
			draw_circle(Vector2.ZERO,10.6,tint,true,-1.,true)
			draw_circle(Vector2.ZERO,7.4,hole,true,-1.,true)
			draw_line(Vector2(-3.8,1.6),Vector2(2.6,-4.2),tint,2.6,true)
			draw_set_transform(at,0.,Vector2.ONE*.66)
			draw_line(Vector2(0,7),Vector2(0,13.4),tint,3.8,true)
		16:
			# The Big Top: a tent with a mouth.
			draw_colored_polygon(PackedVector2Array([Vector2(0,-12.6),Vector2(3.4,-7.4),Vector2(11,-1.2),Vector2(9.2,1.4),Vector2(9.8,11),Vector2(-9.8,11),Vector2(-9.2,1.4),Vector2(-11,-1.2),Vector2(-3.4,-7.4)]),tint)
			for side in [-1.,1.]:
				draw_colored_polygon(PackedVector2Array([Vector2(side*1.4,-2.2),Vector2(side*6.2,-4.6),Vector2(side*5.4,-.2)]),hole)
			draw_colored_polygon(PackedVector2Array([Vector2(0,2.),Vector2(4.6,11),Vector2(-4.6,11)]),hole)
		17:
			# The Puppeteer: a cross of wood with strings.
			draw_line(Vector2(-10,-7.4),Vector2(10,-7.4),tint,3.8,true)
			draw_line(Vector2(0,-12.6),Vector2(0,-2.),tint,3.8,true)
			for x in [-8.4,0.,8.4]:
				draw_line(Vector2(x,-7.4),Vector2(x*.62,5.4),tint,1.5,true)
				draw_circle(Vector2(x*.62,7.4),2.9,tint,true,-1.,true)
		18:
			# The cellar: a mushroom.
			draw_colored_polygon(PackedVector2Array([Vector2(-3.4,1),Vector2(3.4,1),Vector2(4.8,12),Vector2(-4.8,12)]),tint)
			var cap := PackedVector2Array()
			for k in 13:
				cap.append(Vector2(0,1.6)+Vector2.from_angle(PI+PI*k/12.)*Vector2(11.4,12.6))
			draw_colored_polygon(cap,tint)
			for dot: Vector3 in [Vector3(-4.8,-3.2,2.1),Vector3(2.4,-6.4,2.3),Vector3(6.,-1.6,1.5)]:
				draw_circle(Vector2(dot.x,dot.y),dot.z,hole,true,-1.,true)
		19:
			# The mill: its wheel.
			draw_arc(Vector2.ZERO,8.2,0.,TAU,30,tint,3.,true)
			for k in 8:
				var way := Vector2.from_angle(TAU*k/8.)
				draw_line(way*2.,way*8.,tint,1.9,true)
				draw_line(way*8.,way*12.6,tint,3.6,true)
			draw_circle(Vector2.ZERO,2.8,tint,true,-1.,true)
		20:
			# The meadow: a flower.
			for k in 6:
				draw_circle(Vector2.from_angle(TAU*k/6.+.5)*6.9,4.4,tint,true,-1.,true)
			draw_circle(Vector2.ZERO,4.8,hole,true,-1.,true)
			draw_circle(Vector2.ZERO,3.2,tint,true,-1.,true)
		21:
			# The mine: three crystals.
			for k in 3:
				var way := Vector2.from_angle(-PI*.5+(k-1)*.62)
				var side := way.orthogonal()*(3.9 if k == 1 else 3.1)
				var long := 13.6 if k == 1 else 10.8
				var foot := Vector2(0,10.5)
				draw_colored_polygon(PackedVector2Array([foot-side*.7,foot+way*long*1.02-side,foot+way*long*1.55,foot+way*long*1.02+side,foot+side*.7]),tint)
			for x in [-1.,1.]:
				draw_line(Vector2(x*2.6,8.),Vector2(x*5.4,-3.),hole,1.5,true)
		22:
			# Torbalan: a full sack, tied up, with two eyes in it.
			draw_circle(Vector2(0,4.2),8.6,tint,true,-1.,true)
			draw_colored_polygon(PackedVector2Array([Vector2(-6.4,-1),Vector2(-2.4,-6.8),Vector2(-5.4,-12),Vector2(0,-9.8),Vector2(5.4,-12),Vector2(2.4,-6.8),Vector2(6.4,-1)]),tint)
			draw_line(Vector2(-3.8,-6.6),Vector2(3.8,-6.6),hole,2.,true)
			for side in [-1.,1.]:
				draw_colored_polygon(PackedVector2Array([Vector2(side*1.2,3.8),Vector2(side*6.2,1.),Vector2(side*5.,5.6)]),hole)
		23:
			# Baba Marta: a kerchief with a knot, and her nose.
			draw_circle(Vector2(0,-1.4),10.2,tint,true,-1.,true)
			for side in [-1.,1.]:
				draw_colored_polygon(PackedVector2Array([Vector2(0,7.4),Vector2(side*7.6,12.8),Vector2(side*3.4,13.4)]),tint)
			draw_circle(Vector2(0,.6),6.8,hole,true,-1.,true)
			for side in [-1.,1.]:
				draw_line(Vector2(side*1.4,-1.4),Vector2(side*4.8,-3.2),tint,2.1,true)
			draw_colored_polygon(PackedVector2Array([Vector2(-1.4,-1.),Vector2(1.4,-1.),Vector2(2.4,4.),Vector2(0,5.4)]),tint)
		24:
			# The club: a ball of mirrors.
			draw_line(Vector2(0,-13),Vector2(0,-8),tint,2.4,true)
			draw_circle(Vector2(0,1.6),9.8,tint,true,-1.,true)
			for y in [-3.4,1.6,6.6]:
				draw_line(Vector2(-9.4,y),Vector2(9.4,y),hole,1.5)
			for x in [-4.6,0.,4.6]:
				draw_line(Vector2(x*.7,-8.),Vector2(x,1.6),hole,1.5)
				draw_line(Vector2(x,1.6),Vector2(x*.7,11.),hole,1.5)
		25:
			# The one with the teeth: a seven.
			draw_polyline(PackedVector2Array([Vector2(-7.4,-9.4),Vector2(8,-9.4),Vector2(1.4,1.),Vector2(-1.8,11.6)]),tint,5.2,true)
		26:
			# The observatory: a star with a tail.
			draw_colored_polygon(Trim.ring_points(Vector2(3.4,-3.4),5,8.8,3.9),tint)
			for k in 3:
				draw_line(Vector2(-3.2+3.*k,3.4+1.6*k-1.2),Vector2(-10.6+4.4*k,9.6+1.4*k),tint,2.4,true)
		27:
			# The hoard: an eye with a slit.
			draw_colored_polygon(PackedVector2Array([Vector2(-12,0),Vector2(-6,-6.6),Vector2(0,-8.6),Vector2(6,-6.6),Vector2(12,0),Vector2(6,6.6),Vector2(0,8.6),Vector2(-6,6.6)]),tint)
			draw_colored_polygon(PackedVector2Array([Vector2(0,-7.),Vector2(2.6,0),Vector2(0,7.),Vector2(-2.6,0)]),hole)
		28:
			# The spring: a drop.
			draw_circle(Vector2(0,3.6),7.8,tint,true,-1.,true)
			draw_colored_polygon(PackedVector2Array([Vector2(-7.,.6),Vector2(0,-13),Vector2(7.,.6)]),tint)
			draw_arc(Vector2(0,3.4),4.4,.5,1.9,10,hole,2.2,true)
		29:
			# The mirrors: something, and the same thing once more.
			for side in [-1.,1.]:
				draw_colored_polygon(PackedVector2Array([Vector2(side*2.2,-9.6),Vector2(side*10.8,8.6),Vector2(side*2.2,8.6)]),tint)
			draw_line(Vector2(0,-12.6),Vector2(0,12.4),tint,1.7,true)
		30:
			# The harbor: a paper boat.
			draw_colored_polygon(PackedVector2Array([Vector2(-12.6,-.6),Vector2(-5.6,2.6),Vector2(5.6,2.6),Vector2(12.6,-.6),Vector2(7.4,10.6),Vector2(-7.4,10.6)]),tint)
			draw_colored_polygon(PackedVector2Array([Vector2(0,-12.4),Vector2(6.6,1.),Vector2(-6.6,1.)]),tint)
			draw_line(Vector2(0,-9.),Vector2(0,1.4),hole,1.6,true)
		31:
			# The planets: one with a ring.
			draw_circle(Vector2.ZERO,7.4,tint,true,-1.,true)
			var ring := PackedVector2Array()
			for k in 25:
				ring.append((Vector2.from_angle(TAU*k/24.)*Vector2(13.,4.4)).rotated(-.38))
			draw_polyline(ring.slice(1,12),hole,5.4,true)
			draw_polyline(ring.slice(0,13),tint,2.8,true)
			draw_polyline(PackedVector2Array([ring[12],ring[13],ring[14]]),tint,2.8,true)
			draw_polyline(PackedVector2Array([ring[22],ring[23],ring[24]]),tint,2.8,true)
		32:
			# The works: a comet.
			draw_circle(Vector2(-4.4,4.4),7.,tint,true,-1.,true)
			for k in 3:
				var way := Vector2.from_angle(-PI*.25+(k-1)*.34)
				draw_line(Vector2(-4.4,4.4)+way*5.,Vector2(-4.4,4.4)+way*(20. if k == 1 else 14.5),tint,3.6,true)
			draw_circle(Vector2(-6.4,2.6),1.9,hole,true,-1.,true)
		33:
			# The Milky Way: a bottle.
			draw_colored_polygon(PackedVector2Array([Vector2(-3.,-12.6),Vector2(3.,-12.6),Vector2(3.,-7.),Vector2(6.8,-1.4),Vector2(6.8,11.6),Vector2(-6.8,11.6),Vector2(-6.8,-1.4),Vector2(-3.,-7.)]),tint)
			draw_line(Vector2(-6.8,1.8),Vector2(6.8,1.8),hole,2.)
			draw_colored_polygon(Trim.ring_points(Vector2(0,7.),5,3.4,1.6),hole)
		34:
			# The last one: a sun with a black middle, and a crack in it.
			for k in 10:
				var way := Vector2.from_angle(TAU*k/10.)
				draw_colored_polygon(PackedVector2Array([way*13.4,way.rotated(.30)*7.6,way.rotated(-.30)*7.6]),tint)
			draw_circle(Vector2.ZERO,8.2,tint,true,-1.,true)
			draw_circle(Vector2.ZERO,5.6,hole,true,-1.,true)
			draw_polyline(PackedVector2Array([Vector2(-1.4,-6.),Vector2(1.6,-1.8),Vector2(-1.8,1.2),Vector2(1.2,6.)]),tint,1.7,true)
	draw_set_transform(Vector2.ZERO)
