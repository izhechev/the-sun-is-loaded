extends "res://creature.gd"
# Heavy and patient. It raises its claws, slams them down and sends a wave across the floor.
const WINDUP := 1.08
const PAUSE := 1.16
const SPEED := 5.2
var model: Node3D = preload("res://art/coral_crab.glb").instantiate()
var wave := Node3D.new()
var claws: Array[Node3D] = []
var snaps: Array[Node3D] = []
var legs: Array[Node3D] = []
var drops: Array[MeshInstance3D] = []
var hides := {}
var prey := Vector3(0,2.,5.75)
var delay := 2.
var striking := false
var heading := 0.
var prowl := 0.
var gait := 0.

func _init() -> void:
	nerves = Nerves.new(11)
	cues = ["claws","smash"]

func _ready() -> void:
	add_child(body)
	body.add_child(model)
	for side in ["L","R"]:
		claws.append(model.find_child("Pincer"+side,true,false))
		snaps.append(model.find_child("Snap"+side,true,false))
		for i in 3:
			legs.append(model.find_child("Leg%s%d" % [side,i],true,false))
		var socket: Node3D = model.find_child("Eye"+side,true,false)
		eyeball(socket,Vector3(.175,.173,.150))
		face.add_eye(socket,Vector3.ZERO,Vector3(.177,.175,.153),Color(1.,.50,.03),Face.leather(),Color("8e1a24"),Color("2c0710"))
	hides = {
		"Shell":Decor.hide("crab",{"rough":.40,"shine":.55,"rim":.26,"rim_tone":Vector3(.45,.80,.95),"least":.08}),
		"Coral":Decor.hide("crab",{"rough":.80,"shine":.20,"rim":.20,"rim_tone":Vector3(1.,.72,.55),"soak":.30,"under":Vector3(1.,.42,.25),"least":.14})}
	Decor.dress(model,hides)
	face.add_mouth(model.find_child("CrabBody",true,false),preload("res://art/jaws_crab.glb"),Vector2(0,.005),.27,Vector3(.72,.50,.585),Vector3(0,-.03,0),
		{"stand":.010,"gape":.85,"curve":.40,"skin":Vector3(.110,.014,.020),"inner":Vector3(.070,.005,.010),"room":Vector3(.20,.50,.56)})
	add_child(face)
	add_child(wave)
	var breaker := PlaneMesh.new()
	breaker.size = Vector2(6.4,1.24)
	breaker.subdivide_width = 100
	breaker.subdivide_depth = 20
	var swell := Shapes.model(wave,breaker,Vector3(0,0,-.52),"46fcff")
	var foam := ShaderMaterial.new()
	foam.shader = preload("res://breaker.gdshader")
	swell.material_override = foam
	for i in 38:
		var bead := Shapes.ball(wave,Vector3((i-19)*.151,.54+.12*sin(i*1.72),-.38+.19*cos(i)),.014+.031*absf(sin(i*3.4)),"baffff")
		bead.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drops = Shapes.make_glints(self,16)
	hide()

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	body.position = Vector3(at.x,.79,at.z)
	heading = 0.
	delay = 2.
	for item in drops:
		item.hide()

func cancel() -> void:
	striking = false
	clock = 0.
	wave.hide()

func busy() -> bool:
	return striking

func radii() -> Vector3:
	return Vector3(.72,.51,.54)

func crest() -> Vector3:
	return center()+Vector3.UP*1.0

func perish(t: float) -> void:
	cancel()
	body.rotation.z = t*2.3
	body.scale = Vector3.ONE*maxf(.001,1.-smoothstep(.0,.68,t))
	for j in drops.size():
		var glint := drops[j]
		glint.visible = t < 1.
		glint.position = body.position+Vector3(cos(j*2.4),sin(j*2.4),sin(j*1.8))*t*1.6-Vector3.UP*t*t
		glint.scale = Vector3.ONE*maxf(.001,.12*sin(t*PI))

func linger(dt: float, viewer: Vector3) -> void:
	cancel()
	prey = viewer
	stalk(dt)

