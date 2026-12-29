extends "res://stage.gd"
# Baba Marta's yard. On one side of her house it is still February, on the other one the trees are in bloom, and the border between them moves with her moods.
# `dawn` runs from 0, when most of it is white, to 1, when it is spring everywhere.
const WINTER := {"horizon":Vector3(.72,.80,1.20),"dusk":Vector3(.34,.44,.92),"zenith":Vector3(.10,.18,.58),"starlight":0.,"orb":Vector3(1.55,1.50,1.35),"crater":Vector3(1.55,1.50,1.35),"halo":Vector3(.26,.28,.36),"cloud_top":Vector3(1.0,1.05,1.30),"cloud_foot":Vector3(.42,.50,.92)}
const SPRING := {"horizon":Vector3(1.35,.86,.66),"dusk":Vector3(.66,.62,1.15),"zenith":Vector3(.12,.36,1.05),"starlight":0.,"orb":Vector3(2.4,1.85,.80),"crater":Vector3(2.4,1.85,.80),"halo":Vector3(.52,.34,.12),"cloud_top":Vector3(1.45,1.20,1.25),"cloud_foot":Vector3(.92,.62,.95)}
const AIR := [{"ambient":Color("d8e0ff"),"light":.56,"haze":Color("c8d4ff"),"fog":.0030,"exposure":.70,"contrast":1.05,"colour":1.18},{"ambient":Color("fff4ea"),"light":.70,"haze":Color("ffe0d0"),"fog":.0008,"exposure":.62,"contrast":1.05,"colour":1.30}]
var dawn := 0.
var storm := 0.
var age := 0.
var smoke: Array[MeshInstance3D] = []
var flurry: ShaderMaterial
var petals: MultiMeshInstance3D

func build() -> void:
	heaven(WINTER.merged({"orb_size":.95}))
	bring("lower/marta_yard",{"Glow":{"power":1.4,"flicker":.04},"Cloth":{"velvet":.6,"through":.35,"sway":.0},"Snow":{"glow":.10}})
	things["Floor"] = Decor.plane(self,Vector2(70,70),Vector3(0,0,3.8),preload("res://lower_floor.gdshader"),{"pattern":5,"one":Vector3(.24,.66,.16),"two":Vector3(.82,.88,1.08),"three":Vector3(.92,.05,.12),"four":Vector3(1.,.66,.08),"five":Vector3(1.,.32,.56),"groove":Vector3(.10,.30,.22),"polish":.72,"border":.6,"thread":1.})
	light("f0f2ff",1.35,Vector3(3.2,8.4,8.),"a8b8ff",.75,Vector3(-3.4,6.,-6.))
	glows([[Vector3(-3.6,3.9,-5.6),"ffcf80",1.4,4.],[Vector3(3.6,3.9,-5.6),"ffcf80",1.4,4.],[Vector3(0,1.6,-6.2),"ffc070",1.4,4.]])
	flurry = flakes(110,.075,{"wind":Vector3(.25,-.50,.12),"stray":Vector3(.4,.2,.4),"power":1.35,"tint":Vector3(1.05,1.10,1.25),"least":.4,"facing":true},Vector3(-9,-.1,-6),Vector3(18,6.5,18)).material_override
	petals = flakes(50,.10,{"petal":true,"wind":Vector3(-.14,-.30,.08),"stray":Vector3(.5,.2,.5),"power":1.0,"tint":Vector3(1.15,.72,.88),"least":.6},Vector3(1.,-.1,-6),Vector3(8,6.5,18))
	var chimney := set_piece.find_child("Smoke",true,false) as Node3D
	var card := QuadMesh.new()
	for i in 5:
		var puff := MeshInstance3D.new()
		puff.mesh = card
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://smoke.gdshader")
		paint.set_shader_parameter("seed",i*1.3)
		puff.material_override = paint
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		chimney.add_child(puff)
		smoke.append(puff)
	set_dawn(0.)

func set_dawn(amount: float) -> void:
	dawn = amount
	var paint: ShaderMaterial = things["Sky"]
	for key in WINTER:
		paint.set_shader_parameter(key,lerp(WINTER[key],SPRING[key],dawn))
	(things["Key"] as Light3D).light_color = Color("f0f2ff").lerp(Color("fff0d0"),dawn)
	(things["Key"] as Light3D).light_energy = lerpf(1.35,1.70,dawn)*(1.-.35*storm)
	(things["Fill"] as Light3D).light_color = Color("a8b8ff").lerp(Color("ffd0e0"),dawn)

func follow(boss: Node3D, environment: Environment) -> void:
	storm = boss.storm
	set_dawn(boss.daylight())
	things["Floor"].set_shader_parameter("winter",boss.snow_from)
	things["Floor"].set_shader_parameter("border",boss.snow_edge)
	flurry.set_shader_parameter("power",1.35*(1.-dawn*.9)+1.4*storm)
	flurry.set_shader_parameter("wind",Vector3(.25,-.50,.12).lerp(Vector3(1.6,-1.6,4.5),storm))
	breathe(environment)

func breathe(environment: Environment) -> void:
	environment.ambient_light_color = AIR[0].ambient.lerp(AIR[1].ambient,dawn)
	environment.ambient_light_energy = lerpf(AIR[0].light,AIR[1].light,dawn)
	environment.fog_light_color = AIR[0].haze.lerp(AIR[1].haze,dawn).lerp(Color("e8eeff"),storm)
	environment.fog_density = lerpf(lerpf(AIR[0].fog,AIR[1].fog,dawn),.085,storm*storm)
	environment.fog_sky_affect = lerpf(.06,.92,storm)
	environment.tonemap_exposure = lerpf(AIR[0].exposure,AIR[1].exposure,dawn)
	environment.adjustment_contrast = lerpf(AIR[0].contrast,AIR[1].contrast,dawn)
	environment.adjustment_saturation = lerpf(AIR[0].colour,AIR[1].colour,dawn)

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	for i in smoke.size():
		var t := fposmod(age*.16+i/5.,1.)
		smoke[i].position = Vector3(.9*t*t+.12*sin(t*7.+i),2.6*t,0.)
		smoke[i].scale = Vector3.ONE*lerpf(.45,1.7,t)
		(smoke[i].material_override as ShaderMaterial).set_shader_parameter("fade",smoothstep(0.,.15,t)*(1.-smoothstep(.55,1.,t))*.7)
