extends Control

const Trim := preload("res://trim.gd")
const OUTLINE := Trim.NIGHT
const HONEY := Color("ffd16e")
const LIGHT := Color("fff7db")
const FIRE := Trim.RED
var mouse_at := Vector2.ZERO
var mouse_inside := false
var warned := false
var above := Vector2.ZERO
var progress := 0.
var hit_left := 0.
var ready_to_throw := true
var using_pad := false
var held_since := -100
var may_hold := not OS.has_feature("web")   # a browser gives the mouse away only after the first click, see pause_menu.gd
# Only in a browser: whether we have had the mouse, and when we last asked for it. Once it is gone, the game is about to pause and must not
# grab it back. And a second request before the first is answered makes the browser let go for a moment, which looks as if you had left.
var had := false
var asked := -9999

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if DisplayServer.get_name() != "headless":
		get_window().focus_entered.connect(capture)
		resized.connect(center_mouse)
		capture()
		get_window().focus_exited.connect(leave)

func capture() -> void:
	if may_hold and not get_tree().paused and get_window().has_focus():
		hold()
		center_mouse()

func hold() -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or had:
		return
	if OS.has_feature("web"):
		if Time.get_ticks_msec()-asked < 1000:
			return
		asked = Time.get_ticks_msec()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	held_since = Engine.get_process_frames()

# Some systems report the jump to the middle of the window as if you had moved the mouse that far.
func settling() -> bool:
	return Engine.get_process_frames()-held_since < 4

func center_mouse() -> void:
	if not using_pad and not get_tree().paused:
		aim(get_viewport_rect().get_center())

func aim(point: Vector2, pad := false) -> void:
	mouse_at = point
	mouse_inside = true
	using_pad = pad
	if may_hold and DisplayServer.get_name() != "headless" and get_window().has_focus():
		hold()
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

func show_power(ice: float) -> void:
	if ice != ice_left:
		ice_left = ice
		queue_redraw()

var wave_time := -1.
var wave_name := "Wave"

func wave_countdown(seconds: float, what := "Wave") -> void:
	if seconds != wave_time or what != wave_name:
		wave_time = seconds
		wave_name = what
		queue_redraw()

var pulse := -1.
var flow := 0

# The beat of the microphone: a ring falls into the crosshair, and when it arrives is the time to sing. The dots are your flow.
func beat(phase: float, much: int, on: bool) -> void:
	pulse = phase if on else -1.
	flow = much
	queue_redraw()

var bait_at := Vector2(-1,-1)
var bait_time := 0.

# The boss's mouth is open: a golden ring closes around it while the chance lasts.
func bait(open: bool, at: Vector2, time: float) -> void:
	var next := at if open else Vector2(-1,-1)
	if next != bait_at or open:
		bait_at = next
		bait_time = maxf(0.,time)
		queue_redraw()

# Which way to go: [angle, how far, whether it is good]. Straight ahead is 0.
var arrows: Array = []

