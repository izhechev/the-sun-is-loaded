extends Node3D
# The secret room, behind the one hollow rock of the floor: a picture palace where the film still runs. The set is modelled in Sculpt/cinema.py.
const Decor := preload("res://decor.gd")
const SEATS := [[-3.35,3.9],[-4.35,3.9],[-2.35,5.75],[-3.35,5.75],[-4.35,5.75],[-2.35,7.6],[-3.35,7.6],[-4.35,7.6],
	[2.35,3.9],[3.35,3.9],[4.35,3.9],[2.35,5.75],[3.35,5.75],[4.35,5.75],[2.35,7.6],[3.35,7.6],[4.35,7.6]]
const FLAKES := 90
var sky := Sky.new()
var film := ShaderMaterial.new()
var room: Node3D
var bag: Node3D
var heap: Node3D
var light: OmniLight3D
var beam: MeshInstance3D
var burst := 9.
var age := 0.
var full := true
var flakes := MultiMeshInstance3D.new()
var ways: Array[Vector3] = []

func _ready() -> void:
	Decor.plane(self,Vector2(11.,16.),Vector3(0,.004,2.6),preload("res://carpet.gdshader"))
	room = Decor.place(self,preload("res://art/cinema.glb"),{},{"Glow":{"power":1.35},"Cloth":{"velvet":.7},"Snow":{"glow":.10,"velvet":.30,"rough":.70}})
	bag = room.find_child("Bag",true,false)
	heap = room.find_child("Heap",true,false)
	var spots := []
	for seat in SEATS:
		spots.append(Decor.spot(Vector3(seat[0],0.,seat[1])))
	Decor.scatter(self,preload("res://art/seat.glb"),spots,{"Cloth":{"velvet":.7}})
	var sheet := QuadMesh.new()
	sheet.size = Vector2(6.24,3.58)
	var screen := MeshInstance3D.new()
	screen.mesh = sheet
	film.shader = preload("res://film.gdshader")
	screen.material_override = film
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(screen)
	screen.position = Vector3(0,3.15,-4.94)
	beam = Decor.beam(self,Vector3(0,4.04,8.9),Vector3(0,3.2,-4.7),.11,2.35,Vector3(.86,.90,1.),.085)
	light = Decor.lamp(self,Vector3(0,3.1,-2.6),"e8ecff",3.,9.5)
	for spot in [Vector3(-4.7,2.7,-1.1),Vector3(4.7,2.7,-1.1),Vector3(-4.7,2.7,2.9),Vector3(4.7,2.7,2.9),Vector3(-4.7,2.7,6.9),Vector3(4.7,2.7,6.9)]:
		Decor.lamp(self,spot,"ffb860",1.5,3.6)
	Decor.lamp(self,Vector3(2.6,2.3,1.3),"ffd8a0",1.5,2.8)
	Decor.lamp(self,Vector3(0,3.4,4.6),"ffc8d8",1.5,6.5)
	Decor.lamp(self,Vector3(0,2.6,8.6),"c8a0ff",1.3,4.5)
	var spot := SpotLight3D.new()
	spot.spot_range = 9.
	spot.spot_angle = 24.
	spot.light_color = Color("fff0c8")
	spot.light_energy = 6.
	spot.shadow_enabled = true
	spot.shadow_blur = 2.6
	add_child(spot)
	spot.look_at_from_position(Vector3(.8,5.6,5.4),Vector3(0,.7,2.42))
	var air := ShaderMaterial.new()
	air.shader = preload("res://room_sky.gdshader")
	air.set_shader_parameter("warm",Vector3(1.5,.80,.50))
	air.set_shader_parameter("cool",Vector3(.07,.03,.12))
	sky.sky_material = air
	# What flies when you take the treasure out of the bag.
	var corn: Node3D = preload("res://art/popcorn.glb").instantiate()
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = corn.find_child("Bit",true,false).find_children("*","MeshInstance3D",true,false).filter(func(part: MeshInstance3D) -> bool: return part.mesh.surface_get_material(0).resource_name == "Snow")[0].mesh
	corn.free()
	many.instance_count = FLAKES
	flakes.multimesh = many
	flakes.material_override = Decor.finish("Snow",{"glow":.14,"velvet":.30,"rough":.7})
	flakes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flakes.custom_aabb = AABB(Vector3(-6,-1,-6),Vector3(12,9,12))
	add_child(flakes)
	flakes.position = Vector3(0,1.05,2.42)
	flakes.hide()
	var dice := RandomNumberGenerator.new()
	dice.seed = 12
	for i in FLAKES:
		var a := i*2.39996
		var out := dice.randf_range(.5,2.6)
		# Up and to all sides, but not into your face.
		ways.append(Vector3(cos(a)*out,dice.randf_range(3.2,7.4),sin(a)*out*(1. if sin(a) < 0. else .34)))
	hide()

func enter(claimed: bool, _taken := true) -> void:
	show()
	age = 0.
	burst = 9.
	full = not claimed
	heap.visible = full
	flakes.visible = claimed
	bag.scale = Vector3.ONE
	if claimed:
		scatter(9.)

func animate(dt: float, claimed: bool, _taken := true) -> void:
	age += dt
	burst += dt
	if claimed and full:
		full = false
		burst = 0.
		heap.hide()
		flakes.show()
	# The bag trembles as long as it is full: something in there wants out. Then it jumps once.
	var hop := exp(-burst*5.)*sin(burst*24.)
	bag.scale = Vector3(1.-.10*hop,1.+.16*hop,1.-.10*hop) if burst < 2. else Vector3(1.,1.+.012*sin(age*7.)*float(full),1.)
	if burst < 4.:
		scatter(burst)
	# The room gets brighter and darker with the film.
	var frame := floorf(Time.get_ticks_msec()*.012)
	light.light_energy = 2.5+.55*sin(frame*1.7)+.35*sin(frame*3.1+1.)
	beam.material_override.set_shader_parameter("power",.085+.015*sin(frame*2.3))

# Popcorn rains on everything and stays there.
func scatter(t: float) -> void:
	for i in FLAKES:
		var v := ways[i]
		var land := (v.y+sqrt(v.y*v.y+2.*9.*1.0))/9.
		var u := minf(t,land)
		var at := v*u-Vector3.UP*4.5*u*u
		at.y = maxf(at.y,-.98)
		var size := .34+.26*fposmod(i*.618,1.)
		flakes.multimesh.set_instance_transform(i,Transform3D(Basis.from_euler(Vector3(i+u*6.,i*2.,u*4.)).scaled(Vector3.ONE*size*smoothstep(0.,.08,t)),at))
