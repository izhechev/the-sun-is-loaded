extends Node3D
signal warn
signal fire
signal impact(hit: bool, second: bool)
const Shapes = preload("res://shapes.gd")
const Decor := preload("res://decor.gd")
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
var drops: Array[MeshInstance3D] = []
const Nerves := preload("res://menace.gd")
const Face := preload("res://evil_face.gd")
var nerves := [Nerves.new(11),Nerves.new(12)]
var faces := [Face.new(),Face.new()]
var legs: Array[Node3D] = []
var snaps: Array[Node3D] = []
var curls: Array[Node3D] = []
var fins: Array[Node3D] = []
var lure: Node3D
var prey := Vector3(0,2.,5.75)
var heading := [0.,0.]
var prowl := 0.
var gait := 0.
var roam := 0.

func _ready() -> void:
	var blue := ShaderMaterial.new()
	blue.shader = preload("res://depths.gdshader")
	sky.sky_material = blue
	Decor.place(self,preload("res://art/sunken_temple.glb"),{},{"Glow":{"power":2.0},"Skin":{"velvet":.55,"glow":.10},"Leaf":{"sway":2.2},"Stone":{"grain":.26}})
	for spot in [[Vector3(0,2.8,-5.),"ffe2ae",3.0,6.5],[Vector3(-4.4,1.4,.6),"58ffd0",2.2,4.],[Vector3(4.4,1.4,.6),"58ffd0",2.2,4.],[Vector3(-6.2,2.0,3.6),"ff8a6a",2.6,5.],[Vector3(6.4,2.0,5.4),"ffb45c",2.8,5.5],[Vector3(0,3.6,11.8),"ffe2ae",2.6,6.5]]:
		Decor.lamp(self,spot[0],spot[1],spot[2],spot[3])
	for spot in [[Vector3(-3.4,0,-3.2),1.1],[Vector3(3.0,0,-6.0),1.4],[Vector3(-6.6,0,3.8),1.2],[Vector3(7.0,0,4.4),1.3],[Vector3(.8,0,8.8),1.0]]:
		Decor.beam(self,spot[0]+Vector3(-2.6,11.,-4.4),spot[0],.30,spot[1],Vector3(.52,1.,.84),.050)
	var pearl := QuadMesh.new()
	pearl.size = Vector2(.075,.075)
	Decor.drift(self,pearl,110,Vector3(-9,-.1,-8),Vector3(18,8.,21),{"wind":Vector3(.02,.42,.0),"stray":Vector3(.16,.05,.16),"facing":true,"bubble":true,"power":1.7,"tint":Vector3(.62,1.,.95),"least":.22})
	var speck := QuadMesh.new()
	speck.size = Vector2(.016,.016)
	Decor.drift(self,speck,120,Vector3(-7,.0,-7),Vector3(14,5.,17),{"wind":Vector3(.03,-.03,.02),"stray":Vector3(.3,.2,.3),"facing":true,"power":1.2,"tint":Vector3(.6,1.,.85),"least":.4})
	for shoal in [[Vector3(-1.,4.4,-10.),Vector3(6.,1.2,3.),34,1.5],[Vector3(-8.5,3.4,3.),Vector3(2.6,1.0,4.5),22,1.2],[Vector3(8.8,3.0,3.6),Vector3(2.4,.9,4.),20,1.2],[Vector3(0.,4.6,12.5),Vector3(5.5,.9,3.),24,1.3]]:
		swim(preload("res://art/fish.glb"),shoal[2],shoal[0],shoal[1],shoal[3],0.)
	swim(preload("res://art/manta.glb"),1,Vector3(0,7.4,1.),Vector3(11.,1.2,11.),1.3,1.)
	var plane := PlaneMesh.new()
	plane.size = Vector2(60,60)
	var floor_mesh := Shapes.model(self,plane,Vector3(0,0,3.8),"21556a")
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://tide.gdshader")
	floor_mesh.material_override = paint
	for i in 2:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = Vector3(-42,-30,0) if i==0 else Vector3(-25,156,0)
		lamp.light_energy = 1.95 if i==0 else 2.1
		lamp.light_color = Color("fff3d8") if i==0 else Color("6ff0ff")
		lamp.shadow_enabled = i==0
		lamp.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		lamp.directional_shadow_max_distance = 20.
		add_child(lamp)
	add_child(crab)
	add_child(squid)
	for side in ["L","R"]:
		claws.append(crab.find_child("Pincer"+side,true,false))
		snaps.append(crab.find_child("Snap"+side,true,false))
		fins.append(squid.find_child("Fin"+side,true,false))
		for i in 3:
			legs.append(crab.find_child("Leg%s%d" % [side,i],true,false))
	for i in 8:
		tentacles.append(squid.find_child("Frill"+str(i),true,false))
		curls.append(squid.find_child("Curl"+str(i),true,false))
	lure = squid.find_child("Lure",true,false)
	for side in ["L","R"]:
		faces[0].add_eye(crab.find_child("Eye"+side,true,false),Vector3.ZERO,Vector3(.177,.175,.153),Color(1.,.50,.03),Face.leather(),Color("d93445"),Color("4b0d22"))
		faces[1].add_eye(squid.find_child("Orb"+side,true,false),Vector3.ZERO,Vector3(.164,.162,.142),Color(.12,.86,.88),Face.leather(),Color("7b4bd0"),Color("241046"),Color(.72,1.,.05))
	faces[0].add_mouth(crab.get_child(0) if crab.name != "CoralCrab" else crab,preload("res://art/jaws_crab.glb"),Vector2(0,.005),.27,Vector3(.72,.50,.585),Vector3(0,-.03,0),
		{"stand":.010,"gape":.85,"curve":.40,"skin":Vector3(.60,.050,.055),"inner":Vector3(.14,.008,.014),"room":Vector3(.20,.50,.56)})
	faces[1].add_mouth(squid.get_child(0) if squid.name != "LanternSquid" else squid,preload("res://art/jaws_squid.glb"),Vector2(0,-.212),.235,Vector3(.48,.346,.323),Vector3(0,-.052,.241),
		{"stand":.008,"chin":Vector3(-.29,-.345,.034),"gape":.52,"curve":.20,"skin":Vector3(.25,.075,.36),"inner":Vector3(.060,.008,.075),"room":Vector3(.20,.50,.56),"stain":Vector3(.20,.16,.09)})
	for face in faces:
		add_child(face)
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
	drops = Shapes.make_glints(self,32)
	hide()

