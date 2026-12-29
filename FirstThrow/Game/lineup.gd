extends CanvasLayer
# Who are you today? Six toys stand on a stage, and whoever you pick steps forward. This opens before every run.
signal decided              # the button is pressed. A browser only gives the mouse away at that moment
signal chosen(who: int)     # and now the run may begin
signal made(cue: String)
const Trim := preload("res://trim.gd")
const Decor := preload("res://decor.gd")
const Heroes := preload("res://heroes.gd")
const Honours := preload("res://honours.gd")
const FIGURES := ["Sunny","Luna","Zvanko","Poppy","Echo","Yana"]
const STEP := 1.30
const DEEP := .16
const DRUM := .336
const HOP := .42
const LEAP := .62            # how long the farewell takes after you have decided
var who := Heroes.SUNNY
var stage := SubViewport.new()
var picture := TextureRect.new()
var sheet := Control.new()   # everything that is written
var camera := Camera3D.new()
var beam := SpotLight3D.new()
var toys: Array[Node3D] = []
var heads: Array[Node3D] = []
var arms: Array[Node3D] = []
var rests: Array[Vector3] = []
var since: Array[float] = [] # how long ago each of them was picked or put back
var stars: Array[Node3D] = []
var start := Button.new()
var quit := Button.new()
var age := 0.
var leaving := -1.
var over := -1               # the toy the mouse points at
var tale := {}               # how the last run went, if there was one
var honours: Honours         # says who is here already
var laurels: CanvasLayer     # and shows what brings the others
var deeds := Button.new()
var shadow := StandardMaterial3D.new()   # what you see of somebody who isn't here yet
var paints: Array[Dictionary] = []       # what they really look like, by part

func _init() -> void:
	name = "Lineup"
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

func open(last := {}) -> void:
	tale = last
	if toys.is_empty():
		build()
	leaving = -1.
	age = 0.
	over = -1
	for i in toys.size():
		since[i] = 9.
	since[who] = 0.
	for i in toys.size():
		for part: MeshInstance3D in paints[i]:
			part.material_override = paints[i][part] if here(i) else shadow
	greet()
	show()
	stage.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	get_tree().root.disable_3d = true
	get_tree().paused = true
	start.show()
	quit.visible = not OS.has_feature("web")
	fit()
	pose(0.)

# Is this one here already? In a run that doesn't count everybody is.
func here(i: int) -> bool:
	return honours == null or honours.asleep or honours.open_to(i)

func greet() -> void:
	start.disabled = not here(who)
	start.text = "Start" if here(who) else "Locked"
	if honours and who in honours.fresh:
		honours.fresh.erase(who)
		honours.stale = true
	deeds.text = "Achievements   %d / %d" % [honours.got.size() if honours else 0,Honours.ALL.size()]
	sheet.queue_redraw()

func close() -> void:
	hide()
	stage.render_target_update_mode = SubViewport.UPDATE_DISABLED
	get_tree().root.disable_3d = false
	get_tree().paused = false

func build() -> void:
	stage.own_world_3d = true
	stage.msaa_3d = Viewport.MSAA_4X
	stage.handle_input_locally = false
	add_child(stage)
	picture.texture = stage.get_texture()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_SCALE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(picture)
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(sheet)
	sheet.mouse_filter = Control.MOUSE_FILTER_PASS
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheet.draw.connect(draw)
	sheet.gui_input.connect(on_mouse)
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color("1a0f3a")
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("a99aff")
	air.ambient_light_energy = .62
	air.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	camera.environment = air
	stage.add_child(camera)
	camera.make_current()
	var set_piece := Decor.place(stage,preload("res://art/wardrobe.glb"),{},{"Glow":{"power":1.5,"flicker":.02},"Gilt":{"glow":.22},"Cloth":{"glow":.05},"Gloss":{"glow":.10}})
	for i in 4:
		stars.append(set_piece.find_child("Star%d" % i,true,false))
	var crowd: Node3D = preload("res://art/heroes/figures.glb").instantiate()
	for i in FIGURES.size():
		var toy: Node3D = crowd.find_child(FIGURES[i],true,false)
		toy.get_parent().remove_child(toy)
		toy.owner = null
		stage.add_child(toy)
		Decor.furnish(toy,{},{"Glow":{"power":1.25},"Gilt":{"glow":.24},"Gloss":{"velvet":.30,"glow":.10},"Skin":{"glow":.10},"Cloth":{"glow":.07},"Snow":{"glow":.16},"Bone":{"glow":.10}})
		var k := i-2.5
		rests.append(Vector3(k*STEP,DRUM,-DEEP*pow(absf(k),1.35)))
		toys.append(toy)
		heads.append(toy.find_child(FIGURES[i]+"Head",true,false))
		arms.append(toy.find_child(FIGURES[i]+"Arm",true,false))
		since.append(9.)
		paints.append({})
		for part: MeshInstance3D in toy.find_children("*","MeshInstance3D",true,false):
			paints[i][part] = part.material_override
	crowd.free()
	shadow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.albedo_color = Color("170a3a")
	# The footlights, a warm one from above, and the beam on whoever you picked.
	var key := DirectionalLight3D.new()
	key.rotation = Vector3(-.78,-.42,0.)
	key.light_color = Color("ffe9d0")
	key.light_energy = .62
	stage.add_child(key)
	for x in [-3.6,0.,3.6]:
		Decor.lamp(stage,Vector3(x,.55,3.2),"ffb870",1.5,4.6)
	beam.light_color = Color("fff2d8")
	beam.light_energy = 5.
	beam.spot_range = 9.
	beam.spot_angle = 17.
	beam.spot_angle_attenuation = .7
	stage.add_child(beam)
	dress(start,"Start",true)
	start.pressed.connect(decide)
	dress(quit,"Quit",false)
	quit.pressed.connect(func() -> void: WindowExit.request_close())
	dress(deeds,"Achievements",false)
	deeds.pressed.connect(func() -> void: laurels.open())
	get_viewport().size_changed.connect(fit)

