extends Control
# What every hit costs, for a moment, right where it lands.
const Trim := preload("res://trim.gd")
const LASTS := .95
const TOGETHER := .10     # hits on the same one so soon after each other count as one
const OUT := Color("fff0b0")
const BACK := Color("a8ffe4")
const BIG := Color("ffb84a")
var marks: Array[Dictionary] = []
var turn := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func pop(at: Vector3, hurt: int, tint := OUT, much := 1., seat := -1) -> void:
	# A handful of popcorn is one number, not eight on top of each other.
	for mark in marks:
		if seat >= 0 and mark.seat == seat and mark.fresh < TOGETHER and mark.tint == tint:
			mark.sum += hurt
			mark.much += much
			mark.words = str(mark.sum)
			mark.size = int(42.*clampf(.45+.55*mark.much,.75,1.7))
			mark.fresh = 0.
			mark.age = minf(mark.age,.12)
			return
	turn += 1
	marks.append({"at":at,"words":str(hurt),"sum":hurt,"much":much,"seat":seat,"fresh":0.,"age":0.,"tint":tint,"size":int(42.*clampf(much,.75,1.7)),"side":[0.,-1.,1.,-.5,.5][turn%5]})
	if marks.size() > 40:
		marks.pop_front()

func clear() -> void:
	marks.clear()
	queue_redraw()

func advance(dt: float, camera: Camera3D) -> void:
	if marks.is_empty():
		return
	for mark in marks:
		mark.age += dt
		mark.fresh += dt
		mark.hidden = camera.is_position_behind(mark.at)
		if not mark.hidden:
			mark.spot = camera.unproject_position(mark.at)
	marks = marks.filter(func(mark: Dictionary) -> bool: return mark.age < LASTS)
	queue_redraw()

func _draw() -> void:
	for mark in marks:
		if mark.get("hidden",true):
			continue
		var t: float = mark.age/LASTS
		var swell := 1.+.55*(1.-smoothstep(0.,.14,t))
		var wide := Trim.wide(Trim.TITLE,mark.words,mark.size)
		var at: Vector2 = mark.spot+Vector2(mark.side*34.*smoothstep(0.,.5,t),-30.-74.*(1.-pow(1.-t,2.)))
		draw_set_transform(at,0.,Vector2.ONE*swell)
		Trim.glow(self,Trim.TITLE,Vector2(-wide*.5,mark.size*.35),mark.words,mark.size,Color(mark.tint,1.-smoothstep(.62,1.,t)))
	draw_set_transform(Vector2.ZERO)
