extends Node3D
# The boss's hall. The set is modelled in Sculpt/eclipse.py. `dawn` runs from 0, total eclipse, to 1, morning.
const Decor := preload("res://decor.gd")
const NIGHT := {"ambient":Color("b2b6d6"),"light":.30,"haze":Color("23253f"),"fog":.004,"exposure":.96,"contrast":1.08,"colour":.96}
const DAY := {"ambient":Color("ffe0bd"),"light":.34,"haze":Color("ffbf88"),"fog":.0020,"exposure":.88,"contrast":1.03,"colour":1.05}
var sky := Sky.new()
var air := ShaderMaterial.new()
var ground := ShaderMaterial.new()
var rings: Array[Node3D] = []
var loose: Array[Node3D] = []
var back := DirectionalLight3D.new()
var front := DirectionalLight3D.new()
var beam := SpotLight3D.new()
var age := 0.
var dawn := 1.
var embers: MultiMeshInstance3D

func _ready() -> void:
	air.shader = preload("res://eclipse_sky.gdshader")
	sky.sky_material = air
	var model := Decor.place(self,preload("res://art/eclipse_hall.glb"),{},{"Glow":{"power":1.7,"flicker":.05},"Stone":{"rough":.60,"shine":.40,"velvet":.35},"Gilt":{"rough":.30,"glow":.03}})
	for name in ["RingA","RingB"]:
		rings.append(model.find_child(name,true,false))
	for name in ["DriftA","DriftB","Husks"]:
		loose.append(model.find_child(name,true,false))
	var disc := PlaneMesh.new()
	disc.size = Vector2.ONE*11.3
	var slab := MeshInstance3D.new()
	slab.mesh = disc
	ground.shader = preload("res://eclipse_floor.gdshader")
	slab.material_override = ground
	slab.position = Vector3(0,.0,4.8)
	add_child(slab)
	add_child(back)
	back.look_at_from_position(Vector3(1.4,4.2,-9.),Vector3(0,.4,2.))
	back.shadow_enabled = true
	back.shadow_blur = 1.6
	back.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	back.directional_shadow_max_distance = 18.
	add_child(front)
	front.look_at_from_position(Vector3(-3.4,5.4,11.),Vector3(0,1.2,0))
	# Sunset from every side at once: two warm lights, low on the left and the right.
	for side in [-1.,1.]:
		var low := DirectionalLight3D.new()
		low.light_color = Color("ff7440")
		low.light_energy = .30
		add_child(low)
		low.look_at_from_position(Vector3(side*9.,1.1,2.5),Vector3(0,1.,1.))
	beam.spot_range = 13.
	beam.spot_angle = 24.
	beam.spot_attenuation = .7
	beam.light_color = Color("e6e4ea")
	add_child(beam)
	beam.look_at_from_position(Vector3(-1.6,5.6,6.4),Vector3(0,2.3,-1.4))
	for at in [Vector3(-3.95,.9,2.0),Vector3(3.75,.7,6.9),Vector3(3.3,.6,.9)]:
		Decor.lamp(self,at,"ff6a24",1.5,2.6)
	Decor.lamp(self,Vector3(0,2.6,11.0),"ff4030",1.6,4.)
	var spark := QuadMesh.new()
	spark.size = Vector2(.020,.034)
	embers = Decor.drift(self,spark,130,Vector3(-9,-1.5,-6),Vector3(18,9.,20),{"wind":Vector3(.06,.32,.03),"stray":Vector3(.35,.2,.35),"facing":true,"power":2.4,"tint":Vector3(1.,.30,.14),"least":.3})
	set_dawn(1.)
	hide()

func set_dawn(amount: float) -> void:
	dawn = amount
	air.set_shader_parameter("dawn",dawn)
	ground.set_shader_parameter("dawn",dawn)
	back.light_color = Color("dfe6ff").lerp(Color("ffd49a"),dawn)
	back.light_energy = lerpf(1.7,2.3,dawn)
	front.light_color = Color("9aa0d8").lerp(Color("ffe6c8"),dawn)
	front.light_energy = lerpf(.62,.62,dawn)
	beam.light_energy = lerpf(7.,2.,dawn)

# The colours of the air, somewhere between the two moods.
func breathe(environment: Environment) -> void:
	environment.ambient_light_color = NIGHT.ambient.lerp(DAY.ambient,dawn)
	environment.ambient_light_energy = lerpf(NIGHT.light,DAY.light,dawn)
	environment.fog_light_color = NIGHT.haze.lerp(DAY.haze,dawn)
	environment.fog_density = lerpf(NIGHT.fog,DAY.fog,dawn)
	environment.tonemap_exposure = lerpf(NIGHT.exposure,DAY.exposure,dawn)
	environment.adjustment_contrast = lerpf(NIGHT.contrast,DAY.contrast,dawn)
	environment.adjustment_saturation = lerpf(NIGHT.colour,DAY.colour,dawn)

# The floor mirrors the head and its corona.
func mirror(at: Vector3, power: float, blood: float) -> void:
	ground.set_shader_parameter("head",at)
	ground.set_shader_parameter("corona",power)
	ground.set_shader_parameter("blood",blood)

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	rings[0].rotation.z -= dt*.035
	rings[1].rotation.z += dt*.022
	for i in loose.size():
		loose[i].position.y = .16*sin(age*(.31+.07*i)+i*2.1)
		loose[i].rotation.z = .006*sin(age*.23+i)
