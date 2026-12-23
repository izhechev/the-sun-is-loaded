extends Control

const OUTLINE := Color("16222e")
const HONEY := Color("ffd16e")
const LIGHT := Color("fff7db")
const FIRE := Color("c13726")
var mouse_at := Vector2.ZERO
var mouse_inside := false
var warned := false
var above := Vector2.ZERO
var progress := 0.
var hit_left := 0.
var ready_to_throw := true
var using_pad := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if DisplayServer.get_name() != "headless":
		get_window().focus_entered.connect(capture)
		resized.connect(center_mouse)
		capture()
		get_window().focus_exited.connect(leave)

func capture() -> void:
	if not get_tree().paused and get_window().has_focus():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		center_mouse()

func center_mouse() -> void:
	if not using_pad and not get_tree().paused:
		aim(get_viewport_rect().get_center())

func aim(point: Vector2, pad := false) -> void:
	mouse_at = point
	mouse_inside = true
	using_pad = pad
	if DisplayServer.get_name() != "headless" and get_window().has_focus():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	queue_redraw()

func leave() -> void:
	mouse_inside = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	queue_redraw()

func _exit_tree() -> void:
	if mouse_inside:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func advance(dt: float, countdown: bool, head_position: Vector2, time: float, idle: bool) -> void:
	var changed := countdown or warned or hit_left>0. or ready_to_throw != idle
	warned = countdown
	above = head_position
	progress = time
	hit_left = maxf(.0,hit_left-dt)
	ready_to_throw = idle
	if changed:
		queue_redraw()

var ice_left := 0.
var nova_left := 0.

func show_power(ice: float, nova: float) -> void:
	if ice != ice_left or nova != nova_left:
		ice_left = ice
		nova_left = nova
		queue_redraw()

var wave_time := -1.

func wave_countdown(seconds: float) -> void:
	if seconds != wave_time:
		wave_time = seconds
		queue_redraw()

func _draw() -> void:
	var center := size*.5
	if wave_time >= 0.:
		var p := center + Vector2(0,81)
		var ready := wave_time < .52
		var text := "JUMP" if ready else "Wave  %.1fs" % wave_time
		var color := Color("84ffed") if ready else HONEY
		var shape := StyleBoxFlat.new()
		shape.set_corner_radius_all(18)
		shape.set_border_width_all(2)
		shape.border_color = color
		shape.bg_color = OUTLINE
		draw_style_box(shape,Rect2(p-Vector2(70,21),Vector2(140,42)))
		draw_string(ThemeDB.fallback_font,p+Vector2(-70,7),text,HORIZONTAL_ALIGNMENT_CENTER,140,21,color)
	if nova_left > 0.:
		var t := 1.-nova_left/.55
		var radius := 30.+size.x*.64*(1.-pow(1.-t,2.))
		for band in 4:
			draw_arc(center,radius*(1.-.05*band),0.,TAU,128,Color(1.,.51,.1,(1.-t)*.24),12.+band*7.,true)
		draw_arc(center,radius,0.,TAU,128,Color(1.,.96,.68,1.-t),5.,true)
	if ice_left > 0.:
		var tint := Color(.48,.95,1.,minf(1.,ice_left*3.))
		for i in 12:
			var a := i*TAU/12.+ice_left*.16
			draw_arc(center,37.,a,a+.24,10,tint,2.,true)
		draw_arc(center,44.,-PI/2.,-PI/2.+TAU*ice_left/3.,96,tint,3.,true)
	if warned:
		var p := Vector2(clampf(above.x,32.,size.x-32.),clampf(above.y-26.,41.,size.y-65.))
		var r := 22.+3.*sin(PI*progress)
		draw_circle(p,r+4.,OUTLINE,true,-1,true)
		draw_circle(p,r+1.,HONEY,true,-1,true)
		draw_circle(p,r-2.,FIRE,true,-1,true)
		draw_arc(p,r+3.,-PI*.5,-PI*.5+TAU*(1.-progress),64,LIGHT,3.,true)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-4.4,-13),p+Vector2(4.4,-13),p+Vector2(2.4,3),p+Vector2(-2.4,3)]),LIGHT)
		draw_circle(p+Vector2(0,10),3.6,LIGHT,true,-1,true)
	if not mouse_inside:
		return
	var tint := HONEY if ready_to_throw else Color("83ffdc")
	var r := 10. if ready_to_throw else 8.
	for j in 4:
		var a := PI*.5*j
		draw_arc(mouse_at,r,a+.24,a+1.33,12,OUTLINE,4.2,true)
		draw_arc(mouse_at,r,a+.24,a+1.33,12,tint,2.,true)
		var heading := Vector2.from_angle(a)
		draw_line(mouse_at+heading*7.,mouse_at+heading*15.,OUTLINE,3.,true)
		draw_line(mouse_at+heading*7.,mouse_at+heading*14.,LIGHT,1.55,true)
		if hit_left>.0:
			var corner := Vector2.from_angle(a+PI*.25)
			var spread := 15.+(.15-hit_left)*56.
			draw_line(mouse_at+corner*spread,mouse_at+corner*(spread+8.),LIGHT,3.,true)
	draw_circle(mouse_at,2.4,OUTLINE,true,-1,true)
	draw_circle(mouse_at,1.35,LIGHT,true,-1,true)
