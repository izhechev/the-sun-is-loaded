extends Control
# Coins and experience, just under your hearts.
const Trim := preload("res://trim.gd")
var coins := 0
var xp := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func refresh(new_coins: int, new_xp: int) -> void:
	coins = new_coins
	xp = new_xp
	accessibility_name = "%d coins, %d experience" % [coins,xp]
	size = Vector2(88.+Trim.wide(Trim.BOLD,str(coins),19)+Trim.wide(Trim.BOLD,str(xp),19)+30.,36.)
	queue_redraw()

func _draw() -> void:
	Trim.panel(self,Rect2(Vector2.ZERO,size),18)
	Trim.coin(self,Vector2(22,18),9.5)
	Trim.say(self,Trim.BOLD,Vector2(39,24.5),str(coins),19,Trim.CREAM)
	var x := 39.+Trim.wide(Trim.BOLD,str(coins),19)+13.
	draw_line(Vector2(x,10),Vector2(x,26),Color(Trim.GOLD,.35),1.)
	Trim.star(self,Vector2(x+18.,18),9.5,Color("9fe4ff"))
	Trim.say(self,Trim.BOLD,Vector2(x+34.,24.5),str(xp),19,Trim.CREAM)
	Trim.say(self,Trim.CAPS,Vector2(x+38.+Trim.wide(Trim.BOLD,str(xp),19),23.5),"XP",12,Trim.MIST)
