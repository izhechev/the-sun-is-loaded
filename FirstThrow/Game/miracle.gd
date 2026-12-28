extends BackBufferCopy
# Supernova and Solar Eclipse as you see them, under the panels. Costs nothing while neither is running.
const BURST := .55
const FREEZE := 3.
var pane := ColorRect.new()
var whole := FREEZE     # how long time stands still, this time
var look := ShaderMaterial.new()

func _ready() -> void:
	copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	look.shader = preload("res://miracle.gdshader")
	pane.material = look
	pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pane)
	hide()

func play(freeze: float, blast: float) -> void:
	visible = freeze > 0. or blast > 0.
	if not visible:
		return
	pane.size = get_viewport_rect().size
	look.set_shader_parameter("shape",pane.size.x/pane.size.y)
	look.set_shader_parameter("nova",1.-blast/BURST if blast > 0. else -1.)
	whole = maxf(whole,freeze) if freeze > 0. else 0.
	var since := whole-freeze
	look.set_shader_parameter("ice",smoothstep(.12,.55,since)*smoothstep(0.,.45,freeze) if freeze > 0. else 0.)
	look.set_shader_parameter("dusk",smoothstep(0.,.14,since)*(1.-smoothstep(.22,.80,since)) if freeze > 0. else 0.)
