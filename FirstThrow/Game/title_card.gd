extends Control
# The name of the place, for a moment, when you arrive. The very first time, the name of the game.
const Trim := preload("res://trim.gd")
const LINES := ["","Trip one","Trip two","Treasure","Cursed","Trip three","Shop","Trip four","Boss"]
const HOLD := 2.5
const OPENING := 3.6
var room := 1
var opening := true
var line := ""
var quiet := false
var age := 9.

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

# A room you have already finished needs no introduction.
func arrive(level: int, known := false, day := 1) -> void:
	room = level
	line = "Day %d" % day if level == 1 and day > 1 else LINES[level]
	quiet = known

# Coming back to a saved run skips the opening and says so instead.
func welcome(words: String) -> void:
	opening = false
	quiet = false
	line = words

func play(t: float) -> void:
	if opening and t >= OPENING:
		opening = false
	var length := OPENING if opening else (2.2 if room == 8 else HOLD)
	age = t
	# The shop has its own sign over the counter.
	visible = t < length and (opening or room != 6 and not quiet)
	if visible:
		modulate.a = smoothstep(.10,.55,t)*(1.-smoothstep(length-.75,length,t))
		queue_redraw()

func covers(area: Rect2) -> bool:
	return visible and Rect2(size.x*.5-300.,30.,600.,190.).intersects(area)

func _draw() -> void:
	var middle := size.x*.5
	var rise := 14.*(1.-smoothstep(0.,1.1,age))
	if opening:
		var words := "The Sun Is Loaded"
		var wide := Trim.wide(Trim.TITLE,words,78)
		var y := size.y*.205+rise
		Trim.sun(self,Vector2(middle,y-92.),25.,Trim.GOLD,Trim.CREAM,16)
		Trim.glow(self,Trim.TITLE,Vector2(middle-wide*.5,y),words,78,Trim.CREAM)
		caps("First Throw",Vector2(middle,y+36.),17,Trim.PALE)
		return
	var hue: Color = Trim.ROOMS[room]
	# Eclipse Hall belongs to its boss.
	var name: String = Trim.ROOM_NAMES[room] if room != 8 or line != "Boss" else "Umbra"
	var wide := Trim.wide(Trim.TITLE,name,58)
	var y := size.y*.225+rise
	caps(line,Vector2(middle,y-56.),16,hue)
	Trim.glow(self,Trim.TITLE,Vector2(middle-wide*.5,y),name,58,Trim.CREAM)
	rule(Vector2(middle,y+26.),104.,hue)

func caps(words: String, at: Vector2, size_px: int, tint: Color) -> void:
	var text := words.to_upper()
	var gap := size_px*.16
	var wide := 0.
	for letter in text:
		wide += Trim.CAPS.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x+gap
	# First the halo of every letter, then the letters, so none is dimmed by its neighbour.
	for ring in [[13,.12],[8,.22],[4,.50],[0,0.]]:
		var x := at.x-(wide-gap)*.5
		for letter in text:
			if ring[0]:
				draw_string_outline(Trim.CAPS,Vector2(x,at.y+1.),letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,ring[0],Color(.02,.05,.10,ring[1]))
			else:
				draw_string(Trim.CAPS,Vector2(x,at.y),letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,tint)
			x += Trim.CAPS.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x+gap

func rule(at: Vector2, reach: float, tint: Color) -> void:
	for side in [-1.,1.]:
		var points := PackedVector2Array([at+Vector2(13.*side,0),at+Vector2(reach*side,0)])
		draw_polyline_colors(points,PackedColorArray([tint,Color(tint,0.)]),1.6,true)
	Trim.star(self,at,7.,tint)
