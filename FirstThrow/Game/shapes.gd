extends RefCounted

static func model(parent: Node3D, shape: Mesh, at: Vector3, color: String) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = shape
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(color)
	mesh.material_override = paint
	parent.add_child(mesh)
	mesh.position = at
	return mesh

static func ball(parent: Node3D, at: Vector3, radius: float, color: String) -> MeshInstance3D:
	var shape := SphereMesh.new()
	shape.radial_segments = 20
	shape.rings = 10
	shape.radius = radius
	shape.height = radius * 2
	return model(parent, shape, at, color)

static func make_glints(parent: Node3D, count: int) -> Array[MeshInstance3D]:
	var glints: Array[MeshInstance3D] = []
	var shine := StandardMaterial3D.new()
	shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shine.albedo_color = Color(2.6,1.8,.62)
	var spark := sparkle_mesh()
	for i in count:
		var star := MeshInstance3D.new()
		star.mesh = spark
		star.material_override = shine
		star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(star)
		glints.append(star)
	return glints

static func sparkle_mesh() -> ArrayMesh:
	var points := PackedVector3Array()
	for i in 8:
		var a := i*TAU/8.
		var r := .30 if i%2 else 1.
		points.append(Vector3(cos(a)*r*.77, sin(a)*r, 0.))
	var star := SurfaceTool.new()
	star.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		star.add_vertex(Vector3.ZERO)
		star.add_vertex(points[(i+1)%8])
		star.add_vertex(points[i])
	return star.commit()

