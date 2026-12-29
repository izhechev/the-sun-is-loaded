extends "res://stage.gd"
# The Edge of Night, where the last fight is. A table for a giant sundial, high above the clouds, with a stone for everybody you had to beat to get here.
# `dawn` runs from 0, the middle of the last night, to 1, the first morning. With every bit of it one more fire burns.
const NIGHT := {"horizon":Vector3(.40,.07,.34),"dusk":Vector3(.085,.022,.24),"zenith":Vector3(.008,.004,.050),"starlight":1.,"orb":Vector3(.30,.06,.24),"crater":Vector3(.26,.05,.22),"halo":Vector3(.16,.03,.14),"cloud_top":Vector3(.40,.16,.62),"cloud_foot":Vector3(.10,.04,.28)}
const MORNING := {"horizon":Vector3(1.55,.88,.55),"dusk":Vector3(.52,.60,1.20),"zenith":Vector3(.10,.28,1.05),"starlight":0.,"orb":Vector3(2.6,1.9,.8),"crater":Vector3(2.6,1.9,.8),"halo":Vector3(.62,.36,.12),"cloud_top":Vector3(1.55,1.15,1.05),"cloud_foot":Vector3(1.0,.55,.80)}
const AIR := [{"ambient":Color("a890f0"),"light":.50,"haze":Color("4a2a90"),"fog":.0040,"exposure":.72,"contrast":1.08,"colour":1.22},{"ambient":Color("fff0e0"),"light":.60,"haze":Color("ffd0b0"),"fog":.0010,"exposure":.56,"contrast":1.05,"colour":1.32}]
var dawn := 0.
var night := 0.                  # the last boss can put out everything there is
var blaze := 0.                  # and burn brighter than anything
var scorch := 0.                 # also where you stand
var age := 0.
var fires: Array[Node3D] = []
var rings: Array[Node3D] = []
var sparks: ShaderMaterial

func build() -> void:
	heaven(NIGHT.merged({"orb_size":.05}))
	bring("sky/summit",{"Glow":{"power":2.0,"flicker":.10},"Petal":{"glow":.05}})
	things["Floor"] = Decor.plane(self,Vector2(20,20),Vector3(0,0,1.6),preload("res://sky_floor.gdshader"),{"pattern":4,"one":Vector3(.055,.030,.19),"two":Vector3(.86,.40,.50),"three":Vector3(.27,.15,.46),"four":Vector3(1.,.66,.12),"groove":Vector3(.03,.01,.10),"polish":.60,"neon":Vector3(1.6,.62,.06),"awake":1.,"dawn":0.})
	light("d8c4ff",.95,Vector3(3.0,8.2,8.),"ff7a3a",.70,Vector3(-3.0,4.4,-8.))
	glows([[Vector3(0,3.2,-7.4),"ff9a3a",2.6,7.],[Vector3(-5.2,2.4,.8),"ffa84a",1.6,4.6],[Vector3(5.2,2.4,.8),"ffa84a",1.6,4.6],[Vector3(0,3.2,11.8),"a890ff",1.4,6.]])
	sparks = flakes(90,.050,{"wind":Vector3(.05,.22,.10),"stray":Vector3(.7,.5,.7),"power":2.4,"tint":Vector3(1.5,.70,.18),"least":.35,"facing":true}).material_override
	for i in 8:
		fires.append(set_piece.find_child("Fire%d" % i,true,false))
	for i in 3:
		rings.append(set_piece.find_child("Ring%d" % i,true,false))
	set_dawn(0.)

func set_dawn(amount: float) -> void:
	dawn = amount
	var paint: ShaderMaterial = things["Sky"]
	var bright := 1.-.94*night
	for key in NIGHT:
		var now: Variant = lerp(NIGHT[key],MORNING[key],dawn)
		paint.set_shader_parameter(key,now*bright if now is Vector3 else now*(1.-night))
	(things["Key"] as Light3D).light_color = Color("d8c4ff").lerp(Color("fff0d0"),dawn)
	(things["Key"] as Light3D).light_energy = lerpf(.95,1.40,dawn)*(1.-.93*night)*(1.+.5*blaze)
	(things["Fill"] as Light3D).light_color = Color("ff7a3a").lerp(Color("ffb0a0"),dawn)
	(things["Fill"] as Light3D).light_energy = lerpf(.70,.90,dawn)*(1.-.95*night)*(1.+1.4*blaze)
	things["Floor"].set_shader_parameter("dawn",dawn)
	things["Floor"].set_shader_parameter("awake",lerpf(1.,.25,night)*(1.+.8*blaze))
	(things["Petal"] as ShaderMaterial).set_shader_parameter("dye",Basis.IDENTITY.scaled(Vector3(.62,.44,.92)) if dawn < .001 else lerp_dye(Vector3(.62,.44,.92),Vector3(1.25,.98,1.0),dawn))
	lamps.power = (1.-night)*(1.+.6*blaze)
	for i in fires.size():
		# From the outside to the middle, first left, then right.
		var turn: int = [0,2,4,6,7,5,3,1][i]
		var lit := smoothstep(turn/9.,(turn+1.)/9.,dawn+.12)
		fires[i].visible = lit > .02
		fires[i].scale = Vector3.ONE*maxf(.02,lit*(1.-.75*night))

static func lerp_dye(a: Vector3, b: Vector3, t: float) -> Basis:
	return Basis.from_scale(a.lerp(b,t))

func follow(boss: Node3D, environment: Environment) -> void:
	night = boss.night
	blaze = boss.blaze
	scorch = boss.scorch
	set_dawn(boss.daylight())
	breathe(environment)

func breathe(environment: Environment) -> void:
	environment.ambient_light_color = AIR[0].ambient.lerp(AIR[1].ambient,dawn)
	environment.ambient_light_energy = lerpf(AIR[0].light,AIR[1].light,dawn)*(1.-.88*night)
	environment.fog_light_color = AIR[0].haze.lerp(AIR[1].haze,dawn).lerp(Color("04020c"),night)
	environment.fog_density = lerpf(AIR[0].fog,AIR[1].fog,dawn)
	environment.fog_sky_affect = .06
	environment.tonemap_exposure = lerpf(AIR[0].exposure,AIR[1].exposure,dawn)*(1.+.42*scorch)
	environment.adjustment_contrast = lerpf(AIR[0].contrast,AIR[1].contrast,dawn)
	environment.adjustment_saturation = lerpf(AIR[0].colour,AIR[1].colour,dawn)

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	# The machine turns the wrong way as long as it is night.
	var way := lerpf(-1.,1.,smoothstep(.70,1.,dawn))
	rings[0].basis = Basis.from_euler(Vector3(1.12+.05*sin(age*.3),.30,0.))*Basis(Vector3.BACK,age*.11*way)
	rings[1].basis = Basis.from_euler(Vector3(.42,-.62+.04*sin(age*.23),0.))*Basis(Vector3.BACK,.9-age*.07*way)
	rings[2].basis = Basis(Vector3.BACK,age*.035*way)
	for i in fires.size():
		if fires[i].visible:
			var k := fires[i].scale.x
			fires[i].scale = Vector3(k*(1.+.05*sin(age*9.+i*2.)),k*(1.+.10*sin(age*7.3+i*1.7)),k)
			fires[i].rotation.z = .05*sin(age*5.1+i)
