extends Node3D
# The middle of a village in the mountains, deep in the snow. The set is modelled in Sculpt/square.py.
# `spring` runs from 0, the coldest night of the year, to 1, a morning in March. The boss keeps it away, and it comes closer with every heart he loses.
const Decor := preload("res://decor.gd")
const NIGHT := {"ambient":Color("7c86ff"),"light":.46,"haze":Color("3a3ea8"),"fog":.0060,"exposure":.82,"contrast":1.05,"colour":1.16}
const DAY := {"ambient":Color("e6ecff"),"light":.66,"haze":Color("c8d8ff"),"fog":.0016,"exposure":.68,"contrast":1.04,"colour":1.26}
const FIRE := Vector3(3.35,.12,-4.9)   # and another one on the left
const FLAMES := [[0.,1.55,2.5],[-.50,1.10,1.7],[.52,1.15,1.8]]
const CROWD := 10
var sky := Sky.new()
var air := ShaderMaterial.new()
var ground: ShaderMaterial
var things := {}
var thaw := ShaderMaterial.new()
var little: Array[Node3D] = []         # the ones who dance along
var growing: Array[Node3D] = []        # snowdrops
var garland: Node3D
var flames: Array[MeshInstance3D] = []
var back := DirectionalLight3D.new()
var front := DirectionalLight3D.new()
var hearths: Array[OmniLight3D] = []
var lamps: Array[OmniLight3D] = []
var flakes: MultiMeshInstance3D
var petals: MultiMeshInstance3D
var stamps: Array[Vector4] = []
var age := 0.
var spring := 0.
var beat := 9.                          # seconds since the last bell; they hop to it
var cheer := 0.                         # 1: they jump for joy

func _ready() -> void:
	air.shader = preload("res://winter_sky.gdshader")
	sky.sky_material = air
	thaw.shader = preload("res://thaw.gdshader")
	things["Snow"] = thaw
	things["Blossom"] = Decor.finish("Petal",{"glow":.14})
	var model := Decor.place(self,preload("res://art/midwinter_square.glb"),things,{"Glow":{"power":1.35,"flicker":.05},"Leaf":{"sway":.6},"Petal":{"sway":0.}})
	for i in CROWD:
		little.append(model.find_child("Little%d" % i,true,false))
	for i in 5:
		growing.append(model.find_child("Spring%d" % i,true,false))
	garland = model.find_child("Garland",true,false)
	ground = Decor.plane(self,Vector2.ONE*46.,Vector3(0,0,1.),preload("res://village_floor.gdshader"))
	for i in 6:
		stamps.append(Vector4.ZERO)
	for side in [-1.,1.]:
		for x in FLAMES:
			var fire := Decor.flame(self,Vector3(FIRE.x*side+x[0],FIRE.y+.25,FIRE.z+.3*absf(x[0])),Vector2(x[1],x[2]))
			fire.material_override.set_shader_parameter("seed",x[0]*3.+side)
			flames.append(fire)
		hearths.append(Decor.lamp(self,Vector3(FIRE.x*side,1.7,FIRE.z+.9),"ff8a3a",3.6,7.5))
	add_child(back)
	back.shadow_enabled = true
	back.shadow_blur = 2.
	back.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	back.directional_shadow_max_distance = 22.
	back.look_at_from_position(Vector3(-3.6,6.4,-8.),Vector3(0,.4,2.))
	add_child(front)
	front.look_at_from_position(Vector3(3.2,5.6,11.),Vector3(0,1.4,0))
	for side in [-1.,1.]:
		lamps.append(Decor.lamp(self,Vector3(side*7.0,2.9,-4.),"ffb050",2.0,5.4))
		lamps.append(Decor.lamp(self,Vector3(side*8.0,2.7,1.6),"ffb050",1.8,5.0))
	var flake := QuadMesh.new()
	flake.size = Vector2(.075,.075)
	flakes = Decor.drift(self,flake,230,Vector3(-9,-.1,-8),Vector3(18,8.,19),{"wind":Vector3(.16,-.62,.05),"stray":Vector3(.30,.06,.30),"facing":true,"power":1.05,"tint":Vector3(.92,.96,1.12),"least":.45})
	var leaf := QuadMesh.new()
	leaf.size = Vector2(.16,.11)
	petals = Decor.drift(self,leaf,70,Vector3(-8,.1,-6),Vector3(16,5.5,17),{"wind":Vector3(.28,-.34,.10),"petal":true,"tint":Vector3(1.,.42,.62),"power":1.15})
	set_spring(0.)
	hide()

