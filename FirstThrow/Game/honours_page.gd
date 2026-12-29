extends CanvasLayer
# Two things about what you have done: a note that comes down when you earn something, and the page with all of it.
signal made(cue: String)
const Trim := preload("res://trim.gd")
const Honours := preload("res://honours.gd")
const Heroes := preload("res://heroes.gd")
const LONG := 4.2             # how long a note stays
const SHORT := 2.8            # and one that only says how far you are
const ACROSS := 3
const HIGH := 39.
var honours: Honours
var note := Control.new()
var page := Control.new()
var back := Button.new()
var waiting: Array[String] = []
var clock := 99.

func _init(book: Honours) -> void:
	honours = book
	name = "HonoursPage"
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	add_child(page)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.draw.connect(draw_page)
	page.gui_input.connect(func(event: InputEvent) -> void: if event is InputEventMouseButton and event.pressed and not sheet().has_point(event.position): close())
	page.hide()
	page.add_child(back)
	back.text = "Back"
	back.name = "Back"
	back.focus_mode = Control.FOCUS_NONE
	back.add_theme_font_override("font",Trim.BOLD)
	back.add_theme_font_size_override("font_size",18)
	for state in ["normal","hover","pressed"]:
		back.add_theme_stylebox_override(state,Trim.box({"normal":Color("4538a0"),"hover":Color("5a4bc4"),"pressed":Color("2a2170")}[state],16,Trim.EDGE,3))
	for tone in ["font_color","font_hover_color","font_pressed_color"]:
		back.add_theme_color_override(tone,Trim.CREAM)
	back.pressed.connect(close)
	add_child(note)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	note.draw.connect(draw_note)
	honours.earned.connect(func(id: String) -> void: waiting.append(id))
	honours.closer.connect(func(id: String) -> void: waiting.append("+"+id))
	get_viewport().size_changed.connect(place)

# --- The page ---

func open() -> void:
	page.show()
	place()
	made.emit("press")

func close() -> void:
	page.hide()
	made.emit("press")

func sheet() -> Rect2:
	var frame := get_viewport().get_visible_rect().size
	var lines := ceilf(Honours.ALL.size()/float(ACROSS))
	var size := Vector2(minf(1130.,frame.x-24.),118.+lines*HIGH)
	return Rect2((frame-size)*.5,size)

func place() -> void:
	var on := sheet()
	back.size = Vector2(98,38)
	back.position = Vector2(on.end.x-back.size.x-24.,on.position.y+24.)
	page.queue_redraw()
	note.queue_redraw()

func draw_page() -> void:
	var frame := get_viewport().get_visible_rect().size
	page.draw_rect(Rect2(Vector2.ZERO,frame),Color(.05,.03,.16,.72))
	var on := sheet()
	Trim.panel(page,on,30,Trim.EDGE,Color("2a2168fa"))
	Trim.say(page,Trim.TITLE,on.position+Vector2(32.,58.),"Achievements",38,Trim.CREAM)
	var words := "%d of %d" % [honours.got.size(),Honours.ALL.size()]
	Trim.say(page,Trim.BOLD,on.position+Vector2(32.+Trim.wide(Trim.TITLE,"Achievements",38)+20.,57.),words,20,Trim.GOLD)
	var ids := Honours.ALL.keys()
	var lines := ceili(ids.size()/float(ACROSS))
	var wide := (on.size.x-48.)/ACROSS
	for i in ids.size():
		var id: String = ids[i]
		var one: Dictionary = Honours.ALL[id]
		var mine := honours.has(id)
		var hidden: bool = one.get("secret",false) and not mine
		var at := on.position+Vector2(24.+wide*floorf(i/float(lines)),88.+HIGH*(i%lines))
		if mine:
			page.draw_style_box(Trim.box(Color("ffc2331c"),12),Rect2(at,Vector2(wide-8.,HIGH-4.)))
		badge(page,"?" if hidden else one.icon,at+Vector2(20.,HIGH*.5-2.),13.5,mine)
		Trim.say(page,Trim.BOLD,at+Vector2(42.,16.),"A secret" if hidden else one.name,15,Trim.PALE if mine else Trim.MIST)
		var line: String = "You will know when it happens" if hidden else one.does
		if one.has("hero"):
			line += " · "+(Heroes.ALL[one.hero].name if mine else "?")
		Trim.say(page,Trim.TEXT,at+Vector2(42.,31.),line,13,Trim.CREAM if mine else Color(Trim.MIST,.75))
		if one.has("of") and not mine and not hidden:
			var far := honours.so_far(id)
			var count := "%d/%d" % [far,one.of]
			Trim.say(page,Trim.BOLD,at+Vector2(wide-16.-Trim.wide(Trim.BOLD,count,13),16.),count,13,Trim.GOLD if far else Color(Trim.MIST,.6))

