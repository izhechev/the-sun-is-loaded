extends Node
# Fills any window without black bars and draws the rooms at its own resolution, up to a limit.
# If the computer cannot keep up, only the 3D picture gets softer; text and panels stay sharp.
const MOST := 1920.*1200.
const LEAST := .52
var ease_off := 1.
var pace := 0.
var slow := 0.
var wait := 6.

func _ready() -> void:
	name = "Clarity"
	# The test suites run without a window and expect the plain 1200 × 750 view.
	if DisplayServer.get_name() == "headless":
		set_process(false)
	else:
		get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	get_window().size_changed.connect(start_over)
	fit()

# A new window size gets a fresh chance at full sharpness.
func start_over() -> void:
	ease_off = 1.
	wait = 2.
	fit()

func fit() -> void:
	var view := get_viewport()
	var window := get_window().size
	var full := clampf(sqrt(MOST/maxf(1.,float(window.x)*window.y)),.4,1.)*ease_off
	var can_sharpen := RenderingServer.get_current_rendering_method() == "forward_plus"
	view.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if full < .99 and can_sharpen else Viewport.SCALING_3D_MODE_BILINEAR
	view.scaling_3d_scale = full
	# Gentle sharpening: the default also sharpens the grain in soft shadows.
	view.fsr_sharpness = 1.2

func _process(dt: float) -> void:
	# Loading hitches and a window in the background say nothing about the computer.
	wait -= dt
	if wait > 0. or dt > .25 or not get_window().has_focus():
		slow = 0.
		pace = 0.
		return
	var screen := DisplayServer.screen_get_refresh_rate(get_window().current_screen)
	var goal := 1./clampf(screen if screen > 0. else 60.,24.,60.)
	pace = lerpf(pace,dt,.05) if pace else dt
	slow = slow+dt if pace > goal*1.28 else 0.
	if slow > 2. and ease_off > LEAST:
		ease_off = maxf(LEAST,ease_off-.12)
		wait = 1.
		fit()
