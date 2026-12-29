extends CanvasLayer
# The first real morning. The sun hangs where it belongs, all six have climbed up to have a look at it, and you see how far you have come.
# Afterwards you choose: the same run goes on, as far as you get, or a new one begins.
signal goes_on
signal starts_over
signal made(cue: String)
const Trim := preload("res://trim.gd")
const Decor := preload("res://decor.gd")
const Heroes := preload("res://heroes.gd")
const FIGURES := ["Sunny","Luna","Zvanko","Poppy","Echo","Yana"]
const CARD := 6.4            # when you may choose
const TURN := 4.2            # when they have seen enough of the sun and turn around to you
const UP := Vector3(0.,3.62,-9.0)
var tale := {}
var age := 0.
var leaving := -1.
var next := true             # go on, or start over
var stage: SubViewport
var picture := TextureRect.new()
var sheet := Control.new()
var camera: Camera3D
var place: Node3D
var air: Environment
var core: Node3D
var beams: Array[Node3D] = []
var halo: MeshInstance3D
var toys: Array[Node3D] = []
var heads: Array[Node3D] = []
var arms: Array[Node3D] = []
var on := Button.new()
var anew := Button.new()
var tune := AudioStreamPlayer.new()

func _init() -> void:
	name = "Ending"
	layer = 45
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

func open(last: Dictionary) -> void:
	tale = last
	age = 0.
	leaving = -1.
	build()
	on.hide()
	anew.hide()
	show()
	get_tree().root.disable_3d = true
	get_tree().paused = true
	fit()
	pose(0.)
	tune.play()

func close() -> void:
	hide()
	tune.stop()
	get_tree().root.disable_3d = false
	get_tree().paused = false
	# Nobody needs it again before the next time.
	stage.queue_free()
	stage = null
	toys.clear()
	heads.clear()
	arms.clear()
	beams.clear()

func build() -> void:
	stage = SubViewport.new()
	stage.own_world_3d = true
	stage.msaa_3d = Viewport.MSAA_4X
	stage.handle_input_locally = false
	add_child(stage)
	move_child(stage,0)
	if not picture.is_inside_tree():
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
		dress(on,"Keep going",true)
		on.pressed.connect(decide.bind(true))
		dress(anew,"New run",false)
		anew.pressed.connect(decide.bind(false))
		tune.stream = load("res://art/sky/foley/sunrise.wav")
		tune.volume_db = -9.
		add_child(tune)
		get_viewport().size_changed.connect(fit)
	picture.texture = stage.get_texture()
	place = load("res://sky/summit.gd").new()
	stage.add_child(place)
	place.show()
	place.set_dawn(1.)
	air = Environment.new()
	air.background_mode = Environment.BG_SKY
	air.sky = place.sky
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	air.adjustment_enabled = true
	air.fog_enabled = true
	place.breathe(air)
	air.tonemap_exposure *= .70
	air.adjustment_saturation = 1.14
	place.things["Floor"].set_shader_parameter("four",Vector3(1.,.50,.07))
	camera = Camera3D.new()
	camera.environment = air
	stage.add_child(camera)
	camera.make_current()
	hang_sun()
	line_up()

# The sun in the middle of its machine, and the light around it.
func hang_sun() -> void:
	var model: Node3D = load("res://art/sky/blacksun.glb").instantiate()
	var paint := Decor.skin("sky/blacksun",{"rough":.22})
	core = model.find_child("Core",true,false)
	var ray: Node3D = model.find_child("Beam",true,false)
	for part: Node3D in [core,ray]:
		part.owner = null
		part.get_parent().remove_child(part)
		for leaf in part.find_children("*","MeshInstance3D",true,false)+([part] if part is MeshInstance3D else []):
			leaf.material_override = paint
	model.free()
	stage.add_child(core)
	for i in 11:
		var it: Node3D = ray.duplicate()
		core.add_child(it)
		beams.append(it)
	ray.free()
	halo = MeshInstance3D.new()
	var card := QuadMesh.new()
	card.size = Vector2.ONE*13.
	halo.mesh = card
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://totality.gdshader")
	Decor.tune(glow,{"disc":1.72,"span":6.5,"gold":1.,"power":.85,"swell":.5})
	halo.material_override = glow
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(halo)

