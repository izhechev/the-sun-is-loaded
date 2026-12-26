extends RefCounted
# Colours, lettering, panels and icons shared by every part of the HUD and the menus.
const NIGHT := Color("0a1929")
const GLASS := Color("0b1b2de6")
const GOLD := Color("e6b459")
const PALE := Color("ffe2a3")
const CREAM := Color("fff6e2")
const MIST := Color("a9bdcf")
const GOOD := Color("8df0b2")
const BAD := Color("ff8f7d")
const RED := Color("ee3a48")
const ROOMS := [Color.WHITE,Color("7df0b8"),Color("8accff"),Color("ffcb57"),Color("ee8bff"),Color("ff9450"),Color("bdf36c"),Color("6ff2ee"),Color("ff5668")]
const ROOM_NAMES := ["","Glasshouse","Moon Court","Sun Vault","Thorn Vault","Ember Forge","The Green Room","Sunken Temple","Eclipse Hall"]
const TEXT := preload("res://art/type/figtree_text.tres")
const BOLD := preload("res://art/type/figtree_bold.tres")
const CAPS := preload("res://art/type/figtree_caps.tres")
const NAME := preload("res://art/type/fraunces_name.tres")
const TITLE := preload("res://art/type/fraunces_title.tres")

static func box(tone: Color, radius: int, border := Color.TRANSPARENT, width := 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = tone
	style.set_corner_radius_all(radius)
	style.corner_detail = 10
	if border.a > 0.:
		style.set_border_width_all(width)
		style.border_color = border
	return style

# Midnight glass: a soft shadow, a fine gold edge and a second, fainter line inside it.
static func panel(on: CanvasItem, rect: Rect2, radius := 15, edge := GOLD, tone := GLASS) -> void:
	var body := box(tone,radius,Color(edge,.80))
	body.shadow_color = Color(.01,.03,.06,.42)
	body.shadow_size = 9
	body.shadow_offset = Vector2(0,4)
	on.draw_style_box(body,rect)
	var inner := box(Color.TRANSPARENT,maxi(2,radius-4),Color(edge,.20))
	inner.draw_center = false
	on.draw_style_box(inner,rect.grow(-4.))

static func plate(radius := 15, edge := GOLD) -> StyleBoxFlat:
	var body := box(GLASS,radius,Color(edge,.80))
	body.shadow_color = Color(.01,.03,.06,.42)
	body.shadow_size = 9
	body.shadow_offset = Vector2(0,4)
	return body

static func wide(font: Font, words: String, size: int) -> float:
	return ceilf(font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)

static func say(on: CanvasItem, font: Font, at: Vector2, words: String, size: int, tint: Color, shade := 0) -> void:
	if shade > 0:
		on.draw_string_outline(font,at+Vector2(0,1.5),words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,shade,Color(.02,.05,.10,.62*tint.a))
	on.draw_string(font,at,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

# Big letters over a soft dark halo, so they read on a bright sky without a hard outline.
static func glow(on: CanvasItem, font: Font, at: Vector2, words: String, size: int, tint: Color) -> void:
	var unit := size/58.
	for ring in [[24.,.09],[16.,.13],[9.,.22],[4.,.50]]:
		on.draw_string_outline(font,at+Vector2(0,1.5),words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,maxi(2,int(ring[0]*unit)),Color(.02,.05,.10,ring[1]))
	on.draw_string(font,at,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

static func key_width(text: String, height := 27.) -> float:
	return maxf(height,wide(BOLD,text,int(height*.60))+height*.62)

# A little ivory keycap. Returns how much room it took.
static func key(on: CanvasItem, at: Vector2, text: String, height := 27.) -> float:
	var width := key_width(text,height)
	on.draw_style_box(box(Color("8d7650"),7),Rect2(at+Vector2(0,3),Vector2(width,height-1.)))
	on.draw_style_box(box(Color("f6e8c9"),7),Rect2(at,Vector2(width,height-1.)))
	on.draw_style_box(box(Color("fffaf0"),6),Rect2(at+Vector2(2,1.5),Vector2(width-4.,height-6.)))
	var size := int(height*.60)
	on.draw_string(BOLD,at+Vector2(0,height*.5+size*.33-1.),text,HORIZONTAL_ALIGNMENT_CENTER,width,size,Color("1b2c3c"))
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

static func coin(on: CanvasItem, at: Vector2, r: float, alive := true) -> void:
	var gold := GOLD if alive else Color("6d7480")
	on.draw_circle(at+Vector2(0,r*.12),r,Color(gold.darkened(.45),1.),true,-1.,true)
	on.draw_circle(at,r,gold,true,-1.,true)
	on.draw_circle(at,r*.76,gold.darkened(.30),false,1.2,true)
	sun(on,at,r*.60,gold.lightened(.45),gold.lightened(.62),8)

static func heart(on: CanvasItem, at: Vector2, r: float, tint := RED, rim := GOLD) -> void:
	var points := PackedVector2Array()
	for i in 40:
		var t := TAU*i/40.
		points.append(at+Vector2(16.*pow(sin(t),3.),-(13.*cos(t)-5.*cos(2.*t)-2.*cos(3.*t)-cos(4.*t))-2.)*r/17.)
	on.draw_colored_polygon(points,tint)
	points.append(points[0])
	on.draw_polyline(points,rim,maxf(1.4,r*.14),true)
	on.draw_circle(at+Vector2(-r*.42,-r*.42),r*.17,Color(1,1,1,.75),true,-1.,true)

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
	on.draw_circle(at,r*.80,Color("1f7fd0"),true,-1.,true)
	star(on,at,r*.62,PALE)

static func flare(on: CanvasItem, at: Vector2, r: float) -> void:
	sun(on,at+Vector2(-r*.40,r*.22),r*.66,Color("ff8a2a"),PALE,10)
	sun(on,at+Vector2(r*.42,-r*.26),r*.60,Color("ffc13c"),CREAM,10)

static func eclipse(on: CanvasItem, at: Vector2, r: float) -> void:
	on.draw_colored_polygon(ring_points(at,16,r,r*.78),Color("9fe8ff"))
	on.draw_circle(at,r*.72,CREAM,true,-1.,true)
	on.draw_circle(at,r*.62,Color("0b1626"),true,-1.,true)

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
