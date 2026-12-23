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
	oval(body,Vector3(0,-.17,0),Vector3(.32,.54,.29),"371732")
	for i in 3:
		oval(body,Vector3(0,-.24-.15*i,0),Vector3(.33-i*.038,.076,.307-i*.034),"ff7e18",.64)
	for side in [-1,1]:
		var wing := Node3D.new()
		wings.append(wing)
		body.add_child(wing)
		wing.position = Vector3(.18*side,0,-.15)
		for j in 2:
			var blade := Node3D.new()
			wing.add_child(blade)
			blade.rotation.z = side*(.59 if j==0 else -.73)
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
		var antenna := oval(body,Vector3(.29*side,.65,0),Vector3(.04,.33,.041),"41162e")
		antenna.rotation.z = -side*.49
		oval(body,Vector3(.44*side,.92,0),Vector3(.079,.098,.08),"ffb72c",1.6)
		for j in 3:
			var tuft := oval(body,Vector3(side*(.13+.135*j),-.086+.061*j,.16),Vector3(.175,.22,.19),"ffc372",.42)
			tuft.rotation.z = -.63*side
	oval(body,Vector3(0,.27,.12),Vector3(.48,.374,.375),"58213c",.15)
	for side in [-1,1]:
		var eye := Vector3(.213*side,.27,.449)
		oval(body,eye,Vector3(.146,.166,.072),"ffbe32",.9)
		oval(body,eye+Vector3(0,0,.031),Vector3(.119,.144,.069),"1e112c")
		oval(body,eye+Vector3(-.03,.047,.094),Vector3.ONE*.044,"fffaff",1.)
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

func advance(dt: float, viewer: Vector3) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	body.scale = Vector3.ONE*maxf(.001,smoothstep(0.,.51,age)*(1.-hurt))
	body.rotation.z = hurt*1.35+.06*sin(3.*age)
	for i in 2:
		wings[i].rotation.y = (1. if i==0 else -1.)*(.25+.53*sin(18.*age))
	if recovery > 0.:
		body.position.x = move_toward(body.position.x,1.04*sin(1.7*age),dt*1.68)
		body.position.y = 1.94+.28*sin(age*2.8)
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
	if before < WINDUP:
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