func line_up() -> void:
	var crowd: Node3D = preload("res://art/heroes/figures.glb").instantiate()
	for i in FIGURES.size():
		var toy: Node3D = crowd.find_child(FIGURES[i],true,false)
		toy.get_parent().remove_child(toy)
		toy.owner = null
		stage.add_child(toy)
		Decor.furnish(toy,{},{"Glow":{"power":1.25},"Gilt":{"glow":.24},"Gloss":{"velvet":.30,"glow":.10},"Skin":{"glow":.10},"Cloth":{"glow":.07},"Snow":{"glow":.16},"Bone":{"glow":.10}})
		toys.append(toy)
		heads.append(toy.find_child(FIGURES[i]+"Head",true,false))
		arms.append(toy.find_child(FIGURES[i]+"Arm",true,false))
	crowd.free()

func dress(item: Button, words: String, bright: bool) -> void:
	item.text = words
	item.focus_mode = Control.FOCUS_NONE
	item.add_theme_font_override("font",Trim.BOLD)
	item.add_theme_font_size_override("font_size",24 if bright else 18)
	for state in ["normal","hover","pressed"]:
		var tone: Color = {"normal":Color("ffc233"),"hover":Color("ffdc7a"),"pressed":Color("e8a21c")}[state] if bright else {"normal":Color("4538a0"),"hover":Color("5a4bc4"),"pressed":Color("2a2170")}[state]
		item.add_theme_stylebox_override(state,Trim.box(tone,18,Color("fff0c4") if bright else Trim.EDGE,3))
	for tone in ["font_color","font_hover_color","font_pressed_color"]:
		item.add_theme_color_override(tone,Color("2a1c08") if bright else Trim.CREAM)
	item.mouse_entered.connect(func() -> void: made.emit("hover"))
	sheet.add_child(item)

func fit() -> void:
	if stage == null:
		return
	var real := Vector2(get_tree().root.size)
	stage.size = Vector2i(maxi(320,int(real.x)),maxi(200,int(real.y)))
	var frame := get_viewport().get_visible_rect().size
	camera.keep_aspect = Camera3D.KEEP_WIDTH if frame.x/frame.y < 1.5 else Camera3D.KEEP_HEIGHT
	camera.fov = 66. if frame.x/frame.y < 1.5 else 46.
	var box := card()
	on.size = Vector2(212,58)
	on.position = Vector2(box.end.x-on.size.x-24.,box.position.y+34.)
	anew.size = Vector2(212,46)
	anew.position = Vector2(box.end.x-anew.size.x-24.,box.position.y+106.)
	sheet.queue_redraw()

func card() -> Rect2:
	var frame := get_viewport().get_visible_rect().size
	var wide := minf(900.,frame.x-40.)
	return Rect2((frame.x-wide)*.5,frame.y-212.,wide,186.)

func ready_() -> bool:
	return age >= CARD and leaving < 0.

func decide(go: bool) -> void:
	if not visible or leaving >= 0.:
		return
	if age < CARD:
		# Whoever has seen it already doesn't have to wait.
		age = CARD
		return
	next = go
	leaving = 0.
	made.emit("begin")

func on_mouse(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed or event is InputEventScreenTouch and event.pressed:
		if age > 1.5 and age < CARD:
			age = CARD

func _input(event: InputEvent) -> void:
	if not visible or not event.is_pressed() or event.is_echo():
		return
	var go := false
	var back := false
	if event is InputEventKey:
		go = event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]
		back = event.keycode == KEY_N
	elif event is InputEventJoypadButton:
		go = event.button_index in [JOY_BUTTON_A,JOY_BUTTON_START]
		back = event.button_index == JOY_BUTTON_Y
	if go or back or event is InputEventKey:
		get_viewport().set_input_as_handled()
	if (go or back) and age > 1.5:
		decide(go)

func _process(dt: float) -> void:
	if not visible or stage == null:
		return
	age += dt
	pose(dt)
	if leaving >= 0.:
		leaving += dt
		if leaving >= .55:
			leaving = -1.
			close()
			(goes_on if next else starts_over).emit()
			return
	on.visible = age >= CARD
	anew.visible = on.visible
	sheet.queue_redraw()

