extends Node3D
const Shapes = preload("res://shapes.gd")
const Health = preload("res://health.gd")
const STOCK := ["Heart", "Shield", "Twinflare", "Mystery pill"] + Health.NAMES
const PRICES := [2,3,5,1,2,2,2,2,2,2]
const DETAILS := ["Heal one heart", "Block one hit", "Double return damage", "Random effect   ·   Q"]
var menu := Control.new()
var selection := 0
var note := ""
var head := Node3D.new()
var smoke: Array[MeshInstance3D] = []
var age := 0.

func enter(open: bool) -> void:
	visible = open
	menu.visible = open
	selection = 0
	note = ""
	menu.queue_redraw()

func handle(key: Key, h: Health) -> bool:
	if not visible or h.level != Health.SHOP:
		return false
	note = ""
	if key == KEY_UP or key == KEY_DOWN:
		selection = wrapi(selection+(1 if key == KEY_DOWN else -1),0,STOCK.size())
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
			note = "Bought "+(Health.NAMES[h.pocket] if selection >= 3 else STOCK[selection])
			menu.queue_redraw()
			return true
	menu.queue_redraw()
	return false

func label(text: String, x: int, y: int, size: int, color: String) -> void:
	menu.draw_string(ThemeDB.fallback_font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(color))

func draw_menu() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("092824f7")
	box.set_border_width_all(2)
	box.border_color = Color("deae67")
	box.set_corner_radius_all(19)
	menu.draw_style_box(box,Rect2(0,0,295,514))
	label("Green Room",19,40,27,"ffda8a")
	label("COINS",225,39,14,"ffda8a")
	for i in STOCK.size():
		var y := 79+i*35
		if i == selection:
			menu.draw_rect(Rect2(10,y-25,275,33),Color("b6ed81"))
		var ink := "10312d" if i == selection else "fff4d8"
		label(STOCK[i],20,y,20,ink)
		label(str(PRICES[i]),250,y,20,ink)
	var detail: String = DETAILS[selection] if selection < 4 else Health.FEEL[selection-4]+"   ·   Q"
	label(note if note != "" else detail,19,447,18,"ffce83")
	label("↑ ↓  Browse      E  Buy",19,487,20,"b6ed81")

func ball(parent: Node3D, at: Vector3, dims: Vector3, color: String) -> MeshInstance3D:
	var part := Shapes.ball(parent,at,1.,color)
	part.scale = dims
	return part

func box(at: Vector3, dims: Vector3, color: String) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dims
	Shapes.model(self,mesh,at,color)

func _ready() -> void:
	menu.position = Vector2(882,45)
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.draw.connect(draw_menu)
	menu.hide()
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35,-29,0)
	light.light_color = Color("ffe6bf")
	light.light_energy = 1.65
	add_child(light)
	box(Vector3(0,-.12,2),Vector3(32,.23,32),"55312e")
	for side in [-1,1]:
		box(Vector3(0,3,side*9),Vector3(20,9,.5),"143e36")
		box(Vector3(side*6,3,0),Vector3(.4,9,20),"143e36")
	box(Vector3(0,3,-2.5),Vector3(13,7,.25),"113431")
	for i in 12:
		box(Vector3(-5.5+i,2.1,-2.21),Vector3(.91,6,.22),"325c45")
	for i in 3:
		box(Vector3(0,.75+i*1.12,-1.62),Vector3(12,.14,.95),"824933")
		for j in 17:
			var at := Vector3((j-8)*.66,.86+i*1.12,-1.68)
			var jar := CylinderMesh.new()
			jar.top_radius = .16
			jar.bottom_radius = .23
			jar.height = .34+.12*((i+j)%3)
			Shapes.model(self,jar,at+Vector3.UP*jar.height*.5,["49bd81","ae5871","e68640","6e79bb"][(i+j*3)%4])
			box(at+Vector3.UP*jar.height,Vector3(.32,.08,.32),"d89a50")
	for j in 15:
		var lamp := ball(self,Vector3((j-7)*.53,3.98-.43*cos(j*1.2),-.4),Vector3.ONE*.085,"ffcc61")
		lamp.material_override.emission_enabled = true
		lamp.material_override.emission = Color(2.,.95,.16)
	box(Vector3(.75,.49,1.66),Vector3(2.85,1.,.52),"74412d")
	box(Vector3(.75,1.04,1.66),Vector3(3.05,.15,.69),"cc8742")
	box(Vector3(.75,.89,1.94),Vector3(2.87,.054,.04),"ffbb53")
	ball(self,Vector3(.64,1.12,.93),Vector3(.8,.71,.44),"704279")
	for side in [-1,1]:
		ball(self,Vector3(.64+side*.61,1.28,1.14),Vector3(.28,.29,.49),"734179")
		ball(self,Vector3(.64+side*.57,1.2,1.62),Vector3(.225,.135,.21),"c7764d")
	add_child(head)
	head.position = Vector3(.64,2.06,1.12)
	ball(head,Vector3.ZERO,Vector3(.656,.68,.52),"c97e55")
	for side in [-1,1]:
		for i in 6:
			ball(head,Vector3(side*(.53+.073*sin(i*3.)),.43-i*.15,.06),Vector3.ONE*.205,"3d2132")
		var eye := Vector3(.25*side,.03,.478)
		ball(head,eye,Vector3(.224,.146,.094),"f15757")
		ball(head,eye+Vector3(-.031,-.018,.083),Vector3(.074,.093,.028),"29162a")
		ball(head,eye+Vector3(-.059,.002,.107),Vector3.ONE*.019,"fffad7")
		ball(head,eye+Vector3(0,.103,.057),Vector3(.236,.109,.066),"b9674a").rotation.z = side*.11
		ball(head,eye+Vector3(0,.232,.023),Vector3(.19,.035,.038),"452333").rotation.z = side*.17
		ball(head,Vector3(side*.15,-.246,.486),Vector3(.183,.08,.08),"422030").rotation.z = -side*.24
	ball(head,Vector3(0,-.126,.54),Vector3(.119,.109,.126),"e78c61")
	ball(head,Vector3(0,-.343,.45),Vector3(.184,.036,.048),"431728").rotation.z = .19
	ball(head,Vector3(0,.506,.02),Vector3(.684,.45,.59),"338754")
	ball(head,Vector3(0,.383,.061),Vector3(.786,.129,.685),"83bd4c")
	ball(head,Vector3(0,.571,.596),Vector3(.131,.128,.03),"ffbd52")
	for i in range(-2,3):
		ball(head,Vector3(.035*i,.577-.012*abs(i),.628),Vector3(.018,.074,.009),"217544").rotation.z = -.55*i
	ball(head,Vector3(-.321,-.32,.596),Vector3(.255,.035,.04),"fff2d6").rotation.z = -.14
	ball(head,Vector3(-.558,-.287,.598),Vector3.ONE*.042,"ff531b")
	for i in 6:
		var puff := ball(head,Vector3.ZERO,Vector3.ONE*.05,"ccdbcc")
		puff.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		smoke.append(puff)

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	head.rotation.z = .055*sin(age*1.3)-.065
	head.position.y = 2.06+.026*sin(2.*age)
	for i in smoke.size():
		var u := fposmod(age*.52+i/6.,1.)
		var puff := smoke[i]
		puff.position = Vector3(-.56-.39*u+.055*sin(9.*u+age),-.27+u*1.12,.6)
		puff.scale = Vector3.ONE*(.025+.102*u)
		puff.material_override.albedo_color.a = .23*(1.-u)
