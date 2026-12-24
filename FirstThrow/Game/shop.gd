extends Node3D
const Decor := preload("res://decor.gd")
const Health = preload("res://health.gd")
const Trim := preload("res://trim.gd")
const Goods := preload("res://goods.gd")
const STOCK := ["Heart", "Shield", "Twinflare", "Mystery pill"] + Health.NAMES
const PRICES := [2,3,5,1,2,2,2,2,2,2]
const DETAILS := ["Heals one heart", "Blocks one hit", "Doubles damage on the return", "Could be anything"]
const TRAY := Vector3(-.28,1.47,1.70)
var menu := Control.new()
var selection := 0
var note := ""
var coins := 0
var wares := {}
var head: Node3D
var keeper: Node3D
var rest := Vector3.ZERO
var nod := 0.
var face := preload("res://evil_face.gd").new()
var mood := preload("res://menace.gd").new(2)
var sky := Sky.new()
var smoke: Array[MeshInstance3D] = []
var age := 0.

func enter(open: bool) -> void:
	visible = open
	menu.visible = open
	selection = 0
	note = ""
	if open:
		present()
	menu.queue_redraw()

func handle(key: Key, h: Health) -> bool:
	if not visible or h.level != Health.SHOP:
		return false
	note = ""
	if key == KEY_UP or key == KEY_DOWN:
		selection = wrapi(selection+(1 if key == KEY_DOWN else -1),0,STOCK.size())
		present()
	else:
		var price: int = PRICES[selection]
		if h.coins < price:
			note = "Not enough coins"
		elif selection == 0 and not h.collect(true):
			note = "Hearts already full"
		elif selection in [1,2] and not h.take(Health.SHIELD if selection == 1 else Health.FLARE):
			note = "Item slot full"
		elif selection >= 3 and h.all_clear():
			note = "No fights left"
		elif selection >= 3 and h.pocket >= 0:
			note = "Pocket full"
		else:
			if selection >= 3:
				h.pocket = randi_range(0,Health.NAMES.size()-1) if selection == 3 else selection-4
			h.coins -= price
			nod = .55
			note = "Bought "+(Health.NAMES[h.pocket] if selection >= 3 else STOCK[selection])
			menu.queue_redraw()
			return true
	menu.queue_redraw()
	return false

func count(owned: int) -> void:
	coins = owned
	menu.queue_redraw()

# What stands on the brass tray: the thing you are looking at in the list.
func present() -> void:
	for ware in wares.values():
		ware.hide()
	if not wares.has(selection):
		var kind: int = Health.PILL if selection >= 3 else [1,Health.SHIELD,Health.FLARE][selection]
		var ware := Goods.make(kind,maxi(0,selection-3))
		add_child(ware)
		ware.position = TRAY
		ware.scale = Vector3.ONE*.92
		wares[selection] = ware
	wares[selection].show()