func pose(_dt: float) -> void:
	place._process(0.)
	place.age = age
	# First only the sun, then further and further back, until everybody is in the picture.
	var u := smoothstep(1.2,5.6,age)
	var from := Vector3(.25*sin(age*.16),3.0,-2.6).lerp(Vector3(.25*sin(age*.16),2.05,8.3),u)
	camera.look_at_from_position(from,UP.lerp(Vector3(0.,1.33,-2.),u))
	var up := smoothstep(0.,2.6,age)
	core.position = UP+Vector3(0.,-1.8*(1.-up)+.07*sin(age*1.1),0.)
	core.rotation = Vector3(.10+.03*sin(age*.8),.10*sin(age*.6),.06*sin(age*1.2))
	core.scale = Vector3.ONE*1.42*(1.+.015*sin(age*2.2))
	halo.position = core.position+Vector3(0.,0.,-.9)
	for i in beams.size():
		var a := TAU*i/beams.size()+age*.10
		beams[i].position = Vector3(sin(a),cos(a),0.)
		beams[i].rotation = Vector3(0.,0.,-a+.05*sin(age*2.1+i))
		beams[i].scale = Vector3(1.25,1.45*(1.+.07*sin(age*2.4+i*1.7)),1.25)
	for i in toys.size():
		var k := i-2.5
		var turned := smoothstep(0.,1.,(age-TURN-.12*i)/.6)
		var joy := smoothstep(0.,.5,age-TURN-.6-.12*i)
		var hop := absf(sin(age*4.2+i*1.1))*.24*joy
		var toy := toys[i]
		# In a half circle, so that nobody stands in front of anybody.
		toy.position = Vector3(k*1.08,hop,.7+.26*absf(k))
		toy.rotation.y = lerpf(PI-k*.10,-k*.12,turned)
		toy.scale = Vector3(1.+.03*sin(age*8.4+i),1.-.03*sin(age*8.4+i),1.)*1.12
		heads[i].rotation = Vector3(-.28*(1.-turned)+.05*sin(age*2.1+i),.12*sin(age*.9+i*2.)*turned,.07*sin(age*2.3+i))
		arms[i].rotation = Vector3(-.2*joy,0.,(1.05+.35*sin(age*7.+i))*joy)

func draw() -> void:
	var frame := get_viewport().get_visible_rect().size
	var fade := 1.-smoothstep(.0,1.3,age)
	var title := "Good morning"
	var pop := smoothstep(2.3,2.75,age)
	if pop > 0.:
		var big := int(84.*(pop+.10*sin(PI*pop)))
		Trim.glow(sheet,Trim.TITLE,Vector2((frame.x-Trim.wide(Trim.TITLE,title,big))*.5,112.),title,big,Color("fff3c4"))
	for part in [["The sun is back where it belongs, and you brought it there.",smoothstep(3.3,3.8,age)*(1.-smoothstep(CARD+1.6,CARD+2.,age))],["The Sun Is Loaded   ·   Thank you for playing",smoothstep(CARD+2.1,CARD+2.6,age)]]:
		if part[1] > 0.:
			var words: String = part[0]
			Trim.glow(sheet,Trim.BOLD,Vector2((frame.x-Trim.wide(Trim.BOLD,words,22))*.5,154.),words,22,Color(Trim.CREAM,part[1]))
	if age >= CARD:
		var box := card()
		box.position.y += 240.*(1.-smoothstep(0.,.35,age-CARD))
		var hero: Dictionary = Heroes.ALL[int(tale.get("who",0))]
		Trim.panel(sheet,box,26,hero.hue,Color("2a2168f7"))
		var x := box.position.x+30.
		var y := box.position.y
		var name_: String = hero.name
		Trim.say(sheet,Trim.TITLE,Vector2(x,y+48.),name_,36,hero.hue.lerp(Color.WHITE,.25))
		Trim.say(sheet,Trim.BOLD,Vector2(x+Trim.wide(Trim.TITLE,name_,36)+16.,y+46.),"did it on day %d   ·   seed %s" % [tale.get("day",8),tale.get("seed","")],19,Trim.PALE)
		var sums := numbers()
		for i in sums.size():
			var at := Vector2(x+(i%3)*196.,y+92.+floorf(i/3.)*52.)
			Trim.say(sheet,Trim.TITLE,at,sums[i][0],28,Trim.CREAM)
			Trim.say(sheet,Trim.BOLD,at+Vector2(0.,20.),sums[i][1],15,Trim.MIST)
	if fade > 0.:
		sheet.draw_rect(Rect2(Vector2.ZERO,frame),Color(1.,.97,.86,fade))
	if leaving >= 0.:
		sheet.draw_rect(Rect2(Vector2.ZERO,frame),Color(Trim.NIGHT,smoothstep(0.,.5,leaving)))

func numbers() -> Array:
	var long := int(tale.get("seconds",0))
	var clock := "%d:%02d h" % [long/3600,long/60%60] if long >= 3600 else "%d:%02d min" % [long/60,long%60]
	return [[Trim.commas(int(tale.get("beaten",0))),"monsters beaten"],[str(int(tale.get("bosses",0))),"bosses beaten"],[clock,"played"],
		[Trim.commas(int(tale.get("dealt",0))),"damage done"],[str(int(tale.get("hurt",0))),"times you were hit"],[str(int(tale.get("pills",0))),"pills taken"]]
