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
		unpack()
	get_window().size_changed.connect(start_over)
	fit()

# A window is measured in pixels. A sharp screen has two of them where others have one, so the window would open at half its size there.
func unpack() -> void:
	var window := get_window()
	var screen := window.current_screen
	var density := DisplayServer.screen_get_scale(screen)
	if OS.get_name() == "Windows":
		density = DisplayServer.screen_get_dpi(screen)/96.
	if density > 1. and window.mode == Window.MODE_WINDOWED and DisplayServer.get_name() in ["macOS","Windows","Wayland"]:
		var spot := roomy(window.size,density,DisplayServer.screen_get_usable_rect(screen))
		window.size = spot.size
		window.position = spot.position

# As big as it was meant to be, but never bigger than the screen, and in the middle of it.
static func roomy(size: Vector2i, density: float, screen: Rect2i) -> Rect2i:
	var fit_ := minf(density,minf(screen.size.x*.92/size.x,screen.size.y*.88/size.y))
	var big := Vector2i(Vector2(size)*maxf(1.,fit_))
	return Rect2i(screen.position+(screen.size-big)/2,big)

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
