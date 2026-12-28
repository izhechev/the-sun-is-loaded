extends Node3D
# A drowned sanctuary. The set is modelled in Sculpt/temple.py; the water, the floor and the fish are shaders.
# It has three looks: sunlit water, the black abyss and a forest of kelp (Sculpt/temple_looks.py).
const Decor := preload("res://decor.gd")
const SHINE := 1.3
const TURNS := [Basis.IDENTITY,Basis(Vector3(.055,.045,.13),Vector3(.035,.060,.17),Vector3(.015,.060,.20)),Basis(Vector3(.62,.46,.12),Vector3(.22,.34,.08),Vector3(-.04,.06,.10))]
const LOOKS := [{},{
	"Skin": {"dye":Basis(Vector3(.85,.08,.60),Vector3(.05,.80,.55),Vector3(.10,.55,1.)),"glow":.62},
	"Glow": {"dye":Basis(Vector3(.10,.25,.45),Vector3(.10,.45,.40),Vector3(.10,.35,.50))},
	"Gilt": {"dye":Basis(Vector3(.30,.22,.20),Vector3(.14,.20,.20),Vector3(.06,.10,.20))},
	"Leaf": {"dye":Basis(Vector3(.05,.20,.30),Vector3(.03,.20,.22),Vector3(.02,.10,.20))},
	"Floor": {"daylight":.25},
	"Key": {"light_color":Color("9cb4ff"),"light_energy":1.5},
	"Rim": {"light_color":Color("b45cff"),"light_energy":.8},
	"Pearls": {"tint":Vector3(.30,.62,1.),"power":.9},
	"Specks": {"tint":Vector3(.25,.95,1.),"power":2.2,"wind":Vector3(.03,-.10,.02)},
	"Lamps": {"modulate":Color("4a7cff"),"strength":.7},
	"Beams": {"power":0.},
},{
	"Key": {"light_color":Color("ffe9a8"),"light_energy":1.6},
	"Rim": {"light_color":Color("c8f05a"),"light_energy":.8},
	"Leaf": {"dye":Basis(Vector3(1.1,.62,.10),Vector3(.40,.70,.08),Vector3(.05,.10,.10))},
	"Skin": {"dye":Basis(Vector3(1.05,.12,.04),Vector3(.20,.90,.10),Vector3(.10,.05,.45))},
	"Gloss": {"dye":Basis(Vector3(.90,.35,.08),Vector3(.20,.50,.10),Vector3(-.04,.10,.16))},
	"Gilt": {"dye":Basis(Vector3(.90,.62,.10),Vector3(.10,.20,.05),Vector3(.0,.0,.10))},
	"Stone": {"dye":Basis(Vector3(.52,.50,.24),Vector3(.20,.36,.16),Vector3(-.03,.05,.16))},
	"Floor": {"dye":Basis(Vector3(.85,.20,.08),Vector3(.20,.55,.10),Vector3(-.02,.10,.20)),"open_sea":Vector3(.10,.42,.30)},
	"Shoals": {"dye":Basis(Vector3(1.15,.22,.0),Vector3(.42,.22,.0),Vector3(.22,.10,.02)),"glow":.35},
	"Pearls": {"tint":Vector3(1.,.95,.55)},
	"Specks": {"tint":Vector3(1.,.85,.35)},
	"Lamps": {"modulate":Color("ffcf6a"),"strength":.8},
	"Beams": {"tint":Vector3(1.,.78,.28),"power":.10},
}]
var sky := Sky.new()
var blue := ShaderMaterial.new()
var things := {}
var shining: Array[ShaderMaterial] = []     # what gives light here, and goes out with it
var lamps := Lamps.new()
var beams: Array[ShaderMaterial] = []
var shoals: Array[ShaderMaterial] = []
var only := [[],[],[]]   # what you see in one look only
var worn := 0
var eye: Node3D
var age := 0.

