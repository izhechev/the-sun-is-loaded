extends Node3D
# The place where suns are hammered. The set is modelled in Sculpt/smithy.py; lava, fire and smoke are shaders.
# It has three looks: lava, the blue fire of the dead, and poison (Sculpt/forge_looks.py).
const Decor := preload("res://decor.gd")
# One matrix turns every orange in the room, first to blue and then to green. The smoke over the poison is violet.
const TURNS := [Basis.IDENTITY,Basis(Vector3(.03,.21,.86),Vector3(.12,.46,.40),Vector3(.30,.30,.78)),Basis(Vector3(.20,.70,.02),Vector3(.18,.46,.10),Vector3(.50,.16,.76))]
const SMOKE := [Basis.IDENTITY,Basis(Vector3(.04,.24,.62),Vector3(.20,.60,.40),Vector3(.30,.30,.85)),Basis(Vector3(.40,.10,.62),Vector3(.30,.50,.30),Vector3(.60,.20,1.1))]
const LOOKS := [{},{
	"Sparks": {"tint":Vector3(.12,.62,1.),"power":2.6,"wind":Vector3(.10,.55,.04)},
	"Key": {"light_color":Color("cfe4ff"),"light_energy":1.05},
},{
	"Sparks": {"tint":Vector3(.45,1.,.10),"bubble":true,"power":1.7,"wind":Vector3(.03,.42,.02)},
	"Key": {"light_color":Color("e4d4ff"),"light_energy":1.10},
	"Rim": {"light_energy":1.2},
	"Iron": {"night":.35,"night_low":Vector3(.022,.010,.036),"night_high":Vector3(.30,.18,.44)},
	"Stone": {"night":.45,"night_low":Vector3(.024,.010,.040),"night_high":Vector3(.34,.20,.50)},
}]
var sky := Sky.new()
var smoke := ShaderMaterial.new()
var things := {}
var only := [[],[],[]]   # what you see in one look only
var worn := 0
var gears: Array[Node3D] = []
var speeds: Array[float] = []
var ghosts: Array[Node3D] = []
# Where each ghost flies: the middle of its round, how far it goes, how fast, where it starts and how big it is.
const HAUNTS := [[Vector3(-1.,3.7,-4.3),Vector3(4.8,.8,1.1),.23,0.,1.25],[Vector3(2.4,5.4,-3.6),Vector3(4.6,.7,2.0),-.19,2.1,1.0],[Vector3(-3.2,5.9,1.2),Vector3(3.6,.6,5.2),.17,4.0,1.15],[Vector3(4.6,4.6,5.6),Vector3(2.6,.7,5.0),-.21,1.2,1.1],[Vector3(0.,4.8,11.6),Vector3(4.2,.8,1.8),.20,3.2,1.2]]
var pot: Node3D
var pour: MeshInstance3D
var age := 0.

