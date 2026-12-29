extends Control
# What you carry and what is happening to you. Whatever you can use or have to watch gets a line with its key.
# Everything that simply works is a small picture, with a number when you have more than one.
const Trim := preload("res://trim.gd")
const Goods := preload("res://goods.gd")
const Items := preload("res://items.gd")
const Health := preload("res://health.gd")
const Keys := preload("res://keys.gd")
const Pills := preload("res://pills.gd")
const ROW := 51.
const CHIP := 44.
const ACROSS := 6     # small pictures side by side, or more of them when they would run into the map
const MOST := 11      # but never more than so many
const KEYED := [Items.FREEZE,Items.NOVA,Items.KERNEL]
var rows: Array[Dictionary] = []
var chips: Array[Dictionary] = []
var spent := ""
var across := ACROSS
var columns := 1      # of lines with a key. When there are too many of them, they stand side by side
var depth := 1000.     # how far down it may reach

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func refresh(h: Health) -> void:
	rows.clear()
	chips.clear()
	if h.count(Items.FREEZE):
		if h.freeze > 0.:
			row(Items.FREEZE,"Solar Eclipse","Frozen for %d s" % ceili(h.freeze),"",Color("9fe8ff"),h.freeze/3.)
		else:
			power(h,Items.FREEZE,"Freeze for 3 s",KEY_R)
	if h.count(Items.NOVA):
		power(h,Items.NOVA,"Hits everybody",KEY_F if h.count(Items.FREEZE) else KEY_R)
	if h.count(Items.KERNEL):
		var many := h.count(Items.KERNEL)
		row(Items.KERNEL,"Corn Kernel"+("   ×%d" % many if many > 1 else ""),"Throw it, then hit it",Keys.cap(KEY_E))
	if h.active_effect >= 0:
		var feel := h.trip()
		var good := h.good and h.low <= 0. or h.active_effect == 4
		var left := h.low if h.low > 0. else h.trip_seconds
		row(-1-h.active_effect,Pills.short(h.active_effect)+"   %d s" % ceili(left),feel.get("brief",feel.get("line","")),"",Trim.GOOD if good else Trim.BAD,left/(Pills.DOWN if h.low > 0. else Pills.ALL[h.active_effect].seconds))
	if not h.pocket.is_empty():
		var held := h.active_effect >= 0
		var next: int = h.pocket[0]
		var same := h.pocket.count(next)
		row(-1-next,Pills.short(next)+("   ×%d" % same if same > 1 else ""),"In your pocket" if held else Pills.ALL[next].feel,"" if held else Keys.cap(KEY_Q))
	for item in h.bag:
		if item not in KEYED:
			chips.append({"icon":item,"many":h.count(item),"used":item == Items.UMBRELLA and h.stopped >= h.count(item)})
	# Pills wait behind the next one.
	for pill in Pills.ALL.size():
		if h.pocket.has(pill) and pill != h.pocket[0]:
			chips.append({"icon":-1-pill,"many":h.pocket.count(pill),"used":false})
	visible = not rows.is_empty() or not chips.is_empty()
	var said := PackedStringArray()
	for r in rows:
		said.append("%s, %s" % [r.name,r.note])
	for c in chips:
		said.append("%s, %d" % [Items.ALL[c.icon].name if c.icon > 0 else Pills.short(-1-c.icon),c.many])
	accessibility_name = ". ".join(said)
	for few in [1,2]:
		columns = few
		across = ACROSS
		while across < mini(chips.size(),MOST) and lines()+ceilf(chips.size()/float(across))*CHIP > depth:
			across += 1
		if rows.size() < 2 or lines()+ceilf(chips.size()/float(across))*CHIP <= depth:
			break
	var state := str(rows)+str(chips)+str(across)+str(columns)
	if state != spent:
		spent = state
		size = Vector2(maxf(columns*(breadth()+6.)-6.,mini(chips.size(),across)*CHIP-4.),lines()+ceilf(chips.size()/float(across))*CHIP)
		queue_redraw()

# How high the lines with a key are all together, and how wide one of them is.
func lines() -> float:
	return ceilf(rows.size()/float(columns))*ROW