# The lamps share one colour in the other looks.
class Lamps:
	var lights: Array[OmniLight3D] = []
	var own: Array = []
	var modulate := Color.WHITE:
		set(tint):
			modulate = tint
			for i in lights.size():
				lights[i].light_color = own[i][0] if tint == Color.WHITE else tint
	var strength := 1.:
		set(much):
			strength = much
			for i in lights.size():
				lights[i].light_energy = own[i][1]*much

func _ready() -> void:
	blue.shader = preload("res://depths.gdshader")
	sky.sky_material = blue
	var finishes := {}
	Decor.place(self,preload("res://art/sunken_temple.glb"),finishes,{"Glow":{"power":SHINE},"Skin":{"glow":.08},"Leaf":{"sway":2.2}})
	things.merge(finishes)
	shining.append(finishes["Glow"])
	for spot in [[Vector3(0,2.8,-5.),"ffe2ae",3.0,6.5],[Vector3(-4.4,1.4,.6),"58ffd0",2.2,4.],[Vector3(4.4,1.4,.6),"58ffd0",2.2,4.],[Vector3(-6.2,2.0,3.6),"ff8a6a",2.6,5.],[Vector3(6.4,2.0,5.4),"ffb45c",2.8,5.5],[Vector3(0,3.6,11.8),"ffe2ae",2.6,6.5]]:
		lamps.lights.append(Decor.lamp(self,spot[0],spot[1],spot[2],spot[3]))
		lamps.own.append([Color(spot[1]),spot[2]])
	things["Lamps"] = lamps
	for spot in [[Vector3(-3.4,0,-3.2),1.1],[Vector3(3.0,0,-6.0),1.4],[Vector3(-6.6,0,3.8),1.2],[Vector3(7.0,0,4.4),1.3],[Vector3(.8,0,8.8),1.0]]:
		beams.append(Decor.beam(self,spot[0]+Vector3(-2.6,11.,-4.4),spot[0],.30,spot[1],Vector3(.52,1.,.84),.035).material_override)
	var pearl := QuadMesh.new()
	pearl.size = Vector2(.150,.150)
	things["Pearls"] = Decor.drift(self,pearl,64,Vector3(-9,-.1,-8),Vector3(18,8.,21),{"wind":Vector3(.02,.42,.0),"stray":Vector3(.16,.05,.16),"facing":true,"bubble":true,"power":1.7,"tint":Vector3(.62,1.,.95),"least":.22}).material_override
	var speck := QuadMesh.new()
	speck.size = Vector2(.036,.036)
	things["Specks"] = Decor.drift(self,speck,60,Vector3(-7,.0,-7),Vector3(14,5.,17),{"wind":Vector3(.03,-.03,.02),"stray":Vector3(.3,.2,.3),"facing":true,"power":1.2,"tint":Vector3(.6,1.,.85),"least":.4}).material_override
	for shoal in [[Vector3(-1.,4.4,-10.),Vector3(6.,1.2,3.),34,1.5],[Vector3(-8.5,3.4,3.),Vector3(2.6,1.0,4.5),22,1.2],[Vector3(8.8,3.0,3.6),Vector3(2.4,.9,4.),20,1.2],[Vector3(0.,4.6,12.5),Vector3(5.5,.9,3.),24,1.3]]:
		swim(preload("res://art/fish.glb"),shoal[2],shoal[0],shoal[1],shoal[3],0.)
	swim(preload("res://art/manta.glb"),1,Vector3(0,7.4,1.),Vector3(11.,1.2,11.),1.3,1.)
	things["Floor"] = Decor.plane(self,Vector2(60,60),Vector3(0,0,3.8),preload("res://tide.gdshader"))
	for i in 2:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = Vector3(-42,-30,0) if i==0 else Vector3(-25,156,0)
		lamp.light_energy = 1.45 if i==0 else .75
		lamp.light_color = Color("fff3d8") if i==0 else Color("6ff0ff")
		lamp.shadow_enabled = i==0
		lamp.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		lamp.directional_shadow_max_distance = 20.
		lamp.shadow_blur = 3.
		add_child(lamp)
		things["Key" if i == 0 else "Rim"] = lamp
	hide()

