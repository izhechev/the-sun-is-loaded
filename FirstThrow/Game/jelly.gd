extends Node3D

const Shapes = preload("res://shapes.gd")
const Rose = preload("res://art/rose.glb")
const Pigment = preload("res://rose.gdshader")

var rise := Node3D.new()
var sparks: Array[MeshInstance3D]
var target := Node3D.new()
var model: Node3D
var burst := preload("res://jelly_burst.gd").new()
var feet: Array[Node3D] = []
var petals: Array[Node3D] = []
var eyes: Array[Node3D] = []
var ticks: Array[MeshInstance3D] = []
var skin := ShaderMaterial.new()
var bell: ShaderMaterial
var age := 0.0
var since_boop := 1.0
var lean := 1.0

func _ready() -> void:
	# The animated model can leave the moving hit volume on the final hit.
	target.name = "Jelly body"
	add_child(target)
	model = Rose.instantiate()
	target.add_child(rise)
	rise.add_child(model)
	sparks = Shapes.make_glints(self,12)
	respawn(1.)
	skin.shader = Pigment
	bell = finish(1., 0.)
	bell.set_shader_parameter("detail",1.)
	var cream := finish(.15,.43)
	var dark := finish(0.,.78)
	var glint := finish(0.,1.)
	for part in model.get_children():
		var id := String(part.name)
		if id == "Bell":
			part.material_override = bell
		elif id.begins_with("Frond"):
			feet.append(part)
			part.material_override = skin
		elif id.begins_with("Petal"):
			petals.append(part)
			part.material_override = skin
		elif id.begins_with("Eye"):
			part.material_override = cream
		elif id.begins_with("Gaze") or id == "Mouth":
			part.material_override = dark
		elif id.begins_with("Glint") or id == "Markings":
			part.material_override = glint
		else:
			part.material_override = skin
	for suffix in ["L","R"]:
		var eye := model.get_node("Eye" + suffix)
		var gaze := model.get_node("Gaze" + suffix)
		var point := model.get_node("Glint" + suffix)
		eyes.append(eye)
		gaze.reparent(eye)
		point.reparent(gaze)
	add_child(burst)
	burst.setup(model,eyes)
	for i in 3:
		var tick := Shapes.ball(self,Vector3.ZERO,.031,"fff1a4")
		tick.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tick.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		tick.hide()
		ticks.append(tick)

func respawn(t: float) -> void:
	var lift := sin(PI*smoothstep(.02,.84,t))
	var settle := sin(PI*smoothstep(.48,1.,t))
	rise.position.y = .34*lift-.063*settle
	rise.rotation.z = .18*lift-.08*settle
	rise.scale = Vector3(1.-.08*lift+.10*settle,1.+.15*lift-.14*settle,1.)
	for i in sparks.size():
		var star := sparks[i]
		star.visible = t < 1.
		if star.visible:
			var u := clampf((t-.05*(i%4))/.83,0.,1.)
			var a := i*2.4+u*.88
			star.position = Vector3(cos(a)*(.67+.48*u),sin(a)*.69+u-.35,.42)
			star.rotation.z = a+u
			star.scale = Vector3.ONE*maxf(.001,.12*sin(PI*u))

func begin_death() -> void:
	respawn(1.)
	model.transform = Transform3D.IDENTITY
	for material in [bell,skin]:
		material.set_shader_parameter("hit",0.)
	burst.begin(model,lean)

func play_death(t: float) -> void:
	burst.pose(t,model,eyes,petals,feet)
	for material in [bell,skin]:
		material.set_shader_parameter("charge",0.)

func end_death() -> void:
	if model.top_level:
		burst.finish(model,eyes)

