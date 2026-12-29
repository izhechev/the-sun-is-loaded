extends Control
# The name of the place, for a moment, when you arrive. The very first time, the name of the game.
const Trim := preload("res://trim.gd")
const Places := preload("res://places.gd")
const HOLD := 2.5
const OPENING := 3.6
const BOSSES := {8:"Umbra",18:"Kukurigu"}   # the last room belongs to whoever waits there
var room := 1
var opening := true
var line := ""
var danger := ""     # what to watch out for, if the room has a trap
var quiet := false
var age := 9.

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

# A room you have already finished needs no introduction.
func arrive(place: int, words: String, known := false, trap := "") -> void:
	room = place
	line = words
	danger = trap
	quiet = known

# Coming back to a saved run skips the opening and says so instead.
func welcome(words: String) -> void:
	opening = false
	quiet = false
	line = words

func play(t: float) -> void:
	if opening and t >= OPENING:
		opening = false
	var length := OPENING if opening else (2.2 if BOSSES.has(room) else HOLD)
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
		# As big as it can be between your hearts and theirs.
		var big := mini(78,int(78.*(size.x-660.)/Trim.wide(Trim.TITLE,words,78)))
		var wide := Trim.wide(Trim.TITLE,words,big)
		var y := size.y*.205+rise
		Trim.sun(self,Vector2(middle,y-92.),25.,Trim.GOLD,Trim.CREAM,16)
		Trim.glow(self,Trim.TITLE,Vector2(middle-wide*.5,y),words,big,Trim.CREAM)
		caps("First Throw",Vector2(middle,y+36.),17,Trim.PALE)
		return
	var hue: Color = Places.ALL[room].ink
	var name: String = BOSSES[room] if BOSSES.has(room) and line == "Boss" else Places.ALL[room].name
	var wide := Trim.wide(Trim.TITLE,name,58)
	var y := size.y*.225+rise
	caps(line,Vector2(middle,y-56.),16,hue)
	Trim.glow(self,Trim.TITLE,Vector2(middle-wide*.5,y),name,58,Trim.CREAM)
	rule(Vector2(middle,y+26.),104.,hue)
	if danger:
		# On red, like every warning, and last to appear, so it is what you remember.
		var show := smoothstep(.45,.80,age)
		var half := caps_width(danger,15)*.5
		var at := Vector2(middle,y+72.)
		draw_set_transform(at,0.,Vector2.ONE*lerpf(1.25,1.,show))
		Trim.panel(self,Rect2(-half-44.,-17.,half*2.+88.,34.),15,Color(1.,.78,.31,show),Color(.43,.10,.13,.95*show))
		caps(danger,Vector2(0,5.5),15,Color(1.,.90,.72,show))
		for side in [-1.,1.]:
			for k in 2:
				fang(Vector2(side*(half+15.+11.*k),0.),Color(1.,.78,.31,show*(1.-.45*k)))
		draw_set_transform(Vector2.ZERO)

# A small thorn.
func fang(at: Vector2, tint: Color) -> void:
	draw_colored_polygon(PackedVector2Array([at+Vector2(-4.2,-5.5),at+Vector2(4.2,-5.5),at+Vector2(0,7.)]),tint)

func caps_width(words: String, size_px: int) -> float:
	var wide := -size_px*.16
	for letter in words.to_upper():
		wide += Trim.CAPS.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x+size_px*.16
	return wide

func caps(words: String, at: Vector2, size_px: int, tint: Color) -> void:
	var text := words.to_upper()
	var gap := size_px*.16
	var wide := caps_width(words,size_px)
	# First the outline of every letter, then the letters, so none is covered by its neighbour.
	for ring in [8,0]:
		var x := at.x-wide*.5
		for letter in text:
			if ring:
				draw_string_outline(Trim.CAPS,Vector2(x,at.y+1.),letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,ring,Color(Trim.NIGHT,tint.a))
			else:
				draw_string(Trim.CAPS,Vector2(x,at.y),letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,tint)
			x += Trim.CAPS.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x+gap

func rule(at: Vector2, reach: float, tint: Color) -> void:
	for side in [-1.,1.]:
		var points := PackedVector2Array([at+Vector2(13.*side,0),at+Vector2(reach*side,0)])
		draw_polyline_colors(points,PackedColorArray([tint,Color(tint,0.)]),1.6,true)
	Trim.star(self,at,7.,tint)