# Put on one of the three looks. What only that look needs is built the first time you see it.
func wear(look: int) -> void:
	if look == 1 and only[1].is_empty():
		abyss()
	elif look == 2 and only[2].is_empty():
		forest()
	worn = look
	Decor.dye(self,TURNS[look],only[1]+only[2]+lamps.lights+[things["Key"],things["Rim"]])
	blue.set_shader_parameter("dye",TURNS[look])
	blue.set_shader_parameter("depth",[0.,1.,0.][look])
	# The matrix already reached every material. Only a few have one of their own.
	Decor.wear(things,LOOKS,look,["dye"])
	for group in [["Beams",beams],["Shoals",shoals]]:
		for paint in group[1]:
			Decor.wear({group[0]:paint},LOOKS,look,["dye"])
	for i in only.size():
		for part in only[i]:
			part.visible = i == look

# When the light is out, the floor is black but for two round pools of light.
func shade(dark: float, lantern: Vector3, torch: Vector3) -> void:
	var floor_: ShaderMaterial = things["Floor"]
	floor_.set_shader_parameter("dark",dark)
	floor_.set_shader_parameter("lantern",lantern)
	floor_.set_shader_parameter("torch",torch)
	for paint: ShaderMaterial in shining:
		paint.set_shader_parameter("power",SHINE*(1.-.94*dark))

func abyss() -> void:
	only[1].append(Decor.place(self,preload("res://art/leviathan.glb"),{},{"Bone":{"dye":Basis(Vector3(.10,.10,.24),Vector3(.05,.10,.22),Vector3(.02,.08,.24)),"velvet":.9}}))
	var blooms := [[Vector3(-2.5,4.6,-3.6),1.25,0],[Vector3(2.9,5.5,-4.4),1.7,1],[Vector3(-6.0,3.4,-2.6),1.0,1],[Vector3(6.1,3.2,-2.0),1.15,0],[Vector3(.4,6.7,-8.5),2.1,0],[Vector3(-7.4,5.2,1.6),1.5,0],[Vector3(7.6,4.8,2.4),1.4,1],[Vector3(-3.6,6.4,3.8),1.0,1],[Vector3(3.4,6.6,5.6),1.1,0],[Vector3(-9.2,6.0,-7.),2.3,1],[Vector3(9.6,6.6,-7.6),2.4,0],[Vector3(-4.6,5.4,11.6),1.6,0],[Vector3(4.8,5.0,12.2),1.5,1],[Vector3(-3.4,2.4,-7.8),.7,0],[Vector3(3.7,2.7,-8.2),.8,1]]
	for kind in 2:
		var spots := []
		for bloom in blooms:
			if bloom[2] == kind:
				spots.append(Decor.spot(bloom[0],bloom[0].x,bloom[1]))
				only[1].append(Decor.lamp(self,bloom[0],["38d8ff","ff4cd0"][kind],1.6*bloom[1],2.6+1.6*bloom[1]))
		only[1].append(Decor.scatter(self,preload("res://art/medusa.glb"),spots,{"Medusa":{"tint":[Vector3(.08,.72,1.),Vector3(1.,.16,.72)][kind]}}))
	var burning := {}
	eye = Decor.place(self,preload("res://art/abyss_eye.glb"),burning,{"Glow":{"power":SHINE},"Gloss":{"dye":Basis(Vector3(.62,.02,.05),Vector3(.02,.60,.03),Vector3(.0,.0,.62))},"Skin":{"dye":Basis(Vector3(.60,.0,.0),Vector3(.0,.60,.0),Vector3(.0,.0,.60))}})
	eye.position = Vector3(0,2.75,-6.2)
	shining.append(burning["Glow"])
	only[1].append(eye)
	only[1].append(Decor.lamp(self,Vector3(0,2.75,-4.7),"ff8a2a",2.4,4.6))
	# A little light from where you stand, or you would only see their eyes.
	var front := DirectionalLight3D.new()
	front.light_color = Color("a8c4ff")
	front.light_energy = .75
	add_child(front)
	front.look_at_from_position(Vector3(1.5,5.,9.),Vector3(0,1.4,0))
	only[1].append(front)

func forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var stems := []
	# Thick at the sides and at the back. Nothing grows where you fight.
	for at in [Vector3(-3.2,0,-1.7),Vector3(3.3,0,-2.2),Vector3(-3.9,0,2.9),Vector3(4.0,0,3.4),Vector3(-4.6,0,-4.6),Vector3(4.4,0,-5.6),Vector3(-5.6,0,.8),Vector3(5.5,0,1.0),Vector3(-5.5,0,3.6),Vector3(5.7,0,3.9),Vector3(-2.2,0,-8.4),Vector3(2.6,0,-9.0),Vector3(-5.9,0,-3.2),Vector3(5.8,0,-4.2),Vector3(-6.1,0,6.8),Vector3(6.2,0,7.2)]:
		stems.append(at)
	while stems.size() < 86:
		var a := rng.randf()*TAU
		var r := rng.randf_range(6.6,17.)
		var at := Vector3(r*cos(a),0,3.8+r*sin(a))
		if absf(at.x) > 3.6 or at.z < -7.4 or at.z > 13.:
			stems.append(at)
	var spots := []
	for at in stems:
		spots.append(Decor.spot(at-Vector3(0,.05,0),rng.randf()*TAU,rng.randf_range(.90,1.30)))
	only[2].append(Decor.scatter(self,preload("res://art/kelp_tree.glb"),spots,{"Leaf":{"sway":13.,"glow":.05,"through":.6,"velvet":.2}}))
	for spot in [Vector3(-1.6,0,-4.6),Vector3(4.6,0,-1.2),Vector3(-4.8,0,1.6)]:
		only[2].append(Decor.beam(self,spot+Vector3(-2.6,11.,-4.4),spot,.30,1.3,Vector3(1.,.78,.28),.08))
	swim(preload("res://art/fish.glb"),40,Vector3(1.2,3.0,-5.4),Vector3(5.,.9,2.2),1.9,0.)
	only[2].append(get_child(get_child_count()-1))

# A shoal, or one slow ray, going round and round on its own.
func swim(scene: PackedScene, count: int, at: Vector3, reach: Vector3, size: float, wings: float) -> void:
	var model := scene.instantiate()
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = model.find_children("*","MeshInstance3D",true,false)[0].mesh
	model.free()
	many.instance_count = count
	for i in count:
		many.set_instance_transform(i,Transform3D.IDENTITY)
	var shoal := MultiMeshInstance3D.new()
	shoal.multimesh = many
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://shoal.gdshader")
	for entry in [["reach",reach],["size",size],["wings",wings],["seed",at.x+at.z*3.]]:
		paint.set_shader_parameter(entry[0],entry[1])
	shoal.material_override = paint
	shoal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shoal.custom_aabb = AABB(-reach-Vector3.ONE*2.,reach*2.+Vector3.ONE*4.)
	add_child(shoal)
	shoal.position = at
	shoals.append(paint)

func _process(dt: float) -> void:
	if not visible or worn != 1:
		return
	age += dt
	# The eye follows you, slowly, and blinks when it wants to.
	var viewer := get_viewport().get_camera_3d()
	var ball: Node3D = eye.find_child("Ball",true,false)
	if viewer:
		var to := (viewer.global_position-eye.global_position).normalized()
		ball.rotation = ball.rotation.lerp(Vector3(-asin(to.y)*.9,atan2(to.x,to.z)*1.5,0.),1.-exp(-1.6*dt))
	var blink := smoothstep(.16,.0,absf(fposmod(age,7.3)-.2))
	var squint := .34+.06*sin(age*.4)
	eye.find_child("Upper",true,false).rotation.x = -lerpf(.62-squint*.5,0.,blink)
	eye.find_child("Lower",true,false).rotation.x = lerpf(.66-squint*.4,0.,blink)