func dress(item: Button, words: String, bright: bool) -> void:
	item.text = words
	item.focus_mode = Control.FOCUS_NONE
	item.add_theme_font_override("font",Trim.BOLD)
	item.add_theme_font_size_override("font_size",24 if bright else 17)
	for state in ["normal","hover","pressed"]:
		var tone: Color = {"normal":Color("ffc233"),"hover":Color("ffdc7a"),"pressed":Color("e8a21c")}[state] if bright else {"normal":Color("4538a0"),"hover":Color("5a4bc4"),"pressed":Color("2a2170")}[state]
		item.add_theme_stylebox_override(state,Trim.box(tone,18,Color("fff0c4") if bright else Trim.EDGE,3))
	for tone in ["font_color","font_hover_color","font_pressed_color"]:
		item.add_theme_color_override(tone,Color("2a1c08") if bright else Trim.CREAM)
	item.mouse_entered.connect(func() -> void: made.emit("hover"))
	sheet.add_child(item)

func fit() -> void:
	if toys.is_empty():
		return
	var frame := get_viewport().get_visible_rect().size
	var real := Vector2(get_tree().root.size)
	stage.size = Vector2i(maxi(320,int(real.x)),maxi(200,int(real.y)))
	# All six have to fit, however narrow the window is.
	var shape := frame.x/frame.y
	camera.keep_aspect = Camera3D.KEEP_WIDTH if shape < 1.6 else Camera3D.KEEP_HEIGHT
	camera.fov = 58. if shape < 1.6 else 38.
	camera.look_at_from_position(Vector3(0.,1.95,7.7),Vector3(0.,.62,0.))
	start.size = Vector2(196,58)
	start.position = Vector2(frame.x*.5+card().size.x*.5-start.size.x-22.,card().end.y-start.size.y-20.)
	quit.size = Vector2(86,38)
	quit.position = Vector2(frame.x-quit.size.x-26.,26.)
	deeds.size = Vector2(226,38)
	deeds.position = Vector2(26.,26.)
	sheet.queue_redraw()

func card() -> Rect2:
	var frame := get_viewport().get_visible_rect().size
	var wide := minf(880.,frame.x-40.)
	return Rect2((frame.x-wide)*.5,frame.y-214.,wide,190.)

func pick(next: int) -> void:
	if leaving >= 0. or next == who:
		return
	since[who] = 0.
	who = next
	since[who] = 0.
	made.emit("choose")
	greet()

func decide() -> void:
	if leaving >= 0. or not visible:
		return
	if not here(who):
		made.emit("deny")
		return
	leaving = 0.
	start.hide()
	made.emit("begin")
	decided.emit()

# Whom does the mouse point at?
func under(at: Vector2) -> int:
	var scale_ := Vector2(stage.size)/get_viewport().get_visible_rect().size
	var best := -1
	var gap := 95.
	for i in toys.size():
		var spot := camera.unproject_position(toys[i].position+Vector3.UP*.75)/scale_
		var off := (at-spot)*Vector2(1.,.55)
		if off.length() < gap:
			gap = off.length()
			best = i
	return best

