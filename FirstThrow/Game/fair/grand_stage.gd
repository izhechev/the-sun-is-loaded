extends "res://stage.gd"
# The big stage, with boxes up to the ceiling, a paper moon and a town made of boards. He stands behind it and pulls the strings.
# `dawn` runs from 0, when only the stage is lit, to 1, when all the lights in the house are on.
const AIR := [{"ambient":Color("8a84ff"),"light":.36,"haze":Color("14083a"),"fog":.0050,"exposure":.80,"contrast":1.06,"colour":1.16},{"ambient":Color("ffe8d0"),"light":.66,"haze":Color("ffd0a0"),"fog":.0010,"exposure":.76,"contrast":1.03,"colour":1.22}]
var dawn := 0.
var age := 0.
var moon: Node3D
var clouds: Node3D
var light_: Node3D

func build() -> void:
	ceiling(Vector3(1.6,1.1,.6),Vector3(.05,.04,.16))
	bring("fair/grand_stage",{"Glow":{"power":1.25,"flicker":.03},"Cloth":{"velvet":.7,"through":.1}})
	ground(2,{"one":Vector3(.08,.07,.62),"two":Vector3(1.,.82,.55),"three":Vector3(.58,.21,.15),"four":Vector3(1.,.52,.05),"five":Vector3(.12,.03,.34),"groove":Vector3(.08,.015,.08)},Vector2(15.,17.),Vector3(0,0,4.9))
	light("d8d8ff",1.05,Vector3(2.2,8.,9.),"8a7aff",.55,Vector3(-3.,6.,-6.))
	glows([[Vector3(0,3.6,-.4),"ffe2b8",2.6,6.5],[Vector3(-4.6,2.4,1.6),"8a9aff",2.,5.5],[Vector3(4.6,2.4,1.6),"8a9aff",2.,5.5],[Vector3(-5.2,2.6,8.),"ffb878",1.8,5.5],[Vector3(5.2,2.6,8.),"ffb878",1.8,5.5],[Vector3(0,4.6,5.6),"ffe2b0",2.2,8.]])
	moon = set_piece.find_child("Moon",true,false)
	clouds = set_piece.find_child("Clouds",true,false)
	light_ = set_piece.find_child("Light",true,false)
	set_dawn(0.)

func set_dawn(amount: float) -> void:
	dawn = amount
	(things["Key"] as Light3D).light_color = Color("d8d8ff").lerp(Color("ffe6c0"),dawn)
	(things["Key"] as Light3D).light_energy = lerpf(1.05,1.65,dawn)
	(things["Fill"] as Light3D).light_color = Color("8a7aff").lerp(Color("ffd0b0"),dawn)
	(things["Fill"] as Light3D).light_energy = lerpf(.55,.85,dawn)
	things["Glow"].set_shader_parameter("power",lerpf(1.10,1.85,dawn))
	lamps.power = lerpf(.85,1.35,dawn)

func follow(boss: Node3D, environment: Environment) -> void:
	set_dawn(boss.daylight())
	breathe(environment)

func breathe(environment: Environment) -> void:
	environment.ambient_light_color = AIR[0].ambient.lerp(AIR[1].ambient,dawn)
	environment.ambient_light_energy = lerpf(AIR[0].light,AIR[1].light,dawn)
	environment.fog_light_color = AIR[0].haze.lerp(AIR[1].haze,dawn)
	environment.fog_density = lerpf(AIR[0].fog,AIR[1].fog,dawn)
	environment.tonemap_exposure = lerpf(AIR[0].exposure,AIR[1].exposure,dawn)
	environment.adjustment_contrast = lerpf(AIR[0].contrast,AIR[1].contrast,dawn)
	environment.adjustment_saturation = lerpf(AIR[0].colour,AIR[1].colour,dawn)

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	moon.position.y = .05*sin(age*.6)
	moon.rotation.z = .02*sin(age*.4)
	clouds.position.x = .28*sin(age*.19)
	light_.rotation.z = .025*sin(age*.7)
