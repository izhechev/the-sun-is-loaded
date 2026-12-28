extends Node3D
# What your items do to a monster: the ice around it, the fire on it, the needles in it and the light that jumps to the next one.
const Decor := preload("res://decor.gd")
const Shapes := preload("res://shapes.gd")
const LEAP := .30       # how long a jump of light stays
const COLOURS := [Color("ff5a6a"),Color("ffc83a"),Color("6af08a"),Color("5ab4ff"),Color("c07aff")]

var ribbon := ImmediateMesh.new()
var leaps: Array[Dictionary] = []
var blocks: Array[MeshInstance3D] = []
var flames: Array[Node3D] = []
var needles: Array[MeshInstance3D] = []
var thorn_age := 9.
var thorn_at := Vector3.ZERO
var melting: Array[float] = []
var syrups: Array[MeshInstance3D] = []

func _ready() -> void:
	var light := MeshInstance3D.new()
	light.mesh = ribbon
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://contrail.gdshader")
	light.material_override = paint
	light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light.custom_aabb = AABB(Vector3(-9,-2,-9),Vector3(18,9,18))
	add_child(light)
	var spike := CylinderMesh.new()
	spike.top_radius = .002
	spike.bottom_radius = .020
	spike.height = .20
	spike.radial_segments = 8
	for i in 14:
		var needle := Shapes.model(self,spike,Vector3.ZERO,"f4ffe0")
		needle.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		needle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		needle.hide()
		needles.append(needle)

# One seat more: its ice and its fire.
func furnish() -> void:
	var cube: Node3D = preload("res://art/ice_block.glb").instantiate()
	var block: MeshInstance3D = cube.find_children("*","MeshInstance3D",true,false)[0]
	block.get_parent().remove_child(block)
	block.owner = null
	cube.free()
	add_child(block)
	block.material_override = Decor.finish("Ice")
	block.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	block.hide()
	blocks.append(block)
	melting.append(9.)
	var fire := Node3D.new()
	add_child(fire)
	for i in 4:
		var a: float = [2.6,.6,.35,1.9][i]
		Decor.flame(fire,Vector3(.86*cos(a),[-.55,.35,-.25,.75][i],.86*sin(a)),Vector2(.50,.78)*(1.-.14*(i%2)))
	fire.hide()
	flames.append(fire)
	var jar: Node3D = preload("res://art/syrup.glb").instantiate()
	var syrup: MeshInstance3D = jar.find_children("*","MeshInstance3D",true,false)[0]
	syrup.get_parent().remove_child(syrup)
	syrup.owner = null
	jar.free()
	add_child(syrup)
	syrup.material_override = Decor.finish("Gloss",{"glow":.30,"velvet":.5,"gleam":.7})
	syrup.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	syrup.hide()
	syrups.append(syrup)

func clear() -> void:
	leaps.clear()
	ribbon.clear_surfaces()
	thorn_age = 9.
	for item in blocks+flames+needles+syrups:
		item.hide()
	for i in melting.size():
		melting[i] = 9.

# Every frame: where the monster is, and whether it is frozen or on fire.
func hold(i: int, at: Vector3, girth: Vector3, ice: float, burning: bool, sticky := 0.) -> void:
	while blocks.size() <= i:
		furnish()
	var block := blocks[i]
	if ice > 0.:
		block.show()
		block.position = at-Vector3.UP*girth.y*.12
		melting[i] = 0.
		# The last half second it gets thin.
		block.scale = Vector3.ONE*maxf(girth.x,girth.y)*1.28
		block.material_override.set_shader_parameter("grown",.45+.55*smoothstep(0.,.5,ice))
	flames[i].visible = burning and ice <= 0.
	flames[i].position = at
	flames[i].scale = Vector3(girth.x,girth.y,girth.z).max(Vector3.ONE*.1)
	# Honey runs down from its head, and at the end it drips off.
	syrups[i].visible = sticky > 0. and girth != Vector3.ZERO
	syrups[i].position = at+Vector3.UP*girth.y*(.34-.35*smoothstep(.4,0.,sticky))
	syrups[i].scale = (Vector3(girth.x*1.42,girth.y*1.15,girth.z*1.42)*smoothstep(0.,.35,sticky)).max(Vector3.ONE*.01)

func freeze(i: int, at: Vector3) -> void:
	while blocks.size() <= i:
		furnish()
	blocks[i].position = at
	blocks[i].rotation = Vector3(.06,.35*(1. if i%2 else -1.),.05)

func melt(i: int) -> void:
	if i < melting.size() and melting[i] < 1.:
		melting[i] = 1.

func prick(at: Vector3) -> void:
	thorn_at = at
	thorn_age = 0.

func jump(from: Vector3, to: Vector3) -> void:
	leaps.append({"from":from,"to":to,"age":0.})

func advance(dt: float) -> void:
	for i in blocks.size():
		if melting[i] >= 1. and blocks[i].visible:
			# It bursts outward and is gone.
			melting[i] += dt*5.
			var t := melting[i]-1.
			blocks[i].scale *= 1.+dt*2.4
			blocks[i].material_override.set_shader_parameter("grown",maxf(0.,.6*(1.-t)))
			blocks[i].visible = t < 1.
	if thorn_age < .5:
		thorn_age += dt
		for i in needles.size():
			var needle := needles[i]
			var t := thorn_age/.45
			needle.visible = t < 1.
			var a := i*2.399963
			var y := 1.-2.*(i+.5)/needles.size()
			var way := Vector3(cos(a)*sqrt(1.-y*y),y,sin(a)*sqrt(1.-y*y))
			needle.position = thorn_at+way*(.35+1.1*sqrt(minf(1.,t)))
			needle.quaternion = Quaternion(Vector3.UP,way)
			needle.scale = Vector3.ONE*maxf(.01,1.-t*t)
	if leaps.is_empty():
		return
	ribbon.clear_surfaces()
	for leap in leaps.duplicate():
		leap.age += dt
		if leap.age >= LEAP:
			leaps.erase(leap)
			continue
		draw(leap)

# A small rainbow from one to the other: five threads side by side, quick at the start and gone at once.
func draw(leap: Dictionary) -> void:
	var t: float = leap.age/LEAP
	var head := minf(1.,t*3.2)
	var tail := smoothstep(.35,1.,t)
	var span: Vector3 = leap.to-leap.from
	var eye := get_viewport().get_camera_3d()
	if not eye or span.length() < .01:
		return
	var across := span.cross(eye.global_position-(leap.from+leap.to)*.5).normalized()
	for k in COLOURS.size():
		var tone: Color = COLOURS[k].srgb_to_linear()
		ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 17:
			var u := lerpf(tail,head,i/16.)
			var point: Vector3 = leap.from+span*u+Vector3.UP*.55*sin(PI*u)+across*(k-2.)*.050
			tone.a = sin(PI*clampf(i/16.,.02,.98))
			for side in [-1.,1.]:
				ribbon.surface_set_color(tone*Color(1.6,1.6,1.6,1.))
				ribbon.surface_set_uv(Vector2(.76,.5))   # clear of the pale stripe in the middle
				ribbon.surface_add_vertex(point+across*side*.026)
		ribbon.surface_end()