func on_mouse(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		over = under(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed or event is InputEventScreenTouch and event.pressed:
		var hit := under(event.position)
		if hit == who:
			decide()
		elif hit >= 0:
			pick(hit)

func _input(event: InputEvent) -> void:
	if not visible or not event.is_pressed() or event.is_echo() or laurels and laurels.page.visible:
		return
	var way := 0
	var go := false
	if event is InputEventKey:
		if event.keycode in [KEY_LEFT,KEY_UP] or event.physical_keycode == KEY_A:
			way = -1
		elif event.keycode in [KEY_RIGHT,KEY_DOWN] or event.physical_keycode == KEY_D:
			way = 1
		elif event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
			go = true
		elif event.keycode >= KEY_1 and event.keycode <= KEY_6:
			pick(event.keycode-KEY_1)
		else:
			return
	elif event is InputEventJoypadButton:
		way = {JOY_BUTTON_DPAD_LEFT:-1,JOY_BUTTON_LEFT_SHOULDER:-1,JOY_BUTTON_DPAD_RIGHT:1,JOY_BUTTON_RIGHT_SHOULDER:1}.get(event.button_index,0)
		go = event.button_index in [JOY_BUTTON_A,JOY_BUTTON_START]
	else:
		return
	get_viewport().set_input_as_handled()
	if go:
		decide()
	elif way:
		pick(wrapi(who+way,0,toys.size()))

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	for i in since.size():
		since[i] += dt
	pose(dt)
	if leaving >= 0.:
		leaving += dt
		if leaving >= LEAP:
			leaving = -1.
			close()
			chosen.emit(who)
			return
	sheet.queue_redraw()

func pose(dt: float) -> void:
	for i in toys.size():
		var here := i == who
		var t := minf(1.,since[i]/HOP)
		var out := smoothstep(0.,1.,t) if here else 1.-smoothstep(0.,1.,t)
		var toy := toys[i]
		var hop := sin(PI*t)*.42*(1. if t < 1. else 0.)
		var bounce := .5+.5*sin(age*(TAU/.52 if i == Heroes.ECHO else 3.2)+i*1.3)
		var size := 1.+.20*out+(.05 if i == over and not here else 0.)
		toy.position = rests[i]+Vector3(-rests[i].x*.06*out,hop,1.05*out)
		if here and out >= 1.:
			toy.position.y = 0.
		elif here:
			toy.position.y = DRUM*(1.-out)+hop
		if here and leaving >= 0.:
			# Off you go.
			var u := leaving/LEAP
			toy.position += Vector3(0.,sin(PI*minf(1.,u*1.25))*.75,1.6*u*u)
			size *= 1.+.35*u*u
		# Whoever stands in front turns from side to side, so you see all of them.
		toy.rotation.y = lerpf(-rests[i].x*.05,.62*sin(age*.85),out) if leaving < 0. else lerp_angle(toy.rotation.y,0.,1.-exp(-dt*9.))
		toy.scale = Vector3(size*(1.+.018*bounce),size*(1.-.022*bounce),size*(1.+.018*bounce))
		heads[i].rotation = Vector3(.05*sin(age*2.1+i),.10*sin(age*.9+i*2.),.05*sin(age*1.6+i)+(.12*sin(age*TAU/1.04) if i == Heroes.ECHO else 0.))
		arms[i].rotation = Vector3(-.10*sin(age*2.2+i*.7)-.25*hop,0.,(.16+.10*sin(age*2.6))*out-(.9*sin(PI*minf(1.,leaving/LEAP*1.3)) if here and leaving >= 0. else 0.))
	for i in stars.size():
		stars[i].rotation = Vector3(0.,.5*sin(age*.5+i*2.),.06*sin(age*.8+i))
	var goal := toys[who].position+Vector3(0.,.7,0.)
	beam.look_at_from_position(goal+Vector3(.5,3.6,3.2),goal)

func draw() -> void:
	var frame := get_viewport().get_visible_rect().size
	var hero: Dictionary = Heroes.ALL[who]
	var title := "Who are you today?"
	Trim.glow(sheet,Trim.TITLE,Vector2((frame.x-Trim.wide(Trim.TITLE,title,46))*.5,70.),title,46,Trim.CREAM)
	if tale:
		var words: String = "Last run   ·   "+tale.words
		var long := Trim.wide(Trim.BOLD,words,17)+36.
		Trim.panel(sheet,Rect2((frame.x-long)*.5,88.,long,36.),16)
		Trim.say(sheet,Trim.BOLD,Vector2((frame.x-long)*.5+18.,112.),words,17,Trim.PALE)
	var box := card()
	var known := here(who)
	Trim.panel(sheet,box,26,hero.hue if known else Trim.EDGE,Color("2a2168f7"))
	var x := box.position.x+30.
	var y := box.position.y
	for i in toys.size():
		if not here(i):
			lock(on_screen(i,.62),17. if i == who else 14.)
		elif honours and i in honours.fresh:
			var tag := on_screen(i,1.62)
			sheet.draw_style_box(Trim.box(Trim.GOLD,11),Rect2(tag-Vector2(27.,14.),Vector2(54.,26.)))
			sheet.draw_string(Trim.BOLD,tag+Vector2(-27.,5.),"New!",HORIZONTAL_ALIGNMENT_CENTER,54.,16,Trim.NIGHT)
	if not known:
		var id := Honours.key_to(who)
		var one: Dictionary = Honours.ALL[id]
		var far := honours.so_far(id)
		Trim.say(sheet,Trim.TITLE,Vector2(x,y+48.),"???",38,Trim.MIST)
		Trim.say(sheet,Trim.BOLD,Vector2(x+82.,y+46.),"Somebody is waiting in the dark",20,Trim.MIST)
		Trim.say(sheet,Trim.BOLD,Vector2(x,y+90.),one.does,22,Trim.CREAM)
		var bar := Rect2(x,y+116.,430.,18.)
		sheet.draw_style_box(Trim.box(Trim.NIGHT,9),bar)
		if far:
			sheet.draw_style_box(Trim.box(Trim.GOLD,9),Rect2(bar.position,Vector2(maxf(18.,bar.size.x*far/one.of),18.)))
		Trim.say(sheet,Trim.BOLD,Vector2(bar.end.x+14.,y+132.),"%d / %d" % [far,one.of],19,Trim.PALE)
		dots(box)
		return
	Trim.say(sheet,Trim.TITLE,Vector2(x,y+48.),hero.name,38,hero.hue.lerp(Color.WHITE,.25))
	var after := x+Trim.wide(Trim.TITLE,hero.name,38)+18.
	Trim.say(sheet,Trim.BOLD,Vector2(after,y+46.),hero.weapon,20,Trim.PALE)
	Trim.say(sheet,Trim.BOLD,Vector2(x,y+84.),hero.does,19,Trim.CREAM)
	Trim.say(sheet,Trim.TEXT,Vector2(x,y+110.),hero.skill,17,Trim.MIST)
	# Hearts, feet, and what is in the bag.
	var at := x+9.
	for i in hero.hearts:
		Trim.heart(sheet,Vector2(at,y+146.),10.)
		at += 25.
	at += 8.
	var pace: float = hero.speed
	var feet := "Fast" if pace > 1.1 else "Quick" if pace > 1. else "Slow" if pace < 1. else "Steady"
	for words: String in [feet,hero.gift]:
		sheet.draw_circle(Vector2(at,y+146.),2.4,Trim.EDGE,true,-1.,true)
		Trim.say(sheet,Trim.BOLD,Vector2(at+12.,y+152.),words,17,Trim.CREAM)
		at += 26.+Trim.wide(Trim.BOLD,words,17)
	dots(box)

# Where a point over somebody's drum is on the screen.
func on_screen(i: int, high: float) -> Vector2:
	return camera.unproject_position(toys[i].position+Vector3.UP*high*toys[i].scale.y)/(Vector2(stage.size)/get_viewport().get_visible_rect().size)

func lock(at: Vector2, r: float) -> void:
	sheet.draw_circle(at,r*1.55,Color(Trim.NIGHT,.80),true,-1.,true)
	sheet.draw_arc(at+Vector2(0,-r*.18),r*.46,PI,TAU,20,Trim.GOLD,r*.24,true)
	sheet.draw_line(at+Vector2(-r*.46,-r*.18),at+Vector2(-r*.46,r*.1),Trim.GOLD,r*.24,true)
	sheet.draw_line(at+Vector2(r*.46,-r*.18),at+Vector2(r*.46,r*.1),Trim.GOLD,r*.24,true)
	sheet.draw_style_box(Trim.box(Trim.GOLD,int(r*.25)),Rect2(at+Vector2(-r*.72,-r*.05),Vector2(r*1.44,r*.95)))
	sheet.draw_circle(at+Vector2(0,r*.34),r*.17,Trim.NIGHT,true,-1.,true)

# Six dots, so you know that there are more, and the keys.
func dots(box: Rect2) -> void:
	var frame := get_viewport().get_visible_rect().size
	for i in toys.size():
		var dot := Vector2(frame.x*.5+(i-2.5)*20.,box.position.y-18.)
		sheet.draw_circle(dot,6.5 if i == who else 4.6,Trim.NIGHT,true,-1.,true)
		sheet.draw_circle(dot,5. if i == who else 3.2,Heroes.ALL[i].hue if i == who else Trim.MIST,true,-1.,true)
	var left := box.position.x+4.
	for cap in ["←","→"]:
		left += Trim.key(sheet,Vector2(left,box.position.y-34.),cap,27.)+5.
	var right := box.end.x-Trim.key_width("Space",27.)-4.
	Trim.key(sheet,Vector2(right,box.position.y-34.),"Space",27.)
