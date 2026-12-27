extends "res://creature.gd"
# It blows itself up in three gulps and fires its thorns, side by side. Beams show where they will fly, and two are missing: stand there.
# Then the air comes out of it and it whizzes around like a balloon. That is your moment.
const SWELL := 1.32
const FLIGHT := .50
const WHIZ := 1.40
const PAUSE := .95
const ROWS := [-1.55,-.93,-.31,.31,.93,1.55]
const REACH := .33       # a thorn hits you when you stand this close to its beam
const BIG := 1.46
const TALL := 1.46       # how high the thorns fly when they are at you
enum Act { SWIM, SWELL, SHOOT, WHIZ }
var model: Node3D = preload("res://art/puffer.glb").instantiate()
var spikes: Node3D
var tail: Node3D
var crest_fin: Node3D
var fins: Array[Node3D] = []
var beams: Array[MeshInstance3D] = []
var thorns: Array[MeshInstance3D] = []
var drops: Array[MeshInstance3D] = []
var hides := {}
var act := Act.SWIM
var prey := Vector3(0,2.,5.75)
var from := Vector3.ZERO
var gaps: Array[int] = []
var depth := 5.75        # where you were when it chose the rows
var delay := 2.
var heading := 0.
var roam := 0.
var air := 0.            # how full it is
var turn_to := 0.
var done := false

func _init(copy := 0) -> void:
	number = copy
	nerves = Nerves.new(23+copy*20)
	cues = ["puffer_fill"]

func _ready() -> void:
	add_child(body)
	body.add_child(model)
	spikes = model.find_child("Spikes",true,false)
	tail = model.find_child("Tail",true,false)
	crest_fin = model.find_child("Crest",true,false)
	hides = {"Skin":Decor.skin("puffer",{"rim_tone":Vector3(1.,.92,.60)})}
	Decor.dress(model,hides)
	var loose: MeshInstance3D = model.find_child("Thorn",true,false).find_children("*","MeshInstance3D",true,false)[0]
	loose.hide()
	for side in ["L","R"]:
		fins.append(model.find_child("Fin"+side,true,false))
		var socket: Node3D = model.find_child("Eye"+side,true,false)
		face.add_ball(socket,Vector3.ZERO,Vector3(.176,.180,.150))
		face.add_eye(socket,Vector3.ZERO,Vector3(.179,.183,.153),Color(.16,.78,1.),face.eyelid(),Color("ff9a1e"),Color("8a2410"),Color(1.,.10,.02))
	face.add_mouth(model.find_child("PufferBody",true,false),preload("res://art/jaws_puffer.glb"),Vector2(0,-.135),.260,Vector3(.60,.55,.54),Vector3.ZERO,
		{"stand":.010,"gape":.60,"curve":.30,"rest":.80,"skin":Vector3(.95,.30,.030),"inner":Vector3(.14,.010,.030)})
	add_child(face)
	var rod := CylinderMesh.new()
	rod.top_radius = .030
	rod.bottom_radius = .048
	rod.height = 1.
	rod.radial_segments = 10
	rod.rings = 1
	rod.cap_top = false
	rod.cap_bottom = false
	for i in ROWS.size():
		var beam := MeshInstance3D.new()
		beam.mesh = rod
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://aimline.gdshader")
		beam.material_override = paint
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(beam)
		beam.hide()
		beams.append(beam)
		var thorn := MeshInstance3D.new()
		thorn.mesh = loose.mesh
		thorn.material_override = hides["Skin"]
		thorn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(thorn)
		thorn.hide()
		thorns.append(thorn)
	drops = Shapes.make_glints(self,16)
	hide()

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	body.position = home
	body.rotation = Vector3.ZERO
	body.scale = Vector3.ONE*.01
	heading = 0.
	roam = number*1.9
	air = 0.
	delay = 1.9
	for item in drops:
		item.hide()

func cancel() -> void:
	act = Act.SWIM
	clock = 0.
	clear()

func clear() -> void:
	for i in beams.size():
		beams[i].hide()
		thorns[i].hide()

func busy() -> bool:
	return act in [Act.SWELL,Act.SHOOT]

func eager() -> bool:
	return alive and act == Act.SWIM and delay <= 0.

func grown() -> float:
	return (1.+(BIG-1.)*maxf(0.,air)+.24*minf(0.,air))*size

func radii() -> Vector3:
	return Vector3(.63,.58,.56)*grown()

