extends "res://trap.gd"
# The golden crescent in the floor of Moon Court. It rises, looks at you, flies one lap along the lane on the floor and lies down again.
# Step out of the lane and stay out: like your own sun, it comes back.
const Lane := preload("res://charge_lane.gd")
const BED := Vector3(0,.035,1.4)
const SIZE := .86
const PERCH := Vector3(0,1.22,2.75)   # where it hangs and looks at you, in front of the monsters
const HALF := .62        # half the width of the lane, and exactly how far the blade reaches
const LOCK := .54        # from here on in the warning it no longer follows you
const PAST := 1.7        # how far it flies past you
const SPIN := 27.
const TURNS := [Basis.IDENTITY,Basis(Vector3(1.05,.10,.06),Vector3(.34,.22,.10),Vector3(.20,.10,.16)),Basis(Vector3(1.12,.16,.10),Vector3(.62,.62,.12),Vector3(.24,.20,.30))]
var model: Node3D
var paints := {}
var lane := Lane.new()
var blur := MeshInstance3D.new()
var mist := ShaderMaterial.new()
var tail := ImmediateMesh.new()
var ribbon := MeshInstance3D.new()
var light := OmniLight3D.new()
var end := Vector3.ZERO  # the far end of the lap
var spin := 0.
var speed := 0.
var last := 0.           # how far along the lane it was a moment ago
var landing := 0.        # the turn it had when it came home
var locked := false

func _init() -> void:
	times = [0.,1.50,1.50,.85]
	card = "Mind the blade"
	cues = ["blade_wake","blade_fly"]

func _ready() -> void:
	model = Decor.place(self,preload("res://art/moon_blade.glb"),paints,{"Glow":{"power":.3},"Gilt":{"rough":.24},"Bone":{"glow":.10}})
	model.scale = Vector3.ONE*SIZE
	var disc := QuadMesh.new()
	disc.size = Vector2(1.5,1.5)
	blur.mesh = disc
	mist.shader = preload("res://blade_blur.gdshader")
	blur.material_override = mist
	blur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.add_child(blur)
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://blade_tail.gdshader")
	ribbon.mesh = tail
	ribbon.material_override = paint
	ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ribbon)
	light.omni_range = 3.4
	light.light_color = Color("ff9a3c")
	model.add_child(light)
	add_child(lane)
	hide()

func dress() -> void:
	paints["Gilt"].set_shader_parameter("dye",TURNS[look])
	light.light_color = [Color("ffb04a"),Color("ff4a2a"),Color("ffb04a")][look]

func aim(viewer: Vector3) -> void:
	locked = false
	follow(viewer)
	lane.timing(0.)

func follow(viewer: Vector3) -> void:
	var way := Vector3(viewer.x-PERCH.x,0.,viewer.z-PERCH.z)
	end = PERCH+way+way.normalized()*PAST
	lane.aim_at(Vector3(PERCH.x,0.,PERCH.z)-way.normalized()*.9,Vector3(viewer.x,0.,viewer.z),HALF)

func begin(next: Phase) -> void:
	match next:
		Phase.WARN:
			made.emit("blade_wake")
		Phase.STRIKE:
			last = 0.
			made.emit("blade_fly")
		Phase.HOME:
			lane.hide()
			landing = spin
			made.emit("blade_bed")
		Phase.REST:
			lane.hide()
			spin = 0.
			speed = 0.

# How far out it is, from 0 to 1 and back.
func lap(t: float) -> float:
	return sin(PI*clampf(t/times[Phase.STRIKE],0.,1.))

func touches(viewer: Vector3, _height: float, _dt: float) -> bool:
	var way := end-PERCH
	var far := way.length()
	var to := viewer-PERCH
	to.y = 0.
	var now := lap(clock)*far
	var along := to.dot(way/far)
	var side := (to-way/far*along).length()
	var hit := side < HALF and along > minf(last,now)-.35 and along < maxf(last,now)+.35
	last = now
	return hit

func pose(dt: float, viewer: Vector3) -> void:
	var up := 0.             # 0 in its bed, 1 in the air
	var lean := -PI*.5       # flat on its back, then upright, then nearly flat again to fly
	var wake := 0.
	var at := BED
	match phase:
		Phase.WARN:
			var t: float = clock/times[Phase.WARN]
			if t < LOCK:
				follow(viewer)
			elif not locked:
				locked = true
				made.emit("blade_aim")
			lane.timing(t)
			up = smoothstep(.0,.36,t)
			lean = lerpf(-PI*.5,-.10,smoothstep(.04,.42,t))
			lean = lerpf(lean,-1.02,smoothstep(.62,.97,t))
			speed = SPIN*pow(smoothstep(.50,1.,t),1.6)
			spin -= speed*dt
			wake = smoothstep(.08,.40,t)
		Phase.STRIKE:
			up = 1.
			lean = -1.02
			speed = SPIN
			spin -= speed*dt
			wake = 1.
			lane.timing(1.)
			at = PERCH.lerp(end,lap(clock))
		Phase.HOME:
			var t: float = clock/times[Phase.HOME]
			# It stops exactly in the turn in which it fits its bed.
			spin = lerpf(landing,(floorf(landing/TAU)-1.)*TAU,1.-pow(1.-smoothstep(0.,.70,t),2.))
			speed = SPIN*(1.-smoothstep(0.,.5,t))
			up = 1.-pow(smoothstep(.10,.74,t),1.7)
			lean = lerpf(-1.02,-PI*.5,smoothstep(.05,.66,t))
			wake = 1.-smoothstep(.55,1.,t)
	var facing := atan2(end.x-PERCH.x,end.z-PERCH.z)*(up if phase != Phase.REST else 0.)
	if phase == Phase.WARN or phase == Phase.HOME:
		# Out of the floor first, then toward you.
		at = Vector3(PERCH.x*up,0.,lerpf(BED.z,PERCH.z,smoothstep(.15,1.,up)))
	model.position = Vector3(at.x,lerpf(BED.y,PERCH.y,up),at.z)
	model.basis = (Basis(Vector3.UP,facing)*Basis(Vector3.RIGHT,lean)*Basis(Vector3.BACK,spin)).scaled_local(Vector3.ONE*SIZE)
	var whirl := speed/SPIN
	paints["Glow"].set_shader_parameter("power",lerpf(.10,3.2,wake))
	paints["Gilt"].set_shader_parameter("glow",.10*wake)
	mist.set_shader_parameter("whirl",whirl)
	blur.visible = whirl > .02
	light.visible = wake > .01
	light.light_energy = 1.7*wake
	light.position = Vector3(0,0,.35)
	draw_tail()

# Light that hangs in the air behind it for a moment.
func draw_tail() -> void:
	tail.clear_surfaces()
	if phase != Phase.STRIKE:
		return
	var side := Vector3(end.z-PERCH.z,0.,PERCH.x-end.x).normalized()*.50
	tail.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 13:
		var ago := i/12.
		var at := PERCH.lerp(end,lap(maxf(0.,clock-.24*ago)))+Vector3.DOWN*.02
		for s in [-1.,1.]:
			tail.surface_set_uv(Vector2(ago,s))
			tail.surface_add_vertex(at+side*s*(1.-.35*ago))
	tail.surface_end()

func crest() -> Vector3:
	return model.position+Vector3.UP*.95

func words(viewer: Vector3) -> String:
	if phase == Phase.STRIKE and clock > times[Phase.STRIKE]*.40:
		return "It comes back   ·   Stay out of the lane"
	return "Step out of the lane"
