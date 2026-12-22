extends Node3D

const Shapes = preload("res://shapes.gd")
var sky := Sky.new()
var lamps: Array[Node3D] = []

func _ready() -> void:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://moonrise.gdshader")
	sky.sky_material = paint
	var plane := PlaneMesh.new()
	plane.size = Vector2(180.,180.)
	var pond := MeshInstance3D.new()
	pond.mesh = plane
	var tiles := ShaderMaterial.new()
	tiles.shader = preload("res://moon_tiles.gdshader")
	pond.material_override = tiles
	add_child(pond)
	for side in [-1,1]:
		for i in 4:
			var base := Vector3(side*(3.74+.54*i),0.,2.8-2.42*i)
			tower(base,1.18 if i<2 else 2.45)
		for i in 7:
			tower(Vector3(side*(5.2+i*3.),0.,-13.-i%3*3.),4.+2.5*sin(i*3.9))
	var rng := RandomNumberGenerator.new()
	rng.seed = 846
	for i in 44:
		var lamp := Node3D.new()
		add_child(lamp)
		lamps.append(lamp)
		var z := rng.randf_range(-24.,-4.)
		lamp.position = Vector3((1 if i%2 else -1)*rng.randf_range(.15,.72)*(5.-z),rng.randf_range(1.,8.),z)
		var bulb := Shapes.ball(lamp,Vector3.ZERO,.166,"ffac58")
		bulb.scale.y = 1.32
		bulb.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bulb.material_override.albedo_color = Color(3.2,1.03,.22)
		for sign_y in [-1,1]:
			band(lamp,Vector3(0,sign_y*.183,0),.105,.105,.046,"6f2836")

func band(parent: Node3D, at: Vector3, lower: float, upper: float, height: float, tint: String) -> void:
	var shape := CylinderMesh.new()
	shape.radial_segments = 8
	shape.bottom_radius = lower
	shape.top_radius = upper
	shape.height = height
	var part := Shapes.model(parent,shape,at,tint)
	part.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if tint == "ffd778":
		part.material_override.albedo_color = Color(2.8,1.36,.41)

func tower(at: Vector3, height: float) -> void:
	band(self,at+Vector3.UP*height*.5,.31,.235,height,"202043")
	for y in [.18,height-.18,height]:
		band(self,at+Vector3.UP*y,.31,.31,.061,"cf8150")
	band(self,at+Vector3.UP*(height+.3),.20,.225,.53,"ffd778")
	band(self,at+Vector3.UP*(height+.59),.46,.46,.062,"e7a969")
	band(self,at+Vector3.UP*(height+.78),.47,.05,.34,"29224c")
	band(self,at+Vector3.UP*(height+1.01),.075,.0,.26,"ffd778")
	for i in 4:
		var a := PI*.5*i+.785
		band(self,at+Vector3(.208*cos(a),height+.30,.208*sin(a)),.028,.028,.53,"432141")

func _process(_dt: float) -> void:
	if not visible:
		return
	var t := Time.get_ticks_msec()*.001
	for i in lamps.size():
		lamps[i].position.y += .14*(sin(t+i)-sin(t-_dt+i))