# A shoal, or one slow ray, going round and round on its own.
func swim(scene: PackedScene, count: int, at: Vector3, reach: Vector3, size: float, wings: float) -> void:
	var model := scene.instantiate()
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = model.find_children("*","MeshInstance3D",true,false)[0].mesh
	model.free()
	many.instance_count = count
	for i in count:
		many.set_instance_transform(i,Transform3D.IDENTITY)
	var shoal := MultiMeshInstance3D.new()
	shoal.multimesh = many
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://shoal.gdshader")
	for entry in [["reach",reach],["size",size],["wings",wings],["seed",at.x+at.z*3.]]:
		paint.set_shader_parameter(entry[0],entry[1])
	shoal.material_override = paint
	shoal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shoal.custom_aabb = AABB(-reach-Vector3.ONE*2.,reach*2.+Vector3.ONE*4.)
	add_child(shoal)
	shoal.position = at

func enter(room: bool, first: bool, second: bool) -> void:
	visible = room
	alive = [room and first,room and second]
	crab.visible = alive[0]
	squid.visible = alive[1]
	crab.position = Vector3(-1.,.79,.9)
	squid.position = Vector3(1.05,2.1,.9)
	hurt = [0.,0.]
	fallen = [0.,0.]
	heading = [0.,0.]
	for mood in nerves:
		mood.reset()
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
		if hurt[i] > .20:
			nerves[i].wound()
		hurt[i] = maxf(0.,hurt[i]-dt)
		var to: Vector3 = prey-actor.position
		heading[i] = lerp_angle(heading[i],clampf(atan2(to.x,maxf(.3,to.z)),-.75,.75),1.-exp(-dt*2.8))
	if alive[0]:
		stalk_crab(dt)
	if alive[1]:
		stalk_squid(dt)

