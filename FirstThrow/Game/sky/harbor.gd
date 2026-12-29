extends "res://stage.gd"
# Star Harbor: from here everything sets out that has nothing left to do down there. In a storm nobody sets out.
var boats: Array[Node3D] = []
var lamp_: Node3D
var ray_: Array[MeshInstance3D] = []
var flash := 0.
var age := 0.

func looks() -> Array:
	return [{},{
		"Sky": {"horizon":Vector3(.16,.34,.50),"dusk":Vector3(.06,.10,.30),"zenith":Vector3(.018,.022,.12),"starlight":.15,"orb":Vector3(.55,.75,1.0),"crater":Vector3(.40,.58,.85),"halo":Vector3(.05,.10,.18),"cloud_top":Vector3(.26,.30,.62),"cloud_foot":Vector3(.08,.09,.28)},
		"Floor": {"one":Vector3(.12,.30,.62),"two":Vector3(.80,.92,1.05),"three":Vector3(.22,.16,.36),"four":Vector3(1.,.72,.12),"five":Vector3(.09,.08,.30),"groove":Vector3(.03,.02,.12),"polish":.28},
		"Petal": {"dye":cast(Vector3(.36,.46,1.1),.80)},"Wood": {"dye":cast(Vector3(.62,.70,1.3),.55)},"Stone": {"dye":cast(Vector3(.55,.70,1.3),.5)},
		"Key": {"light_color":Color("b8d8ff"),"light_energy":.95},
		"Fill": {"light_color":Color("5a6aff"),"light_energy":.60},
		"Lamps": {"turn":cast(Vector3(.9,1.0,1.2),.4),"power":.75},
		"Dust": {"tint":Vector3(.55,.80,1.3),"power":1.9,"wind":Vector3(1.1,-3.4,.5),"least":.55},
	}]

func build() -> void:
	heaven({"horizon":Vector3(1.0,.42,.72),"dusk":Vector3(.34,.15,.72),"zenith":Vector3(.045,.030,.30),"starlight":1.,"orb":Vector3(1.6,1.3,.75),"halo":Vector3(.34,.20,.34),"cloud_top":Vector3(.85,.55,1.05),"cloud_foot":Vector3(.34,.18,.66),"orb_size":.8})
	bring("sky/harbor",{"Glow":{"power":1.7,"flicker":.06},"Petal":{"glow":.10},"Cloth":{"velvet":.4,"glow":.04}})
	things["Floor"] = Decor.plane(self,Vector2(8.9,16.6),Vector3(0,0,4.95),preload("res://sky_floor.gdshader"),{"pattern":0,"one":Vector3(.88,.14,.22),"two":Vector3(1.05,.92,.74),"three":Vector3(.58,.25,.20),"four":Vector3(1.,.56,.08),"five":Vector3(.16,.10,.48),"groove":Vector3(.10,.03,.12),"polish":.5})
	light("fff0dc",1.30,Vector3(-3.0,7.5,8.),"9a7cff",.80,Vector3(3.4,6.,-6.))
	glows([[Vector3(0,6.6,-8.2),"ffe08a",4.2,9.],[Vector3(-3.4,3.6,-5.),"ffd070",1.8,5.],[Vector3(5.2,3.2,-3.),"ffb0e0",1.8,5.],[Vector3(-5.6,3.4,3.4),"ffd070",1.8,5.],[Vector3(5.6,3.4,2.4),"a0e4ff",1.8,5.],[Vector3(0,3.6,11.5),"ffc8a0",2.0,6.]])
	things["Dust"] = flakes(76,.055,{"wind":Vector3(.03,.06,.02),"stray":Vector3(.5,.3,.5),"power":2.3,"tint":Vector3(1.3,1.1,.55),"least":.35,"facing":true}).material_override
	for name in ["Boat","Skiff"]:
		boats.append(set_piece.find_child(name,true,false))
	lamp_ = set_piece.find_child("Lamp",true,false)
	for i in 2:
		ray_.append(Decor.beam(self,Vector3(0,7.5,-9.4),Vector3(0,6.4,-2.),.25,1.6,Vector3(1.,.82,.40),.20))
		ray_[i].hide()

func _process(dt: float) -> void:
	if not visible:
		return
	age += dt
	var storm := worn == 1
	for i in boats.size():
		var sea := sin(age*(.9 if storm else .55)+i*2.)
		boats[i].position.y = [.1,0.][i]+(.34 if storm else .12)*sea
		boats[i].rotation = Vector3((.12 if storm else .04)*sin(age*.8+i),0.,(.20 if storm else .06)*cos(age*.7+i*1.4))
	# The lighthouse looks around, and in a storm it looks for you.
	for i in 2:
		var a := age*(.55 if storm else .30)+i*PI
		var way := Vector3(sin(a),-.10,cos(a))
		var top := Vector3(0,7.35,-9.4)
		ray_[i].visible = way.z > -.35
		ray_[i].transform = Transform3D(Basis(Quaternion(Vector3.UP,-way.normalized())),top+way.normalized()*3.9)
	if storm:
		# Now and then there is lightning somewhere behind the clouds.
		flash = maxf(0.,flash-dt*3.2)
		if fposmod(age,5.3) < dt:
			flash = 1.
		things["Key"].light_energy = .95+1.5*flash
		things["Sky"].set_shader_parameter("cloud_top",Vector3(.26,.30,.62)*(1.+2.6*flash))
