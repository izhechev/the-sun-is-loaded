extends Control
# Coins, experience and how hard you hit, just under your hearts. When your sun is stronger on its way back, that number has the colour of its way back.
const Trim := preload("res://trim.gd")
const BACK := Color("8affdc")
var coins := 0
var xp := 0
var out := 0
var back := 0
var unit := "DMG"
var glow := 0.       # it has just changed
var better := true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func refresh(new_coins: int, new_xp: int, new_out := 3, new_back := 3, words := "DMG") -> void:
	if out and new_out+new_back != out+back:
		glow = 1.
		better = new_out+new_back > out+back
	coins = new_coins
	xp = new_xp
	out = new_out
	back = new_back
	unit = words
	accessibility_name = "%d coins, %d experience, %s damage" % [coins,xp,str(out) if back == out else "%d and on the way back %d" % [out,back]]
	size = Vector2(lay(false),36.)
	queue_redraw()

func _process(dt: float) -> void:
	if glow > 0.:
		glow = maxf(0.,glow-dt*.8)
		queue_redraw()

func _draw() -> void:
	Trim.panel(self,Rect2(Vector2.ZERO,size),18)
	lay(true)

# Draws it from left to right, or only measures how long it gets.
func lay(ink: bool) -> float:
	var x := 22.
	if ink:
		Trim.coin(self,Vector2(x,18),9.5)
	x = word(ink,x+17.,str(coins),19,Trim.CREAM)
	x = dot(ink,x)
	if ink:
		Trim.star(self,Vector2(x,18),9.5,Color("9fe4ff"))
	x = word(ink,x+16.,str(xp),19,Trim.CREAM)
	x = word(ink,x+5.,"XP",12,Trim.MIST,Trim.CAPS)
	x = dot(ink,x)
	var hot := Trim.GOOD if better else Trim.BAD
	if ink:
		Trim.sun(self,Vector2(x,18),11.+4.*glow)
	x = word(ink,x+16.,str(out),19,Trim.CREAM.lerp(hot,glow))
	if back != out:
		x = word(ink,x+5.,"/",17,Trim.MIST)
		x = word(ink,x+5.,str(back),19,BACK.lerp(hot,glow))
	return word(ink,x+5.,unit,12,Trim.MIST,Trim.CAPS)+15.

func word(ink: bool, x: float, words: String, tall: int, tint: Color, font: Font = Trim.BOLD) -> float:
	if ink:
		Trim.say(self,font,Vector2(x,24.5 if tall > 12 else 23.5),words,tall,tint)
	return x+Trim.wide(font,words,tall)

func dot(ink: bool, x: float) -> float:
	if ink:
		draw_circle(Vector2(x+13.,18),2.,Trim.EDGE,true,-1.,true)
	return x+30.
