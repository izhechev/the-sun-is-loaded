extends CanvasLayer
# Everything stops, the room goes soft behind glass, and the controls are there if you forgot them.
# Here you also find the seed of this run. Type another one, or let the game pick, and you start over on a new floor.
const Trim := preload("res://trim.gd")
const Places := preload("res://places.gd")
const Seed := preload("res://seed.gd")
const Goods := preload("res://goods.gd")
const Items := preload("res://items.gd")
const Heroes := preload("res://heroes.gd")
const Satchel := preload("res://satchel.gd")
const Keys := preload("res://keys.gd")
const Licenses := preload("res://licenses.gd")
const ABOUT := "The same seed always builds the same rooms"
const OWN := "A seed you type is just for fun, without achievements"
const FUN := "This run is just for fun, without achievements"
const CONTROLS := [[[KEY_W,KEY_A,KEY_S,KEY_D],"Move"],[["Space"],"Jump"],[["Mouse"],"Aim and throw"],[[KEY_E],"Throw a kernel"],[[KEY_R,KEY_F],"Use a power"],[[KEY_Q],"Take a pill"],[["Esc"],"Pause"]]
var sight: Control
var exit := Button.new()
var letters := LineEdit.new()
var advice := ABOUT
var both := HBoxContainer.new()
var card := Control.new()
var bag := Control.new()   # everything you carry, next to the card
var over := -1             # which of them the mouse is on
var papers := Control.new()   # the licenses, in place of both
var small_print := RichTextLabel.new()
# Only in a browser: whether the page is still waiting for your first click, whether the game holds the mouse, and when it lost it.
var waiting := false
var holding := false
var let_go := -1000
var here := func() -> bool: return get_window().has_focus()

func _init(reticle: Control) -> void:
	sight = reticle
	name = "PauseMenu"
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	hide()

func _ready() -> void:
	waiting = OS.has_feature("web")
	set_process(waiting)
	if not waiting:
		get_window().focus_exited.connect(look_away)
	get_tree().paused = waiting
	var veil := ColorRect.new()
	var soft := ShaderMaterial.new()
	soft.shader = preload("res://frost.gdshader")
	veil.material = soft
	add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	veil.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	both.add_theme_constant_override("separation",22)
	center.add_child(both)
	card.custom_minimum_size = Vector2(452,690)
	both.add_child(card)
	card.draw.connect(draw_card)
	both.add_child(bag)
	bag.draw.connect(draw_bag)
	bag.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouse:
			point_at(event.position))
	bag.mouse_exited.connect(point_at.bind(Vector2(-1,-1)))
	bag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var resume := button("Resume",Rect2(76,200,300,60),true)
	resume.name = "Resume"
	resume.pressed.connect(set_paused.bind(false))
	exit = button("Save & Exit",Rect2(76,271,300,46),false)
	exit.pressed.connect(save_and_exit)
	exit.pressed.connect(func() -> void: get_parent().foley.play("press"))
	var deeds := button("Achievements",Rect2(76,325,300,46),false)
	deeds.name = "Achievements"
	deeds.pressed.connect(func() -> void: get_parent().laurels.open())
	var again := button("New run",Rect2(242,412,134,46),false)
	again.name = "NewRun"
	# Untouched letters are the ones you are playing now, and then the button picks others.
	again.pressed.connect(func() -> void: begin("" if Seed.tidy(letters.text) == get_parent().health.seed_text else letters.text))
	letters.name = "Seed"
	letters.max_length = Seed.LENGTH+1
	letters.alignment = HORIZONTAL_ALIGNMENT_CENTER
	letters.context_menu_enabled = false
	letters.select_all_on_focus = true
	letters.placeholder_text = "Seed"
	letters.accessibility_name = "Seed"
	letters.add_theme_font_override("font",Trim.BOLD)
	letters.add_theme_font_size_override("font_size",19)
	letters.add_theme_color_override("font_color",Trim.PALE)
	letters.add_theme_color_override("caret_color",Trim.GOLD)
	letters.add_theme_color_override("selection_color",Color(Trim.GOLD,.30))
	letters.add_theme_stylebox_override("normal",Trim.box(Color("1d1747"),16,Color(Trim.EDGE,.60),3))
	letters.add_theme_stylebox_override("focus",Trim.box(Color.TRANSPARENT,15,Trim.GOLD,3))
	card.add_child(letters)
	letters.position = Vector2(76,412)
	letters.size = Vector2(156,46)
	letters.text_submitted.connect(begin)
	letters.text_changed.connect(func(_words: String) -> void: tell(OWN))
	var credit := LinkButton.new()
	credit.name = "Licenses"
	credit.text = "Licenses"
	credit.focus_mode = Control.FOCUS_NONE
	credit.add_theme_font_override("font",Trim.TEXT)
	credit.add_theme_font_size_override("font_size",15)
	credit.add_theme_color_override("font_color",Trim.MIST)
	for tone in ["font_hover_color","font_pressed_color","font_hover_pressed_color"]:
		credit.add_theme_color_override(tone,Trim.CREAM)
	card.add_child(credit)
	credit.size = credit.get_combined_minimum_size()
	credit.position = Vector2((card.custom_minimum_size.x-credit.size.x)*.5,649)
	credit.pressed.connect(read_licenses.bind(true))
	credit.pressed.connect(func() -> void: get_parent().foley.play("press"))
	set_licenses(center)
	for item in [resume,exit,deeds,again,credit,papers.get_node("Back")]:
		item.mouse_entered.connect(func() -> void: if not item.disabled: get_parent().foley.play("hover"))

