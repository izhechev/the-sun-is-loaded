extends "res://stage.gd"
# Closing Time: the storeroom behind the Green Room, where Bai Penko wanted to be alone. A red light turns as long as he is angry.
# When he has calmed down he sits on a crate and sells you everything for half.
const AIR := [{"ambient":Color("ff9a9a"),"light":.44,"haze":Color("4a1420"),"fog":.004,"exposure":.80,"contrast":1.06,"colour":1.16},{"ambient":Color("f0fff0"),"light":.66,"haze":Color("5a8a60"),"fog":.0010,"exposure":.72,"contrast":1.04,"colour":1.22}]
const Nerves := preload("res://menace.gd")
var dawn := 0.
var age := 0.
var fans: Array[Node3D] = []
var signs: Array[Node3D] = []
var seat: Node3D
var keeper: Node3D
var head: Node3D
var rest := Vector3.ZERO
var face := preload("res://evil_face.gd").new()
var mood := Nerves.new(2)
var alarm: OmniLight3D
var smoke := 0.

func build() -> void:
	ceiling(Vector3(1.6,.70,.50),Vector3(.10,.05,.06))
	bring("dens/storeroom",{"Glow":{"power":1.5,"flicker":.05},"Cloth":{"velvet":.5},"Shade":{"glow":.35},"Glass":{}})
	things["Floor"] = Decor.plane(self,Vector2(12.,18.),Vector3(0,.004,3.0),preload("res://den_floor.gdshader"),{"pattern":6})
	light("ffd8c0",1.05,Vector3(-3.0,6.,7.),"ff9a80",.45,Vector3(3.4,5.,-6.))
	glows([[Vector3(-2.8,3.4,1.0),"ffd9a0",2.0,5.4],[Vector3(2.8,3.4,1.0),"ffd9a0",2.0,5.4],[Vector3(-2.6,3.4,6.6),"ffd9a0",1.8,5.6],[Vector3(2.6,3.4,6.6),"ffd9a0",1.8,5.6],[Vector3(0,4.8,-3.6),"ff4a4a",3.0,6.5],[Vector3(0,3.4,3.4),"fff0e0",1.5,6.5]])
	alarm = Decor.lamp(self,Vector3(0,5.2,-1.),"ff2020",0.,9.)
	for side in ["L","R"]:
		fans.append(set_piece.find_child("Fan"+side,true,false))
	for i in 3:
		signs.append(set_piece.find_child("Sign%d" % i,true,false))
	seat = set_piece.find_child("Seat",true,false)
	# The same man, once he is himself again.
	var room: Node3D = preload("res://art/green_room.glb").instantiate()
	keeper = room.find_child("Keeper",true,false)
	keeper.get_parent().remove_child(keeper)
	keeper.owner = null
	room.free()
	add_child(keeper)
	Decor.furnish(keeper,{},{"Glow":{"power":1.25}})
	keeper.position = Vector3(.55,.10,.10)
	head = keeper.find_child("Head",true,false)
	rest = head.position
	add_child(face)
	for side: float in [-1.,1.]:
		var eye := Vector3(.225*side,.075,.415)
		var ball := MeshInstance3D.new()
		ball.mesh = SphereMesh.new()
		ball.mesh.radius = 1.
		ball.mesh.height = 2.
		ball.scale = Vector3(.158,.150,.118)
		var white := StandardMaterial3D.new()
		white.albedo_color = Color("fff4ec")
		white.roughness = .2
		ball.material_override = white
		head.add_child(ball)
		ball.position = eye
		face.add_eye(head,eye,Vector3(.158,.150,.118),Color(.36,.20,.05),face.eyelid(),Color("f0a468"),Color("5a2a1a"))
	calm(false)
	set_dawn(0.)

# He sits there only after the fight.
func calm(now: bool) -> void:
	keeper.visible = now
	face.visible = now
	seat.visible = now

func set_dawn(amount: float) -> void:
	dawn = amount
	(things["Key"] as Light3D).light_color = Color("ffd8c0").lerp(Color("fff4dc"),dawn)
	(things["Key"] as Light3D).light_energy = lerpf(1.05,1.55,dawn)
	(things["Fill"] as Light3D).light_color = Color("ff9a80").lerp(Color("d8ffe0"),dawn)
	lamps.power = lerpf(.85,1.25,dawn)

func follow(boss: Node3D, environment: Environment) -> void:
	set_dawn(boss.daylight())
	smoke = boss.fog
	for i in 3:
		# The prices come up out of the floor when he has a sale. When he changes them, they jump over each other.
		var up: float = boss.signs_up
		var way: float = boss.LANES[boss.signs[i]]-boss.signs_at[i]
		signs[i].visible = up > .01
		signs[i].position = Vector3(boss.signs_at[i],-1.55+1.55*(1.-pow(1.-up,3.)*(1.-2.2*up))+.42*minf(1.,absf(way)*1.4),1.35+.30*clampf(way,-1.,1.))
		signs[i].rotation = Vector3(-.20,0.,.022*sin(age*2.3+i*2.)-.22*clampf(way,-1.,1.))
	fans[0].rotation.x = age*1.2 if boss.fan > 0. else fans[0].rotation.x+.5*boss.fan_speed
	fans[1].rotation.x = age*1.2 if boss.fan < 0. else fans[1].rotation.x-.5*boss.fan_speed
	breathe(environment)

func breathe(environment: Environment) -> void:
	environment.ambient_light_color = AIR[0].ambient.lerp(AIR[1].ambient,dawn).lerp(Color("b0a8c0"),.6*smoke)
	environment.ambient_light_energy = lerpf(AIR[0].light,AIR[1].light,dawn)
	environment.fog_light_color = AIR[0].haze.lerp(AIR[1].haze,dawn).lerp(Color("9a94a8"),smoke)
	environment.fog_density = lerpf(lerpf(AIR[0].fog,AIR[1].fog,dawn),.045,smoke*smoke)
	environment.tonemap_exposure = lerpf(AIR[0].exposure,AIR[1].exposure,dawn)
	environment.adjustment_contrast = lerpf(AIR[0].contrast,AIR[1].contrast,dawn)
	environment.adjustment_saturation = lerpf(AIR[0].colour,AIR[1].colour,dawn)

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	alarm.light_energy = 5.*(1.-dawn)*pow(.5+.5*sin(age*2.6),3.)
	if not keeper.visible:
		return
	# He looks at you, then at the floor. He is sorry.
	var viewer := get_viewport().get_camera_3d()
	var shy := smoothstep(.2,.8,sin(age*.6))
	head.rotation = Vector3(.10+.26*shy,0.,.05*sin(age*.9))
	head.position = rest+Vector3(0,.018*sin(age*1.7),0)
	if viewer:
		var to := viewer.global_position-head.global_position
		head.rotation.y = clampf(atan2(to.x,to.z),-.5,.5)*(1.-.7*shy)
		mood.lids = lerpf(.42,1.,smoothstep(.10,.0,absf(fposmod(age,4.1)-.12)))
		mood.squint = .2
		mood.scowl = -.35
		mood.slit = 1.
		mood.grin = 0.
		face.express(mood,viewer.global_position)