# Heavy and patient. It circles sideways, one leg at a time, and the claws open and close like slow scissors.
func stalk_crab(dt: float) -> void:
	var turn := shooter == 0 and delay <= 0.
	var wind := clampf(clock/WINDUP,0.,1.) if turn else 0.
	var loose := turn and clock >= WINDUP
	var mood: Nerves = nerves[0]
	mood.advance(dt,0. if loose else wind,1. if loose and clock < WINDUP+.45 else 0.)
	var rise := mood.ease_to("rise",0. if loose else smoothstep(0.,.60,wind),.07 if loose else .20,dt)
	var slam := mood.ease_to("slam",1. if loose and clock < WINDUP+.22 else 0.,.07 if loose and clock < WINDUP+.22 else .40,dt)
	var pace := mood.ease_to("pace",0. if turn or age < 1. else 1.,.40,dt)
	prowl += dt*pace*.95
	var before := crab.position.x
	crab.position.x = -1.02+.27*sin(prowl+.32*sin(2.*prowl))
	var step := crab.position.x-before
	# The legs turn over with the distance covered, so the feet never slide.
	gait += step*20.
	var run := mood.ease_to("run",clampf(absf(step)/maxf(dt,.0001)/.25,0.,1.),.22,dt)
	var emerge := smoothstep(.05,1.15,age)
	var flinch := mood.ease_to("flinch",smoothstep(0.,.10,hurt[0]),.10 if hurt[0] > 0. else .32,dt)
	crab.position.y = .73+.014*mood.heave+.15*rise-.14*slam-1.5*(1.-emerge)
	crab.rotation = Vector3(.10-.34*rise+.28*slam-.22*flinch,heading[0]+.06*sin(age*.4),mood.cock*.45-.05*signf(step)*run)
	crab.scale = Vector3(1.+.04*slam,1.-.09*slam+.03*rise,1.)*maxf(.001,smoothstep(0.,.12,age))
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
	faces[0].express(mood,prey,flinch*.45)

# It hangs in the water and breathes. The arms close one after another, like fingers.
func stalk_squid(dt: float) -> void:
	var turn := shooter == 1 and delay <= 0.
	var wind := clampf(clock/WINDUP,0.,1.) if turn else 0.
	var loose := turn and clock >= WINDUP
	var mood: Nerves = nerves[1]
	mood.advance(dt,0. if loose else wind,1. if loose and clock < WINDUP+.45 else 0.)
	var gather := mood.ease_to("gather",0. if loose else smoothstep(0.,.60,wind),.08 if loose else .22,dt)
	var fling := mood.ease_to("fling",1. if loose and clock < WINDUP+.24 else 0.,.08 if loose and clock < WINDUP+.24 else .45,dt)
	var pace := mood.ease_to("pace",0. if turn else 1.,.45,dt)
	roam += dt*pace
	# A short push and a long sink, with no hard edges.
	var f := fposmod(roam/3.6,1.)
	var swell := smoothstep(0.,.30,f)*(1.-smoothstep(.30,1.,f))
	var squeeze := sin(PI*clampf(f/.36,0.,1.))*pace
	var arrive := smoothstep(0.,1.25,age)
	var flinch := mood.ease_to("flinch",smoothstep(0.,.10,hurt[1]),.10 if hurt[1] > 0. else .32,dt)
	squid.position.x = 1.07+.25*sin(roam*.72+.3*sin(roam*1.44))
	squid.position.y = 1.95+.15*swell+2.4*(1.-arrive)
	squid.rotation = Vector3(.16-.26*gather+.34*fling-.22*flinch,heading[1]+.07*sin(age*.37),mood.cock*.9+.05*sin(age*.45))
	squid.scale = Vector3(1.-.06*squeeze+.04*gather,1.+.08*squeeze-.04*gather,1.-.06*squeeze+.04*gather)*maxf(.001,smoothstep(0.,.10,age))
	for i in tentacles.size():
		var a := TAU*i/8.
		var front := maxf(0.,sin(a))
		var close := .5+.5*sin(age*.85-i*.75)
		var out := .22-.24*close-.10*squeeze
		var hook := -.20-.55*close
		out = lerpf(lerpf(out,.32+.85*front,gather),1.12,fling)
		hook = lerpf(lerpf(hook,-.95*front-.35,gather),.45,fling)
		tentacles[i].rotation = Vector3(-sin(a)*out,0.,cos(a)*out)
		curls[i].rotation = Vector3(-sin(a)*hook,0.,cos(a)*hook)
	for i in 2:
		var side := 1. if i else -1.
		fins[i].rotation = Vector3(-.30+.40*gather,0.,side*(-.40+.10*sin(age*.95+i*.6)+.55*gather+.22*squeeze))
	lure.rotation = Vector3(.10*sin(age*.8)-.12*swell+.22*fling,0.,.14*sin(age*.62+1.)-mood.cock)
	faces[1].express(mood,prey,flinch*.45)

func advance(dt: float, viewer: Vector3, height: float) -> void:
	prey = viewer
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