func crest() -> Vector3:
	return center()+Vector3.UP*(.86*grown()+.24*size)

func warning() -> float:
	return clock/SWELL if act == Act.SWELL else -1.

func instruction(viewer: Vector3) -> String:
	if busy():
		return "Stay here" if safe(viewer.x) else "!Out of the red beams!"
	return "Now! It is out of thorns" if act == Act.WHIZ else "Aim for the puffer"

# Does none of them point at you?
func safe(x: float) -> bool:
	for i in ROWS.size():
		if not i in gaps and absf(ROWS[i]-x) < REACH:
			return false
	return true

func perish(t: float) -> void:
	clear()
	# It pops, and what is left sinks.
	body.rotation.z = t*2.6
	body.scale = Vector3.ONE*(1.+.5*sin(PI*minf(1.,t*3.)))*maxf(.001,1.-smoothstep(.0,.60,t))*size
	for j in drops.size():
		var glint := drops[j]
		glint.visible = t < 1.
		glint.position = body.position+Vector3(cos(j*2.4),sin(j*2.4),sin(j*1.8))*t*1.8-Vector3.UP*t*t
		glint.scale = Vector3.ONE*maxf(.001,.12*sin(t*PI))

func linger(dt: float, viewer: Vector3) -> void:
	if act != Act.SWIM:
		cancel()
	prey = viewer
	swim(dt)
	pose(dt)

func go(next: Act) -> void:
	act = next
	clock = 0.

func perch() -> Vector3:
	return home+Vector3((.60 if alone else .24*size)*sin(roam*.70+.3*sin(roam*1.4)),.04+.10*sin(roam*1.05),0.)

func swim(dt: float) -> void:
	roam += dt*nerves.ease_to("roam",0. if act == Act.SWELL else 1.,.35,dt)
	body.position = perch()+Vector3.UP*2.3*(1.-smoothstep(0.,1.2,age))

# Two beams are missing, and neither is where you already stand.
func choose(viewer: Vector3) -> void:
	depth = viewer.z
	var far: Array[int] = []
	for i in range(1,ROWS.size()-1):
		if absf(ROWS[i]-viewer.x) > .42:
			far.append(i)
	gaps = [far[nerves.rng.randi()%far.size()]]
	var rest := far.filter(func(i: int) -> bool: return absi(i-gaps[0]) > 1)
	if rest:
		gaps.append(rest[nerves.rng.randi()%rest.size()])

# From the skin of the puffer past you.
func aim(progress: float) -> void:
	for i in ROWS.size():
		beams[i].visible = not i in gaps
		if not beams[i].visible:
			continue
		var a := start(i)
		var b := Vector3(ROWS[i],TALL,depth)
		b += (b-a).normalized()*1.4
		var way := (a-b).normalized()
		var side := way.cross(Vector3.BACK).normalized()
		beams[i].transform = Transform3D(Basis(side,(a-b),side.cross(way)),(a+b)*.5)
		var paint: ShaderMaterial = beams[i].material_override
		paint.set_shader_parameter("span",a.distance_to(b))
		paint.set_shader_parameter("progress",progress)
		paint.set_shader_parameter("hot",1. if absf(ROWS[i]-prey.x) < REACH else 0.)

func start(i: int) -> Vector3:
	return Vector3(lerpf(body.position.x,ROWS[i],.45),body.position.y,body.position.z+.45*BIG*size)

