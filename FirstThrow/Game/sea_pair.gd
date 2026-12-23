extends Node3D
signal warn
signal fire
signal impact(hit: bool, second: bool)
const Shapes = preload("res://shapes.gd")
const WINDUP := 1.08
var crab: Node3D = preload("res://art/coral_crab.glb").instantiate()
var squid: Node3D = preload("res://art/lantern_squid.glb").instantiate()
var bubble := Node3D.new()
var wave := Node3D.new()
var line := preload("res://charge_lane.gd").new()
var sky := Sky.new()
var alive := [false,false]
var hurt := [0.,0.]
var fallen := [0.,0.]
var age := 0.
var delay := 0.
var clock := 0.
var shooter := 0
var origin := Vector3.ZERO
var target := Vector3.ZERO
var claws: Array[Node3D] = []
var tentacles: Array[Node3D] = []
var motes: Array[MeshInstance3D] = []
var drops: Array[MeshInstance3D] = []

func _ready() -> void:
	var blue := ShaderMaterial.new()
	blue.shader = preload("res://depths.gdshader")
	sky.sky_material = blue
	add_child(preload("res://art/sunken_temple.glb").instantiate())
	var plane := PlaneMesh.new()
	plane.size = Vector2(60,60)
	var floor_mesh := Shapes.model(self,plane,Vector3(0,0,3.8),"21556a")
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://tide.gdshader")
	floor_mesh.material_override = paint
	for i in 2:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = Vector3(-42,-30,0) if i==0 else Vector3(-25,156,0)
		lamp.light_energy = 2.15 if i==0 else 3.2
		lamp.light_color = Color("fff6df") if i==0 else Color("58fffa")
		lamp.shadow_enabled = i==0
		add_child(lamp)
	add_child(crab)
	add_child(squid)
	for tag in ["PincerL","PincerR"]:
		claws.append(crab.find_child(tag,true,false))
	for i in 8:
		tentacles.append(squid.find_child("Frill"+str(i),true,false))
	add_child(bubble)
	add_child(wave)
	add_child(line)
	var orb := Shapes.ball(bubble,Vector3.ZERO,.32,"51d5ff")
	var glass: StandardMaterial3D = orb.material_override
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color.a = .58
	glass.roughness = .08
	for i in 2:
		var rim := TorusMesh.new()
		rim.inner_radius = .287 if i==0 else .233
		rim.outer_radius = rim.inner_radius+.022
		var part := Shapes.model(bubble,rim,Vector3(0,0,i*.16),"8bffff" if i==0 else "ff93ee")
		part.rotation.x = PI*.5
		part.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	Shapes.ball(bubble,Vector3(-.105,.157,.23),.064,"ffffff")
	Shapes.ball(bubble,Vector3(-.033,.22,.21),.029,"ffffff")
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
	var rng := RandomNumberGenerator.new()
	rng.seed = 197
	for i in 68:
		var dot := Shapes.ball(self,Vector3(rng.randf_range(-4.,4.),rng.randf_range(0.,6.),rng.randf_range(-5.,3.)),rng.randf_range(.006,.026),"87ffed")
		dot.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		motes.append(dot)
	drops = Shapes.make_glints(self,32)
	hide()

func enter(room: bool, first: bool, second: bool) -> void:
	visible = room
	alive = [room and first,room and second]
	crab.visible = alive[0]
	squid.visible = alive[1]
	crab.position = Vector3(-1.,.79,.9)
	squid.position = Vector3(1.05,2.1,.9)
	hurt = [0.,0.]
	fallen = [0.,0.]
	for item in drops:
		item.hide()
	age = 0.
	shooter = 0 if first else 1
	cancel(2.)

func cancel(wait: float) -> void:
	delay = wait
	clock = 0.
	bubble.hide()
	wave.hide()
	line.hide()

func defeat(i: int) -> void:
	alive[i] = false
	if shooter == i:
		cancel(1.45)
		shooter = 1-i

