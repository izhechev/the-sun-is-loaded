extends Node3D
const Shapes = preload("res://shapes.gd")
var sky := Sky.new()
var sparks: Array[MeshInstance3D] = []

func metal(node: MeshInstance3D, glow: float) -> void:
	var mat: StandardMaterial3D = node.material_override
	mat.metallic = .35
	if glow > 0.:
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		mat.emission_energy_multiplier = glow

func block(at: Vector3, dims: Vector3, color: String, glow := 0.) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = dims
	var part := Shapes.model(self,box,at,color)
	metal(part,glow)
	return part

func ring(at: Vector3, r: float, width: float, color: String, glow: float) -> MeshInstance3D:
	var torus := TorusMesh.new()
	torus.inner_radius = r-width
	torus.outer_radius = r+width
	torus.rings = 36
	torus.ring_segments = 8
	var part := Shapes.model(self,torus,at,color)
	part.rotation.x = PI*.5
	metal(part,glow)
	return part

func _ready() -> void:
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38,-40,0)
	key.light_color = Color("ffe5cc")
	key.light_energy = 1.45
	add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-18,145,0)
	rim.light_color = Color("ff763f")
	rim.light_energy = 2.4
	add_child(rim)
	var dusk := ProceduralSkyMaterial.new()
	dusk.sky_top_color = Color("241535")
	dusk.sky_horizon_color = Color("fb6c36")
	dusk.ground_horizon_color = dusk.sky_horizon_color
	sky.sky_material = dusk
	var plane := PlaneMesh.new()
	plane.size = Vector2(100,100)
	var floor_mesh := Shapes.model(self,plane,Vector3(0,0,4.35),"231830")
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://forge_floor.gdshader")
	floor_mesh.material_override = surface
	var rng := RandomNumberGenerator.new()
	rng.seed = 783
	for side in [-1,1]:
		for i in 12:
			var z := -17.+i*2.9
			var x: float = side*rng.randf_range(7.,10.)
			var h := rng.randf_range(3.,14.)
			block(Vector3(x,h*.5,z),Vector3(3.,h,2.8),"432539")
			block(Vector3(x-side*1.52,h*.5,z),Vector3(.1,h,.14),"ff6418",2.)
		for i in 4:
			var base := Vector3(side*(4.15 if i!=0 else 3.55),0,-2.8+i*4.4)
			block(base+Vector3.UP*4.,Vector3(1.05,8,1.05),"292033")
			for y in [.24,.54,3.8,4.1,6.6]:
				block(base+Vector3.UP*y,Vector3(1.32,.18,1.32),"ac562b")
			block(base+Vector3.UP*.38,Vector3(1.35,.07,1.35),"ff711a",3.)
			block(base+Vector3(-side*.54,2.1,0),Vector3(.06,3.,.24),"ff7514",3.)
		for n in 2:
			var x: float = side*(2.45+n*3.1)
			block(Vector3(x,3.4,-5.7),Vector3(.68,7.,.3),"ff5011",2.4)
			block(Vector3(x,3.4,-5.52),Vector3(.19,7.,.05),"ffb537",2.)
			for k in 13:
				var link := ring(Vector3(x*.72,1.8+k*.35,-2.2-n),.17,.045,"632d25",.08)
				link.scale.z = 1.53
				link.rotation.y = .3 if k%2 else 1.27
	for z in [-7.,14.]:
		block(Vector3(0,4,z),Vector3(19,9,1),"321d32")
		var hub := Vector3(0,1.9,z+(.65 if z<0 else -.65))
		ring(hub,1.86,.24,"813924",.1)
		ring(hub,1.6,.062,"ff891c",3.)
		ring(hub,2.23,.032,"fe5d23",2.)
		for i in 16:
			var a := TAU*i/16.
			var stud := block(hub+Vector3(cos(a),sin(a),0)*1.95,Vector3(.42,.3,.58),"b55429")
			stud.rotation.z = a
		for i in range(-4,5):
			block(hub+Vector3(i*.29,0,0),Vector3(.08,2.*sqrt(2.1-pow(i*.29,2.)),.12),"f94d0c",.62)
	sparks = Shapes.make_glints(self,85)
	for spark in sparks:
		spark.position = Vector3(rng.randf_range(-6.,6.),rng.randf_range(0.,6.),rng.randf_range(-5.,3.))
		spark.scale = Vector3(.012,.036,.012)*rng.randf_range(.4,1.4)

func _process(dt: float) -> void:
	if visible:
		for spark in sparks:
			spark.position.y = fposmod(spark.position.y+dt*(.74+spark.scale.y*13.),6.)