func _ready() -> void:
	smoke.shader = preload("res://smoke_sky.gdshader")
	sky.sky_material = smoke
	var finishes := {}
	var set_piece := Decor.place(self,preload("res://art/ember_forge.glb"),finishes,{"Glow":{"power":2.0,"flicker":.07},"Iron":{"rough":.50,"grain":.42},"Gilt":{"rough":.32}})
	things.merge(finishes)
	for entry in [["GearA",.16],["GearB",-.267],["GearC",-.40],["GearD",-.267],["GearE",.13],["GearF",-.15]]:
		gears.append(set_piece.find_child(entry[0],true,false))
		speeds.append(entry[1])
	pot = set_piece.find_child("Crucible",true,false)
	var ground := PlaneMesh.new()
	ground.size = Vector2(70,70)
	card(ground,Vector3(0,.0,4.35),"res://forge_floor.gdshader")
	var mouth := QuadMesh.new()
	mouth.size = Vector2(4.6,4.6)
	card(mouth,Vector3(0,2.55,-7.25),"res://furnace_fire.gdshader")
	var stream := CylinderMesh.new()
	stream.top_radius = .15
	stream.bottom_radius = .10
	stream.height = 3.66
	stream.radial_segments = 12
	stream.rings = 14
	pour = card(stream,Vector3(-4.24,2.36,-4.4),"res://pour.gdshader")
	# Lava falls between the cliffs.
	for spot in [Vector3(-9.55,3.4,-.6),Vector3(9.55,3.9,.4),Vector3(-9.6,3.0,10.8),Vector3(9.6,3.4,11.4)]:
		var fall := CylinderMesh.new()
		fall.top_radius = .42
		fall.bottom_radius = .62
		fall.height = spot.y*2.
		fall.radial_segments = 14
		fall.rings = 18
		var sheet := card(fall,spot,"res://pour.gdshader")
		sheet.scale.x = .45
		Decor.lamp(self,spot*Vector3(.93,.35,1.),"ff5a1a",3.2,5.5)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38,-40,0)
	key.light_color = Color("ffe0c8")
	key.light_energy = 1.25
	key.shadow_enabled = true
	key.shadow_blur = 1.6
	key.directional_shadow_max_distance = 16.
	key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(key)
	things["Key"] = key
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-18,145,0)
	rim.light_color = Color("ff6f36")
	rim.light_energy = 2.0
	add_child(rim)
	things["Rim"] = rim
	# A little cold light from the smoke hole keeps the iron from turning orange all over.
	var cold := DirectionalLight3D.new()
	cold.rotation_degrees = Vector3(-80,30,0)
	cold.light_color = Color("7f8cff")
	cold.light_energy = .42
	add_child(cold)
	Decor.lamp(self,Vector3(0,2.5,-5.0),"ff6420",5.0,8.5)
	Decor.lamp(self,Vector3(-4.3,2.6,-3.4),"ff8a30",3.4,6.)
	for side in [-1.,1.]:
		Decor.lamp(self,Vector3(side*6.0,.7,-1.6),"ff4c14",3.0,6.)
		Decor.lamp(self,Vector3(side*6.0,.7,10.6),"ff4c14",3.0,6.5)
	Decor.lamp(self,Vector3(7.2,2.0,3.7),"ff8230",2.6,4.5)
	Decor.lamp(self,Vector3(-7.4,3.0,5.0),"ffa040",3.4,5.)
	Decor.lamp(self,Vector3(0,3.6,11.4),"ff8a3c",2.6,7.)
	var spark := QuadMesh.new()
	spark.size = Vector2(.024,.050)
	things["Sparks"] = Decor.drift(self,spark,170,Vector3(-9,-.1,-7),Vector3(18,8.,21),{"wind":Vector3(.10,.80,.04),"stray":Vector3(.35,.2,.35),"facing":true,"power":3.4,"tint":Vector3(1.,.36,.06),"least":.3}).material_override
	hide()

# Put on one of the three looks. What only that look needs is built the first time you see it.
func wear(look: int) -> void:
	if look == 1 and only[1].is_empty():
		haunt()
	elif look == 2 and only[2].is_empty():
		poison()
	worn = look
	Decor.dye(self,TURNS[look],only[1]+only[2])
	smoke.set_shader_parameter("dye",SMOKE[look])
	Decor.wear(things,LOOKS,look)
	for i in only.size():
		for part in only[i]:
			part.visible = i == look