func breadth() -> float:
	var width := 0.
	for r in rows:
		width = maxf(width,62.+maxf(Trim.wide(Trim.BOLD,r.name,17),Trim.wide(Trim.TEXT,r.note,15))+(16. if r.key.is_empty() else 50.))
	return width

func power(h: Health, item: int, note: String, key: Key) -> void:
	var left := h.charges(item)
	if h.count(item) > 1:
		note += "   ×%d" % left
	row(item,Items.ALL[item].name,note if left > 0 else "Back tomorrow",Keys.cap(key) if left > 0 else "",Trim.MIST,-1.,left <= 0)

# `icon` is an item, 0 for a goal, or below zero for a pill.
func row(icon: int, name: String, note: String, key := "", tint := Trim.MIST, fill := -1., used := false) -> void:
	rows.append({"icon":icon,"name":name,"note":note,"key":key,"tint":tint,"fill":fill,"used":used})

func _draw() -> void:
	var width := breadth()
	for i in rows.size():
		var r := rows[i]
		var y := 0.
		draw_set_transform(Vector2((i%columns)*(width+6.),floorf(i/float(columns))*ROW))
		var fade := .55 if r.used else 1.
		Trim.panel(self,Rect2(0,y,width,ROW-7.),14)
		var at := Vector2(26,y+22.)
		Trim.medal(self,at,15.,Color(Trim.GOLD,.35) if r.fill >= 0. or r.used else Trim.GOLD)
		if r.fill >= 0.:
			draw_arc(at,15.,-PI*.5,-PI*.5+TAU*clampf(r.fill,.001,1.),48,r.tint,2.6,true)
		draw_icon(r.icon,at,26.)
		if r.used:
			draw_circle(at,14.,Color(Trim.NIGHT,.62),true,-1.,true)
		Trim.say(self,Trim.BOLD,Vector2(52,y+19.5),r.name,17,Color(Trim.CREAM,fade))
		Trim.say(self,Trim.TEXT,Vector2(52,y+36.5),r.note,15,Color(r.tint,fade))
		if not r.key.is_empty():
			Trim.key(self,Vector2(width-38.,y+9.),r.key,25.)
	draw_set_transform(Vector2.ZERO)
	for i in chips.size():
		var c := chips[i]
		var at := Vector2((i%across)*CHIP,lines()+floorf(i/float(across))*CHIP)
		Trim.panel(self,Rect2(at,Vector2.ONE*(CHIP-5.)),13)
		draw_icon(c.icon,at+Vector2.ONE*(CHIP-5.)*.5,32.)
		if c.used:
			# Folded up until the next room.
			draw_style_box(Trim.box(Color(Trim.NIGHT,.62),13),Rect2(at,Vector2.ONE*(CHIP-5.)))
		if c.many > 1:
			badge(self,at+Vector2(CHIP-5.,CHIP-5.),c.many)

# How many you have, on a gold button at the corner that ends at `corner`.
static func badge(on: CanvasItem, corner: Vector2, many: int) -> void:
	var words := "×%d" % many
	var wide := Trim.wide(Trim.BOLD,words,13)+8.
	var spot := Rect2(corner-Vector2(wide-3.,15.),Vector2(wide,18.))
	on.draw_style_box(Trim.box(Trim.NIGHT,9),spot.grow(2.))
	on.draw_style_box(Trim.box(Trim.GOLD,8),spot)
	Trim.say(on,Trim.BOLD,spot.position+Vector2(4.,13.5),words,13,Trim.NIGHT)

func draw_icon(icon: int, at: Vector2, side: float) -> void:
	if icon > 0:
		draw_texture_rect(Goods.picture(icon),Rect2(at-Vector2.ONE*side*.5,Vector2.ONE*side),false)
	elif icon == 0:
		Trim.star(self,at,9.5,Trim.PALE)
	else:
		pill_icon(self,-1-icon,at,side)

# A capsule in its colour, or the pressed one with its stamp. Below zero is the mystery.
static func pill_icon(on: CanvasItem, pill: int, at: Vector2, side: float) -> void:
	if pill >= Pills.MDMA:
		on.draw_texture_rect(Goods.stamp(pill),Rect2(at-Vector2.ONE*side*.54,Vector2.ONE*side*1.08),false)
	else:
		Trim.capsule(on,at,side*.40,Goods.cap(pill))
