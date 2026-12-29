extends "res://stage.gd"
# Under the bed, where everything ends up: slippers, marbles, biscuits, and he. The room out there is as big as a country.
# `dawn` runs from 0, when only the moon looks in, to 1, when somebody pulls the curtains open. He can put out all the light there is.
const AIR := [{"ambient":Color("8a90ff"),"light":.42,"haze":Color("141450"),"fog":.010,"exposure":.82,"contrast":1.06,"colour":1.16},{"ambient":Color("ffe8d8"),"light":.66,"haze":Color("ffd0a8"),"fog":.0030,"exposure":.74,"contrast":1.04,"colour":1.22}]
var dawn := 0.
var dark := 0.
var age := 0.
var blanket: Node3D

func build() -> void:
	ceiling(Vector3(.7,.95,1.6),Vector3(.05,.06,.20))
	bring("lower/under_bed",{"Glow":{"power":1.5,"flicker":.03},"Cloth":{"velvet":.7,"through":.25},"Snow":{"glow":.04}})
	things["Floor"] = Decor.plane(self,Vector2(44,46),Vector3(0,0,0.),preload("res://lower_floor.gdshader"),{"pattern":4,"one":Vector3(.72,.06,.12),"two":Vector3(1.,.82,.58),"three":Vector3(.46,.19,.16),"four":Vector3(1.,.52,.06),"five":Vector3(.10,.20,.72),"groove":Vector3(.06,.02,.09),"polish":.46})
	light("c4d8ff",1.15,Vector3(-3.4,6.2,-8.),"ffb890",.62,Vector3(3.4,6.,10.))
	glows([[Vector3(5.9,1.0,.5),"ffb050",2.6,5.],[Vector3(0,2.6,-6.6),"9ac8ff",3.2,8.],[Vector3(-4.6,2.8,1.8),"a8b4ff",1.7,5.5],[Vector3(3.9,3.2,6.5),"ffc098",1.7,6.],[Vector3(0,4.2,3.2),"ffe0c8",1.7,7.5]])
	things["Dust"] = flakes(60,.045,{"wind":Vector3(.03,.03,.02),"stray":Vector3(.5,.3,.5),"power":1.7,"tint":Vector3(.85,.95,1.25),"least":.35,"facing":true}).material_override
	blanket = set_piece.find_child("Blanket",true,false)
	set_dawn(0.)

func set_dawn(amount: float) -> void:
	dawn = amount
	var day := 1.-dark
	(things["Key"] as Light3D).light_color = Color("c4d8ff").lerp(Color("ffdca8"),dawn)
	(things["Key"] as Light3D).light_energy = lerpf(1.15,1.75,dawn)*day
	(things["Fill"] as Light3D).light_color = Color("ffb890").lerp(Color("ffe8d8"),dawn)
	(things["Fill"] as Light3D).light_energy = lerpf(.62,.90,dawn)*day
	things["Glow"].set_shader_parameter("tint",Vector3.ONE.lerp(Vector3(1.35,1.0,.62),dawn))
	things["Glow"].set_shader_parameter("power",lerpf(1.5,1.9,dawn)*maxf(.0,1.-dark*1.05))
	things["Distant"].set_shader_parameter("dye",Basis.IDENTITY.scaled(Vector3.ONE*maxf(.02,1.-dark)) if dawn < .001 else cast(Vector3(1.5,.95,.62),dawn*.75).scaled(Vector3.ONE*maxf(.02,1.-dark)))
	things["Dust"].set_shader_parameter("power",1.7*(1.-dark))
	lamps.power = lerpf(1.,1.25,dawn)*maxf(.0,1.-dark)

func follow(boss: Node3D, environment: Environment) -> void:
	dark = smoothstep(0.,1.,boss.dark)
	set_dawn(boss.daylight())
	breathe(environment)

func breathe(environment: Environment) -> void:
	environment.ambient_light_color = AIR[0].ambient.lerp(AIR[1].ambient,dawn)
	environment.ambient_light_energy = lerpf(AIR[0].light,AIR[1].light,dawn)*lerpf(1.,.05,dark)
	environment.fog_light_color = AIR[0].haze.lerp(AIR[1].haze,dawn).lerp(Color("02010a"),dark)
	environment.fog_density = lerpf(lerpf(AIR[0].fog,AIR[1].fog,dawn),.30,dark*dark)
	environment.tonemap_exposure = lerpf(AIR[0].exposure,AIR[1].exposure,dawn)
	environment.adjustment_contrast = lerpf(AIR[0].contrast,AIR[1].contrast,dawn)
	environment.adjustment_saturation = lerpf(AIR[0].colour,AIR[1].colour,dawn)

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	# Somebody in the bed turns over.
	blanket.position = Vector3(.03*sin(age*.5),.03*sin(age*.8),.05*sin(age*.6))
