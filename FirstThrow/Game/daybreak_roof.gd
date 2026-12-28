extends Node3D
# A terrace on the highest roof of a town that is still asleep. The set is modelled in Sculpt/roof.py.
# `dawn` runs from 0, the last minutes of the night, to 1, a clear morning. The boss lets go of it heart by heart.
const Decor := preload("res://decor.gd")
const NIGHT := {"ambient":Color("7a70e8"),"light":.36,"haze":Color("3a1450"),"fog":.0030,"exposure":.84,"contrast":1.05,"colour":1.18}
const DAY := {"ambient":Color("ffe6dc"),"light":.60,"haze":Color("ffc8a0"),"fog":.0012,"exposure":.68,"contrast":1.04,"colour":1.26}
const PERCH := Vector3(0.,.86,-1.95)   # where the arrow turns
const REST := 1.55                     # half its length when he sits on it
var sky := Sky.new()
var air := ShaderMaterial.new()
var ground: ShaderMaterial
var things := {}
var vane: Node3D
var shaft: Node3D
var tip: Node3D
var fletch: Node3D
var tile: MeshInstance3D                # a loose one, for when he breaks the roof
var smoke: Array[Node3D] = []
var washing: Node3D
var back := DirectionalLight3D.new()
var front := DirectionalLight3D.new()
var lamps: Array[OmniLight3D] = []
var age := 0.
var dawn := 0.

func _ready() -> void:
	air.shader = preload("res://dawn_sky.gdshader")
	sky.sky_material = air
	var model := Decor.place(self,preload("res://art/daybreak_roof.glb"),things,{"Glow":{"power":1.4,"flicker":.05},"Petal":{"glow":.16,"sway":0.}})
	vane = model.find_child("Vane",true,false)
	shaft = model.find_child("Shaft",true,false)
	tip = model.find_child("Tip",true,false)
	fletch = model.find_child("Fletch",true,false)
	washing = model.find_child("Washing",true,false)
	tile = model.find_child("Tile",true,false).find_children("*","MeshInstance3D",true,false)[0]
	tile.hide()
	for name in ["SmokeA","SmokeB"]:
		smoke.append(model.find_child(name,true,false))
	ground = Decor.plane(self,Vector2.ONE*11.3,Vector3(0,0,4.8),preload("res://roof_floor.gdshader"))
	add_child(back)
	back.shadow_enabled = true
	back.shadow_blur = 2.
	back.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	back.directional_shadow_max_distance = 20.
	back.look_at_from_position(Vector3(-2.2,5.0,-9.),Vector3(0,.4,2.))
	add_child(front)
	front.look_at_from_position(Vector3(3.2,5.6,11.),Vector3(0,1.4,0))
	for side in [-1.,1.]:
		var low := DirectionalLight3D.new()
		low.light_color = Color("ff5a4a")
		low.light_energy = .26
		add_child(low)
		low.look_at_from_position(Vector3(side*9.,1.1,1.5),Vector3(0,1.4,0.))
	for at in [Vector3(-5.0,1.3,2.4),Vector3(5.0,1.3,2.4),Vector3(0,1.8,11.2)]:
		lamps.append(Decor.lamp(self,at,"ff9a48",1.8,4.6))
	var spark := QuadMesh.new()
	spark.size = Vector2(.05,.05)
	Decor.drift(self,spark,46,Vector3(-9,-.5,-7),Vector3(18,6.,20),{"wind":Vector3(.10,.10,.04),"stray":Vector3(.4,.25,.4),"facing":true,"power":1.9,"tint":Vector3(1.,.62,.24),"least":.3})
	set_dawn(0.)
	hold(0.,REST,PERCH.y)
	hide()

func set_dawn(amount: float) -> void:
	dawn = amount
	air.set_shader_parameter("dawn",dawn)
	ground.set_shader_parameter("dawn",dawn)
	back.light_color = Color("ff5a5a").lerp(Color("ffc27a"),dawn)
	back.light_energy = lerpf(1.35,2.1,dawn)
	front.light_color = Color("9a8cff").lerp(Color("ffeedd"),dawn)
	front.light_energy = lerpf(.52,.95,dawn)
	for light in lamps:
		light.light_energy = 1.8*(1.-dawn)
		light.visible = dawn < .98
	things["Glow"].set_shader_parameter("power",lerpf(1.45,.75,dawn))
	things["Distant"].set_shader_parameter("dye",blend(dawn))

# The hills and the far roofs, somewhere between night and morning.
func blend(t: float) -> Basis:
	var night := Basis(Vector3(.16,.02,.08),Vector3(.02,.08,.10),Vector3(.05,.025,.24))
	var day := Basis(Vector3(1.05,.30,.20),Vector3(.10,.90,.12),Vector3(.10,.05,.95))
	return Basis(night.x.lerp(day.x,t),night.y.lerp(day.y,t),night.z.lerp(day.z,t))

func follow(boss: Node3D, environment: Environment) -> void:
	set_dawn(boss.daylight())
	breathe(environment)

func breathe(environment: Environment) -> void:
	environment.ambient_light_color = NIGHT.ambient.lerp(DAY.ambient,dawn)
	environment.ambient_light_energy = lerpf(NIGHT.light,DAY.light,dawn)
	environment.fog_light_color = NIGHT.haze.lerp(DAY.haze,dawn)
	environment.fog_density = lerpf(NIGHT.fog,DAY.fog,dawn)
	environment.tonemap_exposure = lerpf(NIGHT.exposure,DAY.exposure,dawn)
	environment.adjustment_contrast = lerpf(NIGHT.contrast,DAY.contrast,dawn)
	environment.adjustment_saturation = lerpf(NIGHT.colour,DAY.colour,dawn)

# Turn the arrow: its angle (0 points to your right), half its length, how high it is and how fat.
func hold(angle: float, long: float, high: float, fat := 1.) -> void:
	vane.position.y = high
	vane.rotation.y = angle
	shaft.scale = Vector3(long,fat,fat)
	tip.scale = Vector3.ONE*lerpf(1.,fat,.4)
	fletch.scale = tip.scale
	tip.position.x = long
	fletch.position.x = -long

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	for i in smoke.size():
		var side := 1. if i == 0 else -1.
		smoke[i].rotation.z = -side*(.10+.05*sin(age*.42+i*2.))
		smoke[i].scale = Vector3.ONE*(1.+.03*sin(age*.8+i))
	washing.position.x = .035*sin(age*1.3)
	washing.position.y = .012*sin(age*1.9)
