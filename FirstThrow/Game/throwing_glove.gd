extends Node3D

const Heroes := preload("res://heroes.gd")
const Finish := preload("res://gauntlet.gdshader")
const HAND_PLANE := .779
const GRIP := Vector2(.802,.783)
const SHAPE := 1.6
const CAST_TIME := preload("res://sun.gd").DURATION
const FACES := ["Gunmetal", "Brass", "Leather", "Amber", "Ray"]
var rig: Node3D
var spool := Node3D.new()
var animation: AnimationPlayer
var materials := {}
var kick_age := 9.        # since it has shot something and kept what shoots
var base: Vector3
var flight := false
var beat := 1.
var age := 0.
var previous_pose := -1.
var revive := 1.
var hit_weight := 0.
var bump_age := 1.
var fall := 0.
var embers := Node3D.new()
var glints: Array[MeshInstance3D] = []

func _ready() -> void:
	settle()
	embers.name = "Last light"
	add_child(embers)
	glints = preload("res://shapes.gd").make_glints(embers,6)
	wear(Heroes.SUNNY)

# Somebody else's hand, with what they throw in its fingers.
func wear(who: int) -> void:
	if rig:
		rig.queue_free()
	rig = load(Heroes.ALL[who].hand).instantiate()
	add_child(rig)
	spool = Node3D.new()
	spool.name = "Solar dial"
	rig.add_child(spool)
	materials.clear()
	previous_pose = -1.
	flight = false
	beat = 1.
	kick_age = 9.
	for part in rig.find_children("*","MeshInstance3D",true,false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var token: String = part.mesh.surface_get_material(0).resource_name
		if not materials.has(token):
			var finish := ShaderMaterial.new()
			finish.shader = Finish
			finish.set_shader_parameter("finish",FACES.find(token))
			finish.set_shader_parameter("reel_center",base)
			materials[token] = finish
		part.material_override = materials[token]
		if part.skin == null:
			part.reparent(spool,false)
	animation = rig.get_node("AnimationPlayer")
	animation.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	animation.play(&"Cast")
	advance(0.,false)

# Always the same distance from the lower right corner, whatever the shape of the window.
static func grip(frame: Vector2) -> Vector2:
	var unit := minf(frame.x,frame.y*SHAPE)
	return frame-(Vector2.ONE-GRIP)*Vector2(unit,unit/SHAPE)

func settle() -> void:
	var lens := get_parent() as Camera3D
	base = lens.to_local(lens.project_position(grip(get_viewport().get_visible_rect().size),HAND_PLANE))
	position = base
	basis = Basis.looking_at(base,Vector3.UP)
	for token in materials:
		materials[token].set_shader_parameter("reel_center",base)
	if animation:
		advance(0.,false)

func set_fall(progress: float) -> void:
	if fall == progress:
		return
	fall = progress
	advance(0.,false)

func release_light() -> void:
	embers.visible = not flight and fall > .105 and fall < .477
	if not embers.visible:
		return
	# Keep the sparks at the point where the gauntlet opened as the fingers fall.
	var origin := base+Vector3(-.097,.080,.072)
	embers.transform = transform.affine_inverse()*Transform3D(Basis.IDENTITY,origin)
	for i in glints.size():
		var u := clampf((fall-.105-.013*(i%4))/.324,0.,1.)
		var angle := .48 + i*.462
		var distance := .045 + (.045+.023*(i%3))*u
		var spark := glints[i]
		spark.position = Vector3(cos(angle)*distance, sin(angle)*distance+.073*u*u,.015)
		spark.rotation.z = .14*i + .83*u
		spark.scale = Vector3.ONE*maxf(.0001,(.007+.0035*(i%3))*sin(PI*u))

func bump() -> void:
	bump_age = .0

# It shoots, and jumps in your hand.
func kick() -> void:
	kick_age = 0.

func set_flight(away: bool) -> void:
	flight = away
	beat = 0.
	spool.visible = not away
	advance(.0,false)

func advance(dt: float, motion_reduced: bool) -> void:
	age += dt
	bump_age += dt
	kick_age += dt
	beat += dt
	var reach := .0
	var recoil := .0
	var light := 1.
	var pose := .0
	if flight:
		pose = minf(CAST_TIME,beat)
		reach = smoothstep(.015,.117,beat)*(1.-smoothstep(.15,.55,beat))
		light = 1.-smoothstep(.00,.155,beat)+smoothstep(CAST_TIME-.125,CAST_TIME,beat)
	elif beat < .30:
		pose = CAST_TIME + beat
		recoil = exp(-12.*beat)*sin(beat*22.)
		light += .55*(1.-smoothstep(.0,.215,beat))
	if motion_reduced:
		reach = .0
		recoil = .0
		pose = .72 if flight else .0
	# The fingers release the dial before the weight of the gauntlet pulls the wrist down.
	var flinch := smoothstep(.0,.13,fall)*(1.-smoothstep(.15,.43,fall))
	var slack := smoothstep(.045,.22,fall)*(1.-smoothstep(.72,.975,fall))
	var drop := smoothstep(.14,.55,fall)*(1.-smoothstep(.76,.985,fall))
	var dim := smoothstep(.08,.33,fall)*(1.-smoothstep(.75,.93,fall))
	pose = lerpf(pose,.147 + .42*drop,slack)
	light *= 1.-dim
	if pose != previous_pose:
		animation.seek(pose,true,true)
		previous_pose = pose
	var lift := .0 if motion_reduced else .00145*sin(age*2.03)
	position = base + Vector3(.009*recoil-.019*reach,-.013*recoil+.012*reach+lift,.009*recoil-.032*reach)
	var jolt := .0 if motion_reduced else sin(PI*minf(1.,bump_age/.29))
	hit_weight = 0. if motion_reduced or fall > 0. else smoothstep(0.,.045,bump_age)*(1.-smoothstep(.06,.32,bump_age))
	var kick := hit_weight - .26*smoothstep(.15,.26,bump_age)*(1.-smoothstep(.26,.39,bump_age))
	if motion_reduced or fall > 0.:
		kick = 0.
	var shot := 0. if motion_reduced else smoothstep(0.,.025,kick_age)*exp(-kick_age*11.)
	light += 1.4*shot
	position += Vector3(.006,.016,.052)*shot
	position += Vector3(-.065,.077,.034)*kick
	position.y -= .031*jolt
	position += Vector3(-.097*flinch-.072*drop,.095*flinch-.34*drop*drop,.056*flinch-.024*drop)
	rig.rotation = Vector3(.20*slack,.09*flinch,-.072*recoil+.043*reach-.15*jolt-.29*flinch+.75*drop)
	rig.rotation += Vector3(.22,.10,-.27)*kick+Vector3(.30,-.05,.04)*shot
	if revive < 1. and not flight:
		var lift_hand := sin(PI*smoothstep(.0,.82,revive))
		position += Vector3(-.052,.078,.016)*lift_hand
		rig.rotation.z -= .29*lift_hand
		light += 2.4*lift_hand
	spool.scale = Vector3.ONE * (1.-.997*dim)
	release_light()
	for surface in materials.values():
		surface.set_shader_parameter("light_up",light)
		surface.set_shader_parameter("reel_center",position if fall > 0. else base)
	spool.rotation.z = -.17*recoil+.037*sin(age*1.35)
	spool.position.y = .0011*recoil
