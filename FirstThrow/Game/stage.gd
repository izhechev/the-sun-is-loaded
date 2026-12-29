extends Node3D
# A room of another dimension: one set from Blender, a floor, a sky and a few lights. It has two looks.
# What belongs to one look only hangs on the nodes First and Second of its set (Sculpt/fairground.py).
const Decor := preload("res://decor.gd")
var sky := Sky.new()
var things := {}
var lamps := Lamps.new()
var only := [[],[]]
var worn := 0
var set_piece: Node3D

# All the lamps of a room. A look can turn all of them into another colour, or dim them.
class Lamps:
	var lights: Array[OmniLight3D] = []
	var own: Array = []
	var turn := Basis.IDENTITY:
		set(to):
			turn = to
			mix_()
	var power := 1.:
		set(to):
			power = to
			mix_()
	func mix_() -> void:
		for i in lights.size():
			var c := (own[i][0] as Color).srgb_to_linear()
			var v := (turn*Vector3(c.r,c.g,c.b)).max(Vector3.ZERO)
			lights[i].light_color = Color(v.x,v.y,v.z).linear_to_srgb()
			lights[i].light_energy = own[i][1]*power
			lights[i].visible = power > .01

func _ready() -> void:
	build()
	for i in 2:
		var part: Node3D = set_piece.find_child(["First","Second"][i],true,false)
		if part:
			only[i].append(part)
	things["Lamps"] = lamps
	hide()

func build() -> void:
	pass

func looks() -> Array:
	return [{},{}]

func wear(look: int) -> void:
	if look == 1:
		second()
	worn = look
	Decor.wear(things,looks(),look)
	for i in only.size():
		for part in only[i]:
			part.visible = i == look

# What only the second look needs is built the first time you see it.
func second() -> void:
	pass

func heaven(colours: Dictionary) -> void:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://moonrise.gdshader")
	for key in colours:
		paint.set_shader_parameter(key,colours[key])
	sky.sky_material = paint
	things["Sky"] = paint

func bring(file: String, extra := {}) -> void:
	var finishes := {}
	set_piece = Decor.place(self,load("res://art/%s.glb" % file),finishes,extra)
	things.merge(finishes)

func ground(pattern: int, colours: Dictionary, size := Vector2(60,60), at := Vector3(0,0,3.8)) -> void:
	colours["pattern"] = pattern
	things["Floor"] = Decor.plane(self,size,at,preload("res://fair_floor.gdshader"),colours)

# One light that throws shadows, and a second one from the other side.
func light(key: String, power: float, from: Vector3, fill: String, power2: float, from2: Vector3) -> void:
	for i in 2:
		var lamp := DirectionalLight3D.new()
		lamp.light_color = Color(key if i == 0 else fill)
		lamp.light_energy = power if i == 0 else power2
		lamp.shadow_enabled = i == 0
		lamp.shadow_bias = .04
		lamp.shadow_normal_bias = 1.
		lamp.shadow_blur = 3.
		lamp.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		lamp.directional_shadow_max_distance = 20.
		add_child(lamp)
		lamp.look_at_from_position(from if i == 0 else from2,Vector3(0,.4,1.6))
		things["Key" if i == 0 else "Fill"] = lamp

func glows(spots: Array) -> void:
	for spot in spots:
		lamps.lights.append(Decor.lamp(self,spot[0],spot[1],spot[2],spot[3]))
		lamps.own.append([Color(spot[1]),spot[2]])

func flakes(count: int, wide: float, looks_: Dictionary, corner := Vector3(-9,-.1,-7), span := Vector3(18,6.5,19)) -> MultiMeshInstance3D:
	var sheet := QuadMesh.new()
	sheet.size = Vector2(wide,wide*(.76 if looks_.get("petal",false) else 1.))
	return Decor.drift(self,sheet,count,corner,span,looks_)

# All colours turned by so many degrees around grey, with more or less colour and light in them.
static func hue(degrees: float, colour := 1., light_ := 1.) -> Basis:
	var axis := Vector3.ONE.normalized()
	var turn := Basis(axis,deg_to_rad(degrees))
	var grey := Basis(Vector3(.30,.30,.30),Vector3(.59,.59,.59),Vector3(.11,.11,.11))
	return Basis((turn.x*colour+grey.x*(1.-colour))*light_,(turn.y*colour+grey.y*(1.-colour))*light_,(turn.z*colour+grey.z*(1.-colour))*light_)

# Everything pulled toward one colour.
static func cast(colour: Vector3, much: float) -> Basis:
	return Basis(Vector3.RIGHT*(1.-much)+colour*.30*much,Vector3.UP*(1.-much)+colour*.59*much,Vector3.BACK*(1.-much)+colour*.11*much)

# Indoors nobody sees the sky, but gold and glass still need something to mirror.
func ceiling(warm: Vector3, cool: Vector3) -> void:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://room_sky.gdshader")
	paint.set_shader_parameter("warm",warm)
	paint.set_shader_parameter("cool",cool)
	sky.sky_material = paint
	things["Sky"] = paint