func button(words: String, place: Rect2, bright: bool, on := card) -> Button:
	var item := Button.new()
	item.text = words
	item.focus_mode = Control.FOCUS_NONE
	item.add_theme_font_override("font",Trim.BOLD)
	item.add_theme_font_size_override("font_size",21 if bright else 19)
	for state in ["normal","hover","pressed","disabled"]:
		var style: StyleBoxFlat
		if bright:
			style = Trim.box({"normal":Color("ffc233"),"hover":Color("ffdc7a"),"pressed":Color("e8a21c"),"disabled":Color("8d84b8")}[state],18,Color("fff0c4"),3)
			style.shadow_color = Color(.95,.66,.20,.26 if state == "hover" else .12)
			style.shadow_size = 14
		else:
			style = Trim.box({"normal":Color("4538a0"),"hover":Color("5a4bc4"),"pressed":Color("2a2170"),"disabled":Color("2a2260")}[state],18,Trim.CREAM if state == "hover" else Trim.EDGE,3)
		item.add_theme_stylebox_override(state,style)
	for tone in ["font_color","font_hover_color","font_pressed_color"]:
		item.add_theme_color_override(tone,Color("2a1c08") if bright else Trim.CREAM)
	item.add_theme_color_override("font_disabled_color",Trim.MIST)
	on.add_child(item)
	item.position = place.position
	item.size = place.size
	return item

func draw_card() -> void:
	var game := get_parent()
	var wide := card.size.x
	Trim.panel(card,Rect2(Vector2.ZERO,card.size),30,Trim.EDGE,Color("2a2168f7"))
	# A sun rises over the edge of the card.
	for i in 5:
		card.draw_circle(Vector2(wide*.5,8),34.+i*9.,Color(1.,.72,.28,.055),true,-1.,true)
	Trim.sun(card,Vector2(wide*.5,8),33.,Trim.GOLD,Trim.CREAM,16)
	card.draw_string(Trim.TITLE,Vector2(0,106),"Paused",HORIZONTAL_ALIGNMENT_CENTER,wide,54,Trim.CREAM)
	var h = game.health
	var here: Dictionary = Places.ALL[h.place()]
	card.draw_string(Trim.NAME,Vector2(0,139),here.name,HORIZONTAL_ALIGNMENT_CENTER,wide,20,here.ink.lerp(Color.WHITE,.3))
	# Coins, experience, and how hard you hit on the way out and back.
	var harm := Heroes.harm(h.who,h.damage(false),h.damage(true))
	var facts := [str(h.coins),"%d XP" % h.xp," / ".join(harm.map(str) if harm[0] != harm[-1] else [str(harm[0])])+(" × 8" if h.who == Heroes.POPPY else "")+" damage"]
	var spaces := facts.map(func(fact: String) -> float: return 26.+Trim.wide(Trim.BOLD,fact,17))
	var x_: float = (wide-spaces[0]-spaces[1]-spaces[2]-44.)*.5
	for i in 3:
		var at := Vector2(x_+8.,168)
		if i == 0:
			Trim.coin(card,at,8.)
		elif i == 1:
			Trim.star(card,at,8.,Color("9fe4ff"))
		else:
			Trim.sun(card,at,9.5)
		Trim.say(card,Trim.BOLD,Vector2(x_+22.,174),facts[i],17,Trim.CREAM)
		x_ += spaces[i]+22.
	for y in [393,496]:
		card.draw_line(Vector2(40,y),Vector2(wide-40,y),Color(Trim.GOLD,.28),1.)
	card.draw_string(Trim.TEXT,Vector2(0,480),advice,HORIZONTAL_ALIGNMENT_CENTER,wide,15,Trim.MIST if advice in [ABOUT,OWN,FUN] else Trim.BAD)
	for i in CONTROLS.size():
		var x := 36.+(i%2)*214.
		var y := 509.+floorf(i/2.)*35.
		for cap in CONTROLS[i][0]:
			x += Trim.key(card,Vector2(x,y),cap if cap is String else Keys.cap(cap),25.)+4.
		Trim.say(card,Trim.TEXT,Vector2(x+6.,y+18.),CONTROLS[i][1],16,Trim.MIST)

