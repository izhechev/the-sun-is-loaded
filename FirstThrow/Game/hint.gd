extends Control

const INK := Color("102b30")
const BRASS := Color("edbd68")
const IVORY := Color("fff3d4")
const COPY_SIZE := 22
const MARGIN := 24.
const HEIGHT := 60.
var copy := FontVariation.new()
var key_type := FontVariation.new()
var message := ""
var shortcut := ""
var movement := false
var mouse := false
var returning := false
var warning := false
var at_top := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	copy.base_font = ThemeDB.fallback_font
	copy.variation_embolden = .28
	key_type.base_font = ThemeDB.fallback_font
	key_type.variation_embolden = .93
	get_viewport().size_changed.connect(place)

func present(state: String, input: String) -> void:
	if state == "flight":
		hide()
		return
	returning = state == "return"
	warning = state == "warning"
	at_top = state in ["Hit!","Bumped!","Dodged!","Blocked!"]
	mouse = input == "Click" and state in ["start","again","miss"]
	movement = state == "start" and mouse
	shortcut = ""
	if state in ["Aim at the crab or squid","Keep throwing","Bubble   ·   Sidestep now","Wave   ·   Jump now!","Wave coming   ·   Get ready","Right portal   ·   Sunken Temple","Return to Ember Forge","Sidestep the fireball!", "Aim for the moth", "Return to Moon Court", "Left   ·   Shop      Right   ·   Ember Forge", "Left portal   ·   Moon Court", "Walk through a portal", "Walk to the chest", "Walk to the crystal", "Return to Glasshouse", "You need 2 hearts", "Moon Court", "Treasure room", "Cursed room"]:
		message = state
	elif state == "back":
		message = "Aim and throw    ·    Left portal returns to Glasshouse"
	elif state == "portal" or state == "repeat":
		message = "Walk to Moon Court" if state == "portal" else "Return to Glasshouse"
		shortcut = "W" if input == "Click" else ""
	elif warning:
		shortcut = "B" if input == "Press A" else "Space"
		message = "Jump or sidestep"
	elif returning:
		message = "It comes back on its own"
	elif at_top:
		message = state
	elif input == "Tap":
		message = "Tap where you want to throw"
	elif input == "Press A":
		shortcut = "A"
		message = "Throw    ·    B   Jump"
	elif state == "miss":
		message = "Missed!  Aim and try again"
	else:
		message = "Aim & throw" if movement else "Throw again"
	var width := measure(message)+MARGIN*2.
	if movement:
		width += 144.+measure("Move")+42.+key_width("Space")+12.+measure("Jump")+42.
	if mouse:
		width += 40.
	elif shortcut:
		width += key_width(shortcut)+12.
	elif returning:
		width += 37.
	size = Vector2(ceilf(width),HEIGHT)
	place()
	show()
	queue_redraw()

func divider(x: float) -> void:
	draw_line(Vector2(x,15),Vector2(x,45),Color("d49f5e9f"),1.,true)
	diamond(Vector2(x,30),4.,BRASS)

func place() -> void:
	var screen := get_viewport().get_visible_rect().size
	position = Vector2(roundf((screen.x-size.x)*.5),31. if at_top else screen.y-HEIGHT-33.)

func measure(words: String) -> float:
	return ceilf(copy.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,COPY_SIZE).x)

func key_width(text: String) -> float:
	return maxf(29.,ceilf(key_type.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x)+15.)

func box(rect: Rect2, tone: Color, radius: int, border: Color = Color.TRANSPARENT) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = tone
	style.set_corner_radius_all(radius)
	if border.a>0:
		style.set_border_width_all(1)
		style.border_color = border
	draw_style_box(style,rect)

func key(at: float, width: float, text: String) -> void:
	box(Rect2(at,16,width,30),Color("b89b6e"),6)
	box(Rect2(at,14,width,29),IVORY,6)
	draw_string(key_type,Vector2(at,35),text,HORIZONTAL_ALIGNMENT_CENTER,width,18,INK)

func pointer(x: float) -> void:
	box(Rect2(x+2,13,23,34),IVORY,11)
	box(Rect2(x+4,15,19,30),INK,10)
	var bright := StyleBoxFlat.new()
	bright.bg_color = Color("ffc355")
	bright.corner_radius_top_left = 10
	bright.corner_radius_bottom_left = 2
	draw_style_box(bright,Rect2(x+4,15,9,13))
	draw_line(Vector2(x+13.5,14),Vector2(x+13.5,29),IVORY,1.5,true)
	draw_line(Vector2(x+3,29),Vector2(x+24,29),IVORY,1.65,true)
	box(Rect2(x+11.5,19,4,7),IVORY,2)

func return_symbol(x: float) -> void:
	var center := Vector2(x+11,30)
	draw_arc(center,10.,-PI*.37,PI*1.14,30,BRASS,2.4,true)
	draw_colored_polygon(PackedVector2Array([center+Vector2(-13,-7),center+Vector2(-3,-6),center+Vector2(-10,1)]),BRASS)
	draw_circle(center,3.8,IVORY,true,-1,true)

func diamond(p: Vector2, width: float, tone: Color) -> void:
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*width*1.4,p+Vector2.RIGHT*width,p+Vector2.DOWN*width*1.4,p+Vector2.LEFT*width]),tone)

func _draw() -> void:
	if message.is_empty():
		return
	box(Rect2(1,4,size.x-2,HEIGHT),Color("051c24a9"),20)
	box(Rect2(Vector2.ZERO,size),Color("7d2923fc") if warning else Color("07282afa"),18,Color("ffcc60") if warning else Color("d5ab61"))
	box(Rect2(Vector2(4,4),size-Vector2(8,8)),Color("12333788"),14,Color("76b69b4b"))
	var x := MARGIN
	if movement:
		for letter in ["W","A","S","D"]:
			key(x,29.,letter)
			x += 33.
		x += 12.
		draw_string(copy,Vector2(x,38),"Move",HORIZONTAL_ALIGNMENT_LEFT,-1,COPY_SIZE,IVORY)
		x += measure("Move")+21.
		divider(x)
		x += 21.
		key(x,key_width("Space"),"Space")
		x += key_width("Space")+12.
		draw_string(copy,Vector2(x,38),"Jump",HORIZONTAL_ALIGNMENT_LEFT,-1,COPY_SIZE,IVORY)
		x += measure("Jump")+21.
		divider(x)
		x += 21.
	if mouse:
		pointer(x)
		x += 40.
	elif shortcut:
		var width := key_width(shortcut)
		key(x,width,shortcut)
		x += width+12.
	elif returning:
		return_symbol(x)
		x += 37.
	draw_string(copy,Vector2(x,38),message,HORIZONTAL_ALIGNMENT_LEFT,-1,COPY_SIZE,IVORY)
