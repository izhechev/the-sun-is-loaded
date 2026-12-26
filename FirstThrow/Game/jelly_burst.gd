extends Node3D

const DropShader = preload("res://jelly_drop.gdshader")
const COUNT := 11

var crosses := Node3D.new()
var drops: Array[MeshInstance3D] = []
var glints: Array[MeshInstance3D] = []
var start_pose: Transform3D
var direction := 1.
var shadow_weight := 1.
var gel := ShaderMaterial.new()

func setup(model: Node3D, eyes: Array[Node3D]) -> void:
	name = "Jelly burst"
	top_level = true
	hide()
	crosses.name = "Closed eyes"
	model.add_child(crosses)
	crosses.hide()
	var stroke := CapsuleMesh.new()
	stroke.radius = .032
	stroke.height = .332
	stroke.radial_segments = 12
	stroke.rings = 5
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.albedo_color = Color("3b1937")
	for eye in eyes:
		var pivot := Node3D.new()
		crosses.add_child(pivot)
		pivot.position = eye.position + Vector3(0,0,.048)
		pivot.rotation = Vector3(-.13,signf(eye.position.x)*.42,0)
		for slant in [-1,1]:
			var bar := mesh_part(pivot,stroke,ink)
			bar.rotation.z = slant*.774

	var pearl := SphereMesh.new()
	pearl.radius = 1.
	pearl.height = 2.
	pearl.radial_segments = 24
	pearl.rings = 12
	gel.shader = DropShader
	for i in COUNT:
		drops.append(mesh_part(self,pearl,gel))
	glints = preload("res://shapes.gd").make_glints(self,7)

# The drops are made of the same stuff as the body.
func recolor(dark: Color, middle: Color, light: Color, molten: float) -> void:
	for entry in [["dark",dark],["middle",middle],["light",light]]:
		var c: Color = entry[1].srgb_to_linear()
		gel.set_shader_parameter(entry[0],Vector3(c.r,c.g,c.b))
	gel.set_shader_parameter("molten",molten)

func mesh_part(parent: Node3D, mesh: Mesh, surface: Material) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.material_override = surface
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(piece)
	return piece

func begin(model: Node3D, side: float) -> void:
	start_pose = model.global_transform
	direction = side
	global_transform = start_pose.orthonormalized()
	model.top_level = true
	model.global_transform = start_pose

func finish(model: Node3D, eyes: Array[Node3D]) -> void:
	hide()
	crosses.hide()
	shadow_weight = 1.
	for eye in eyes:
		eye.show()
	model.top_level = false
	model.transform = Transform3D.IDENTITY
	model.show()

func pose(t: float, model: Node3D, eyes: Array[Node3D], petals: Array[Node3D], feet: Array[Node3D]) -> void:
	# Hold the last impact in world space while the sun follows its normal path.
	var shock := smoothstep(.0,.075,t)*(1.-smoothstep(.075,.19,t))
	var fold := smoothstep(.245,.39,t)
	var swell := smoothstep(.39,.46,t)
	var pop := smoothstep(.463,.51,t)
	var emerge := smoothstep(.785,.962,t)
	var rebound := sin(PI*smoothstep(.887,1.,t))
	var shut := t>.048 and t<.79
	for eye in eyes:
		eye.visible = not shut
	crosses.visible = shut
	var radius := 1.-pop+emerge
	shadow_weight = radius
	model.visible = radius>.005
	if t<.785:
		var jump := clampf((t-.05)/.34,0.,1.)
		var rise := 4.*jump*(1.-jump)*.32
		var shape := Vector3(1.+shock*.16+fold*.36-swell*.30,1.-shock*.28-fold*.53+swell*.68,1.+fold*.18-swell*.15)
		var orientation := start_pose.basis.orthonormalized()
		var roll := direction*(.29*sin(PI*jump)+.135*fold)
		var twist := Basis.from_euler(Vector3(-.14*jump,.12*direction*jump,roll))
		var size := start_pose.basis.get_scale().lerp(Vector3.ONE,.55*jump)
		var offset := Vector3(.10*direction*jump,rise-.09*shock-.23*fold+.17*swell,0.)
		model.global_transform = Transform3D(orientation*twist*Basis.from_scale(size*shape*maxf(radius,.002)), start_pose.origin+offset)
		for i in petals.size():
			petals[i].rotation.z += (.53-.265*i)*fold
			petals[i].rotation.x -= .63*fold
		for i in feet.size():
			var a := PI*.5 + TAU*i/feet.size()
			feet[i].rotation += Vector3(-sin(a),0,cos(a))*(.52*fold-.27*swell-.34*shock)
	else:
		var live := model.get_parent() as Node3D
		var stretch := Vector3(1.-.05*rebound,1.+.14*rebound,1.-.05*rebound)
		model.global_transform = live.global_transform.scaled_local(stretch*maxf(.002,emerge))
	spray(t)

func spray(t: float) -> void:
	visible = t>=.438 and t<.925
	if not visible:
		return
	# Each bead leaves in a different direction, lengthens with speed and then falls.
	for i in drops.size():
		var bead := drops[i]
		var a := TAU*i/COUNT+.21+.12*sin(2.65*i)
		var u := clampf((t-.445-.009*(i%3))/(.32+.042*(i%4)),0.,1.)
		var span := 1.04+.224*(i%4)
		var speed := Vector3(cos(a)*span+.14*direction, sin(a)*span+.76, .52*sin(i*7.9))
		var gravity := Vector3.DOWN*1.03
		bead.position = Vector3(.1*direction,-.06,0)+speed*(u+.19)+gravity*u*u
		var velocity := speed+gravity*2.*u
		bead.rotation.z = atan2(velocity.y,velocity.x)
		var r := (.084+.035*(i%3))*smoothstep(0.,.09,u)*(1.-smoothstep(.58,1.,u))
		bead.scale = Vector3(1.+.33*velocity.length(),1.,1.)*maxf(.001,r)
		bead.visible = r>.003 and bead.global_position.y>.04+r
	for i in glints.size():
		var a := TAU*(i+.33)/glints.size()
		var u := clampf((t-.438-.018*(i%4))/.37,0.,1.)
		var star := glints[i]
		star.position = Vector3(cos(a),sin(a),.13)*(.37+1.48*u)+Vector3.UP*(.27*u)
		star.rotation.z = (.25+u*.58)*direction
		star.scale = Vector3.ONE*maxf(.001,(.14+.034*(i%3))*sin(PI*u))