func _draw() -> void:
	var center := size*.5
	for arrow in arrows:
		var unit := size.y/750.
		var way := Vector2.from_angle(arrow[0]-PI*.5)
		var good: bool = arrow[2]
		var shown := smoothstep(.18,.45,arrow[1]) if good else 1.
		var close := smoothstep(2.6,.5,arrow[1])
		var big := (23. if good else 18.+11.*close)*unit
		var tip := center+way*(118.*unit+big*.5)
		for layer in [[1.55,Color(OUTLINE,.80*shown)],[1.,Color(HONEY if good else FIRE,shown)]]:
			var k: float = big*layer[0]
			var end := tip+way*(k-big)*.62
			draw_colored_polygon(PackedVector2Array([end,end-way*k*1.25+way.orthogonal()*k*.86,end-way*k*.78,end-way*k*1.25-way.orthogonal()*k*.86]),layer[1])
	if bait_at.x >= 0.:
		var unit := size.y/750.
		var r := lerpf(118.,64.,bait_time)*unit
		var tint := Color("ffd15c")
		# A dark edge keeps it in sight in front of anything.
		for ring in [[8.4,Color(.10,.05,.26,.72)],[4.,tint]]:
			for k in 4:
				var a := TAU*k/4.+bait_time*1.3
				draw_arc(bait_at,r,a+.20,a+TAU/4.-.20,28,ring[1],ring[0]*unit,true)
		for k in 4:
			var a := TAU*k/4.+bait_time*1.3
			var way := Vector2.from_angle(a)
			var tip := bait_at+way*(r-9.*unit)
			draw_colored_polygon(PackedVector2Array([tip,tip+(way*15.+way.orthogonal()*7.)*unit,tip+(way*15.-way.orthogonal()*7.)*unit]),tint)
	if wave_time >= 0.:
		# Low enough to leave the crab's face free.
		var p := center+Vector2(0,size.y*.255)
		var now := wave_time < .52
		if now:
			var wide := Trim.key_width("Space",30.)+12.+Trim.wide(Trim.TITLE,"Jump!",30)
			Trim.panel(self,Rect2(p-Vector2(wide*.5+18.,25),Vector2(wide+36.,50)),20,Color("7dffe6"),Color("13626aee"))
			Trim.key(self,p+Vector2(-wide*.5,-15),"Space",30.)
			Trim.say(self,Trim.TITLE,p+Vector2(-wide*.5+Trim.key_width("Space",30.)+12.,11),"Jump!",30,Color("a8fff0"))
		else:
			var words := "%s in %.1f s" % [wave_name,wave_time]
			var wide := maxf(136.,ceilf(Trim.wide(Trim.BOLD,wave_name+" in 0.0 s",18))+36.)
			Trim.panel(self,Rect2(p-Vector2(wide*.5,19),Vector2(wide,38)),15)
			draw_string(Trim.BOLD,p+Vector2(-wide*.5,6.5),words,HORIZONTAL_ALIGNMENT_CENTER,wide,18,Trim.PALE)
	if ice_left > 0.:
		# A small eclipse around the crosshair: the bright rim is the time that is left.
		var tint := Color(.66,.95,1.,minf(1.,ice_left*3.))
		draw_arc(center,36.,0.,TAU,96,Color(.02,.06,.12,.60*tint.a),11.,true)
		draw_arc(center,36.,0.,TAU,96,Color(tint,.28*tint.a),1.2,true)
		draw_arc(center,36.,-PI/2.,-PI/2.+TAU*ice_left/3.,96,tint,4.,true)
		var tip := center+Vector2.from_angle(-PI/2.+TAU*ice_left/3.)*36.
		draw_circle(tip,7.,Color(tint,.30*tint.a),true,-1,true)
		draw_circle(tip,3.6,Color(1.,1.,1.,tint.a),true,-1,true)
	if warned:
		var p := Vector2(clampf(above.x,38.,size.x-38.),clampf(above.y-26.,41.,size.y-65.))
		# Never on top of the hearts, the satchel or the map.
		if p.x < 330.:
			p.y = clampf(p.y,size.y*.60,size.y*.72)
		elif p.x > size.x-330.:
			p.y = maxf(p.y,190.)
		var r := 22.+3.*sin(PI*progress)
		draw_circle(p,r+4.,OUTLINE,true,-1,true)
		draw_circle(p,r+1.,HONEY,true,-1,true)
		draw_circle(p,r-2.,FIRE,true,-1,true)
		draw_arc(p,r+3.,-PI*.5,-PI*.5+TAU*(1.-progress),64,LIGHT,3.,true)
		stick(p+Vector2(0,-10),p+Vector2(0,1),6.6,LIGHT)
		draw_circle(p+Vector2(0,10),3.9,LIGHT,true,-1,true)
	if not mouse_inside:
		return
	if pulse >= 0.:
		var hit := maxf(1.-pulse*5.,0.)
		var far := lerpf(46.,13.,pulse)
		draw_arc(mouse_at,far,0.,TAU,48,Color(OUTLINE,.55*pulse),6.,true)
		draw_arc(mouse_at,far,0.,TAU,48,Color(1.,.62,.86,.95*pulse),3.,true)
		if hit > 0.:
			draw_arc(mouse_at,13.+9.*(1.-hit),0.,TAU,40,Color(1.,.86,.44,hit),4.,true)
		for i in flow:
			var at := mouse_at+Vector2((i-(flow-1)*.5)*12.,34.)
			draw_circle(at,5.2,OUTLINE,true,-1,true)
			draw_circle(at,3.4,Color("ff8ac8") if i < 7 else HONEY,true,-1,true)
	# One fat ring with a dot in it.
	var tint := HONEY if ready_to_throw else Color("83ffdc")
	var r := 11. if ready_to_throw else 8.5
	draw_arc(mouse_at,r,0.,TAU,40,OUTLINE,7.4,true)
	draw_arc(mouse_at,r,0.,TAU,40,tint,3.6,true)
	if hit_left > 0.:
		for j in 4:
			var way := Vector2.from_angle(PI*.5*j+PI*.25)
			var spread := 18.+(.15-hit_left)*56.
			stick(mouse_at+way*spread,mouse_at+way*(spread+7.),8.,OUTLINE)
			stick(mouse_at+way*spread,mouse_at+way*(spread+7.),4.6,LIGHT)
	draw_circle(mouse_at,4.,OUTLINE,true,-1,true)
	draw_circle(mouse_at,2.3,LIGHT,true,-1,true)

# A line with round ends.
func stick(from: Vector2, to: Vector2, wide: float, tint: Color) -> void:
	draw_line(from,to,tint,wide,true)
	for p in [from,to]:
		draw_circle(p,wide*.5,tint,true,-1,true)
