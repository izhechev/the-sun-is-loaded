extends Node3D
# Fat eyelids, slit pupils and a mouth full of teeth for any creature. The mood comes from menace.gd.

const Nerves := preload("res://menace.gd")
const EyeInk := preload("res://evil_eye.gdshader")
const MouthInk := preload("res://mouth.gdshader")
const SkinLips := preload("res://lips.gdshader")
const RIM := deg_to_rad(62.)
const SHUT := deg_to_rad(-40.)

var eyes: Array[Dictionary] = []
var whites: Array[ShaderMaterial] = []
var mouth: Node3D
var maw := ShaderMaterial.new()
var lips := ShaderMaterial.new()

# A cap of the unit sphere facing +Z with flat 0..1 coordinates for the iris drawing.
static func cap(spread: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	const RINGS := 7
	const SIDES := 28
	for j in RINGS+1:
		var r := j/float(RINGS)
		for i in SIDES+1:
			var a := TAU*i/SIDES
			var p := Vector3(cos(a)*sin(spread*r),sin(a)*sin(spread*r),cos(spread*r))
			tool.set_normal(p)
			tool.set_uv(Vector2(.5+.5*r*cos(a),.5-.5*r*sin(a)))
			tool.add_vertex(p)
	for j in RINGS:
		for i in SIDES:
			var k := j*(SIDES+1)+i
			for n in [k,k+1,k+SIDES+1,k+1,k+SIDES+2,k+SIDES+1]:
				tool.add_index(n)
	return tool.commit()

# Half a unit sphere, pole up, with a rolled rim so the lid has some thickness.
# The rim thins out toward the corners and `sink` tucks them into the eye, so the two lids meet.
static func lid(flesh: Color, edge: Color, sink := 0.) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SIDES := 48
	var rows := []
	for j in 11:
		var t := PI*.5*(1.-j/10.)
		rows.append([Vector2(cos(t),sin(t)),Vector2(cos(t),sin(t)),0.])
	rows.append([Vector2(1.045,-.030),Vector2(1.,.05),0.])
	rows.append([Vector2(1.050,-.080),Vector2(.85,-.55),.35])
	rows.append([Vector2(1.005,-.125),Vector2(.2,-1.),1.])
	rows.append([Vector2(.90,-.09),Vector2(-.3,-1.),1.])
	for row in rows:
		for i in SIDES+1:
			var a := TAU*i/SIDES
			tool.set_color(flesh.lerp(edge,row[2]))
			tool.set_normal(Vector3(row[1].x*cos(a),row[1].y,row[1].x*sin(a)).normalized())
			var corner := pow(absf(cos(a)),5.)
			var at: Vector2 = row[0] if row[0].y >= 0. else row[0].lerp(Vector2(1.,0.),corner)
			tool.add_vertex(Vector3(at.x*cos(a),at.y,at.x*sin(a))*(1.-sink*corner*row[2]))
	for j in rows.size()-1:
		for i in SIDES:
			var k := j*(SIDES+1)+i
			for n in [k,k+SIDES+1,k+1,k+1,k+SIDES+1,k+SIDES+2]:
				tool.add_index(n)
	return tool.commit()

func part(parent: Node3D, shape: Mesh, paint: Material) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = shape
	piece.material_override = paint
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(piece)
	return piece

static func eyelid() -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://lid.gdshader")
	return paint

# A white ball for the iris to slide over. It goes black when its owner is about to strike.
func add_ball(parent: Node3D, at: Vector3, size: Vector3) -> void:
	var globe := SphereMesh.new()
	globe.radius = 1.
	globe.height = 2.
	globe.radial_segments = 32
	globe.rings = 16
	var white := ShaderMaterial.new()
	white.shader = preload("res://sclera.gdshader")
	white.set_shader_parameter("size",Vector2.ONE)
	whites.append(white)
	var ball := part(parent,globe,white)
	ball.position = at
	ball.scale = size

# `size` is the radius of the eyeball on each axis; `skin` paints the lids from their vertex colours.
func add_eye(parent: Node3D, at: Vector3, size: Vector3, tone: Color, skin: Material, flesh: Color, edge: Color, fury := Color(1.,.20,.015)) -> void:
	var pivot := Node3D.new()
	parent.add_child(pivot)
	pivot.position = at
	var ink := ShaderMaterial.new()
	ink.shader = EyeInk
	ink.set_shader_parameter("tone",Vector3(tone.r,tone.g,tone.b))
	ink.set_shader_parameter("fury",Vector3(fury.r,fury.g,fury.b))
	eyes.append({"pivot":pivot,"size":size,"ink":ink,"iris":part(pivot,cap(.80),ink),
		"upper":part(pivot,lid(flesh,edge,.07),skin),"lower":part(pivot,lid(flesh,edge,.13),skin),"side":signf((parent.position+at).x)})

func recolor(tone: Color) -> void:
	for eye in eyes:
		eye.ink.set_shader_parameter("tone",Vector3(tone.r,tone.g,tone.b))

# A real set of jaws behind a pair of lips. `spot` and `size` place it on the face; `shell` and `core` say how the face curves.
func add_mouth(parent: Node3D, jaws: PackedScene, spot: Vector2, size: float, shell: Vector3, core: Vector3, looks := {}) -> void:
	mouth = Node3D.new()
	mouth.name = "Mouth set"
	parent.add_child(mouth)
	maw.shader = MouthInk
	lips.shader = SkinLips
	for paint in [maw,lips]:
		for entry in [["spot",spot],["size",size],["shell",shell],["core",core]]:
			paint.set_shader_parameter(entry[0],entry[1])
		for key in looks:
			paint.set_shader_parameter(key,looks[key])
	var set_piece := jaws.instantiate()
	var bite := part(mouth,set_piece.find_child("Jaws",true,false).mesh,maw)
	set_piece.free()
	var rim := part(mouth,ribbon(84,9),lips)
	for piece in [bite,rim]:
		piece.custom_aabb = AABB(core-shell*1.2,shell*2.4)

# A flat strip of quads. lips.gdshaderinc wraps it around the opening.
static func ribbon(around: int, across: int) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in across+1:
		for i in around+1:
			tool.set_normal(Vector3.BACK)
			tool.set_uv(Vector2(i/float(around),j/float(across)))
			tool.add_vertex(Vector3(i/float(around),j/float(across),0.))
	for j in across:
		for i in around:
			var k := j*(around+1)+i
			for n in [k,k+around+1,k+1,k+1,k+around+1,k+around+2]:
				tool.add_index(n)
	return tool.commit()

# Rotate in unit-sphere space and stretch afterwards, so lids hug an oval eye at every angle.
func hug(node: MeshInstance3D, size: Vector3, turn: Basis) -> void:
	node.transform = Transform3D(Basis.from_scale(size)*turn,Vector3.ZERO)

func express(mood: Nerves, prey: Vector3, flash := 0.) -> void:
	for white in whites:
		white.set_shader_parameter("hollow",.97*smoothstep(.12,.75,mood.rage))
	for eye in eyes:
		var pivot: Node3D = eye.pivot
		if not pivot.is_visible_in_tree():
			continue
		var local := pivot.to_local(prey)
		var yaw := clampf(atan2(local.x,maxf(.2,local.z)),-.50,.50)
		var pitch := clampf(atan2(local.y,maxf(.2,Vector2(local.x,local.z).length())),-.36,.42)
		hug(eye.iris,eye.size*1.018,Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,-pitch))
		var slant: float = mood.scowl*eye.side
		var top := lerpf(RIM,SHUT,mood.lids)
		var bottom := lerpf(-RIM-.25,-.12,mood.squint)
		hug(eye.upper,eye.size*1.075,Basis(Vector3.BACK,slant)*Basis(Vector3.RIGHT,-top))
		hug(eye.lower,eye.size*1.05,Basis(Vector3.BACK,-slant*.35)*Basis(Vector3.RIGHT,-bottom)*Basis(Vector3.BACK,PI))
		eye.ink.set_shader_parameter("slit",mood.slit)
		eye.ink.set_shader_parameter("glow",mood.glow)
		eye.ink.set_shader_parameter("flash",flash)
	if mouth:
		for paint in [maw,lips]:
			paint.set_shader_parameter("grin",mood.grin)
			paint.set_shader_parameter("jaw",mood.jaw)
			paint.set_shader_parameter("flash",flash)
