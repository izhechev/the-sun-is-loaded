extends Node3D
signal marked
signal fired
signal resolved(hit: bool)
const Shapes = preload("res://shapes.gd")
const WINDUP := .98
const FLIGHT := .72
var body := Node3D.new()
var wings: Array[Node3D] = []
var missile := Node3D.new()
var line := preload("res://charge_lane.gd").new()
var age := 0.
var clock := 0.
var recovery := 0.
var origin := Vector3.ZERO
var locked := Vector3.ZERO
var hurt := 0.
var embers: Array[MeshInstance3D] = []
var nerves := preload("res://menace.gd").new(7)
var face := preload("res://evil_face.gd").new()
var blades: Array[Node3D] = []
var feelers: Array[Node3D] = []
var tail := Node3D.new()
var beat := 0.
var kick := 0.
var drift := 0.
var heading := 0.
var bank := 0.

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
	# The abdomen curls forward like a wasp's when it takes aim.
	body.add_child(tail)
	tail.position = Vector3(0,.06,-.02)
	oval(tail,Vector3(0,-.23,.02),Vector3(.32,.54,.29),"371732")
	for i in 3:
		oval(tail,Vector3(0,-.30-.15*i,.02),Vector3(.33-i*.038,.076,.307-i*.034),"ff7e18",.64)
	oval(tail,Vector3(0,-.80,.03),Vector3(.045,.17,.045),"ffdb75",1.6)
	for side in [-1,1]:
		var wing := Node3D.new()
		wings.append(wing)
		body.add_child(wing)
		wing.position = Vector3(.18*side,0,-.15)
		for j in 2:
			var blade := Node3D.new()
			wing.add_child(blade)
			blade.rotation.z = side*(.59 if j==0 else -.73)
			blades.append(blade)
			blade.scale = Vector3(1.,1.,1.) if j==0 else Vector3(.71,.81,.9)
			oval(blade,Vector3(.77*side,0,0),Vector3(.84,.41,.091),"381436")
			oval(blade,Vector3(.73*side,0,.027),Vector3(.75,.35,.08),"e12c32",.5)
			for k in range(-1,2):
				var vein := oval(blade,Vector3(.66*side,.15*k,.089),Vector3(.59,.077,.034),"ff9d1c",1.3)
				vein.rotation.z = side*k*.19
			for i in 3:
				var rad := .238-i*.073
				oval(blade,Vector3(1.11*side,0,.12+i*.027),Vector3(rad,rad,.041),["4b1034","ffcb44","611241"][i],.44)
			for k in range(-2,3):
				oval(blade,Vector3(side*(1.51-.046*k*k),.119*k,.055),Vector3(.039,.032,.025),"ffdb75",1.)
		var feeler := Node3D.new()
		feelers.append(feeler)
		body.add_child(feeler)
		feeler.position = Vector3(.15*side,.42,0)
		var antenna := oval(feeler,Vector3(.14*side,.23,0),Vector3(.04,.33,.041),"41162e")
		antenna.rotation.z = -side*.49
		oval(feeler,Vector3(.29*side,.50,0),Vector3(.079,.098,.08),"ffb72c",1.6)
		for j in 3:
			var tuft := oval(body,Vector3(side*(.13+.135*j),-.086+.061*j,.16),Vector3(.175,.22,.19),"ffc372",.42)
			tuft.rotation.z = -.63*side
	oval(body,Vector3(0,.27,.12),Vector3(.48,.374,.375),"58213c",.15)
	for side in [-1,1]:
		var eye := Vector3(.213*side,.275,.425)
		var size := Vector3(.155,.172,.112)
		oval(body,eye,size,"17060f")
		face.add_eye(body,eye,size*1.01,Color(1.,.46,.02),face.leather(),Color("70284a"),Color("1c0713"),Color(1.,.10,.01))
	face.add_mouth(body,preload("res://art/jaws_moth.glb"),Vector2(0,.085),.205,Vector3(.48,.42,.37),Vector3(0,.20,.12),
		{"gape":.70,"curve":.36,"skin":Vector3(.085,.022,.045),"inner":Vector3(.045,.004,.012),"room":Vector3(.85,.42,.18)})
	add_child(face)
	oval(missile,Vector3.ZERO,Vector3.ONE*.225,"ff3904",2.)
	oval(missile,Vector3(0,0,.075),Vector3.ONE*.181,"ffda49",3.)
	for i in 8:
		var a := i*TAU/8.
		oval(missile,Vector3(cos(a)*.16,sin(a)*.16,-.19),Vector3(.059,.065,.37),"ff6c09",1.6)
	embers = Shapes.make_glints(self,28)
	hide()

