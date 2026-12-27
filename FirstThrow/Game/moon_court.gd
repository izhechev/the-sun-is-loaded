extends Node3D
# A stage like a cake on a still lake. The set is modelled in Sculpt/court.py; the lake, the sky and everything in the air are shaders.
# It has three looks: a full moon, a blood moon and a morning in spring (Sculpt/court_looks.py).
const Decor := preload("res://decor.gd")
# What the second and the third look change. Everything not named here stays as it is under the full moon.
const RED := Basis(Vector3(.80,.03,.06),Vector3(.25,.42,.25),Vector3(.22,.10,.20))
const DAY := Basis(Vector3(1.09,.05,.10),Vector3(-.16,.91,-.09),Vector3(-.09,.36,.97))
const LOOKS := [{},{
	"Sky": {"horizon":Vector3(1.20,.30,.09),"dusk":Vector3(.46,.035,.085),"zenith":Vector3(.065,.006,.060),"starlight":.6,
		"orb":Vector3(1.55,.17,.055),"crater":Vector3(1.9,.66,.08),"orb_size":1.42,"orb_slit":1.,"halo":Vector3(.40,.05,.03),
		"cloud_top":Vector3(.80,.16,.17),"cloud_foot":Vector3(.26,.018,.085)},
	"Lake": {"deep":Vector3(.090,.006,.045),"pale":Vector3(.25,.018,.075),"lamplight":Vector3(1.35,.46,.10),"path_light":Vector3(1.6,.34,.10),"glint":Vector3(1.,.17,.15)},
	"Tiles": {"dye":RED},"Stone": {"dye":RED},"Gloss": {"dye":RED},
	"Wood": {"dye":Basis(Vector3(.50,.03,.05),Vector3(.10,.20,.10),Vector3(.10,.0,.06))},
	"Petal": {"dye":Basis(Vector3(.80,.01,.035),Vector3(.10,.16,.07),Vector3(.10,.0,.05))},
	"Leaf": {"dye":Basis(Vector3(.40,.03,.07),Vector3(.36,.05,.08),Vector3(.10,.02,.06))},
	"Bark": {"dye":Basis(Vector3(.60,.03,.08),Vector3(.20,.10,.10),Vector3(.10,.0,.10))},
	"Distant": {"dye":Basis(Vector3(.50,.02,.10),Vector3(.10,.05,.05),Vector3(.22,.02,.12))},
	"Glow": {"tint":Vector3(1.,.60,.36),"power":1.5},
	"Moon": {"light_color":Color("ff8a6a"),"light_energy":1.35},
	"Fill": {"light_color":Color("c05a9a"),"light_energy":.60},
	"Lamps": {"modulate":Color("ff6a2c")},
	"Petals": {"tint":Vector3(1.,.10,.12)},
	"Sparks": {"tint":Vector3(1.,.24,.06),"wind":Vector3(.05,.34,.03)},
},{
	"Sky": {"horizon":Vector3(1.02,.92,.96),"dusk":Vector3(.20,.64,1.08),"zenith":Vector3(.030,.28,.92),"starlight":0.,
		"orb":Vector3(2.2,1.9,1.25),"crater":Vector3(2.2,1.9,1.25),"orb_size":.60,"halo":Vector3(.34,.24,.02),
		"cloud_top":Vector3(1.16,1.05,1.06),"cloud_foot":Vector3(.94,.76,.98)},
	"Lake": {"deep":Vector3(.050,.44,.62),"pale":Vector3(.15,.74,.82),"lamps_on":0.,"path_light":Vector3(1.5,1.35,1.0),"glint":Vector3(.80,1.05,1.05)},
	"Tiles": {"dye":DAY,"litter":.55},"Stone": {"dye":DAY},"Gloss": {"dye":DAY},
	"Leaf": {"dye":Basis(Vector3(1.,.20,.0),Vector3(.30,1.,.0),Vector3(.0,.10,.60))},
	"Distant": {"dye":Basis(Vector3(.20,.20,.10),Vector3(.40,.80,.30),Vector3(.12,.62,.24))},
	"Glow": {"power":1.05},
	"Moon": {"light_color":Color("fff0d2"),"light_energy":1.6},
	"Fill": {"light_color":Color("dcecff"),"light_energy":.62},
	"Lamps": {"modulate":Color("000000")},
	"Petals": {"tint":Vector3(1.,.66,.78),"power":1.},
}]
var sky := Sky.new()
var things := {}
var lamps := Lamps.new()
var only := [[],[],[]]   # what you see in one look only
var worn := 0

# All the lanterns share one colour.
class Lamps:
	var lights: Array[OmniLight3D] = []
	var modulate := Color("ff9a48"):
		set(tint):
			modulate = tint
			for light in lights:
				light.light_color = tint
				light.visible = tint != Color.BLACK

