extends CanvasLayer

var sight: Control
var exit := Button.new()

func _init(reticle: Control) -> void:
	sight = reticle
	name = "PauseMenu"
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	hide()

func _ready() -> void:
	var veil := ColorRect.new()
	veil.color = Color("041120a8")
	add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	veil.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("08262ef8")
	frame.border_color = Color("e6ad58")
	frame.set_border_width_all(2)
	frame.set_corner_radius_all(24)
	frame.set_content_margin_all(32)
	panel.add_theme_stylebox_override("panel",frame)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	stack.add_theme_constant_override("separation",16)
	var title := Label.new()
	title.text = "Paused"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",46)
	title.add_theme_color_override("font_color",Color("fff3cf"))
	stack.add_child(title)
	var resume := Button.new()
	resume.text = "Resume    ·    Esc"
	resume.custom_minimum_size = Vector2(260,56)
	resume.add_theme_font_size_override("font_size",22)
	for state in ["normal","hover","pressed","focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("ffd070") if state == "normal" else Color("fff0b5")
		style.set_corner_radius_all(13)
		resume.add_theme_stylebox_override(state,style)
		resume.add_theme_color_override("font_"+state+"_color",Color("072631"))
	resume.add_theme_color_override("font_color",Color("072631"))
	resume.focus_mode = Control.FOCUS_NONE
	resume.pressed.connect(set_paused.bind(false))
	stack.add_child(resume)
	exit.text = "Save & Exit"
	exit.custom_minimum_size = Vector2(260,50)
	exit.focus_mode = Control.FOCUS_NONE
	exit.add_theme_font_size_override("font_size",21)
	exit.add_theme_color_override("font_color",Color("fff0b5"))
	for state in ["normal","hover","pressed"]:
		var border := StyleBoxFlat.new()
		border.bg_color = Color("143a40") if state == "normal" else Color("23565b")
		border.set_corner_radius_all(13)
		exit.add_theme_stylebox_override(state,border)
	stack.add_child(exit)
	exit.pressed.connect(save_and_exit)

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
	if value:
		exit.disabled = get_parent().health.player <= 0
		exit.text = "Run ended" if exit.disabled else "Save & Exit"
		sight.leave()
	else:
		sight.capture()

func _exit_tree() -> void:
	if visible:
		get_tree().paused = false