func haunt() -> void:
	var stakes := []
	for at in [Vector3(3.15,.0,.35),Vector3(4.45,.0,2.6),Vector3(3.6,.0,8.2)]:
		for side in [-1.,1.]:
			var foot := Vector3(at.x*side,.03,at.z)
			stakes.append(Decor.spot(foot,atan2(-foot.x,6.6-foot.z),1.,0.))
			var fire := Decor.flame(self,foot+Vector3(0,1.70,.0),Vector2(.62,.80),Vector3(.9,2.1,2.7),Vector3(.04,.42,1.6))
			only[1].append(fire)
			only[1].append(Decor.lamp(self,foot+Vector3(0,2.05,.1),"4fb8ff",1.5,3.2))
	only[1].append(Decor.scatter(self,preload("res://art/skull_pike.glb"),stakes,{"Glow":{"power":2.6,"tint":Vector3(.5,1.,1.2)},"Iron":{"rough":.5}}))
	only[1].append(Decor.scatter(self,preload("res://art/skull_heap.glb"),[Decor.spot(Vector3(-6.95,.20,3.0),.6,1.15),Decor.spot(Vector3(6.95,.20,2.75),-.7,1.1),Decor.spot(Vector3(6.9,.22,6.6),-1.4,1.1),Decor.spot(Vector3(-3.6,-.10,-1.15),.3,.95),Decor.spot(Vector3(3.9,-.10,-1.0),-.5,.9)],{}))
	for haunt_of in HAUNTS:
		var spirit := Decor.place(self,preload("res://art/ghost.glb"),{},{"Ghost":{"power":1.9}})
		spirit.scale = Vector3.ONE*float(haunt_of[4])
		ghosts.append(spirit)
		only[1].append(spirit)

func poison() -> void:
	only[2].append(Decor.place(self,preload("res://art/poison_forge.glb"),{},{"Glow":{"power":2.2},"Iron":{"rough":.42},"Gilt":{"rough":.30}}))
	only[2].append(Decor.scatter(self,preload("res://art/slime_barrel.glb"),[Decor.spot(Vector3(-4.75,.05,.35),.5,1.05),Decor.spot(Vector3(-5.35,.22,1.9),1.0,1.1),Decor.spot(Vector3(4.85,.05,.25),-.6,1.05),Decor.spot(Vector3(5.95,.22,1.5),-.4,1.1),Decor.spot(Vector3(6.6,.22,2.7),-1.1,1.1),Decor.spot(Vector3(-6.3,.22,6.2),1.5,1.1),Decor.spot(Vector3(5.9,.22,7.4),-1.8,1.1)],{"Glow":{"power":1.6},"Slime":{"power":.62}}))
	for spot in [Vector3(-3.45,1.5,-1.2),Vector3(3.55,1.4,-1.0),Vector3(7.0,1.4,2.4),Vector3(-7.1,1.4,3.1)]:
		only[2].append(Decor.lamp(self,spot,"9cff3c",2.2,3.6))
	only[2].append(Decor.lamp(self,Vector3(-5.5,5.5,4.),"a040ff",3.4,8.))
	only[2].append(Decor.lamp(self,Vector3(5.5,5.5,4.),"a040ff",3.0,8.))

func card(shape: Mesh, at: Vector3, shader: String) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = shape
	var paint := ShaderMaterial.new()
	paint.shader = load(shader)
	part.material_override = paint
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	part.position = at
	return part

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	for i in gears.size():
		gears[i].rotation.z += dt*speeds[i]
	pot.rotation.z = -.45+.012*sin(age*.8)
	if worn == 1:
		for i in ghosts.size():
			fly(ghosts[i],HAUNTS[i])

# Round and round, slowly, always facing where it goes.
func fly(spirit: Node3D, round_trip: Array) -> void:
	var a: float = age*float(round_trip[2])+float(round_trip[3])
	var reach: Vector3 = round_trip[1]
	var at: Vector3 = round_trip[0]+Vector3(cos(a),sin(a*2.3)*.8,sin(a))*reach
	var next: Vector3 = round_trip[0]+Vector3(cos(a+.05*signf(round_trip[2])),sin((a+.05*signf(round_trip[2]))*2.3)*.8,sin(a+.05*signf(round_trip[2])))*reach
	spirit.basis = Basis.looking_at(next-at,Vector3.UP,true).scaled(Vector3.ONE*float(round_trip[4]))
	spirit.position = at
