extends Node3D
# A stone dais on a still lake. The set is modelled in Sculpt/court.py; the lake, the sky and everything in the air are shaders.
# It has three looks: a full moon, a blood moon and a morning in spring (Sculpt/court_looks.py).
const Decor := preload("res://decor.gd")
# What the second and the third look change. Everything not named here stays as it is under the full moon.
const LOOKS := [{},{
	"Sky": {"horizon":Vector3(.80,.055,.025),"horizon_back":Vector3(.30,.020,.020),"dusk":Vector3(.20,.010,.018),"zenith":Vector3(.020,.002,.006),
		"starlight":.35,"orb":Vector3(2.5,.30,.10),"orb_face":Vector3(.30,1.15,17.),"orb_size":1.62,"orb_slit":1.,"halo":Vector3(.62,.07,.03),"band":Vector3.ZERO,
		"cloud":Vector3(.75,.05,.02),"cloud_back":Vector3(.20,.01,.01),"peak":Vector3(.30,.03,.03),"peak_back":Vector3(.12,.010,.015),
		"foothill":Vector3(.018,.003,.006),"foothill_back":Vector3(.014,.002,.005),"crest":Vector3(.26,.03,.02),"valley":Vector3(.50,.05,.03),"valley_back":Vector3(.18,.015,.015)},
	"Lake": {"deep":Vector3(.030,.001,.002),"lamplight":Vector3(1.9,.30,.08),"path_light":Vector3(1.9,.22,.07)},
	"Tiles": {"dye":Basis(Vector3(.60,.10,.10),Vector3(.25,.10,.08),Vector3(.42,.05,.10)),"inlay":Vector3(.62,.20,.09),"spark":Vector3(.90,.06,.03),
		"lamplight":Vector3(.62,.10,.03),"litter":.16,"litter_dark":Vector3(.10,.0,.005),"litter_light":Vector3(.55,.03,.03)},
	"Stone": {"night":.88,"night_low":Vector3(.010,.004,.007),"night_high":Vector3(.34,.13,.14)},
	"Gloss": {"night":.60,"night_low":Vector3(.020,.002,.004),"night_high":Vector3(.35,.03,.03)},
	"Petal": {"night":.90,"night_low":Vector3(.06,.0,.005),"night_high":Vector3(.55,.02,.03)},
	"Leaf": {"night":.80,"night_low":Vector3(.010,.008,.008),"night_high":Vector3(.14,.07,.05)},
	"Bark": {"night":.80,"night_low":Vector3(.008,.004,.006),"night_high":Vector3(.10,.05,.05)},
	"Glow": {"tint":Vector3(1.,.42,.26),"power":1.7},
	"Moon": {"light_color":Color("ff5a3c"),"light_energy":1.5},
	"Fill": {"light_color":Color("7a3a5e"),"light_energy":.55},
	"Lamps": {"modulate":Color("ff5a24")},
	"Petals": {"tint":Vector3(.75,.03,.04)},
	"Sparks": {"tint":Vector3(1.,.16,.04),"wind":Vector3(.05,.34,.03)},
},{
	"Sky": {"horizon":Vector3(1.30,.86,.66),"horizon_back":Vector3(.98,.82,.84),"dusk":Vector3(.50,.72,1.04),"zenith":Vector3(.075,.30,.80),
		"starlight":0.,"orb":Vector3(4.2,3.5,2.5),"orb_face":Vector3(1.,.0,10.),"orb_size":.62,"halo":Vector3(.85,.62,.42),"band":Vector3.ZERO,
		"cloud":Vector3(1.35,1.10,1.02),"cloud_back":Vector3(1.05,.98,1.02),"peak":Vector3(.58,.60,.86),"peak_back":Vector3(.56,.60,.82),
		"foothill":Vector3(.20,.30,.46),"foothill_back":Vector3(.22,.32,.46),"crest":Vector3(.30,.22,.20),"valley":Vector3(1.10,.80,.76),"valley_back":Vector3(.88,.78,.84)},
	"Lake": {"deep":Vector3(.035,.120,.150),"lamplight":Vector3.ZERO,"path_light":Vector3(1.6,1.3,.9),"mirror":.30},
	"Tiles": {"dye":Basis(Vector3(1.50,1.24,1.14),Vector3(1.50,1.30,1.22),Vector3(.90,.80,.84)),"inlay":Vector3(.95,.56,.22),"spark":Vector3(.90,.30,.42),
		"lamplight":Vector3.ZERO,"litter":.85,"litter_dark":Vector3(.80,.26,.42),"litter_light":Vector3(1.15,.66,.80)},
	"Stone": {"night":.92,"night_low":Vector3(.16,.17,.20),"night_high":Vector3(1.15,1.05,1.0)},
	"Gloss": {"night":.90,"night_low":Vector3(.50,.060,.030),"night_high":Vector3(1.,.30,.14)},
	"Glow": {"power":.9},
	"Moon": {"light_color":Color("fff0d2"),"light_energy":2.3},
	"Fill": {"light_color":Color("dfe8ff"),"light_energy":1.15},
	"Lamps": {"modulate":Color("000000")},
	"Petals": {"tint":Vector3(1.,.72,.80),"power":1.},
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
	var set_piece := Decor.place(self,preload("res://art/moon_court.glb"),finishes,{"Glow":{"power":1.55,"flicker":.10},"Stone":{"velvet":.30},"Petal":{"glow":.34}})
	set_piece.name = "Set"
	things.merge(finishes)
	things["Tiles"] = sheet(Vector2(9.,20.),Vector3(0,.0,7.4),"res://moon_tiles.gdshader").material_override
	var lake := sheet(Vector2(220.,220.),Vector3(0,-.32,0),"res://lake.gdshader")
	things["Lake"] = lake.material_override
	# Lanterns to mirror in the water: where their flames stand, and how bright.
	var flames := PackedVector4Array()
	for at in [Vector3(4.16,1.49,2.8),Vector3(4.28,1.49,.38),Vector3(4.82,2.76,-2.04),Vector3(5.36,2.76,-4.46),Vector3(5.4,3.63,-13.),Vector3(8.5,2.32,-16.),Vector3(11.6,5.53,-19.),Vector3(14.7,2.18,-13.),Vector3(8.4,2.18,8.2),Vector3(13.5,2.88,11.),Vector3(17.,3.28,4.)]:
		for side in [-1.,1.]:
			flames.append(Vector4(at.x*side,at.y,at.z,1.))
	for at in [Vector3(2.95,3.35,14.9),Vector3(-2.95,3.35,14.9),Vector3(13.,1.3,1.2),Vector3(-14.6,1.2,5.2)]:
		flames.append(Vector4(at.x,at.y,at.z,1.6))
	lake.material_override.set_shader_parameter("lamps",flames)
	lake.material_override.set_shader_parameter("lit",flames.size())
	var moon := DirectionalLight3D.new()
	moon.light_color = Color("c9c4ff")
	moon.light_energy = 1.15
	add_child(moon)
	moon.look_at_from_position(Vector3(1.2,7.,-10.),Vector3.ZERO)
	things["Moon"] = moon
	var fill := DirectionalLight3D.new()
	fill.light_color = Color("7f86e6")
	fill.light_energy = .62
	add_child(fill)
	fill.look_at_from_position(Vector3(-3.,6.,9.),Vector3.ZERO)
	things["Fill"] = fill
	for side in [-1.,1.]:
		lamps.lights.append(Decor.lamp(self,Vector3(side*3.95,1.75,3.1),"ff9a48",1.7,3.6))
		lamps.lights.append(Decor.lamp(self,Vector3(side*4.5,2.9,-1.9),"ff9a48",1.8,4.6))
		lamps.lights.append(Decor.lamp(self,Vector3(side*2.9,3.0,13.9),"ff9a48",3.2,7.))
	lamps.lights.append(Decor.lamp(self,Vector3(13.,1.5,3.4),"ff9a48",2.4,6.))
	things["Lamps"] = lamps
	only[0].append(Decor.lamp(self,Vector3(-8.4,1.4,1.7),"ff86b4",2.4,5.5))
	var lantern: Mesh = mesh_in(preload("res://art/sky_lantern.glb"))
	only[0].append(Decor.drift(self,lantern,46,Vector3(-21,1.4,-27),Vector3(42,10.5,22),{"wind":Vector3(.10,.10,.02),"stray":Vector3(.25,.14,.2),"upright":true,"power":2.6,"least":1.0}))
	only[0].append(Decor.drift(self,lantern,26,Vector3(-24,2.2,14),Vector3(48,10.,22),{"wind":Vector3(-.08,.10,.0),"stray":Vector3(.25,.14,.2),"upright":true,"power":2.2,"least":1.}))
	var petal := QuadMesh.new()
	petal.size = Vector2(.055,.040)
	things["Petals"] = Decor.drift(self,petal,150,Vector3(-9,-.3,-5),Vector3(18,6.,15),{"wind":Vector3(.42,-.33,.10),"stray":Vector3(.30,.06,.30),"spin":.8,"petal":true,"power":.85,"tint":Vector3(1.,.40,.60)}).material_override
	var spark := QuadMesh.new()
	spark.size = Vector2(.030,.030)
	var sparks := Decor.drift(self,spark,60,Vector3(-9,-.2,-6),Vector3(18,2.4,18),{"wind":Vector3(.05,.04,.03),"stray":Vector3(.6,.25,.6),"power":3.2,"tint":Vector3(.9,1.,.35),"least":.4,"facing":true})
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
	only[1].append(Decor.place(self,preload("res://art/blood_moon.glb"),{},{"Bark":{"velvet":.3},"Petal":{"glow":.25}}))
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	# Spider lilies stand in the water all round the dais, and thick on both sides of it.
	var beds := []
	for i in 230:
		var a := rng.randf_range(-.35,PI+.35)
		var r := 4.62+absf(rng.randfn(0.,.55))
		if i%3 == 0:
			a = (0. if i%2 else PI)+rng.randfn(0.,.30)
			r = rng.randf_range(4.6,6.0)
		beds.append(Decor.spot(Vector3(r*cos(a),-.36,1.4-r*sin(a)),rng.randf()*TAU,rng.randf_range(1.45,2.05),rng.randf_range(-.12,.12)))
	for i in 90:
		var side := -1. if i%2 else 1.
		beds.append(Decor.spot(Vector3(side*rng.randf_range(2.75,4.6),-.36,rng.randf_range(4.6,13.5)),rng.randf()*TAU,rng.randf_range(1.2,1.8),rng.randf_range(-.12,.12)))
	only[1].append(Decor.scatter(self,preload("res://art/spider_lily.glb"),beds,{"Petal":{"glow":.42,"velvet":.8},"Leaf":{"sway":.8}}))
	# Crows on the railing. All of them face you.
	var perches := []
	for post in [1,3,9,11]:
		var a: float = .28+(PI-.56)*post/12.
		var at := Vector3(3.96*cos(a),.80,1.4-3.96*sin(a))
		perches.append(Decor.spot(at,atan2(-at.x,7.2-at.z)+rng.randf_range(-.25,.25),rng.randf_range(1.15,1.35)))
	only[1].append(Decor.scatter(self,preload("res://art/crow.glb"),perches,{"Glow":{"power":3.4},"Gloss":{"rough":.32,"velvet":.9}}))
	var swarm := MultiMesh.new()
	swarm.transform_format = MultiMesh.TRANSFORM_3D
	swarm.mesh = mesh_in(preload("res://art/bat.glb"),"*Wing*")
	swarm.instance_count = 26
	for i in 26:
		swarm.set_instance_transform(i,Transform3D.IDENTITY)
	var bats := MultiMeshInstance3D.new()
	bats.multimesh = swarm
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://butterfly.gdshader")
	paint.set_shader_parameter("span",Vector3(22.,6.5,11.))
	paint.set_shader_parameter("size",Vector2(1.5,2.6))
	paint.set_shader_parameter("beat",2.4)
	paint.set_shader_parameter("mixed",0.)
	paint.set_shader_parameter("glow",.02)
	bats.material_override = paint
	bats.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bats.custom_aabb = AABB(Vector3.ZERO,Vector3(22.,6.5,11.))
	add_child(bats)
	bats.position = Vector3(-11.,2.6,-15.)
	only[1].append(bats)
	only[1].append(Decor.lamp(self,Vector3(0,2.6,-5.),"ff2a18",2.4,8.))

func blossom() -> void:
	only[2].append(Decor.place(self,preload("res://art/blossom_court.glb"),{},{"Leaf":{"sway":0.}}))
	var trees := [Decor.spot(Vector3(-6.6,-.27,-2.4),.9,1.),Decor.spot(Vector3(6.7,-.27,-3.6),2.6,1.12),Decor.spot(Vector3(7.6,-.27,5.4),.2,.88),Decor.spot(Vector3(-7.8,-.27,6.6),4.,.82)]
	only[2].append(Decor.scatter(self,preload("res://art/cherry.glb"),trees,{"Petal":{"glow":.10,"velvet":.35,"sway":.6}}))
	var petal := QuadMesh.new()
	petal.size = Vector2(.070,.050)
	only[2].append(Decor.drift(self,petal,420,Vector3(-9,-.3,-6),Vector3(18,6.6,17),{"wind":Vector3(.34,-.40,.08),"stray":Vector3(.34,.08,.34),"spin":.9,"petal":true,"power":1.,"tint":Vector3(1.,.70,.79)}))

func sheet(size: Vector2, at: Vector3, shader: String) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = size
	var part := MeshInstance3D.new()
	part.mesh = plane
	var paint := ShaderMaterial.new()
	paint.shader = load(shader)
	part.material_override = paint
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	part.position = at
	return part

func mesh_in(scene: PackedScene, called := "*Glow*") -> Mesh:
	var model := scene.instantiate()
	var part: MeshInstance3D = model.find_children(called,"MeshInstance3D",true,false)[0]
	var found := part.mesh
	model.free()
	return found
