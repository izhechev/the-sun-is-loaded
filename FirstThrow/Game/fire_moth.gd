extends "res://creature.gd"
# It hangs on slow, heavy wingbeats, marks where you stand and spits fire at that spot.
const WINDUP := .98
const FLIGHT := .72
var wings: Array[Node3D] = []
var missile := Node3D.new()
var line := preload("res://charge_lane.gd").new()
var recovery := 0.
var origin := Vector3.ZERO
var locked := Vector3.ZERO
var embers: Array[MeshInstance3D] = []
var blades: Array[Node3D] = []
var feelers: Array[Node3D] = []
var legs: Array[Node3D] = []
var tail: Node3D
var hides := {}
var beat := 0.
var kick := 0.
var drift := 0.
var heading := 0.
var bank := 0.

func _init(copy := 0) -> void:
	number = copy
	nerves = Nerves.new(7+copy*20)
	cues = ["kindle"]

func oval(parent: Node3D, at: Vector3, dims: Vector3, color: String, glow := 0.) -> MeshInstance3D:
	var part := Shapes.ball(parent,at,1.,color)
	part.scale = dims
	var paint: StandardMaterial3D = part.material_override
	paint.roughness = .38
	if glow > 0.:
		paint.emission_enabled = true
		paint.emission = paint.albedo_color
		paint.emission_energy_multiplier = glow
	return part

func _ready() -> void:
	add_child(body)
	add_child(missile)
	add_child(line)
	var flame := OmniLight3D.new()
	flame.light_color = Color("ff9939")
	flame.omni_range = 1.65
	flame.light_energy = 2.1
	missile.add_child(flame)
	var model: Node3D = preload("res://art/moth.glb").instantiate()
	body.add_child(model)
	hides = {
		"Skin":Decor.skin("moth",{"rim_tone":Vector3(1.,.72,.60)}),
		"Wing":Decor.skin("moth",{"rim_tone":Vector3(1.,.85,.45),"rim":.55,"inner":.26,"flutter":.060,"root":.75,"flicker":1.})}
	Decor.dress(model,hides)
	# The abdomen curls forward like a wasp's when it takes aim.
	tail = model.find_child("Tail",true,false)
	for side in ["L","R"]:
		wings.append(model.find_child("Wing"+side,true,false))
		blades.append(model.find_child("Fore"+side,true,false))
		blades.append(model.find_child("Hind"+side,true,false))
		blades[-1].scale = Vector3(.71,.81,.9)
		feelers.append(model.find_child("Feeler"+side,true,false))
		for i in 3:
			legs.append(model.find_child("Leg%s%d" % [side,i],true,false))
	for side in [-1,1]:
		var eye := Vector3(.222*side,.285,.400)
		var size := Vector3(.178,.184,.150)
		face.add_ball(body,eye,size)
		face.add_eye(body,eye,size*1.015,Color(1.,.60,.03),face.eyelid(),Color("b03a6a"),Color("3a0c30"),Color(1.,.10,.01))
	face.add_mouth(body,preload("res://art/jaws_moth.glb"),Vector2(0,.075),.235,Vector3(.50,.45,.42),Vector3(0,.21,.08),
		{"gape":.62,"curve":.36,"rest":.80,"skin":Vector3(.22,.020,.090),"inner":Vector3(.070,.004,.030)})
	add_child(face)
	oval(missile,Vector3.ZERO,Vector3.ONE*.225,"ff3904",2.)
	oval(missile,Vector3(0,0,.075),Vector3.ONE*.181,"ffda49",3.)
	for i in 8:
		var a := i*TAU/8.
		oval(missile,Vector3(cos(a)*.16,sin(a)*.16,-.19),Vector3(.059,.065,.37),"ff6c09",1.6)
	embers = Shapes.make_glints(self,28)
	hide()

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	# Its wings need room.
	if size == 1.:
		home.x *= 1.22
	body.position = home
	body.rotation = Vector3.ZERO
	body.scale = Vector3.ONE*.01
	kick = 0.
	drift = number*2.1
	beat = number*1.7
	heading = 0.
	bank = 0.
	recovery = 2.
	for ember in embers:
		ember.hide()

func cancel() -> void:
	line.hide()
	missile.hide()

func busy() -> bool:
	return missile.visible

func eager() -> bool:
	return alive and not missile.visible and recovery <= .511

func hurry(much: float) -> void:
	if not missile.visible and recovery > .51:
		recovery = maxf(.51,recovery-much)

func radii() -> Vector3:
	return Vector3(.74,.68,.44)*size

func warning() -> float:
	return clock/WINDUP if line.visible else -1.

func instruction(_viewer: Vector3) -> String:
	return "Sidestep the fireball!" if missile.visible else "Aim for the moth"

func perish(t: float) -> void:
	cancel()
	body.scale = Vector3.ONE*maxf(.001,1.-smoothstep(.0,.48,t))*size
	body.rotation.z = t*4.
	for i in embers.size():
		var a := i*2.4
		var point := embers[i]
		point.show()
		point.position = body.position+Vector3(cos(a),sin(a),sin(3.*a))*t*(1.5+i%4)-Vector3.UP*t*t*2.
		point.scale = Vector3.ONE*maxf(.001,.12*sin(PI*t))
		point.rotation.z = a+t*5.