func finish(wet: float, matte: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Pigment
	mat.set_shader_parameter("wetness",wet)
	mat.set_shader_parameter("flat_color",matte)
	return mat

func sidelight(source: Vector3, glowing: bool) -> void:
	var local_source := model.to_local(source)
	var light := 1. - smoothstep(.44,2.1,local_source.length()) if glowing else 0.
	for material in [bell,skin]:
		material.set_shader_parameter("light_up",light)
		material.set_shader_parameter("source",local_source)

func boop(returning: bool) -> void:
	since_boop = 0.0
	lean = -1.0 if returning else 1.0
	for tick in ticks:
		tick.material_override.albedo_color = Color("acffdb") if returning else Color("fff1a4")

func body_center() -> Vector3:
	return target.to_global(Vector3(0,.085,0))

func body_radii() -> Vector3:
	return target.scale*Vector3(.699,.565,.671)

func advance(dt: float, focus: Vector3, motion: RefCounted) -> void:
	age += dt
	since_boop += dt
	var pulse := exp(-7.3 * since_boop) * sin(since_boop * 23.0)
	var bounce := sin(clampf(since_boop / .52, 0.0, 1.0) * PI)
	var size_y: float = clampf(1.-pulse*.32+.014*sin(age*2.85+.9)-.23*motion.crouch,.63,1.27)
	target.scale = Vector3(1.0/sqrt(size_y),size_y,1.0/sqrt(size_y))*(1.-.32*motion.dash)
	for material in [bell,skin]:
		material.set_shader_parameter("charge",motion.tension)
	target.position.y = .056*sin(age*2.85)+.21*bounce
	# Recoil only the visible body so the sun still follows the same collision path.
	if not model.top_level:
		var snap := smoothstep(0.,.045,since_boop)*(1.-smoothstep(.055,.185,since_boop))
		var spring := smoothstep(.105,.205,since_boop)*(1.-smoothstep(.205,.34,since_boop))
		var kick := snap - .36*spring
		model.position = Vector3(.075*lean*kick,0.,-.13*lean*kick)
		model.rotation = Vector3(-.25*lean*kick,0.,.16*lean*kick)
		model.scale = Vector3(1.+.115*kick,1.-.18*kick,1.+.05*kick)
	var flash := 0. if model.top_level else 1.-smoothstep(.027,.18,since_boop)
	for material in [bell,skin]:
		material.set_shader_parameter("hit",flash)
	var viewer := get_viewport().get_camera_3d()
	var heading := .07
	if viewer:
		var delta := viewer.global_position - global_position
		heading = atan2(delta.x,delta.z)
	target.rotation = Vector3(-.055, heading+.038*sin(age*1.7), .042*sin(age*2.6)+lean*.3*bounce+motion.tilt)
	var local := target.to_local(focus)
	var look := Vector2(local.x, local.y).limit_length() * .24
	var blink := 1.0 - .955 * maxf(1.0 - smoothstep(.015,.125,since_boop), 1.0 - smoothstep(.012,.10,absf(fmod(age,4.7) - 3.8)))
	for eye in eyes:
		eye.scale.y = blink*(1.-.36*motion.tension)
		eye.rotation.z = signf(eye.position.x)*.25*motion.tension
		var gaze := eye.get_child(0)
		gaze.position = Vector3(look.x*.125,look.y*.14,.087)
		gaze.rotation = Vector3(-look.y,look.x,0)
	for i in feet.size():
		var a := PI*.50 + TAU*i/feet.size()
		var wave := .20*sin(age*3.0 - i*.83)+.39*pulse
		feet[i].rotation = Vector3(-sin(a)*wave, .16*sin(age*2.0+i), cos(a)*wave+.15*lean*pulse)
	for i in petals.size():
		petals[i].rotation.z = .048*sin(age*2.85-i*.51)+pulse*.18
		petals[i].rotation.x = .087*cos(age*2.85-i*.65)

	var reach := clampf(since_boop / .29, 0.0, 1.0)
	for i in ticks.size():
		var tick := ticks[i]
		tick.visible = reach < 1.0
		if tick.visible:
			var angle := .065 + .43*i
			var direction := Vector3(lean*cos(angle),sin(angle),0)
			tick.position = target.position + direction * (.87 + .34 * (1.0 - pow(1.0-reach,2.0)))
			tick.rotation.z = atan2(direction.y,direction.x)
			tick.scale = Vector3(4.7 if i==1 else 3.2, 1, 1) * (1.0-reach*reach)