func _ready() -> void:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://moonrise.gdshader")
	sky.sky_material = paint
	things["Sky"] = paint
	var finishes := {}
	var set_piece := Decor.place(self,preload("res://art/moon_court.glb"),finishes,{"Glow":{"power":1.35,"flicker":.08},"Petal":{"glow":.10,"sway":.7},"Leaf":{"sway":.3}})
	set_piece.name = "Set"
	things.merge(finishes)
	things["Tiles"] = Decor.plane(self,Vector2(9.,20.),Vector3(0,0,7.4),preload("res://moon_tiles.gdshader"))
	var lake := Decor.plane(self,Vector2(220.,220.),Vector3(0,-.32,0),preload("res://lake.gdshader"))
	things["Lake"] = lake
	# The lanterns that lie on the water: where their flames are, and how bright.
	var flames := PackedVector4Array()
	for at in [Vector3(4.40,1.38,2.70),Vector3(4.85,1.48,.20),Vector3(5.35,2.58,-2.30),Vector3(6.10,2.58,-5.00),Vector3(8.40,2.08,8.20),Vector3(13.50,2.58,11.00),Vector3(17.00,2.98,4.00)]:
		for side in [-1.,1.]:
			flames.append(Vector4(at.x*side,at.y,at.z,1.))
	for at in [Vector2(3.10,-7.40),Vector2(1.40,-10.40),Vector2(5.20,-12.20),Vector2(9.40,-14.50),Vector2(11.50,-4.20)]:
		flames.append(Vector4(-at.x,.04,at.y,.8))
		flames.append(Vector4(at.x+.6,.04,at.y,.8))
	for at in [Vector3(3.15,3.42,14.86),Vector3(-3.15,3.42,14.86),Vector3(11.6,1.1,-2.9),Vector3(-10.9,1.0,-7.9)]:
		flames.append(Vector4(at.x,at.y,at.z,1.4))
	lake.set_shader_parameter("lamps",flames)
	lake.set_shader_parameter("lit",flames.size())
	var moon := DirectionalLight3D.new()
	moon.light_color = Color("c9c4ff")
	moon.light_energy = 1.15
	moon.shadow_enabled = true
	moon.shadow_bias = .04
	moon.shadow_normal_bias = 1.
	moon.shadow_blur = 3.
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	moon.directional_shadow_max_distance = 18.
	add_child(moon)
	moon.look_at_from_position(Vector3(2.4,9.,-7.),Vector3.ZERO)
	things["Moon"] = moon
	var fill := DirectionalLight3D.new()
	fill.light_color = Color("7f86e6")
	fill.light_energy = .62
	add_child(fill)
	fill.look_at_from_position(Vector3(-3.,6.,9.),Vector3.ZERO)
	things["Fill"] = fill
	for side in [-1.,1.]:
		lamps.lights.append(Decor.lamp(self,Vector3(side*3.95,1.55,2.8),"ff9a48",1.7,3.6))
		lamps.lights.append(Decor.lamp(self,Vector3(side*4.7,2.6,-1.9),"ff9a48",1.8,4.6))
		lamps.lights.append(Decor.lamp(self,Vector3(side*2.9,3.0,13.9),"ff9a48",3.2,7.))
	lamps.lights.append(Decor.lamp(self,Vector3(11.6,1.4,-1.2),"ff9a48",2.4,6.))
	things["Lamps"] = lamps
	only[0].append(Decor.lamp(self,Vector3(-7.6,1.2,3.2),"ff86b4",2.,5.))
	var lantern: Mesh = mesh_in(preload("res://art/sky_lantern.glb"))
	only[0].append(Decor.drift(self,lantern,26,Vector3(-21,1.4,-27),Vector3(42,10.5,22),{"wind":Vector3(.10,.10,.02),"stray":Vector3(.25,.14,.2),"upright":true,"power":1.5,"least":1.0}))
	only[0].append(Decor.drift(self,lantern,14,Vector3(-24,2.2,14),Vector3(48,10.,22),{"wind":Vector3(-.08,.10,.0),"stray":Vector3(.25,.14,.2),"upright":true,"power":1.4,"least":1.}))
	var petal := QuadMesh.new()
	petal.size = Vector2(.105,.080)
	things["Petals"] = Decor.drift(self,petal,70,Vector3(-9,-.3,-5),Vector3(18,6.,15),{"wind":Vector3(.42,-.33,.10),"stray":Vector3(.30,.06,.30),"spin":.8,"petal":true,"power":.85,"tint":Vector3(1.,.40,.60)}).material_override
	var spark := QuadMesh.new()
	spark.size = Vector2(.050,.050)
	var sparks := Decor.drift(self,spark,44,Vector3(-9,-.2,-6),Vector3(18,2.4,18),{"wind":Vector3(.05,.04,.03),"stray":Vector3(.6,.25,.6),"power":3.2,"tint":Vector3(.9,1.,.35),"least":.4,"facing":true})
	things["Sparks"] = sparks.material_override
	only[0].append(sparks)
	only[1].append(sparks)
	hide()

