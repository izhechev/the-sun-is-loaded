extends Node3D
const Decor := preload("res://decor.gd")
const Health = preload("res://health.gd")
const Trim := preload("res://trim.gd")
const Goods := preload("res://goods.gd")
const Items := preload("res://items.gd")
const Keys := preload("res://keys.gd")
const Pills := preload("res://pills.gd")
const Satchel := preload("res://satchel.gd")
# From top to bottom: a heart, a shield, a corn kernel, three treasures that change every day, a mystery pill and three others, new ones every day.
const PRICE_HEART := 3
const PRICE_MYSTERY := 1
const PRICE_PILL := 2
const TREASURES := 3
const DEARER := .15
const BASICS := [Items.HEART,Items.SHIELD,Items.KERNEL]
const FIRST_PILL := 3+TREASURES
const PILLS := 3
const ROWS := FIRST_PILL+1+PILLS
const HIGH := 532.
const TRAY := Vector3(-.28,1.47,1.70)
const CRATE := Vector3(-.36,1.30,1.75)    # and in his storeroom he holds it out to you
var menu := Control.new()
var selection := 0
var note := ""
var bought := 0        # what you bought last, by number (items.gd)
var health: Health
var today := []        # the pills he has, by number (pills.gd)
var wares := {}
var head: Node3D
var keeper: Node3D
var rest := Vector3.ZERO
var nod := 0.
var face := preload("res://evil_face.gd").new()
var mood := preload("res://menace.gd").new(2)
var sky := Sky.new()
var smoke: Array[MeshInstance3D] = []
var away := false
var age := 0.

# `out` is when he sits in his storeroom and sells from there (dens/storeroom.gd): then only what he sells is in here.
func enter(open: bool, h: Health, out := false) -> void:
	health = h
	away = out
	for part in get_children():
		if part not in wares.values() and part is Node3D:
			part.visible = not out
	today = h.pills_today()
	visible = open
	menu.visible = open
	selection = 0
	note = ""
	if open:
		present()
	menu.queue_redraw()

# What a row sells, by number (items.gd).
func kind_of(i: int) -> int:
	if i < BASICS.size():
		return BASICS[i]
	return health.gifts[i-BASICS.size()+1] if i < FIRST_PILL else Items.PILL

func name_of(i: int) -> String:
	if i == 0:
		return "Heart"
	if i < FIRST_PILL:
		return Items.ALL[kind_of(i)].name
	return "Mystery pill" if i == FIRST_PILL else Pills.short(pill_of(i))

func line_of(i: int) -> String:
	if i == 0:
		return "Heals one heart"
	if i < FIRST_PILL:
		return Items.ALL[kind_of(i)].does
	return "Could be anything" if i == FIRST_PILL else ("MDMA. " if pill_of(i) >= Pills.MDMA else "")+Pills.ALL[pill_of(i)].feel

# Which pill a row sells, or below zero for the mystery.
func pill_of(i: int) -> int:
	return today[i-FIRST_PILL-1] if i > FIRST_PILL else -1

# He likes you, but not that much: everything gets dearer each time you buy it, until tomorrow.
func price_of(i: int) -> int:
	var price: int = PRICE_HEART
	if i in range(1,FIRST_PILL):
		price = Items.ALL[kind_of(i)].price
		if i >= BASICS.size():
			# Treasures cost more every day.
			price = roundi(price*(1.+DEARER*mini(health.day-1,9)))
	elif i >= FIRST_PILL:
		price = PRICE_MYSTERY if i == FIRST_PILL else PRICE_PILL
	price += health.sold.count(i)*(1 if i < BASICS.size() or i >= FIRST_PILL else 5)
	if health.charges(Items.SHOPPING_BAG) > 0:
		return 0
	return ceili(price*.5) if health.mod("half",0.) or health.sorry() else price

func handle(key: Key, h: Health) -> bool:
	if not visible or h.level != Health.SHOP:
		return false
	health = h
	note = ""
	var done := false
	if key == KEY_UP or key == KEY_DOWN:
		selection = wrapi(selection+(1 if key == KEY_DOWN else -1),0,ROWS)
		present()
	elif h.purse() < price_of(selection):
		note = "Not enough coins"
	elif selection == 0 and not h.collect(true):
		note = "Hearts already full"
	else:
		h.coins -= price_of(selection)
		if h.charges(Items.SHOPPING_BAG) > 0:
			h.used[Items.SHOPPING_BAG] = h.used.get(Items.SHOPPING_BAG,0)+1
		h.sold.append(selection)
		bought = kind_of(selection)
		note = "Bought "+name_of(selection)
		if selection >= FIRST_PILL:
			h.pocket.append(randi_range(0,Pills.ALL.size()-1) if selection == FIRST_PILL else pill_of(selection))
			note = "Bought "+Pills.short(h.pocket[-1])
		elif selection > 0:
			h.own(bought)
		nod = .55
		done = true
	menu.queue_redraw()
	return done

