extends Node3D
# The bottom of a well as wide as a house. The set is modelled in Sculpt/well.py.
# `flood` runs from 0, bone dry, to 1, full of clear water. It comes back frog by frog: one for each head she loses.
const Decor := preload("res://decor.gd")
const DRY := {"ambient":Color("8f86ff"),"light":.42,"haze":Color("22145e"),"fog":.012,"exposure":.80,"contrast":1.05,"colour":1.18}
const FULL := {"ambient":Color("c4f0ff"),"light":.70,"haze":Color("9fe8ff"),"fog":.004,"exposure":.72,"contrast":1.04,"colour":1.24}
const PIT := Vector3(0.,0.,-2.5)
var sky := Sky.new()
var air := ShaderMaterial.new()
var ground: ShaderMaterial
var things := {}
var bucket: Node3D
var roots: Node3D
var lilies: Array[Node3D] = []
var falls: Array[Dictionary] = []      # the three frogs and what comes out of them
var candles: Array[OmniLight3D] = []
var back := DirectionalLight3D.new()
var front := DirectionalLight3D.new()
var gloom: OmniLight3D                 # the light out of the pit
var shaft: MeshInstance3D
var pool := MeshInstance3D.new()       # what stands in the pit
var spray: Array[MeshInstance3D] = []
var age := 0.
var flood := 0.
var running := 0                       # how many frogs give water

func _ready() -> void:
	air.shader = preload("res://well_sky.gdshader")
	sky.sky_material = air
	var model := Decor.place(self,preload("res://art/thirsty_well.glb"),things,{"Glow":{"power":1.5,"flicker":.10},"Leaf":{"sway":.5},"Petal":{"glow":.14},"Hoard":{"glow":.25}})
	bucket = model.find_child("Bucket",true,false)
	roots = model.find_child("Roots",true,false)
	for i in 9:
		lilies.append(model.find_child("Lily%d" % i,true,false))
	ground = Decor.plane(self,Vector2.ONE*20.,Vector3(0,0,2.6),preload("res://well_floor.gdshader"))
	for i in 3:
		var frog: Node3D = model.find_child("Frog%d" % i,true,false)
		var rope := CylinderMesh.new()
		rope.top_radius = .20
		rope.bottom_radius = .20
		rope.height = frog.position.y+.1
		rope.radial_segments = 20
		rope.rings = 24
		rope.cap_top = false
		rope.cap_bottom = false
		var jet := MeshInstance3D.new()
		jet.mesh = rope
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://stream.gdshader")
		jet.material_override = paint
		jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(jet)
		jet.position = Vector3(frog.position.x,frog.position.y*.5-.05,frog.position.z)
		jet.rotation.y = atan2(-frog.position.x,2.6-frog.position.z)
		jet.hide()
		falls.append({"node":jet,"paint":paint,"much":0.,"reach":0.,"at":frog.position})
	var drop := Decor.finish("Glow",{"power":.9,"tint":Vector3(.75,1.,1.)})
	for i in 18:
		var bead := preload("res://shapes.gd").ball(self,Vector3.ZERO,.07+.03*(i%3),"d8ffff")
		bead.material_override = drop
		bead.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bead.hide()
		spray.append(bead)
	var disc := CylinderMesh.new()
	disc.top_radius = 2.22
	disc.bottom_radius = 2.22
	disc.height = .02
	disc.radial_segments = 40
	disc.cap_bottom = false
	pool.mesh = disc
	var wet := ShaderMaterial.new()
	wet.shader = preload("res://pond.gdshader")
	pool.material_override = wet
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pool)
	add_child(back)
	back.shadow_enabled = true
	back.shadow_blur = 2.
	back.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	back.directional_shadow_max_distance = 22.
	back.look_at_from_position(Vector3(-1.4,9.,-3.2),Vector3(0,.4,1.2))
	add_child(front)
	front.look_at_from_position(Vector3(2.6,6.0,11.),Vector3(0,1.6,-1.))
	for name in ["Candle0","Candle1","Candle2","Candle3"]:
		var spot: Node3D = model.find_child(name,true,false)
		if spot:
			candles.append(Decor.lamp(self,spot.position+Vector3(-spot.position.x,0.,2.6-spot.position.z).normalized()*.7,"ffa850",1.9,4.6))
	gloom = Decor.lamp(self,PIT+Vector3(0,-.5,.2),"38ffb0",1.5,5.0)
	shaft = Decor.beam(self,Vector3(.8,15.,-2.6),Vector3(-.2,-1.4,-1.8),1.8,2.6,Vector3(.80,.95,1.),.16)
	var dust := QuadMesh.new()
	dust.size = Vector2(.045,.045)
	Decor.drift(self,dust,60,Vector3(-6,0.,-5),Vector3(12,7.,15),{"wind":Vector3(.03,.06,.02),"stray":Vector3(.4,.3,.4),"facing":true,"power":1.1,"tint":Vector3(.85,.95,1.),"least":.4})
	set_flood(0.)
	hide()