# Put on one of the three looks. What only that look needs is built the first time you see it.
func wear(look: int) -> void:
	if look == 1 and only[1].size() == 1:
		blood_moon()
	elif look == 2 and only[2].is_empty():
		blossom()
	worn = look
	# The lake and the wet stone mirror the same sky.
	Decor.wear(things,LOOKS.map(func(part: Dictionary) -> Dictionary:
		var all := part.duplicate()
		for wet in ["Lake","Tiles"]:
			all[wet] = part.get("Sky",{}).merged(part.get(wet,{}))
		return all),look)
	for i in only.size():
		for part in only[i]:
			part.visible = part in only[look]

func blood_moon() -> void:
	only[1].append(Decor.place(self,preload("res://art/blood_moon.glb")))
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	# Spider lilies stand in the water all round the stage, and thick on both sides of it.
	var beds := []
	for i in 84:
		var a := rng.randf_range(-.35,PI+.35)
		var r := 5.10+absf(rng.randfn(0.,.45))
		if i%3 == 0:
			a = (0. if i%2 else PI)+rng.randfn(0.,.30)
			r = rng.randf_range(5.1,6.3)
		beds.append(Decor.spot(Vector3(r*cos(a),-.36,1.4-r*sin(a)),rng.randf()*TAU,rng.randf_range(1.25,1.85),rng.randf_range(-.12,.12)))
	for i in 34:
		var side := -1. if i%2 else 1.
		beds.append(Decor.spot(Vector3(side*rng.randf_range(3.1,4.9),-.36,rng.randf_range(5.4,13.5)),rng.randf()*TAU,rng.randf_range(1.1,1.6),rng.randf_range(-.12,.12)))
	only[1].append(Decor.scatter(self,preload("res://art/spider_lily.glb"),beds,{"Petal":{"glow":.30,"velvet":.8},"Leaf":{"sway":.8}}))
	# Crows on the railing. All of them face you.
	var perches := []
	for post in [1,2,6,7]:
		var a: float = .28+(PI-.56)*post/8.
		var at := Vector3(4.0*cos(a),.86,1.4-4.0*sin(a))
		perches.append(Decor.spot(at,atan2(-at.x,7.2-at.z)+rng.randf_range(-.25,.25),rng.randf_range(1.15,1.4)))
	only[1].append(Decor.scatter(self,preload("res://art/crow.glb"),perches,{"Glow":{"power":1.8}}))
	var swarm := MultiMesh.new()
	swarm.transform_format = MultiMesh.TRANSFORM_3D
	swarm.mesh = mesh_in(preload("res://art/bat.glb"),"*Wing*")
	swarm.instance_count = 15
	for i in 15:
		swarm.set_instance_transform(i,Transform3D.IDENTITY)
	var bats := MultiMeshInstance3D.new()
	bats.multimesh = swarm
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://butterfly.gdshader")
	paint.set_shader_parameter("span",Vector3(22.,6.,11.))
	paint.set_shader_parameter("size",Vector2(2.0,3.0))
	paint.set_shader_parameter("beat",2.4)
	paint.set_shader_parameter("mixed",0.)
	paint.set_shader_parameter("glow",.10)
	bats.material_override = paint
	bats.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bats.custom_aabb = AABB(Vector3.ZERO,Vector3(22.,6.,11.))
	add_child(bats)
	bats.position = Vector3(-11.,2.6,-16.)
	only[1].append(bats)
	only[1].append(Decor.lamp(self,Vector3(0,2.6,-5.),"ff2a18",2.4,8.))

func blossom() -> void:
	only[2].append(Decor.place(self,preload("res://art/blossom_court.glb"),{},{"Leaf":{"sway":0.}}))
	var trees := [Decor.spot(Vector3(-4.9,-.10,-8.5),.9,1.),Decor.spot(Vector3(5.4,-.10,-9.1),2.6,1.08),Decor.spot(Vector3(-7.8,-.10,-2.3),.2,.86),Decor.spot(Vector3(-7.7,-.10,7.2),4.,.84),Decor.spot(Vector3(8.3,-.10,-6.9),1.4,.92)]
	only[2].append(Decor.scatter(self,preload("res://art/cherry.glb"),trees,{"Petal":{"glow":.06,"sway":.7}}))
	var petal := QuadMesh.new()
	petal.size = Vector2(.125,.095)
	only[2].append(Decor.drift(self,petal,170,Vector3(-9,-.3,-6),Vector3(18,6.6,17),{"wind":Vector3(.34,-.40,.08),"stray":Vector3(.34,.08,.34),"spin":.9,"petal":true,"power":1.,"tint":Vector3(1.,.70,.79)}))

func mesh_in(scene: PackedScene, called := "*Glow*") -> Mesh:
	var model := scene.instantiate()
	var part: MeshInstance3D = model.find_children(called,"MeshInstance3D",true,false)[0]
	var found := part.mesh
	model.free()
	return found