func advance(dt: float, viewer: Vector3, height: float, turn: bool) -> void:
	prey = viewer
	clock += dt
	match act:
		Act.SWIM:
			delay = maxf(0.,delay-dt)
			swim(dt)
			if delay <= 0. and turn:
				go(Act.SWELL)
				choose(viewer)
				marked.emit()
				made.emit("puffer_fill")
		Act.SWELL:
			swim(dt)
			aim(clock/(SWELL*.45))
			if clock >= SWELL:
				go(Act.SHOOT)
				done = false
				from = body.position
				fired.emit()
				made.emit("puffer_burst")
		Act.SHOOT:
			var t := clock/FLIGHT
			var before := maxf(0.,(clock-dt)/FLIGHT)
			aim(9.)
			for i in ROWS.size():
				var there: bool = not i in gaps
				thorns[i].visible = there and t < 1.45
				if not there:
					continue
				var a := start(i)
				var b := Vector3(ROWS[i],TALL,depth)
				var now := a.lerp(b,t)
				var past := a.lerp(b,before)
				thorns[i].position = now
				thorns[i].rotation = Vector3(-atan2(b.y-a.y,b.z-a.z),atan2(b.x-a.x,b.z-a.z),t*5.)
				thorns[i].scale = Vector3.ONE*(1.15*smoothstep(0.,.10,t))
				var me := Vector2(viewer.x,viewer.z)
				var near := Geometry2D.get_closest_point_to_segment(me,Vector2(past.x,past.z),Vector2(now.x,now.z))
				if not done and near.distance_to(me) < REACH and height < TALL-.12:
					done = true
					resolved.emit(true)
			if t >= 1.45:
				clear()
				if not done:
					done = true
					resolved.emit(false)
				go(Act.WHIZ)
				from = body.position
				turn_to = -1. if nerves.rng.randf() < .5 else 1.
				made.emit("puffer_deflate")
		Act.WHIZ:
			var t := minf(1.,clock/WHIZ)
			var room := smoothstep(0.,.14,t)*(1.-smoothstep(.66,1.,t))*(1. if alone else .42*size)
			body.position = from.lerp(perch(),smoothstep(.55,1.,t))+Vector3(turn_to*1.10*sin(TAU*1.15*t),.52*sin(TAU*2.3*t)-.10,.45*sin(TAU*1.15*t+1.))*room
			if t >= 1.:
				go(Act.SWIM)
				delay = PAUSE
	pose(dt)

# Everything you see besides where it is.
func pose(dt: float) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	var to := prey-body.position
	heading = lerp_angle(heading,clampf(atan2(to.x,maxf(.3,to.z)),-.75,.75),1.-exp(-dt*3.))
	var wind := clampf(clock/SWELL,0.,1.) if act == Act.SWELL else 0.
	nerves.advance(dt,wind,1. if act == Act.SHOOT and clock < .5 else 0.)
	# Three gulps, each a little bigger, and then all of it at once.
	var gulp := wind*3.
	var full := (floorf(gulp)+smoothstep(0.,.62,gulp-floorf(gulp)))/3. if act == Act.SWELL else 0.
	if act == Act.SHOOT:
		full = 1.-.45*smoothstep(0.,.12,clock)
	elif act == Act.WHIZ:
		full = lerpf(.5,-1.,smoothstep(0.,.35,clock/WHIZ))*(1.-smoothstep(.70,1.,clock/WHIZ))
	air = nerves.ease_to("air",full,.07 if act in [Act.SWELL,Act.SHOOT] else .12,dt)
	var bare := nerves.ease_to("bare",1. if act == Act.SHOOT or act == Act.WHIZ and clock < WHIZ*.72 else 0.,.05 if act == Act.SHOOT else .30,dt)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.10,hurt),.10 if hurt > 0. else .32,dt)
	var whiz := clampf(clock/WHIZ,0.,1.) if act == Act.WHIZ else 0.
	var spin := turn_to*TAU*smoothstep(.04,.80,whiz) if act == Act.WHIZ else 0.
	var gasp := sin(age*1.6+number)
	body.rotation = Vector3(.06-.16*maxf(0.,air)-.26*flinch,heading+.07*sin(age*.4),nerves.cock*.8+.05*sin(age*.8)-spin)
	var now := maxf(.001,smoothstep(0.,.10,age))*grown()
	body.scale = Vector3(1.+.018*gasp-.05*minf(0.,air),1.-.018*gasp+.10*minf(0.,air),1.+.018*gasp)*now
	# The thorns slide out of the skin as it fills, and grow back after it has fired them.
	spikes.scale = Vector3.ONE*lerpf(lerpf(.80,1.08,maxf(0.,air)),.66,bare)
	tail.rotation = Vector3(0.,(.34+.30*float(act == Act.WHIZ))*sin(age*(2.3 if act != Act.WHIZ else 9.)),0.)
	crest_fin.rotation = Vector3(.10*sin(age*1.1)-.35*maxf(0.,air),0.,.06*sin(age*.9))
	for i in 2:
		var side := 1. if i else -1.
		var row := sin(age*2.5-i*.5)
		fins[i].rotation = Vector3(.25*row,side*(.22+.34*row-.25*maxf(0.,air)),side*(-.12+.10*sin(age*1.3+i)+.40*maxf(0.,air)))
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	face.express(nerves,prey,flare()*.45)