func set_spring(amount: float) -> void:
	if is_equal_approx(amount,spring) and age > 0.:
		return
	spring = amount
	air.set_shader_parameter("spring",spring)
	ground.set_shader_parameter("spring",spring)
	thaw.set_shader_parameter("melt",smoothstep(.10,.92,spring))
	# In winter the two blossom trees are nothing but snow.
	var bloom := smoothstep(.35,.85,spring)
	var white := Vector3(.30,.37,.86).lerp(Vector3(.90,.94,1.),smoothstep(0.,.6,spring))
	things["Blossom"].set_shader_parameter("dye",Basis((white*.30).lerp(Vector3.RIGHT,bloom),(white*.50).lerp(Vector3.UP,bloom),(white*.35).lerp(Vector3.BACK,bloom)))
	things["Leaf"].set_shader_parameter("snow",.55*(1.-smoothstep(.05,.45,spring)))
	back.light_color = Color("a8bcff").lerp(Color("fff0c8"),spring)
	back.light_energy = lerpf(1.10,1.75,spring)
	front.light_color = Color("ffe4d4").lerp(Color("fff2e4"),spring)
	front.light_energy = lerpf(.80,.90,spring)
	thaw.set_shader_parameter("dye",Basis.from_scale(Vector3(.27,.33,.82).lerp(Vector3(.86,.92,1.),smoothstep(0.,.75,spring))))
	things["Glow"].set_shader_parameter("power",lerpf(1.45,.70,spring))
	things["Ice"].set_shader_parameter("grown",1.-smoothstep(.15,.6,spring))
	# The hills: blue with snow at night, and green with white tops in spring.
	things["Distant"].set_shader_parameter("dye",blend(spring))
	for i in growing.size():
		var t := smoothstep(.12+.13*i,.40+.13*i,spring)
		growing[i].visible = t > .01
		growing[i].scale = Vector3(1.,maxf(.01,t),1.)
	flakes.multimesh.visible_instance_count = roundi(230*(1.-smoothstep(.05,.70,spring)))
	petals.multimesh.visible_instance_count = roundi(70*smoothstep(.45,1.,spring))
	petals.visible = spring > .45
	flakes.visible = spring < .70

func blend(t: float) -> Basis:
	var night := Basis(Vector3(.14,.03,.10),Vector3(.04,.16,.14),Vector3(.06,.10,.42))
	var day := Basis(Vector3(.55,.55,.10),Vector3(.25,.85,.20),Vector3(.10,.20,.55))
	return Basis(night.x.lerp(day.x,t),night.y.lerp(day.y,t),night.z.lerp(day.z,t))

func follow(boss: Node3D, environment: Environment) -> void:
	set_spring(boss.daylight())
	breathe(environment)

func breathe(environment: Environment) -> void:
	environment.ambient_light_color = NIGHT.ambient.lerp(DAY.ambient,spring)
	environment.ambient_light_energy = lerpf(NIGHT.light,DAY.light,spring)
	environment.fog_light_color = NIGHT.haze.lerp(DAY.haze,spring)
	environment.fog_density = lerpf(NIGHT.fog,DAY.fog,spring)
	environment.tonemap_exposure = lerpf(NIGHT.exposure,DAY.exposure,spring)
	environment.adjustment_contrast = lerpf(NIGHT.contrast,DAY.contrast,spring)
	environment.adjustment_saturation = lerpf(NIGHT.colour,DAY.colour,spring)

# He came down here, and pressed the snow flat.
func stamp(at: Vector3, wide: float) -> void:
	stamps.pop_back()
	stamps.push_front(Vector4(at.x,at.z,wide,0.))
	beat = 0.

# His weight on the ground. `high` is how far above it he is.
func shade(at: Vector3, wide: float, high: float) -> void:
	ground.set_shader_parameter("under",Vector4(at.x,at.z,wide*(1.+.25*high),1./(1.+.8*high)))

func clean() -> void:
	for i in stamps.size():
		stamps[i] = Vector4.ZERO
	beat = 9.
	cheer = 0.

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	beat += dt
	for i in stamps.size():
		stamps[i].w = minf(1.,stamps[i].w+dt/14.)
	ground.set_shader_parameter("stamps",stamps)
	garland.position.y = .03*sin(age*1.1)
	garland.position.x = .03*sin(age*.7)
	for i in little.size():
		# They sway while they wait, hop with every bell, and jump about when he is gone.
		var late := beat-.05*(i%3)
		var hop := .16*sin(PI*clampf(late/.34,0.,1.))
		var joy := cheer*.30*absf(sin(age*5.2+i*1.3))
		little[i].position.y = hop+joy
		little[i].rotation.z = .07*sin(age*1.5+i*1.1)+cheer*.12*sin(age*5.2+i)
	var tall := lerpf(1.,.45,spring)*(1.+.05*sin(age*3.1))
	for i in flames.size():
		var full: Array = FLAMES[i%3]
		flames[i].scale = Vector3(full[1]*lerpf(1.,.7,spring),full[2]*tall,1.)
	for i in hearths.size():
		hearths[i].light_energy = lerpf(3.6,.7,spring)*(1.+.08*sin(age*7.3+i*2.)+.05*sin(age*11.7+i))
	for light in lamps:
		light.light_energy = 1.9*(1.-smoothstep(.2,.8,spring))
		light.visible = light.light_energy > .02
