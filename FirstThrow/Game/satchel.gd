extends Control
# What you carry and what is happening to you: one line each, with the key that uses it.
const Trim := preload("res://trim.gd")
const Goods := preload("res://goods.gd")
const Health := preload("res://health.gd")
const ROW := 51.
var rows: Array[Dictionary] = []
var spent := ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func refresh(h: Health) -> void:
	rows.clear()
	match h.power:
		Health.Power.TRIPLE:
			row("triple","Triple Sun","Always on")
		Health.Power.ECLIPSE:
			if h.freeze > 0.:
				row("eclipse","Solar Eclipse","Frozen for %d s" % ceili(h.freeze),"",Color("9fe8ff"),h.freeze/3.)
			else:
				row("eclipse","Solar Eclipse","Used" if h.spent else "Freeze for 3 s","" if h.spent else "R",Trim.MIST,-1.,h.spent)
		Health.Power.NOVA:
			row("nova","Supernova","Used" if h.spent else "2 damage to all","" if h.spent else "R",Trim.MIST,-1.,h.spent)
	if h.bonus == Health.FLARE:
		row("flare","Twinflare","2 damage on return")
	if h.bonus == Health.SHIELD:
		row("shield","Shield","Blocks one hit")
	if h.active_effect >= 0:
		var seconds := ceili(h.trip_seconds)
		var time := "%d:%02d" % [floori(seconds/60.),seconds%60] if seconds else "Overtime"
		row("pill%d" % (h.active_effect+1),Health.NAMES[h.active_effect]+"   "+time,"Good trip   +35%" if h.good else "Bad trip   −30%","",Trim.GOOD if h.good else Trim.BAD,h.trip_seconds/Health.DURATION)
		if h.finish_pending:
			row("goal","Hold on","Survive %d s to win" % ceili(Health.MIN_COMBAT-h.combat_time),"",Trim.PALE)
		elif not h.clear_met:
			var fought := h.combat_time >= Health.MIN_COMBAT
			row("goal","Win this fight" if fought else "Fight, then win","It wears off after" if fought else "%d of 5 s" % floori(h.combat_time),"",Trim.PALE,1. if fought else h.combat_time/Health.MIN_COMBAT)
	if h.pocket >= 0:
		var held := h.active_effect >= 0 or h.all_clear()
		row("pill%d" % (h.pocket+1),Health.NAMES[h.pocket],"In your pocket" if held else Health.FEEL[h.pocket],"" if held else "Q")
	visible = not rows.is_empty()
	var said := PackedStringArray()
	for r in rows:
		said.append("%s, %s" % [r.name,r.note])
	accessibility_name = ". ".join(said)
	var state := str(rows)
	if state != spent:
		spent = state
		var width := 0.
		for r in rows:
			width = maxf(width,62.+maxf(Trim.wide(Trim.BOLD,r.name,17),Trim.wide(Trim.TEXT,r.note,15))+(16. if r.key.is_empty() else 50.))
		size = Vector2(width,rows.size()*ROW)
		queue_redraw()

func row(icon: String, name: String, note: String, key := "", tint := Trim.MIST, fill := -1., used := false) -> void:
	rows.append({"icon":icon,"name":name,"note":note,"key":key,"tint":tint,"fill":fill,"used":used})

func _draw() -> void:
	var width := size.x
	for i in rows.size():
		var r := rows[i]
		var y := i*ROW
		var fade := .55 if r.used else 1.
		Trim.panel(self,Rect2(0,y,width,ROW-7.),14)
		var at := Vector2(26,y+22.)
		Trim.medal(self,at,15.,Color(Trim.GOLD,.35) if r.fill >= 0. or r.used else Trim.GOLD)
		if r.fill >= 0.:
			draw_arc(at,15.,-PI*.5,-PI*.5+TAU*clampf(r.fill,.001,1.),48,r.tint,2.6,true)
		draw_icon(r.icon,at)
		if r.used:
			draw_circle(at,14.,Color(Trim.NIGHT,.62),true,-1.,true)
		Trim.say(self,Trim.BOLD,Vector2(52,y+19.5),r.name,17,Color(Trim.CREAM,fade))
		Trim.say(self,Trim.TEXT,Vector2(52,y+36.5),r.note,15,Color(r.tint,fade))
		if not r.key.is_empty():
			Trim.key(self,Vector2(width-38.,y+9.),r.key,25.)

func draw_icon(icon: String, at: Vector2) -> void:
	match icon:
		"triple": Trim.triple(self,at,11.)
		"eclipse": Trim.eclipse(self,at,10.5)
		"nova": Trim.nova(self,at,11.5)
		"flare": Trim.flare(self,at,11.)
		"shield": Trim.shield(self,at,10.)
		"goal": Trim.star(self,at,9.5,Trim.PALE)
		_: Trim.capsule(self,at,10.5,Goods.CAPS[int(icon.trim_prefix("pill"))])