func count() -> void:
	menu.queue_redraw()

# What stands on the brass tray: the thing you are looking at in the list.
func present() -> void:
	for ware in wares.values():
		ware.hide()
	var kind := kind_of(selection)
	var pill := pill_of(selection)
	var key := kind*100+pill
	if not wares.has(key):
		var ware := Goods.make(kind,pill)
		add_child(ware)
		ware.position = tray()
		ware.scale = Vector3.ONE*.92
		wares[key] = ware
	wares[key].position = tray()
	wares[key].show()

func tray() -> Vector3:
	return CRATE if away else TRAY

func draw_menu() -> void:
	if not health:
		return
	const WIDE := 306.
	var coins := health.coins
	Trim.panel(menu,Rect2(0,0,WIDE,HIGH),24,Color("9be84a"),Color("14523af7"))
	Trim.say(menu,Trim.TITLE,Vector2(22,44),"Sorry! Half price" if health.sorry() else "The Green Room",27,Color("e9f7c9"))
	Trim.coin(menu,Vector2(WIDE-52.,35),9.5)
	Trim.say(menu,Trim.BOLD,Vector2(WIDE-37.,41.5),str(coins),19,Trim.CREAM)
	menu.draw_line(Vector2(22,60),Vector2(WIDE-22.,60),Color("9be84a55"),3.)
	for i in ROWS:
		var y := 70.+i*36.
		var here := i == selection
		var price := price_of(i)
		var able := health.purse() >= price
		if here:
			menu.draw_style_box(Trim.box(Color("c4f05a"),14),Rect2(12,y,WIDE-24.,34))
		elif i%2 == 1:
			menu.draw_style_box(Trim.box(Color("ffffff0c"),14),Rect2(12,y,WIDE-24.,34))
		var ink := Color("17301c") if here else (Trim.CREAM if able else Color(Trim.MIST,.62))
		var at := Vector2(36,y+17.)
		if i == 0:
			Trim.heart(menu,at,11.)
		elif i < FIRST_PILL:
			menu.draw_texture_rect(Goods.picture(kind_of(i)),Rect2(at-Vector2.ONE*15.,Vector2.ONE*30.),false)
		else:
			Satchel.pill_icon(menu,pill_of(i),at,29.)
		if i == FIRST_PILL:
			menu.draw_string(Trim.BOLD,at+Vector2(-8,5.5),"?",HORIZONTAL_ALIGNMENT_CENTER,16,15,Color("1a2838"))
		Trim.say(menu,Trim.BOLD,Vector2(58,y+23.5),name_of(i),18,ink)
		if price == 0:
			Trim.say(menu,Trim.BOLD,Vector2(WIDE-59.,y+23.5),"Free",18,ink)
			continue
		Trim.coin(menu,Vector2(WIDE-52.,y+17.),7.5,able or here)
		Trim.say(menu,Trim.BOLD,Vector2(WIDE-39.,y+23.5),str(price),18,ink)
	menu.draw_line(Vector2(22,HIGH-93.),Vector2(WIDE-22.,HIGH-93.),Color("9be84a55"),3.)
	var words := note if note else line_of(selection)
	Trim.say(menu,Trim.TEXT,Vector2(22,HIGH-68.),words,17 if Trim.wide(Trim.TEXT,words,17) < WIDE-40. else 15,Trim.PALE if note else Trim.MIST)
	var x := 22.
	for cap in ["↑","↓"]:
		x += Trim.key(menu,Vector2(x,HIGH-47.),cap,25.)+4.
	Trim.say(menu,Trim.TEXT,Vector2(x+5.,HIGH-29.),"Pick",16,Trim.CREAM)
	x += Trim.wide(Trim.TEXT,"Pick",16)+20.
	x += Trim.key(menu,Vector2(x,HIGH-47.),Keys.cap(KEY_E),25.)+4.
	Trim.say(menu,Trim.TEXT,Vector2(x+5.,HIGH-29.),"Buy",16,Trim.CREAM)
	if selection >= FIRST_PILL:
		x += Trim.wide(Trim.TEXT,"Buy",16)+20.
		x += Trim.key(menu,Vector2(x,HIGH-47.),Keys.cap(KEY_Q),25.)+4.
		Trim.say(menu,Trim.TEXT,Vector2(x+5.,HIGH-29.),"Take",16,Trim.CREAM)

