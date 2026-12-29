extends RefCounted
# Colours, lettering, panels and icons shared by every part of the HUD and the menus.
const NIGHT := Color("1d1747")
const GLASS := Color("2e256ef2")
const EDGE := Color("8f80ff")
const GOLD := Color("ffc233")
const PALE := Color("ffe89a")
const CREAM := Color("fffaf0")
const MIST := Color("cdc8f4")
const GOOD := Color("6ff2a2")
const BAD := Color("ff9d8c")
const RED := Color("ff3d55")
const TEXT := preload("res://art/type/figtree_text.tres")
const BOLD := preload("res://art/type/figtree_bold.tres")
const CAPS := preload("res://art/type/figtree_caps.tres")
const NAME := preload("res://art/type/fredoka_name.tres")
const TITLE := preload("res://art/type/fredoka_title.tres")

static func box(tone: Color, radius: int, border := Color.TRANSPARENT, width := 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = tone
	style.set_corner_radius_all(radius)
	style.corner_detail = 10
	if border.a > 0.:
		style.set_border_width_all(width)
		style.border_color = border
	return style

# A fat pill with a thick edge and its shadow right under it, like a sticker.
static func panel(on: CanvasItem, rect: Rect2, radius := 18, edge := EDGE, tone := GLASS) -> void:
	on.draw_style_box(box(Color(NIGHT,.55*tone.a),radius),Rect2(rect.position+Vector2(0,4),rect.size))
	on.draw_style_box(box(tone,radius,Color(edge,edge.a),3),rect)

static func plate(radius := 18, edge := EDGE) -> StyleBoxFlat:
	var body := box(GLASS,radius,edge,3)
	body.shadow_color = Color(NIGHT,.55)
	body.shadow_size = 1
	body.shadow_offset = Vector2(0,4)
	return body

static func wide(font: Font, words: String, size: int) -> float:
	return ceilf(font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)

static func say(on: CanvasItem, font: Font, at: Vector2, words: String, size: int, tint: Color, shade := 0) -> void:
	if shade > 0:
		on.draw_string_outline(font,at+Vector2(0,1.5),words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,shade,Color(.02,.05,.10,.62*tint.a))
	on.draw_string(font,at,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

# 1234567 as 1,234,567.
static func commas(number: int) -> String:
	var words := str(number)
	for i in range(words.length()-3,0,-3):
		words = words.insert(i,",")
	return words

# Big letters with a fat dark outline, so they read on a bright sky.
static func glow(on: CanvasItem, font: Font, at: Vector2, words: String, size: int, tint: Color) -> void:
	var fat := maxi(6,int(size*.26))
	on.draw_string_outline(font,at+Vector2(0,size*.075),words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,fat,Color(NIGHT,tint.a))
	on.draw_string_outline(font,at,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,fat,Color(NIGHT,tint.a))
	on.draw_string(font,at,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

static func key_width(text: String, height := 27.) -> float:
	return maxf(height,wide(BOLD,text,int(height*.60))+height*.62)

# A fat white keycap. Returns how much room it took.
static func key(on: CanvasItem, at: Vector2, text: String, height := 27.) -> float:
	var width := key_width(text,height)
	on.draw_style_box(box(Color("a99bf0"),9),Rect2(at+Vector2(0,3),Vector2(width,height-1.)))
	on.draw_style_box(box(Color("fffdf8"),9),Rect2(at,Vector2(width,height-1.)))
	var size := int(height*.60)
	if text in ["←","→"]:
		# The font only knows the arrows up and down.
		var c := at+Vector2(width,height-1.)*.5
		var way := Vector2(-1. if text == "←" else 1.,1.)*height/27.
		on.draw_line(c-Vector2(6.,0.)*way,c,NIGHT,2.8,true)
		on.draw_colored_polygon(PackedVector2Array([c+Vector2(6.6,0.)*way,c+Vector2(-.6,-5.4)*way,c+Vector2(-.6,5.4)*way]),NIGHT)
		return width
	on.draw_string(BOLD,at+Vector2(0,height*.5+size*.33-1.),text,HORIZONTAL_ALIGNMENT_CENTER,width,size,NIGHT)
	return width

static func ring_points(at: Vector2, count: int, outer: float, inner: float, turn := -PI*.5) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in count*2:
		points.append(at+Vector2.from_angle(turn+PI*i/count)*(outer if i%2 == 0 else inner))
	return points

static func sun(on: CanvasItem, at: Vector2, r: float, tint := GOLD, core := PALE, rays := 12) -> void:
	on.draw_colored_polygon(ring_points(at,rays,r,r*.60),tint)
	on.draw_circle(at,r*.52,core,true,-1.,true)

static func star(on: CanvasItem, at: Vector2, r: float, tint := PALE) -> void:
	on.draw_colored_polygon(ring_points(at,4,r,r*.34),tint)

# The bright spot on everything round.
static func shine(on: CanvasItem, at: Vector2, r: float, much := .85) -> void:
	on.draw_circle(at+Vector2(-r*.36,-r*.38),r*.20,Color(1,1,1,much),true,-1.,true)

static func coin(on: CanvasItem, at: Vector2, r: float, alive := true) -> void:
	var gold := GOLD if alive else Color("7d76a8")
	on.draw_circle(at,r*1.12,gold.darkened(.32),true,-1.,true)
	on.draw_circle(at,r*.90,gold,true,-1.,true)
	shine(on,at,r,.9 if alive else .35)

static func heart(on: CanvasItem, at: Vector2, r: float, tint := RED) -> void:
	var points := PackedVector2Array()
	for i in 40:
		var t := TAU*i/40.
		points.append(at+Vector2(16.*pow(sin(t),3.),-(13.*cos(t)-5.*cos(2.*t)-2.*cos(3.*t)-cos(4.*t))-2.)*r/17.)
	on.draw_colored_polygon(points,tint)
	on.draw_circle(at+Vector2(-r*.42,-r*.42),r*.19,Color(1,1,1,.85),true,-1.,true)

static func capsule(on: CanvasItem, at: Vector2, r: float, tint: Color) -> void:
	var way := Vector2.from_angle(-.85)
	var side := way.orthogonal()
	var w := r*.44
	for half in [1.,-1.]:
		var tone := tint if half > 0. else Color("fdf7ea")
		var points := PackedVector2Array([at+side*w,at-side*w])
		for i in 13:
			var a := PI*i/12.
			points.append(at+way*half*(r*.50+sin(a)*w)-side*w*cos(a))
		on.draw_colored_polygon(points,tone)
	on.draw_line(at+way*r*.62+side*w*.42,at-way*r*.52+side*w*.42,Color(1,1,1,.55),maxf(1.2,r*.13),true)

static func shield(on: CanvasItem, at: Vector2, r: float) -> void:
	on.draw_circle(at,r,GOLD,true,-1.,true)
	on.draw_circle(at,r*.78,Color("3f9bff"),true,-1.,true)
	on.draw_colored_polygon(ring_points(at,5,r*.60,r*.30),PALE)

static func flare(on: CanvasItem, at: Vector2, r: float) -> void:
	sun(on,at+Vector2(-r*.40,r*.22),r*.66,Color("ff8a2a"),PALE,10)
	sun(on,at+Vector2(r*.42,-r*.26),r*.60,Color("ffc13c"),CREAM,10)

static func eclipse(on: CanvasItem, at: Vector2, r: float) -> void:
	on.draw_colored_polygon(ring_points(at,16,r,r*.78),Color("9fe8ff"))
	on.draw_circle(at,r*.72,CREAM,true,-1.,true)
	on.draw_circle(at,r*.60,NIGHT,true,-1.,true)

# A fat feather that stands on `at` and leans.
static func feather(on: CanvasItem, at: Vector2, lean: float, long: float, tint: Color) -> void:
	var points := PackedVector2Array()
	for i in 17:
		var t := i/16.
		var a := TAU*t
		var y := .5-.5*cos(a)
		points.append(at+(Vector2(signf(sin(a))*pow(absf(sin(a)),1.2)*.24*(1.25-.5*y),-y)*long).rotated(lean))
	on.draw_colored_polygon(points,tint)

# The comb of a cock: three flames on a red ball.
static func comb(on: CanvasItem, at: Vector2, r: float) -> void:
	on.draw_circle(at,r,NIGHT,true,-1.,true)
	on.draw_circle(at,r-2.4,Color("ffb23c"),true,-1.,true)
	for k in 3:
		feather(on,at+Vector2((k-1)*r*.30,r*.42),(k-1)*.42,r*(1.18 if k == 1 else .95),Color("e8203a"))

# A horn that curls up and out. `side` is -1 or 1.
static func horn(on: CanvasItem, at: Vector2, side: float, r: float, tint: Color, tip: Color) -> void:
	for i in 9:
		var t := i/8.
		var a := lerpf(PI*.5,-PI*.42,t)
		on.draw_circle(at+Vector2(side*(cos(a)*r*.62-r*.10),sin(a)*r*.62-r*.45),r*lerpf(.30,.10,t),tint.lerp(tip,smoothstep(.45,.75,t)),true,-1.,true)

# A drop of water that hangs from `at`.
static func drop(on: CanvasItem, at: Vector2, r: float, tint: Color) -> void:
	on.draw_circle(at+Vector2(0,r*.25),r*.72,tint,true,-1.,true)
	on.draw_colored_polygon(PackedVector2Array([at+Vector2(-r*.62,0.),at+Vector2(0,-r*1.15),at+Vector2(r*.62,0.)]),tint)

# The head of a dragon from the front: two eyes, two nostrils, two ears.
static func dragon(on: CanvasItem, at: Vector2, r: float) -> void:
	on.draw_circle(at,r,NIGHT,true,-1.,true)
	on.draw_circle(at,r-2.4,Color("123a78"),true,-1.,true)
	for side in [-1.,1.]:
		on.draw_colored_polygon(PackedVector2Array([at+Vector2(side*r*.30,-r*.16),at+Vector2(side*r*.80,-r*.52),at+Vector2(side*r*.52,r*.14)]),Color("ff6a4a"))
	on.draw_circle(at+Vector2(0,-r*.10),r*.42,Color("17c7a2"),true,-1.,true)
	on.draw_circle(at+Vector2(0,r*.26),r*.34,Color("17c7a2"),true,-1.,true)
	for side in [-1.,1.]:
		on.draw_circle(at+Vector2(side*r*.20,-r*.20),r*.13,GOLD,true,-1.,true)
		on.draw_circle(at+Vector2(side*r*.14,r*.26),r*.06,NIGHT,true,-1.,true)

# A fat bell with a red ribbon.
static func bell(on: CanvasItem, at: Vector2, r: float) -> void:
	on.draw_circle(at,r,NIGHT,true,-1.,true)
	on.draw_circle(at,r-2.4,Color("7fb4ff"),true,-1.,true)
	on.draw_circle(at+Vector2(0,r*.50),r*.17,Color("a8481a"),true,-1.,true)
	on.draw_colored_polygon(PackedVector2Array([Vector2(-.58,.44),Vector2(-.44,.10),Vector2(-.36,-.34),Vector2(-.16,-.58),Vector2(.16,-.58),Vector2(.36,-.34),Vector2(.44,.10),Vector2(.58,.44)].map(func(p: Vector2) -> Vector2: return at+p*r) as Array),GOLD)
	on.draw_line(at+Vector2(-r*.42,-r*.02),at+Vector2(r*.42,-r*.02),Color("e8203a"),r*.16,true)

static func nova(on: CanvasItem, at: Vector2, r: float) -> void:
	on.draw_colored_polygon(ring_points(at,8,r,r*.36),Color("ff7a2a"))
	on.draw_colored_polygon(ring_points(at,8,r*.74,r*.30,-PI*.5+PI/8.),Color("ffc64a"))
	on.draw_circle(at,r*.28,CREAM,true,-1.,true)

static func triple(on: CanvasItem, at: Vector2, r: float) -> void:
	for i in 3:
		sun(on,at+Vector2.from_angle(-PI*.5+TAU*i/3.)*r*.52,r*.50,GOLD,CREAM,8)

static func medal(on: CanvasItem, at: Vector2, r: float, edge := GOLD) -> void:
	on.draw_circle(at,r,NIGHT,true,-1.,true)
	on.draw_circle(at,r,Color(edge,.95),false,1.6,true)
