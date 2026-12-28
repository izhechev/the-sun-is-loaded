extends Node3D
# Every fifth hit, when you carry fireworks: a ball of coloured stars that opens and falls.
const Shapes := preload("res://shapes.gd")
const STARS := 54
const LONG := 1.1
const TONES := [Color("ffd24a"),Color("ff6ab8"),Color("6ae0ff"),Color("a8ff6a"),Color("ff7a3a")]
var stars := MultiMeshInstance3D.new()
var flash := OmniLight3D.new()
var age := 9.
var ways: Array[Vector3] = []

func _ready() -> void:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_colors = true
	many.mesh = Shapes.sparkle_mesh()
	many.instance_count = STARS
	stars.multimesh = many
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	paint.disable_fog = true
	stars.material_override = paint
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stars.custom_aabb = AABB(Vector3(-5,-5,-5),Vector3(10,10,10))
	add_child(stars)
	for i in STARS:
		var y := 1.-2.*(i+.5)/STARS
		var a := i*2.39996
		ways.append(Vector3(cos(a)*sqrt(1.-y*y),y,sin(a)*sqrt(1.-y*y))*(2.5+.9*fposmod(i*.618,1.)))
		var tone: Color = TONES[i%TONES.size()]
		many.set_instance_color(i,Color(tone.r*1.7,tone.g*1.7,tone.b*1.7))
	flash.light_color = Color("ffd8f0")
	flash.omni_range = 6.
	add_child(flash)
	hide()

func open(at: Vector3) -> void:
	position = at
	age = 0.
	show()

func advance(dt: float) -> void:
	if not visible:
		return
	age += dt
	visible = age < LONG
	var t := age/LONG
	flash.light_energy = 5.*(1.-smoothstep(0.,.35,t))
	for i in STARS:
		# Fast at first, then the air holds them, and they sink.
		var at := ways[i]*(1.-exp(-age*3.4))*.62-Vector3.UP*.9*age*age
		var size := (.13+.07*fposmod(i*.37,1.))*smoothstep(0.,.06,t)*(1.-smoothstep(.45,1.,t))*(1.+.35*sin(age*30.+i))
		stars.multimesh.set_instance_transform(i,Transform3D(Basis.from_euler(Vector3(0,0,i+age*3.)).scaled(Vector3.ONE*maxf(.001,size)),at))