func draw_menu() -> void:
	const WIDE := 306.
	Trim.panel(menu,Rect2(0,0,WIDE,532),20,Color("b9d96a"),Color("0b221ef2"))
	Trim.say(menu,Trim.TITLE,Vector2(22,44),"The Green Room",27,Color("e9f7c9"))
	Trim.coin(menu,Vector2(WIDE-52.,35),9.5)
	Trim.say(menu,Trim.BOLD,Vector2(WIDE-37.,41.5),str(coins),19,Trim.CREAM)
	menu.draw_line(Vector2(22,60),Vector2(WIDE-22.,60),Color("b9d96a55"),1.)
	for i in STOCK.size():
		var y := 72.+i*35.5
		var here := i == selection
		var able: bool = coins >= PRICES[i]
		if here:
			menu.draw_style_box(Trim.box(Color("c6ea72"),11,Color("f0ffc2")),Rect2(12,y,WIDE-24.,33))
		elif i%2 == 1:
			menu.draw_style_box(Trim.box(Color("ffffff08"),11),Rect2(12,y,WIDE-24.,33))
		var ink := Color("17301c") if here else (Trim.CREAM if able else Color(Trim.MIST,.62))
		var at := Vector2(36,y+16.5)
		match i:
			0: Trim.heart(menu,at,11.)
			1: Trim.shield(menu,at,10.)
			2: Trim.flare(menu,at,11.5)
			_: Trim.capsule(menu,at,11.5,Goods.CAPS[i-3])
		if i == 3:
			menu.draw_string(Trim.BOLD,at+Vector2(-8,5.5),"?",HORIZONTAL_ALIGNMENT_CENTER,16,15,Color("1a2838"))
		Trim.say(menu,Trim.BOLD,Vector2(58,y+23.),STOCK[i],18,ink)
		Trim.coin(menu,Vector2(WIDE-52.,y+16.5),7.5,able or here)
		Trim.say(menu,Trim.BOLD,Vector2(WIDE-39.,y+23.),str(PRICES[i]),18,ink)
	menu.draw_line(Vector2(22,438),Vector2(WIDE-22.,438),Color("b9d96a55"),1.)
	var detail: String = DETAILS[selection] if selection < 4 else Health.FEEL[selection-4]
	Trim.say(menu,Trim.TEXT,Vector2(22,463),note if note else detail,17,Trim.PALE if note else Trim.MIST)
	var x := 22.
	for cap in ["↑","↓"]:
		x += Trim.key(menu,Vector2(x,484),cap,25.)+4.
	Trim.say(menu,Trim.TEXT,Vector2(x+5.,502),"Pick",16,Trim.CREAM)
	x += Trim.wide(Trim.TEXT,"Pick",16)+20.
	x += Trim.key(menu,Vector2(x,484),"E",25.)+4.
	Trim.say(menu,Trim.TEXT,Vector2(x+5.,502),"Buy",16,Trim.CREAM)
	if selection >= 3:
		x += Trim.wide(Trim.TEXT,"Buy",16)+20.
		x += Trim.key(menu,Vector2(x,484),"Q",25.)+4.
		Trim.say(menu,Trim.TEXT,Vector2(x+5.,502),"Take",16,Trim.CREAM)

func place() -> void:
	menu.position = Vector2(get_viewport().get_visible_rect().size.x-332.,34.)

func _ready() -> void:
	get_viewport().size_changed.connect(place)
	place()
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.draw.connect(draw_menu)
	menu.hide()
	var ground := PlaneMesh.new()
	ground.size = Vector2(12.,13.)
	var parquet := MeshInstance3D.new()
	parquet.mesh = ground
	var oak := ShaderMaterial.new()
	oak.shader = preload("res://parquet.gdshader")
	parquet.material_override = oak
	parquet.position = Vector3(0,.004,3.75)
	add_child(parquet)
	var room := Decor.place(self,preload("res://art/green_room.glb"),{},{"Glow":{"power":2.1,"flicker":.03}})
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
		white.albedo_color = Color("f0c4b4")
		white.roughness = .2
		ball.material_override = white
		head.add_child(ball)
		ball.position = eye
		face.add_eye(head,eye,Vector3(.158,.150,.118),Color(.36,.20,.05),face.leather(),Color("9c5932"),Color("4a2214"))
	var air := ShaderMaterial.new()
	air.shader = preload("res://room_sky.gdshader")
	air.set_shader_parameter("warm",Vector3(1.6,.86,.32))
	air.set_shader_parameter("cool",Vector3(.03,.10,.07))
	sky.sky_material = air
	for spot in [Vector3(-.62,2.82,1.95),Vector3(2.02,2.82,1.95)]:
		Decor.lamp(self,spot,"ffb765",2.2,4.2)
	Decor.lamp(self,Vector3(.64,2.7,-1.2),"ffab4a",2.4,4.)
	Decor.lamp(self,Vector3(-3.4,3.0,4.6),"ffb765",2.6,6.)
	Decor.lamp(self,Vector3(4.2,3.0,4.6),"ffb765",2.6,6.)
	Decor.lamp(self,Vector3(5.1,2.8,3.0),"54f0c0",1.2,2.6)
	Decor.lamp(self,Vector3(0,3.4,8.2),"ffc27a",2.0,6.)
	var key := SpotLight3D.new()
	key.spot_range = 9.
	key.spot_angle = 34.
	key.light_color = Color("ffe2b8")
	key.light_energy = 7.5
	key.shadow_enabled = true
	key.shadow_blur = 1.8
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
	if wares.has(selection):
		wares[selection].rotation.y = age*.9
		wares[selection].position.y = TRAY.y+.018*sin(age*1.7)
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