# It circles sideways, one leg at a time, and the claws open and close like slow scissors.
func stalk(dt: float) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	var to := prey-body.position
	heading = lerp_angle(heading,clampf(atan2(to.x,maxf(.3,to.z)),-.75,.75),1.-exp(-dt*2.8))
	var wind := clampf(clock/WINDUP,0.,1.) if striking else 0.
	var loose := striking and clock >= WINDUP
	nerves.advance(dt,0. if loose else wind,1. if loose and clock < WINDUP+.45 else 0.)
	var rise := nerves.ease_to("rise",0. if loose else smoothstep(0.,.60,wind),.07 if loose else .20,dt)
	var slam := nerves.ease_to("slam",1. if loose and clock < WINDUP+.22 else 0.,.07 if loose and clock < WINDUP+.22 else .40,dt)
	var pace := nerves.ease_to("pace",0. if striking or age < 1. else 1.,.40,dt)
	prowl += dt*pace*(.62 if alone else .95)
	var before := body.position.x
	body.position.x = home.x+(.62 if alone else .27)*sin(prowl+.32*sin(2.*prowl))
	var step := body.position.x-before
	# The legs turn over with the distance covered, so the feet never slide.
	gait += step*20.
	var run := nerves.ease_to("run",clampf(absf(step)/maxf(dt,.0001)/.25,0.,1.),.22,dt)
	var emerge := smoothstep(.05,1.15,age)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.10,hurt),.10 if hurt > 0. else .32,dt)
	body.position.y = .73+.014*nerves.heave+.15*rise-.14*slam-1.5*(1.-emerge)
	body.rotation = Vector3(.10-.34*rise+.28*slam-.22*flinch,heading+.06*sin(age*.4),nerves.cock*.45-.05*signf(step)*run)
	body.scale = Vector3(1.+.04*slam,1.-.09*slam+.03*rise,1.)*maxf(.001,smoothstep(0.,.12,age))
	for i in legs.size():
		var side := -1. if i < 3 else 1.
		var j := i%3
		var phase := gait+j*TAU/3.+(PI if i < 3 else 0.)
		var lift := pow(maxf(0.,sin(phase)),1.5)
		legs[i].rotation = Vector3(0.,side*.17*cos(phase)*run,side*(.34*lift*run+.03*sin(age*.8-i)*(1.-run)-.22*rise+.10*slam))
	for i in 2:
		var side := 1. if i else -1.
		var creep := .10*sin(age*.55+i*2.4)
		claws[i].rotation = Vector3(.45*slam-.20*rise,side*-.18*rise,side*(creep*(1.-rise)+1.05*rise-.55*slam))
		var open := .10+.34*(.5-.5*cos(age*.75+i*2.7))
		snaps[i].rotation.z = side*lerpf(open,.62,rise)*(1.-slam)
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	face.express(nerves,prey,flare()*.45)

func advance(dt: float, viewer: Vector3, height: float, turn: bool) -> void:
	prey = viewer
	stalk(dt)
	if not striking:
		delay = maxf(0.,delay-dt)
		if delay > 0. or not turn:
			return
		striking = true
		marked.emit()
		made.emit("claws")
	var before := clock
	clock += dt
	if clock < WINDUP:
		return
	if before < WINDUP:
		fired.emit()
		made.emit("smash")
	wave.show()
	wave.position = Vector3(0,0,1.18+(clock-WINDUP)*SPEED)
	if wave.position.z >= viewer.z-.16:
		cancel()
		delay = PAUSE
		made.emit("splash")
		resolved.emit(height < .34)

func wave_eta(viewer: Vector3) -> float:
	return maxf(0.,(viewer.z-1.34)/SPEED+WINDUP-clock) if striking else -1.

func instruction(viewer: Vector3) -> String:
	if not striking:
		return "Aim for the crab"
	return "Wave   ·   Jump now!" if wave_eta(viewer) < .52 else "Wave coming   ·   Get ready"