func set_licenses(center: Control) -> void:
	papers.name = "Papers"
	papers.custom_minimum_size = Vector2(820,650)
	center.add_child(papers)
	papers.hide()
	papers.draw.connect(func() -> void:
		Trim.panel(papers,Rect2(Vector2.ZERO,papers.size),30,Trim.EDGE,Color("2a2168f7"))
		papers.draw_style_box(Trim.box(Color("1d1747"),18,Color(Trim.EDGE,.60),3),Rect2(36,120,748,446))
		papers.draw_string(Trim.TITLE,Vector2(0,66),"Licenses",HORIZONTAL_ALIGNMENT_CENTER,papers.size.x,42,Trim.CREAM)
		papers.draw_string(Trim.TEXT,Vector2(0,98),Licenses.MADE_OF,HORIZONTAL_ALIGNMENT_CENTER,papers.size.x,16,Trim.MIST))
	papers.add_child(small_print)
	small_print.position = Vector2(60,136)
	small_print.size = Vector2(710,414)
	small_print.focus_mode = Control.FOCUS_ALL
	small_print.accessibility_name = "Licenses"
	small_print.add_theme_font_override("normal_font",Trim.TEXT)
	small_print.add_theme_font_size_override("normal_font_size",15)
	small_print.add_theme_color_override("default_color",Trim.MIST)
	small_print.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	small_print.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
	var slider := small_print.get_v_scroll_bar()
	var tones := {"scroll":Color(Trim.EDGE,.18),"scroll_focus":Color(Trim.EDGE,.18),"grabber":Trim.EDGE,"grabber_highlight":Trim.CREAM,"grabber_pressed":Trim.GOLD}
	for part in tones:
		var style := Trim.box(tones[part],6)
		style.set_content_margin_all(6)
		slider.add_theme_stylebox_override(part,style)
	var back := button("Back",Rect2(310,584,200,46),false,papers)
	back.name = "Back"
	back.pressed.connect(read_licenses.bind(false))
	back.pressed.connect(func() -> void: get_parent().foley.play("press"))

# It is long, so nobody lays it out before somebody wants to read it.
func read_licenses(value: bool) -> void:
	both.visible = not value
	papers.visible = value
	if not value:
		return
	if small_print.get_total_character_count() == 0:
		for chapter in Licenses.chapters():
			small_print.push_font(Trim.NAME,24)
			small_print.push_color(Trim.CREAM)
			small_print.add_text(chapter[0]+"\n")
			small_print.pop()
			small_print.pop()
			small_print.add_text("\n"+chapter[1].strip_edges()+"\n\n\n")
	small_print.scroll_to_line(0)
	small_print.grab_focus()

const WIDE := 330.
const FEW := 30        # more than these don't fit with their names. Then there are only pictures, and you read about the one you point at
const CELL := 58.
const ACROSS := 9

# So many of them in a column, and how high each of them is. When you carry nearly everything, they move closer together.
func down() -> int:
	return 11 if carried().size() <= 22 else 15

func line() -> float:
	return 47. if down() == 11 else 40.

func carried() -> Array:
	return get_parent().health.bag.keys()

func measure_bag() -> void:
	var many := carried().size()
	bag.visible = many > 0
	over = -1
	bag.custom_minimum_size = Vector2(ACROSS*CELL+36.,146.+CELL*ceilf(many/float(ACROSS))) if many > FEW else Vector2(WIDE*ceilf(many/float(down()))+14.,74.+line()*mini(many,down()))
	bag.queue_redraw()

func point_at(at: Vector2) -> void:
	var cell := Vector2i(((at-Vector2(18.,62.))/CELL).floor())
	var now := cell.x+cell.y*ACROSS if at.x >= 18. and at.y >= 62. and cell.x < ACROSS and carried().size() > FEW else -1
	if now >= carried().size():
		now = -1
	if now != over:
		over = now
		bag.queue_redraw()

