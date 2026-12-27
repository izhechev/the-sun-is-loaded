extends "res://trap.gd"
# Something lives in the lily pond. It rises behind the monsters, comes down beside you and sweeps across the floor at the height of your ankles. Jump over it.
const Footwork := preload("res://footwork.gd")
const DEEP := 13.4
const REARED := -8.2      # this much of it stays in the water when it rears up,
const NECK := 1.5         # and this much above the water stays straight
# It rears up beside one monster or between two. It comes down on one side of you and sweeps to the other: from and to, in radians.
const ALONE := [.09,-.76]
const BETWEEN := [.40,-.54]
const LAG := .50          # its tip comes behind
const TURNS := [
	{"dye":Basis.IDENTITY,"glow":0.,"snow":0.},
	{"dye":Basis(Vector3(.42,.05,.62),Vector3(.06,.40,.44),Vector3(.10,.20,.55)),"glow":.42,"snow":0.},
	{"dye":Basis(Vector3(.62,.18,.20),Vector3(.30,.74,.42),Vector3(.10,.10,.60)),"glow":0.,"snow":.72}]
var model: Node3D
var paints := {}
var side := 1.            # 1 comes down on your right, -1 on your left
var root := Vector3.ZERO  # where it comes out of the water

func _init() -> void:
	times = [0.,1.45,1.20,1.30]
	card = "Mind the creeper"
	cues = ["creeper_rise","creeper_sweep"]

func _ready() -> void:
	model = Decor.place(self,preload("res://art/creeper.glb"),paints,{"Bone":{"glow":.10},"Gloss":{"velvet":.12}})
	for part in model.find_children("*","MeshInstance3D",true,false):
		part.extra_cull_margin = 14.
	hide()

func dress() -> void:
	Decor.tune(paints["Creeper"],TURNS[look])
	Decor.tune(paints["Bone"],{"glow":[.10,.55,.10][look],"snow":[0.,0.,.35][look]})
	Decor.tune(paints["Gloss"],{"glow":[.55,.85,.45][look]})

func aim(_viewer: Vector3) -> void:
	side = 1. if rng.randf() < .5 else -1.
	root = Vector3(0. if crowded else 2.2*side,.13,-3.2)

func begin(next: Phase) -> void:
	match next:
		Phase.WARN:
			made.emit("creeper_rise")
		Phase.STRIKE:
			made.emit("creeper_slam")
			made.emit("creeper_sweep")
		Phase.HOME:
			made.emit("creeper_sink")

# Which way it points `t` seconds into its sweep, in radians away from you, at a distance of `far` from its root.
func heading(t: float, far := 0.) -> float:
	var u := clampf(t/times[Phase.STRIKE],0.,1.)
	return side*(lerpf(arc()[0],arc()[1],pow(u,1.25))+LAG*.1*far*.5*smoothstep(0.,.25,u))

func arc() -> Array:
	return BETWEEN if crowded else ALONE

# Where you stand, seen from its root.
func bearing(viewer: Vector3) -> Vector2:
	var to := viewer-root
	return Vector2(atan2(to.x,to.z),Vector2(to.x,to.z).length())

func touches(viewer: Vector3, height: float, dt: float) -> bool:
	var you := bearing(viewer)
	var before := heading(clock-dt,you.y)-you.x
	var after := heading(clock,you.y)-you.x
	return before*side > 0. and after*side <= 0. and height < Footwork.CLEARANCE

# Seconds until it is under your feet.
func wave_eta(viewer: Vector3) -> float:
	if not busy() or struck:
		return -1.
	var you := bearing(viewer)
	var soon := 0.
	var late: float = times[Phase.STRIKE]
	for i in 14:
		var middle := (soon+late)*.5
		if (heading(middle,you.y)-you.x)*side > 0.:
			soon = middle
		else:
			late = middle
	var left: float = soon+(times[Phase.WARN]-clock if phase == Phase.WARN else -clock)
	return left if left > 0. else -1.

func pose(_dt: float, _viewer: Vector3) -> void:
	var depth := -DEEP
	var pitch := PI*.5
	var way := 0.
	var arch := -6.
	var lag := 0.
	var neck := NECK
	match phase:
		Phase.WARN:
			var t: float = clock/times[Phase.WARN]
			var fall := pow(clampf((t-.70)/.30,0.,1.),2.2)
			depth = lerpf(lerpf(-DEEP,REARED,1.-pow(1.-smoothstep(0.,.46,t),1.5)),0.,smoothstep(.66,.97,t))
			# It uncurls, looks at you from above, bends back and then it falls.
			arch = lerpf(lerpf(-7.5,-5.6,smoothstep(.10,.44,t)),2.2,smoothstep(.54,.76,t))*(1.-fall)
			neck = NECK*(1.-fall)
			way = side*lerpf(0. if crowded else -.22,arc()[0],smoothstep(.46,.72,t))
			pitch = lerpf(PI*.5,1.62,smoothstep(.44,.70,t))*(1.-fall)
		Phase.STRIKE:
			depth = 0.
			neck = 0.
			pitch = 0.
			arch = .10*exp(-clock*9.)*cos(clock*30.)
			way = heading(clock)
			lag = side*LAG*smoothstep(0.,.25,clock/times[Phase.STRIKE])
		Phase.HOME:
			var t: float = clock/times[Phase.HOME]
			pitch = PI*.5*smoothstep(0.,.55,t)
			arch = 2.2*sin(PI*smoothstep(0.,.8,t))
			way = side*arc()[1]*(1.-.7*smoothstep(0.,.6,t))
			lag = side*LAG*(1.-smoothstep(0.,.35,t))
			neck = 0.
			depth = -DEEP*pow(smoothstep(.12,1.,t),1.25)
	model.visible = depth > -DEEP+.05
	model.position = root+Vector3(0,depth,0)
	# The model lies along X. Zero is straight at you.
	model.basis = Basis(Vector3.UP,way-PI*.5)*Basis(Vector3.BACK,pitch)
	for paint in paints.values():
		paint.set_shader_parameter("straight",maxf(0.,-depth)+neck)
		paint.set_shader_parameter("arch",arch)
		paint.set_shader_parameter("trail",-lag)

func crest() -> Vector3:
	return root+(Vector3(0,1.3,0) if crowded else Vector3(side*1.15,2.3,0))

func words(viewer: Vector3) -> String:
	var left := wave_eta(viewer)
	if left < 0.:
		return ""
	return "Creeper   ·   Jump now!" if left < .52 else "Creeper coming   ·   Get ready"