func place() -> void:
	menu.position = Vector2(get_viewport().get_visible_rect().size.x-332.,26.)

func _ready() -> void:
	get_viewport().size_changed.connect(place)
	place()
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.draw.connect(draw_menu)
	menu.hide()
	Decor.plane(self,Vector2(12.,13.),Vector3(0,.004,3.75),preload("res://parquet.gdshader"))
	var room := Decor.place(self,preload("res://art/green_room.glb"),{},{"Glow":{"power":1.25,"flicker":.03},"Shade":{"glow":.30}})
	keeper = room.find_child("Keeper",true,false)
	head = room.find_child("Head",true,false)
	rest = head.position
	add_child(face)
	for side in [-1.,1.]:
		var eye := Vector3(.225*side,.075,.415)
		var ball := MeshInstance3D.new()
		ball.mesh = SphereMesh.new()
		ball.mesh.radius = 1.
		ball.mesh.height = 2.
		ball.scale = Vector3(.158,.150,.118)
		var white := StandardMaterial3D.new()
		white.albedo_color = Color("fff4ec")
		white.roughness = .2
		ball.material_override = white
		head.add_child(ball)
		ball.position = eye
		face.add_eye(head,eye,Vector3(.158,.150,.118),Color(.36,.20,.05),face.eyelid(),Color("f0a468"),Color("5a2a1a"))
	var air := ShaderMaterial.new()
	air.shader = preload("res://room_sky.gdshader")
	air.set_shader_parameter("warm",Vector3(1.6,.86,.32))
	air.set_shader_parameter("cool",Vector3(.03,.10,.07))
	sky.sky_material = air
	for spot in [Vector3(-.62,2.82,1.95),Vector3(2.02,2.82,1.95)]:
		Decor.lamp(self,spot,"ffd9a0",1.5,4.2)
	Decor.lamp(self,Vector3(.64,2.7,-1.2),"ffc070",1.4,4.)
	Decor.lamp(self,Vector3(-3.4,3.0,4.6),"ffd9a0",1.7,6.)
	Decor.lamp(self,Vector3(4.2,3.0,4.6),"ffd9a0",1.7,6.)
	Decor.lamp(self,Vector3(5.1,2.8,3.0),"54f0c0",1.2,2.6)
	Decor.lamp(self,Vector3(0,3.4,8.2),"ffd9a0",1.5,6.)
	var key := SpotLight3D.new()
	key.spot_range = 9.
	key.spot_angle = 34.
	key.light_color = Color("ffe2b8")
	key.light_energy = 4.2
	key.shadow_enabled = true
	key.shadow_blur = 2.6
	add_child(key)
	key.look_at_from_position(Vector3(-1.3,4.5,5.2),Vector3(.62,1.55,1.2))
	for i in 7:
		var puff := MeshInstance3D.new()
		var card := QuadMesh.new()
		puff.mesh = card
		var haze := ShaderMaterial.new()
		haze.shader = preload("res://smoke.gdshader")
		haze.set_shader_parameter("seed",float(i))
		puff.material_override = haze
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		head.add_child(puff)
		smoke.append(puff)

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	nod = maxf(0.,nod-dt)
	var viewer := get_viewport().get_camera_3d()
	# He takes his time: a slow sway, a slower blink, and one nod when you buy.
	var yes := sin(PI*clampf(1.-nod/.55,0.,1.)) if nod > 0. else 0.
	head.rotation = Vector3(.05*sin(age*.7)+.26*yes,0.,.055*sin(age*1.3)-.05)
	head.position = rest+Vector3(0,.022*sin(2.*age),0)
	keeper.scale.y = 1.+.006*sin(age*1.6)
	for ware in wares.values():
		if ware.visible:
			ware.rotation.y = age*.9
			ware.position.y = tray().y+.018*sin(age*1.7)
	if viewer:
		var to := viewer.global_position-head.global_position
		head.rotation.y = clampf(atan2(to.x,to.z),-.5,.5)*.75
		var blink := smoothstep(.10,.0,absf(fposmod(age,4.6)-.12))
		mood.lids = lerpf(.50+.04*sin(age*.5),1.,blink)
		mood.squint = .30
		mood.scowl = -.10
		mood.slit = 1.
		mood.grin = 0.
		face.express(mood,viewer.global_position)
	for i in smoke.size():
		var u := fposmod(age*.30+i/7.,1.)
		var puff := smoke[i]
		puff.position = Vector3(.42+.16*u+.05*sin(6.*u+age),-.34+u*1.35,.75)
		puff.scale = Vector3.ONE*(.05+.30*u)
		puff.material_override.set_shader_parameter("fade",smoothstep(0.,.14,u)*(1.-u)*.42)