# To aim, the wings open wide and stay there. To fire, they close once.
func stalk(dt: float, viewer: Vector3, aim := 0., strike := 0.) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	nerves.advance(dt,aim,strike)
	var hold := nerves.ease_to("hold",smoothstep(0.,.45,aim),.20,dt)
	var clap := nerves.ease_to("clap",1. if strike > 0. and kick > .55 else 0.,.08 if kick > .55 else .42,dt)
	kick = maxf(0.,kick-dt*2.2)
	beat += dt*lerpf(6.6,1.2,hold)
	var stroke := sin(beat+.45*sin(beat))
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.12,hurt),.10 if hurt > 0. else .34,dt)
	body.scale = Vector3.ONE*maxf(.001,smoothstep(0.,.10,age))*size
	var to := viewer-body.position
	heading = lerp_angle(heading,clampf(atan2(to.x,maxf(.3,to.z)),-.7,.7),1.-exp(-dt*3.))
	body.rotation = Vector3(.22-.30*hold+.36*clap-.30*flinch,heading+.06*sin(age*.45),bank+nerves.cock*.8+flinch*.20)
	tail.rotation.x = -.16-.07*sin(age*.9)-.44*hold+.62*clap
	for i in 2:
		var side := 1. if i == 0 else -1.
		wings[i].rotation.y = side*(lerpf(.20+.46*stroke,-.12,hold)+.88*clap)
		wings[i].rotation.z = side*.07*stroke*(1.-hold)
		blades[i*2].rotation.z = -side*(.42+.32*hold)
		blades[i*2+1].rotation.z = -side*(-.63-.22*hold)
		feelers[i].rotation = Vector3(-.50+.72*hold+.08*sin(age*.8+i),0.,side*.12*sin(age*.65+i*1.4))
	for i in 6:
		# The legs hang and pluck at the air, then reach for you.
		var side := -1. if i < 3 else 1.
		var pluck := sin(age*.9-i*.8)
		legs[i].rotation = Vector3(.10*pluck-.55*hold+.50*clap,side*(.08*pluck-.20*hold),side*(.10*sin(age*.6+i)+.22*hold-.30*clap))
	# The fire in its wings wakes up while it takes aim.
	hides["Wing"].set_shader_parameter("glow",.60+.75*hold+.8*flinch)
	hides["Skin"].set_shader_parameter("glow",.8+1.6*hold+1.2*clap)
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	face.express(nerves,viewer,flare()*.45)

func linger(dt: float, viewer: Vector3) -> void:
	if missile.visible:
		cancel()
		recovery = 1.36
	stalk(dt,viewer)

func advance(dt: float, viewer: Vector3, _height: float, turn: bool) -> void:
	var aiming := recovery <= 0. and clock < WINDUP
	stalk(dt,viewer,clampf(clock/WINDUP*2.2,0.,1.) if aiming else 0.,1. if recovery <= 0. and not aiming and clock < WINDUP+.35 else 0.)
	if recovery > 0.:
		# It drifts across the room and slows down at each end, also while it waits for its turn. The path stops while it takes aim.
		var pace := nerves.ease_to("pace",1. if recovery > .50 else 0.,.38,dt)
		drift += dt*pace
		var old := body.position.x
		body.position.x = home.x+(.92 if alone else .34*size)*sin(1.15*drift+.22*sin(2.3*drift))
		bank = lerpf(bank,-.13*clampf((body.position.x-old)/maxf(dt,.0001)/1.4,-1.,1.),1.-exp(-dt*3.5))
		body.position.y = home.y-.02+.16*sin(drift*.95)-.035*sin(beat+.45*sin(beat))*pace+2.3*(1.-smoothstep(0.,1.05,age))
		recovery = maxf(0. if turn else .51,recovery-dt)
		if recovery > 0.:
			return
		clock = 0.
		origin = body.position+Vector3(0,-.24,.61)*size
		locked = Vector3(viewer.x,1.29,viewer.z)
		line.aim_at(origin,locked,.56)
		missile.show()
		marked.emit()
		made.emit("kindle")
	var before := clock
	clock += dt
	if clock < WINDUP:
		line.timing(clock/WINDUP)
		missile.position = origin
		missile.scale = Vector3.ONE*(.08+.92*clock/WINDUP)
		return
	bank = lerpf(bank,0.,1.-exp(-dt*3.5))
	if before < WINDUP:
		kick = 1.
		fired.emit()
		made.emit("fireball")
		line.hide()
	var start := missile.position
	missile.scale = Vector3.ONE
	missile.position = origin.lerp(locked,minf(1.,(clock-WINDUP)/FLIGHT))
	var nearest := Geometry3D.get_closest_point_to_segment(viewer-Vector3.UP*.71,start,missile.position)
	var hit := nearest.distance_to(viewer-Vector3.UP*.71)<.56
	if hit or clock >= WINDUP+FLIGHT:
		missile.hide()
		recovery = 1.36
		made.emit("scorch" if hit else "fizzle")
		resolved.emit(hit)