func set_flood(amount: float) -> void:
	flood = amount
	ground.set_shader_parameter("flood",flood)
	back.light_color = Color("b8c8ff").lerp(Color("fff6d8"),flood)
	back.light_energy = lerpf(.85,1.7,flood)
	front.light_color = Color("ffe2d8").lerp(Color("eafcff"),flood)
	front.light_energy = lerpf(.66,.95,flood)
	for light in candles:
		light.light_energy = 1.9*(1.-.7*flood)
	pool.position = PIT+Vector3(0.,lerpf(-2.2,.20,smoothstep(.30,.95,flood)),0.)
	pool.visible = flood > .30
	gloom.light_color = Color("38ffb0").lerp(Color("50e8ff"),flood)
	shaft.material_override.set_shader_parameter("power",lerpf(.05,.20,flood))
	for i in lilies.size():
		var t := smoothstep(.42+.03*i,.62+.03*i,flood)
		lilies[i].visible = t > .01
		lilies[i].scale = Vector3.ONE*maxf(.01,t)
		lilies[i].position.y = .05*t

func follow(boss: Node3D, environment: Environment) -> void:
	set_flood(boss.daylight())
	running = boss.stage if boss.alive else 3
	breathe(environment)

func breathe(environment: Environment) -> void:
	environment.ambient_light_color = DRY.ambient.lerp(FULL.ambient,flood)
	environment.ambient_light_energy = lerpf(DRY.light,FULL.light,flood)
	environment.fog_light_color = DRY.haze.lerp(FULL.haze,flood)
	environment.fog_density = lerpf(DRY.fog,FULL.fog,flood)
	environment.tonemap_exposure = lerpf(DRY.exposure,FULL.exposure,flood)
	environment.adjustment_contrast = lerpf(DRY.contrast,FULL.contrast,flood)
	environment.adjustment_saturation = lerpf(DRY.colour,FULL.colour,flood)

func shade(at: Vector3, wide: float, much: float) -> void:
	ground.set_shader_parameter("under",Vector4(at.x,at.z,wide,much))

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	bucket.position.x = 3.1+.16*sin(age*.7)
	bucket.position.z = -2.9+.09*sin(age*.9+1.)
	bucket.rotation = Vector3(.05*sin(age*.9),age*.12,.06*sin(age*.7+.4))
	roots.position.x = .02*sin(age*.8)
	for i in falls.size():
		var fall := falls[i]
		var on := i < running
		fall.reach = move_toward(fall.reach,1. if on else 0.,dt*(1.6 if on else 9.))
		fall.much = move_toward(fall.much,1. if on else 0.,dt*2.)
		fall.node.visible = fall.much > .01
		fall.paint.set_shader_parameter("much",fall.much*(.94+.06*sin(age*3.+i)))
		fall.paint.set_shader_parameter("reach",fall.reach)
		for k in 6:
			var bead := spray[i*6+k]
			var t := fposmod(age*1.7+k/6.+i*.3,1.)
			var a := k*2.4+i+floorf(age*1.7+k/6.)*1.9
			bead.visible = fall.reach > .95
			bead.position = Vector3(fall.at.x,0.,fall.at.z)+Vector3(cos(a)*.75*t,1.5*t*(1.-t)+.06,sin(a)*.75*t)
			bead.scale = Vector3.ONE*maxf(.01,1.-t)
	for i in lilies.size():
		lilies[i].rotation.y = .12*sin(age*.4+i)
		lilies[i].rotation.x = .03*sin(age*.9+i*1.7)
