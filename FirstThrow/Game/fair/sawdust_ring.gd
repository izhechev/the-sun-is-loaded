extends "res://stage.gd"
# A circus ring under the stars. The tent that belongs over it stands in the middle and doesn't want the night to end.
# `dawn` runs from 0, the middle of the night, to 1, the morning after the show.
const NIGHT := {"horizon":Vector3(.42,.12,.52),"dusk":Vector3(.14,.05,.42),"zenith":Vector3(.022,.016,.17),"starlight":1.,"orb":Vector3(1.55,1.30,.85),"crater":Vector3(1.12,.80,.46),"halo":Vector3(.24,.15,.26),"cloud_top":Vector3(.52,.34,.86),"cloud_foot":Vector3(.17,.09,.44)}
const DAY := {"horizon":Vector3(1.45,.72,.26),"dusk":Vector3(1.02,.36,.50),"zenith":Vector3(.20,.26,.86),"starlight":0.,"orb":Vector3(2.6,1.70,.62),"crater":Vector3(2.6,1.70,.62),"halo":Vector3(.50,.26,.04),"cloud_top":Vector3(1.35,.82,.62),"cloud_foot":Vector3(.92,.36,.56)}
const AIR := [{"ambient":Color("8a7cff"),"light":.44,"haze":Color("2a1458"),"fog":.0040,"exposure":.82,"contrast":1.05,"colour":1.18},{"ambient":Color("ffe4d8"),"light":.62,"haze":Color("ff9a80"),"fog":.0010,"exposure":.70,"contrast":1.04,"colour":1.24}]
var dawn := 0.
var age := 0.
var wheel: Node3D
var gondolas: Array[Node3D] = []
var crowd: Array[Node3D] = []
var joy := 0.                  # how excited they are

func build() -> void:
	heaven(NIGHT.merged({"orb_size":.9}))
	bring("fair/sawdust_ring",{"Glow":{"power":1.6,"flicker":.05},"Cloth":{"through":.2}})
	ground(5,{"one":Vector3(.72,.05,.16),"two":Vector3(1.,.74,.50),"three":Vector3(.80,.40,.20),"four":Vector3(1.,.52,.05),"five":Vector3(.14,.06,.38),"groove":Vector3(.30,.11,.09)},Vector2(74,74),Vector3(0,0,4.7))
	light("c8b8ff",1.1,Vector3(-3.0,7.6,-7.),"ffd8c0",.80,Vector3(3.2,5.8,11.))
	glows([[Vector3(-4.6,3.4,.2),"ffcf8a",2.4,6.5],[Vector3(4.6,3.4,.2),"ffcf8a",2.4,6.5],[Vector3(-4.8,3.2,8.),"ff9ac8",2.,6.],[Vector3(4.8,3.2,8.),"ff9ac8",2.,6.],[Vector3(0,4.2,4.),"ffe0b0",2.2,8.]])
	flakes(50,.05,{"wind":Vector3(.06,.05,.03),"stray":Vector3(.4,.25,.4),"power":1.9,"tint":Vector3(1.2,.85,.45),"least":.4,"facing":true})
	wheel = set_piece.find_child("Wheel",true,false)
	for i in 12:
		gondolas.append(set_piece.find_child("Gondola%d" % i,true,false))
	for i in 4:
		crowd.append(set_piece.find_child("Crowd%d" % i,true,false))
	set_dawn(0.)

func set_dawn(amount: float) -> void:
	dawn = amount
	var paint: ShaderMaterial = things["Sky"]
	for key in NIGHT:
		paint.set_shader_parameter(key,lerp(NIGHT[key],DAY[key],dawn))
	(things["Key"] as Light3D).light_color = Color("c8b8ff").lerp(Color("ffcf9a"),dawn)
	(things["Key"] as Light3D).light_energy = lerpf(1.10,1.85,dawn)
	(things["Fill"] as Light3D).light_color = Color("ffd8c0").lerp(Color("fff0e0"),dawn)
	(things["Fill"] as Light3D).light_energy = lerpf(.80,.95,dawn)
	things["Glow"].set_shader_parameter("power",lerpf(1.6,.9,dawn))
	things["Distant"].set_shader_parameter("dye",Basis.IDENTITY if dawn < .001 else blend(dawn))
	lamps.power = 1.-dawn

func blend(t: float) -> Basis:
	var day := Basis(Vector3(1.2,.55,.55),Vector3(.45,.95,.40),Vector3(.35,.30,.95))
	return Basis(Vector3.RIGHT.lerp(day.x,t),Vector3.UP.lerp(day.y,t),Vector3.BACK.lerp(day.z,t))

func follow(boss: Node3D, environment: Environment) -> void:
	set_dawn(boss.daylight())
	joy = maxf(joy,1. if not boss.alive or boss.hurt > .1 else 0.)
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
	joy = maxf(0.,joy-dt*.8)
	wheel.rotation.z += dt*.05
	for box: Node3D in gondolas:
		box.rotation.z = -wheel.rotation.z+.05*sin(age*.8)
	# The guests sway, and jump up when you hit it.
	for i in crowd.size():
		crowd[i].position.y = .03*sin(age*1.6+i*1.7)+.22*joy*absf(sin(age*7.+i*1.1))
