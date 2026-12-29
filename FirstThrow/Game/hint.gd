extends Control

const Trim := preload("res://trim.gd")
const Keys := preload("res://keys.gd")
const COPY_SIZE := 20
const MARGIN := 22.
const HEIGHT := 50.
const LOUD := 44
# These have pictures of keys, or words that depend on what you play with. Any other text is shown as it is.
const SPECIAL := ["start","again","miss","portal","repeat","warning","return"]
# What came of a throw or an attack: one word in the air instead of a panel at the bottom.
const CALLS := {"Hit!":Trim.PALE,"Dodged!":Trim.GOOD,"Bumped!":Trim.BAD,"Blocked!":Color("8fd8ff"),"Hit back!":Trim.GOOD,"Swallowed!":Color("ffcf5e"),"Burst!":Color("ffcf5e"),"Ding dong!":Color("ffcf5e"),"Melted!":Color("9fe8ff"),"Lights on!":Color("ffcf5e"),
	"Back again!":Color("ffb04a"),"Right through you!":Color("d8d0ff"),"Comedown":Trim.BAD,"Solid rock":Trim.PALE,"It sounds hollow":Color("ffe9b0"),"A secret room!":Color("ffcf5e")}
var message := ""
var shortcut := ""
var movement := false
var mouse := false
var returning := false
var warning := false
var at_top := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(place)

func present(state: String, input: String) -> void:
	if state == "flight" or state.is_empty():
		hide()
		return
	returning = state == "return"
	# What a trap wants from you comes with a "!" in front and on red.
	var alert := state.begins_with("!")
	state = state.trim_prefix("!")
	warning = state == "warning"
	at_top = CALLS.has(state)
	mouse = input == "Click" and state in ["start","again","miss"]
	movement = state == "start" and mouse
	shortcut = ""
	if state not in SPECIAL:
		message = state
		warning = alert
	elif state == "portal" or state == "repeat":
		message = "Walk to Moon Court" if state == "portal" else "Return to Glasshouse"
		shortcut = Keys.cap(KEY_W) if input == "Click" else ""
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
	if at_top:
		# Feedback on a throw is a word in the air, not a panel.
		size = Vector2(Trim.wide(Trim.TITLE,message,LOUD)+40.,68.)
	else:
		var width := spread(message,-1.)+MARGIN*2.
		if movement:
			width += keys(-1.,0.)+6.+measure("Move")+37.+Trim.key_width("Space")+10.+measure("Jump")+37.
		if mouse:
			width += 37.
		elif shortcut:
			width += Trim.key_width(shortcut)+11.
		elif returning:
			width += 34.
		size = Vector2(ceilf(width),HEIGHT)
	accessibility_name = message
	place()
	show()
	queue_redraw()

func place() -> void:
	var screen := get_viewport().get_visible_rect().size
	position = Vector2(roundf((screen.x-size.x)*.5),86. if at_top else screen.y-HEIGHT-30.)

func keys(x: float, top: float) -> float:
	var used := 0.
	for letter in [KEY_W,KEY_A,KEY_S,KEY_D].map(Keys.cap):
		if x >= 0.:
			Trim.key(self,Vector2(x+used,top),letter)
		used += Trim.key_width(letter)+4.
	return used

func measure(words: String) -> float:
	return Trim.wide(Trim.BOLD,words,COPY_SIZE)

# Writes "A · B      C · D" with small gold marks between the pieces. With x < 0 it only measures.
func spread(words: String, x: float) -> float:
	var start := maxf(0.,x)
	var at := start
	var groups := words.split("      ",false)
	for g in groups.size():
		if g > 0:
			if x >= 0.:
				divider(at+19.)
			at += 38.
		var parts := groups[g].split("·",false)
		for i in parts.size():
			if i > 0:
				if x >= 0.:
					Trim.star(self,Vector2(at+13.,HEIGHT*.5),4.5,Trim.GOLD)
				at += 26.
			var part := parts[i].strip_edges()
			# "B   Jump" is a button and what it does.
			if part.substr(1,3) == "   ":
				if x >= 0.:
					Trim.key(self,Vector2(at,HEIGHT*.5-14.),part[0])
				at += Trim.key_width(part[0])+10.
				part = part.substr(4)
			if x >= 0.:
				var quiet := parts.size() == 2 and i == 0 and groups.size() > 1
				Trim.say(self,Trim.BOLD,Vector2(at,HEIGHT*.5+7.),part,COPY_SIZE,Trim.MIST if quiet else Trim.CREAM)
			at += measure(part)
	return at-start

func divider(x: float) -> void:
	draw_circle(Vector2(x,HEIGHT*.5),2.4,Trim.EDGE,true,-1.,true)

func pointer(x: float) -> void:
	var y := HEIGHT*.5-15.
	draw_style_box(Trim.box(Color("fffaf0"),11),Rect2(x,y,22,31))
	draw_style_box(Trim.box(Trim.NIGHT,10),Rect2(x+2,y+2,18,27))
	var bright := StyleBoxFlat.new()
	bright.bg_color = Color("ffbf4a")
	bright.corner_radius_top_left = 9
	bright.corner_radius_bottom_left = 2
	draw_style_box(bright,Rect2(x+2,y+2,8.6,12))
	draw_line(Vector2(x+11,y+1),Vector2(x+11,y+15),Color("fffaf0"),1.5,true)
	draw_line(Vector2(x+2,y+15),Vector2(x+20,y+15),Color("fffaf0"),1.6,true)
	draw_style_box(Trim.box(Color("fffaf0"),2),Rect2(x+9,y+5,4,7))

func return_symbol(x: float) -> void:
	var center := Vector2(x+11,HEIGHT*.5)
	draw_arc(center,9.,-PI*.37,PI*1.14,30,Trim.GOLD,2.3,true)
	draw_colored_polygon(PackedVector2Array([center+Vector2(-12,-6),center+Vector2(-3,-5),center+Vector2(-9,1)]),Trim.GOLD)
	Trim.sun(self,center,5.5,Trim.GOLD,Trim.CREAM,8)

func _draw() -> void:
	if message.is_empty():
		return
	if at_top:
		Trim.glow(self,Trim.TITLE,Vector2(20,50),message,LOUD,CALLS[message])
		return
	if warning:
		Trim.panel(self,Rect2(Vector2.ZERO,size),16,Color("ffc84f"),Color("6d1a20f2"))
	else:
		Trim.panel(self,Rect2(Vector2.ZERO,size),16)
	var x := MARGIN
	var top := HEIGHT*.5-14.
	if movement:
		x += keys(x,top)+6.
		x += spread("Move",x)+18.5
		divider(x)
		x += 18.5
		x += Trim.key(self,Vector2(x,top),"Space")+10.
		x += spread("Jump",x)+18.5
		divider(x)
		x += 18.5
	if mouse:
		pointer(x)
		x += 37.
	elif shortcut:
		x += Trim.key(self,Vector2(x,top),shortcut)+11.
	elif returning:
		return_symbol(x)
		x += 34.
	spread(message,x)
