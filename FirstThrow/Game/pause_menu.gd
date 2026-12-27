extends CanvasLayer
# Everything stops, the room goes soft behind glass, and the controls are there if you forgot them.
const Trim := preload("res://trim.gd")
const CONTROLS := [[["W","A","S","D"],"Move"],[["Space"],"Jump"],[["Mouse"],"Aim and throw"],[["R"],"Use your power"],[["Q"],"Take a capsule"],[["Esc"],"Pause"]]
var sight: Control
var exit := Button.new()
var card := Control.new()

func _init(reticle: Control) -> void:
	sight = reticle
	name = "PauseMenu"
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	hide()

func _ready() -> void:
	var veil := ColorRect.new()
	var soft := ShaderMaterial.new()
	soft.shader = preload("res://frost.gdshader")
	veil.material = soft
	add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	veil.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.custom_minimum_size = Vector2(452,524)
	center.add_child(card)
	card.draw.connect(draw_card)
	var resume := button("Resume",Rect2(76,206,300,62),true)
	resume.pressed.connect(set_paused.bind(false))
	exit = button("Save & Exit",Rect2(76,280,300,48),false)
	exit.pressed.connect(save_and_exit)
	exit.pressed.connect(func() -> void: get_parent().foley.play("press"))
	for item in [resume,exit]:
		item.mouse_entered.connect(func() -> void: if not item.disabled: get_parent().foley.play("hover"))

func button(words: String, place: Rect2, bright: bool) -> Button:
	var item := Button.new()
	item.text = words
	item.focus_mode = Control.FOCUS_NONE
	item.add_theme_font_override("font",Trim.BOLD)
	item.add_theme_font_size_override("font_size",21 if bright else 19)
	for state in ["normal","hover","pressed","disabled"]:
		var style: StyleBoxFlat
		if bright:
			style = Trim.box({"normal":Color("f3c063"),"hover":Color("ffdc93"),"pressed":Color("d9a146"),"disabled":Color("8d8268")}[state],16,Color("fff0c4"),1)
			style.shadow_color = Color(.95,.66,.20,.26 if state == "hover" else .12)
			style.shadow_size = 14
		else:
			style = Trim.box({"normal":Color("14303fcc"),"hover":Color("24506299"),"pressed":Color("0d2230"),"disabled":Color("14202c")}[state],15,Color(Trim.GOLD,.85 if state == "hover" else .42),1)
		item.add_theme_stylebox_override(state,style)
	for tone in ["font_color","font_hover_color","font_pressed_color"]:
		item.add_theme_color_override(tone,Color("2a1c08") if bright else Trim.CREAM)
	item.add_theme_color_override("font_disabled_color",Trim.MIST)
	card.add_child(item)
	item.position = place.position
	item.size = place.size
	return item

func draw_card() -> void:
	var game := get_parent()
	var wide := card.size.x
	Trim.panel(card,Rect2(Vector2.ZERO,card.size),28,Trim.GOLD,Color("0a1a2bf2"))
	# A sun rises over the edge of the card.
	for i in 5:
		card.draw_circle(Vector2(wide*.5,8),34.+i*9.,Color(1.,.72,.28,.055),true,-1.,true)
	Trim.sun(card,Vector2(wide*.5,8),33.,Trim.GOLD,Trim.CREAM,16)
	card.draw_string(Trim.TITLE,Vector2(0,106),"Paused",HORIZONTAL_ALIGNMENT_CENTER,wide,54,Trim.CREAM)
	var h = game.health
	var hue: Color = Trim.ROOMS[h.level]
	card.draw_string(Trim.NAME,Vector2(0,139),Trim.ROOM_NAMES[h.level],HORIZONTAL_ALIGNMENT_CENTER,wide,20,hue.lerp(Color.WHITE,.3))
	var middle := wide*.5
	Trim.coin(card,Vector2(middle-56.,168),8.)
	Trim.say(card,Trim.BOLD,Vector2(middle-42.,174),str(h.coins),17,Trim.CREAM)
	Trim.star(card,Vector2(middle+18.,168),8.,Color("9fe4ff"))
	Trim.say(card,Trim.BOLD,Vector2(middle+32.,174),"%d XP" % h.xp,17,Trim.CREAM)
	card.draw_line(Vector2(40,350),Vector2(wide-40,350),Color(Trim.GOLD,.28),1.)
	for i in CONTROLS.size():
		var x := 36.+(i%2)*214.
		var y := 371.+floorf(i/2.)*44.
		for cap in CONTROLS[i][0]:
			x += Trim.key(card,Vector2(x,y),cap,25.)+4.
		Trim.say(card,Trim.TEXT,Vector2(x+6.,y+18.),CONTROLS[i][1],16,Trim.MIST)

func save_and_exit() -> void:
	var game := get_parent()
	if not visible or WindowExit.closing:
		return
	if game.checkpoint.save(game):
		WindowExit.request_close()
	else:
		exit.text = "Save failed · Retry"

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo and not WindowExit.closing:
			set_paused(not get_tree().paused)

func set_paused(value: bool) -> void:
	get_tree().paused = value
	visible = value
	get_parent().foley.play("pause" if value else "resume")
	if value:
		exit.disabled = get_parent().health.player <= 0
		exit.text = "Run ended" if exit.disabled else "Save & Exit"
		card.queue_redraw()
		sight.leave()
	else:
		sight.capture()

func _exit_tree() -> void:
	if visible:
		get_tree().paused = false
