extends "res://trap.gd"
# The drowned sun in the wheel of the temple has bronze lids. It floats out, opens and stares, and whatever moves in its light gets burnt.
# Stand still until it shuts.
const SOCKET := Vector3(0,2.75,-6.10)
const PERCH := Vector3(0,3.85,-4.3)
const SMALL := .80
const LARGE := 1.30
const GRACE := .22        # time to let go of the keys
const STILL := .07        # this much is not moving yet
const TURNS := [Basis.IDENTITY,Basis(Vector3(.50,.22,.20),Vector3(.16,.34,.30),Vector3(.10,.20,.40)),Basis(Vector3(1.02,.40,.05),Vector3(.30,.74,.12),Vector3(.05,.16,.22))]
var model: Node3D
var ball: Node3D
var upper: Node3D
var lower: Node3D
var hole: MeshInstance3D
var paints := {}
var ray: MeshInstance3D
var light: OmniLight3D
var mark := Vector3.ZERO  # where you stood when it opened
var until := GRACE        # up to here it only takes in where you are
var age := 0.
var seen := 0.

func _init() -> void:
	times = [0.,1.30,1.75,1.05]
	card = "Mind the eye"
	cues = ["eye_wake","eye_stare"]

func _ready() -> void:
	model = Decor.place(self,preload("res://art/sun_eye.glb"),paints,{"Glow":{"power":2.2},"Gloss":{"velvet":.3},"Gilt":{"rough":.30}})
	ball = model.find_child("Ball",true,false)
	upper = model.find_child("Upper",true,false)
	lower = model.find_child("Lower",true,false)
	# With the eye out of it, the wheel is an empty socket.
	var disc := CylinderMesh.new()
	disc.top_radius = 1.22
	disc.bottom_radius = 1.22
	disc.height = .02
	disc.radial_segments = 48
	hole = MeshInstance3D.new()
	hole.mesh = disc
	hole.material_override = Decor.finish("Void")
	hole.material_override.set_shader_parameter("dye",Basis(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO))
	hole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(hole)
	hole.position = Vector3(0,2.75,-5.74)
	hole.rotation.x = PI*.5
	ray = Decor.beam(self,Vector3(0,1,0),Vector3.ZERO,.34,1.05,Vector3(1.25,.50,.03),0.)
	light = Decor.lamp(self,PERCH+Vector3(0,0,2.),"ffb23a",0.,9.)
	hide()

func dress() -> void:
	paints["Gilt"].set_shader_parameter("dye",TURNS[look])

func begin(next: Phase) -> void:
	match next:
		Phase.WARN:
			made.emit("eye_wake")
		Phase.STRIKE:
			until = GRACE
			made.emit("eye_stare")
		Phase.HOME:
			made.emit("eye_shut")

func touches(viewer: Vector3, height: float, _dt: float) -> bool:
	if clock < until:
		mark = viewer
		return false
	return height > .05 or Vector2(viewer.x-mark.x,viewer.z-mark.z).length() > STILL

# What you did while it was frozen, it didn't see.
func thaw() -> void:
	until = clock+GRACE

func pose(dt: float, viewer: Vector3) -> void:
	age += dt
	var out := 0.
	var open := 0.
	match phase:
		Phase.WARN:
			var t: float = clock/times[Phase.WARN]
			out = smoothstep(0.,.72,t)
			# A line of light first: it is awake.
			open = .10*smoothstep(.55,.92,t)
		Phase.STRIKE:
			out = 1.
			open = lerpf(.10,1.,1.-pow(1.-minf(1.,clock/.16),3.))
			open *= 1.-.07*(.5+.5*sin(clock*5.))
			open *= 1.-smoothstep(times[Phase.STRIKE]-.10,times[Phase.STRIKE],clock)
		Phase.HOME:
			out = 1.-smoothstep(.22,1.,clock/times[Phase.HOME])
	model.position = SOCKET.lerp(PERCH,out)+Vector3(0,.55*sin(PI*out)*(1.-out)+.05*sin(age*1.7)*out,.6*sin(PI*out))
	model.scale = Vector3.ONE*lerpf(SMALL,LARGE,out)
	var to := viewer+Vector3.DOWN*.4-model.position
	# The whole thing leans toward you a little, the ball does the rest.
	model.rotation = Vector3(-asin(to.normalized().y)*.35,atan2(to.x,to.z)*.5,0.)*out
	ball.rotation = Vector3(-asin(to.normalized().y)*.65,atan2(to.x,to.z)*.5,0.)*open
	upper.rotation.x = -.98*open
	lower.rotation.x = .80*open
	paints["Glow"].set_shader_parameter("power",1.2+2.2*open)
	light.visible = open > .02
	light.light_energy = 3.4*open
	ray.visible = open > .12
	if ray.visible:
		var from := model.position+to.normalized()*1.1*model.scale.x
		var foot := viewer+Vector3.DOWN*1.2
		var axis := (from-foot)
		ray.transform = Transform3D(Basis(Quaternion(Vector3.UP,axis.normalized()))*Basis.from_scale(Vector3(1.,axis.length(),1.)),(from+foot)*.5)
		ray.material_override.set_shader_parameter("power",.24*open)
	seen = open if phase == Phase.STRIKE else 0.

func glare() -> float:
	return 0. if held else seen

func crest() -> Vector3:
	return model.position+Vector3.UP*1.30

func words(_viewer: Vector3) -> String:
	if held:
		return "It is frozen   ·   You can move"
	return "Don't move!" if phase == Phase.STRIKE else "It is waking up   ·   Stand still"
