extends Node3D
const Shapes = preload("res://shapes.gd")
var lid := Node3D.new()
var chest := Node3D.new()
var jewel := Node3D.new()
var rays := Node3D.new()
var age := 0.
var cursed := false
var open := 0.
var room := Node3D.new()
var lights: Array[MeshInstance3D] = []

func part(parent: Node3D, mesh: Mesh, p: Vector3, color: String) -> MeshInstance3D:
	var piece := Shapes.model(parent,mesh,p,"ffffff" if color=="glow" else color)
	var mat: StandardMaterial3D = piece.material_override
	mat.roughness = .42
	if color == "glow":
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lights.append(piece)
		mat.albedo_color = Color(2.,1.,.35)
	elif color == "ffc266":
		mat.metallic = .4
	return piece

func box(parent: Node3D, at: Vector3, size: Vector3, tint: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return part(parent,mesh,at,tint)

func band(parent: Node3D, at: Vector3, low: float, high: float, h: float, tint: String, sides := 12) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = sides
	mesh.height = h
	mesh.bottom_radius = low
	mesh.top_radius = high
	return part(parent,mesh,at,tint)

func ring(parent: Node3D, at: Vector3, radius: float, w: float, tint: String) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius-w
	mesh.outer_radius = radius+w
	return part(parent,mesh,at,tint)

func _ready() -> void:
	add_child(room)
	add_child(chest)
	add_child(jewel)
	add_child(rays)
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(26.,26.)
	part(room,floor_mesh,Vector3.ZERO,"211938")
	for radius in [1.32,1.42,3.8,3.9,4.35,6.6]:
		ring(room,Vector3(0,.01,2.4),radius,.018,"ffc266")
	for i in 36:
		var a := i*TAU/36.
		var at := Vector3(sin(a),0,cos(a))
		var tile := box(room,at*4.12+Vector3(0,.018,2.4),Vector3(.22,.024,.22),"glow")
		tile.rotation.y = a+PI*.25
	for i in 18:
		var a := (i-8.5)*.229
		var axis := Vector3(sin(a),0,-cos(a))
		var wall := box(room,axis*8.6+Vector3(0,3.3,2.5),Vector3(2.12,8.,.5),"38214c")
		wall.rotation.y = -a
		var base := axis*7.4+Vector3(0,0,2.5)
		band(room,base+Vector3.UP*3.1,.42,.31,6.2,"483358")
		for y in [.34,.6,3.9,4.1,5.88]:
			band(room,base+Vector3.UP*y,.49,.49,.093,"ffc266")
		band(room,base+Vector3.UP*2.24,.434,.434,.055,"glow")
		var tip := axis*5.7+Vector3(0,0,2.5)
		band(room,tip+Vector3.UP*.43,.33,.18,.86,"9c5356")
		band(room,tip+Vector3.UP*.91,.15,.37,.14,"ffc266")
		band(room,tip+Vector3.UP*1.22,.16,0.,.48,"glow",5)
	rays.position = Vector3(0,2.4,-3.85)
	for r in [1.65,1.74,2.32]:
		ring(rays,Vector3.ZERO,r,.026,"glow").rotation.x=PI*.5
	for i in 32:
		var a := TAU*i/32.
		var spoke := band(rays,Vector3(cos(a),sin(a),0)*2.,.066,.0,.82 if i%2 else .46,"ffc266",4)
		spoke.rotation.z=a-PI*.5
	var lamp := OmniLight3D.new()
	lamp.name = "VaultLight"
	lamp.omni_range = 12.
	lamp.light_energy = 8.
	lamp.position = Vector3(0,3.85,3.55)
	add_child(lamp)
	var rim := OmniLight3D.new()
	rim.position = Vector3(0,2.,-2.)
	rim.omni_range = 8.
	rim.light_energy = 9.
	rim.name = "Rim"
	add_child(rim)
	chest.position = Vector3(0,.76,2.42)
	band(room,Vector3(0,.24,2.42),1.11,1.,.48,"483455")
	band(room,Vector3(0,.47,2.42),1.03,1.03,.042,"glow")
	box(chest,Vector3.ZERO,Vector3(1.48,.58,.86),"8d3923")
	for y in [-.24,.25]:
		box(chest,Vector3(0,y,0),Vector3(1.55,.085,.93),"ffc266")
	for x in [-.62,.62]:
		box(chest,Vector3(x,0,0),Vector3(.122,.62,.94),"ffc266")
	box(chest,Vector3(0,.29,0),Vector3(1.31,.04,.78),"glow")
	chest.add_child(lid)
	lid.position = Vector3(0,.31,-.42)
	band(lid,Vector3(0,.0,.42),.45,.45,1.49,"b14a24").rotation.z=PI*.5
	for x in [-.66,.0,.66]:
		band(lid,Vector3(x,.0,.42),.471,.471,.106,"ffc266").rotation.z=PI*.5
	box(lid,Vector3(0,.0,.91),Vector3(.24,.24,.055),"glow").rotation.z=PI*.25
	for side in [-1,1]:
		for i in 5:
			var p := Vector3(side*(2.45+.53*i),.0,.38-i*.46)
			var h := 1.7+.61*sin(i*4.3)
			var shard := band(jewel,p+Vector3.UP*h*.5,.39,.0,h,"ba58e9",5)
			shard.rotation.z=side*(.23+.32*sin(i*2.))
	var stone := Node3D.new()
	stone.name = "Stone"
	jewel.add_child(stone)
	band(stone,Vector3.UP*.36,.51,.0,.72,"e668ff",5)
	band(stone,Vector3.DOWN*.36,.0,.51,.72,"a71bd6",5)
	ring(stone,Vector3.ZERO,.56,.026,"glow")
	ring(stone,Vector3.ZERO,.79,.016,"ffc266").rotation.z=.64
	hide()

func enter(dark: bool, claimed: bool) -> void:
	show()
	cursed = dark
	chest.visible = not dark
	jewel.visible = dark
	age = 0.
	open = 1. if claimed else .0
	for light in lights:
		light.material_override.albedo_color = Color(1.56,.23,2.7) if dark else Color(2.6,1.02,.16)
	$VaultLight.light_color = Color("d599ff") if dark else Color("ffdf88")
	$Rim.light_color = Color("f72eff") if dark else Color("ff7920")

func animate(dt: float, claimed: bool) -> void:
	age += dt
	rays.rotation.z = age*.08
	if claimed:
		open = minf(1.,open+dt*1.38)
	lid.rotation.x = -1.96*smoothstep(.0,.48,open)
	chest.position.y = .76-2.25*smoothstep(.30,1.,open)
	var stone := jewel.get_node("Stone") as Node3D
	stone.position = Vector3(0,1.68+.086*sin(age*2.6),2.42)
	stone.rotation.y = .79*age
	stone.scale = Vector3.ONE*(1.-.999*open)