func pose(dt: float) -> void:
	age += dt
	for i in 2:
		var actor := crab if i==0 else squid
		if not actor.visible:
			continue
		if not alive[i]:
			fallen[i] = minf(1.,fallen[i]+dt*1.35)
			var t: float = fallen[i]
			actor.rotation.z = t*2.3
			actor.scale = Vector3.ONE*maxf(.001,1.-smoothstep(.0,.68,t))
			for j in 16:
				var glint := drops[16*i+j]
				glint.visible = t<1.
				glint.position = actor.position+Vector3(cos(j*2.4),sin(j*2.4),sin(j*1.8))*t*1.6-Vector3.UP*t*t
				glint.scale = Vector3.ONE*maxf(.001,.12*sin(t*PI))
			actor.visible = t<1.
			continue
		hurt[i] = maxf(0.,hurt[i]-dt)
		actor.scale = Vector3.ONE*maxf(.001,smoothstep(.0,.57,age)*(1.-hurt[i]))
		actor.rotation.z = .04*sin(age*4.+i)+hurt[i]*1.14
	if alive[0]:
		crab.position.x = -1.02+.26*sin(age*1.89)
		crab.position.y = .76+.034*sin(8.*age)
		for i in 2:
			var raise := smoothstep(.0,WINDUP,clock) if shooter == 0 and not wave.visible else .0
			claws[i].rotation.z = (1. if i else -1.)*(.14*sin(age*4.+i)+.81*raise)
	if alive[1]:
		squid.position.x = 1.07+.24*sin(age*1.31)
		squid.position.y = 2.05+.19*sin(age*2.25)
		for i in tentacles.size():
			tentacles[i].rotation.z = .26*sin(age*4.+i)
	for dot in motes:
		dot.position.y = fposmod(dot.position.y+dt*.3,6.)

func advance(dt: float, viewer: Vector3, height: float) -> void:
	pose(dt)
	if not alive[shooter]:
		return
	if delay>0.:
		delay = maxf(0.,delay-dt)
		if delay>0.:
			return
		warn.emit()
		origin = squid.position+Vector3(0,-.28,.6)
		target = Vector3(viewer.x,1.29,viewer.z)
		if shooter == 1:
			line.aim_at(origin,target,.62)
			bubble.position = origin
			bubble.show()
	var before := clock
	clock += dt
	if clock < WINDUP:
		if shooter == 1:
			line.timing(clock/WINDUP)
			bubble.scale = Vector3.ONE*maxf(.01,clock/WINDUP)
		return
	if before < WINDUP:
		fire.emit()
		line.hide()
	var elapsed := clock-WINDUP
	if shooter == 0:
		wave.show()
		wave.position = Vector3(0,0,1.18+elapsed*5.2)
		if wave.position.z >= viewer.z-.16:
			finish(height<.34)
	else:
		var start := bubble.position
		bubble.scale = Vector3.ONE
		bubble.position = origin.lerp(target,minf(1.,elapsed/.85))
		var chest := viewer-Vector3.UP*.71
		var hit := Geometry3D.get_closest_point_to_segment(chest,start,bubble.position).distance_to(chest)<.6
		if hit or elapsed>=.85:
			finish(hit)

func finish(hit: bool) -> void:
	var second := shooter==1
	cancel(1.16)
	if alive[1-shooter]:
		shooter = 1-shooter
	impact.emit(hit,second)

func wave_eta(viewer: Vector3) -> float:
	if not visible or shooter != 0 or delay > 0. or not alive[0]:
		return -1.
	return maxf(.0,(viewer.z-1.34)/5.2+WINDUP-clock)

func instruction(viewer: Vector3) -> String:
	if delay>0.:
		return "Aim at the crab or squid" if alive[0] and alive[1] else "Keep throwing"
	if shooter==1:
		return "Bubble   ·   Sidestep now"
	if wave_eta(viewer) < .52:
		return "Wave   ·   Jump now!"
	return "Wave coming   ·   Get ready"