func reset(at: Vector3, alive: bool) -> void:
	visible = alive
	body.position = at
	body.rotation = Vector3.ZERO
	body.scale = Vector3.ONE*.01
	age = 0.
	clock = 0.
	hurt = 0.
	kick = 0.
	drift = 0.
	heading = 0.
	bank = 0.
	nerves.reset()
	recovery = 2.
	cancel()
	for ember in embers:
		ember.hide()

func cancel() -> void:
	line.hide()
	missile.hide()

func collapse(t: float) -> void:
	cancel()
	body.scale = Vector3.ONE*maxf(.001,1.-smoothstep(.0,.48,t))
	body.rotation.z = t*4.
	for i in embers.size():
		var a := i*2.4
		var point := embers[i]
		point.show()
		point.position = body.position+Vector3(cos(a),sin(a),sin(3.*a))*t*(1.5+i%4)-Vector3.UP*t*t*2.
		point.scale = Vector3.ONE*maxf(.001,.12*sin(PI*t))
		point.rotation.z = a+t*5.

# It hangs on slow, heavy wingbeats. To aim, the wings open wide and stay there. To fire, they close once.
func stalk(dt: float, viewer: Vector3, aim := 0., strike := 0.) -> void:
	age += dt
	if hurt > .23:
		nerves.wound()
	hurt = maxf(0.,hurt-dt)
	nerves.advance(dt,aim,strike)
	var hold := nerves.ease_to("hold",smoothstep(0.,.45,aim),.20,dt)
	var clap := nerves.ease_to("clap",1. if strike > 0. and kick > .55 else 0.,.08 if kick > .55 else .42,dt)
	kick = maxf(0.,kick-dt*2.2)
	beat += dt*lerpf(6.6,1.2,hold)
	var stroke := sin(beat+.45*sin(beat))
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.12,hurt),.10 if hurt > 0. else .34,dt)
	body.scale = Vector3.ONE*maxf(.001,smoothstep(0.,.10,age))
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
	face.express(nerves,viewer,flinch*.45)

# Nothing left to aim at. Stay and enjoy it.
func linger(dt: float, viewer: Vector3) -> void:
	stalk(dt,viewer)

func advance(dt: float, viewer: Vector3) -> void:
	var aiming := recovery <= 0. and clock < WINDUP
	stalk(dt,viewer,clampf(clock/WINDUP*2.2,0.,1.) if aiming else 0.,1. if recovery <= 0. and not aiming and clock < WINDUP+.35 else 0.)
	if recovery > 0.:
		# It drifts across the room and slows down at each end. The path waits while it takes aim.
		var pace := nerves.ease_to("pace",1. if recovery > .50 else 0.,.38,dt)
		drift += dt*pace
		var old := body.position.x
		body.position.x = .92*sin(1.15*drift+.22*sin(2.3*drift))
		bank = lerpf(bank,-.13*clampf((body.position.x-old)/maxf(dt,.0001)/1.4,-1.,1.),1.-exp(-dt*3.5))
		body.position.y = 1.92+.16*sin(drift*.95)-.035*sin(beat+.45*sin(beat))*pace+2.3*(1.-smoothstep(0.,1.05,age))
		recovery = maxf(0.,recovery-dt)
		if recovery > 0.:
			return
		clock = 0.
		origin = body.position+Vector3(0,-.24,.61)
		locked = Vector3(viewer.x,1.29,viewer.z)
		line.aim_at(origin,locked,.56)
		missile.show()
		marked.emit()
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
		line.hide()
	var start := missile.position
	missile.scale = Vector3.ONE
	missile.position = origin.lerp(locked,minf(1.,(clock-WINDUP)/FLIGHT))
	var nearest := Geometry3D.get_closest_point_to_segment(viewer-Vector3.UP*.71,start,missile.position)
	var hit := nearest.distance_to(viewer-Vector3.UP*.71)<.56
	if hit or clock >= WINDUP+FLIGHT:
		missile.hide()
		recovery = 1.36
		resolved.emit(hit)