func draw_bag() -> void:
	var h = get_parent().health
	Trim.panel(bag,Rect2(Vector2.ZERO,bag.size),26,Trim.EDGE,Color("2a2168f7"))
	Trim.say(bag,Trim.TITLE,Vector2(24,44),"You carry",27,Trim.CREAM)
	var all := carried()
	if all.size() > FEW:
		for i in all.size():
			var spot := Vector2(18.+CELL*(i%ACROSS),62.+CELL*floorf(i/float(ACROSS)))
			if i == over:
				bag.draw_style_box(Trim.box(Color(Trim.GOLD,.25),14),Rect2(spot,Vector2.ONE*(CELL-4.)))
			bag.draw_texture_rect(Goods.picture(all[i]),Rect2(spot+Vector2.ONE*4.,Vector2.ONE*(CELL-12.)),false)
			if h.count(all[i]) > 1:
				Satchel.badge(bag,spot+Vector2.ONE*(CELL-6.),h.count(all[i]))
		var low := bag.custom_minimum_size.y-44.
		if over >= 0:
			var it: Dictionary = Items.ALL[all[over]]
			Trim.say(bag,Trim.BOLD,Vector2(24,low),it.name,20,it.hue.lerp(Color.WHITE,.55))
			Trim.say(bag,Trim.TEXT,Vector2(24,low+24.),it.does,16,Trim.CREAM)
		else:
			Trim.say(bag,Trim.TEXT,Vector2(24,low+12.),"Point at one of them to read what it does",16,Trim.MIST)
		return
	for i in all.size():
		var item: int = all[i]
		var at := Vector2(18.+WIDE*floorf(i/float(down())),62.+line()*(i%down()))
		var side := line()-7.
		bag.draw_texture_rect(Goods.picture(item),Rect2(at,Vector2.ONE*side),false)
		if h.count(item) > 1:
			Satchel.badge(bag,at+Vector2.ONE*(side+2.),h.count(item))
		Trim.say(bag,Trim.BOLD,at+Vector2(52.,side*.45),Items.ALL[item].name,17,Items.ALL[item].hue.lerp(Color.WHITE,.55))
		Trim.say(bag,Trim.TEXT,at+Vector2(52.,side*.90),Items.ALL[item].does,14,Trim.MIST)

func tell(words: String) -> void:
	advice = words
	card.queue_redraw()

# Start over. Empty letters let the game pick a seed.
func begin(words: String) -> void:
	var wish := Seed.tidy(words)
	if words and wish.is_empty():
		get_parent().foley.play("deny")
		tell("A seed is 8 letters or numbers, without I, O, 0 and 1")
		return
	get_parent().foley.play("press")
	set_paused(false)
	get_parent().restart(wish)

func save_and_exit() -> void:
	var game := get_parent()
	if not visible or WindowExit.closing:
		return
	game.honours.save()
	if game.checkpoint.save(game):
		WindowExit.request_close()
	else:
		exit.text = "Save failed · Retry"

func _input(event: InputEvent) -> void:
	if get_parent().lineup.visible or get_parent().laurels.page.visible:
		return
	if event is InputEventKey and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo and not WindowExit.closing and not waiting and Time.get_ticks_msec()-let_go > 400:
			if papers.visible:
				read_licenses(false)
			else:
				set_paused(not get_tree().paused)

# In a browser the page starts the game with its own button, because sound and mouse need a click first.
# And Esc belongs to the browser: it frees the mouse and the game may never hear the key. So losing the mouse is what pauses.
func _process(_dt: float) -> void:
	if waiting:
		if JavaScriptBridge.eval("window.sunBegun ? 1 : 0") == 1:
			waiting = false
			get_tree().paused = get_parent().lineup.visible
			sight.may_hold = true
			# The page has already asked for the mouse.
			sight.asked = Time.get_ticks_msec()
			sight.capture()
		return
	var held := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	sight.had = sight.had or held
	if holding and not held and not get_tree().paused:
		let_go = Time.get_ticks_msec()
		set_paused(true)
	elif held and get_tree().paused and get_parent().lineup.leaving < 0.:
		# The browser took its time to hand it over. By now the menu needs it.
		sight.leave()
	holding = held

# Another window is in front. The monsters wait until you are back.
# Some systems take the keyboard away and hand it back at once, for example while the game starts. Then you haven't left.
func look_away() -> void:
	get_tree().create_timer(.2,true,false,true).timeout.connect(wait_for_you)

func wait_for_you() -> void:
	if not here.call() and not get_tree().paused and not WindowExit.closing:
		set_paused(true)

func set_paused(value: bool) -> void:
	get_tree().paused = value
	visible = value
	get_parent().foley.play("pause" if value else "resume")
	read_licenses(false)
	if value:
		exit.disabled = get_parent().health.player <= 0
		exit.text = "Run ended" if exit.disabled else "Save & Exit"
		letters.text = Seed.pretty(get_parent().health.seed_text)
		letters.release_focus()
		advice = FUN if get_parent().health.for_fun else ABOUT
		card.queue_redraw()
		measure_bag()
		sight.leave()
	else:
		sight.had = false
		sight.asked = -9999
		sight.capture()

func _exit_tree() -> void:
	if visible:
		get_tree().paused = false