# A round medal with a small picture on it. What you don't have yet is dark.
static func badge(on: CanvasItem, icon: String, at: Vector2, r: float, mine: bool) -> void:
	on.draw_circle(at,r,Trim.GOLD if mine else Color("5a4fa8"),true,-1.,true)
	on.draw_circle(at,r*.80,Color("4a2fa8") if mine else Color("342a78"),true,-1.,true)
	var tint := Color.WHITE if mine else Color(1.,1.,1.,.42)
	var k := r*.50
	match icon:
		"sun": Trim.sun(on,at,k*1.15,Trim.GOLD*tint,Trim.CREAM*tint,10)
		"star": Trim.star(on,at,k*1.25,Trim.PALE*tint)
		"heart": Trim.heart(on,at,k*1.15,Trim.RED*tint)
		"coin": Trim.coin(on,at,k*.95,mine)
		"pill": Trim.capsule(on,at,k*1.35,Color("ff7ac2")*tint)
		"corn":
			for i in 5:
				on.draw_circle(at+Vector2.from_angle(TAU*i/5.-.3)*k*.55,k*.46,Color("fff6de")*tint,true,-1.,true)
			on.draw_circle(at,k*.44,Color("ffd76a")*tint,true,-1.,true)
		"boss":
			for side in [-1.,1.]:
				on.draw_colored_polygon(PackedVector2Array([at+Vector2(side*.16,-.10)*k*1.2,at+Vector2(side*1.,-.78)*k*1.1,at+Vector2(side*.80,.14)*k*1.1]),Color("ff7a6a")*tint)
			on.draw_colored_polygon(PackedVector2Array([at+Vector2(-.85,.36)*k,at+Vector2(-.5,.98)*k,at+Vector2(-.25,.55)*k,at+Vector2(0,1.06)*k,at+Vector2(.25,.55)*k,at+Vector2(.5,.98)*k,at+Vector2(.85,.36)*k]),Color("ff7a6a")*tint)
		_:
			on.draw_string(Trim.BOLD,at+Vector2(-r,k*.75),"?",HORIZONTAL_ALIGNMENT_CENTER,r*2.,int(r*1.25),Color(Trim.MIST,.8))

func _input(event: InputEvent) -> void:
	if page.visible and event is InputEventKey and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo:
			close()

# --- The note ---

func lasts() -> float:
	return SHORT if waiting and waiting[0].begins_with("+") else LONG

func _process(dt: float) -> void:
	if waiting.is_empty():
		return
	if clock > 90.:
		clock = 0.
		if not waiting[0].begins_with("+"):
			made.emit("unlock" if Honours.ALL[waiting[0]].has("hero") else "honour")
	else:
		clock += dt
		if clock >= lasts():
			waiting.pop_front()
			clock = 99.
	note.queue_redraw()

func draw_note() -> void:
	if clock > 90. or waiting.is_empty():
		return
	var id := waiting[0].trim_prefix("+")
	var closer := waiting[0].begins_with("+")
	var one: Dictionary = Honours.ALL[id]
	var frame := get_viewport().get_visible_rect().size
	var hero: Dictionary = Heroes.ALL[one.hero] if one.has("hero") else {}
	var title: String = one.does if closer else one.name
	var line: String = one.does if hero.is_empty() else hero.name+" joins you"
	var hue: Color = hero.hue if hero and not closer else Trim.GOLD
	var count := "%d / %d" % [honours.so_far(id),one.get("of",1)]
	var tall := 22 if closer else 26
	var wide := maxf(Trim.wide(Trim.TITLE,title,tall),260. if closer else Trim.wide(Trim.BOLD,line,17))+118.
	var shown := smoothstep(0.,.35,clock)*(1.-smoothstep(lasts()-.4,lasts(),clock))
	var at := Vector2((frame.x-wide)*.5,lerpf(-84.,22.,shown))
	Trim.panel(note,Rect2(at,Vector2(wide,72.)),24,hue if not closer else Trim.EDGE,Color("2a2168fa"))
	var swell := 1.+(.35*(1.-smoothstep(.30,.62,clock)) if not closer else 0.)
	badge(note,one.icon,at+Vector2(42.,36.),23.*swell,not closer)
	Trim.say(note,Trim.TITLE,at+Vector2(80.,33.),title,tall,Trim.CREAM)
	if closer:
		# How far you are, as a bar that has just grown a little.
		var bar := Rect2(at+Vector2(80.,45.),Vector2(wide-118.-Trim.wide(Trim.BOLD,count,16)-2.,12.))
		note.draw_style_box(Trim.box(Trim.NIGHT,6),bar)
		var much: float = (honours.so_far(id)-1.+smoothstep(.45,1.1,clock))/one.get("of",1)
		note.draw_style_box(Trim.box(Trim.GOLD,6),Rect2(bar.position,Vector2(maxf(12.,bar.size.x*much),12.)))
		Trim.say(note,Trim.BOLD,Vector2(bar.end.x+10.,at.y+57.),count,16,Trim.PALE)
	else:
		Trim.say(note,Trim.BOLD,at+Vector2(80.,57.),line,17,hue.lerp(Color.WHITE,.35))
