extends "res://creature.gd"
# It hangs in the air and breathes. It marks where you stand and blows a bubble at that spot.
const WINDUP := 1.08
const FLIGHT := .85
const PAUSE := 1.16
var model: Node3D = preload("res://art/lantern_squid.glb").instantiate()
var bubble := Node3D.new()
var line := preload("res://charge_lane.gd").new()
var tentacles: Array[Node3D] = []
var curls: Array[Node3D] = []
var fins: Array[Node3D] = []
var drops: Array[MeshInstance3D] = []
var hides := {}
var lure: Node3D
var prey := Vector3(0,2.,5.75)
var origin := Vector3.ZERO
var target := Vector3.ZERO
var delay := 2.
var striking := false
var heading := 0.
var roam := 0.

func _init() -> void:
	nerves = Nerves.new(12)
	cues = ["blow"]

func _ready() -> void:
	add_child(body)
	body.add_child(model)
	for side in ["L","R"]:
		fins.append(model.find_child("Fin"+side,true,false))
		var socket: Node3D = model.find_child("Orb"+side,true,false)
		eyeball(socket,Vector3(.162,.160,.140))
		face.add_eye(socket,Vector3.ZERO,Vector3(.164,.162,.142),Color(.12,.86,.88),Face.leather(),Color("4c2a86"),Color("160a30"),Color(.72,1.,.05))
	for i in 8:
		tentacles.append(model.find_child("Frill"+str(i),true,false))
		curls.append(model.find_child("Curl"+str(i),true,false))
	lure = model.find_child("Lure",true,false)
	hides = {
		"Skin":Decor.hide("squid",{"rough":.24,"shine":.62,"rim":.55,"rim_tone":Vector3(.50,.55,1.),"soak":.85,"under":Vector3(1.,.55,1.),"cool":Vector3(.02,.42,.55),"hot":Vector3(.55,2.4,2.5),"least":.10}),
		"Fin":Decor.hide("squid",{"rough":.30,"shine":.5,"flutter":.10,"root":.22,"through":.75,"least":.25},true),
		"Lamp":Decor.hide("squid",{"rough":.2,"shine":.6,"cool":Vector3(1.1,.45,.08),"hot":Vector3(2.6,1.75,.55),"least":.5})}
	Decor.dress(model,hides)
	face.add_mouth(model.find_child("SquidBody",true,false),preload("res://art/jaws_squid.glb"),Vector2(0,-.212),.235,Vector3(.48,.346,.323),Vector3(0,-.052,.241),
		{"stand":.008,"chin":Vector3(-.29,-.345,.034),"gape":.52,"curve":.20,"skin":Vector3(.060,.022,.105),"inner":Vector3(.045,.006,.055),"room":Vector3(.20,.50,.56),"stain":Vector3(.20,.16,.09)})
	add_child(face)
	add_child(bubble)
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
	drops = Shapes.make_glints(self,16)
	hide()

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	body.position = Vector3(at.x,2.1,at.z)
	heading = 0.
	delay = 2.
	for item in drops:
		item.hide()

func cancel() -> void:
	striking = false
	clock = 0.
	bubble.hide()
	line.hide()

func busy() -> bool:
	return striking

func radii() -> Vector3:
	return Vector3(.55,.7,.52)

func crest() -> Vector3:
	return center()+Vector3.UP*1.18

func warning() -> float:
	return clock/WINDUP if striking and clock < WINDUP else -1.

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

# The arms close one after another, like fingers.
func stalk(dt: float) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	var to := prey-body.position
	heading = lerp_angle(heading,clampf(atan2(to.x,maxf(.3,to.z)),-.75,.75),1.-exp(-dt*2.8))
	var wind := clampf(clock/WINDUP,0.,1.) if striking else 0.
	var loose := striking and clock >= WINDUP
	nerves.advance(dt,0. if loose else wind,1. if loose and clock < WINDUP+.45 else 0.)
	var gather := nerves.ease_to("gather",0. if loose else smoothstep(0.,.60,wind),.08 if loose else .22,dt)
	var fling := nerves.ease_to("fling",1. if loose and clock < WINDUP+.24 else 0.,.08 if loose and clock < WINDUP+.24 else .45,dt)
	var pace := nerves.ease_to("pace",0. if striking else 1.,.45,dt)
	roam += dt*pace
	# A short push and a long sink, with no hard edges.
	var f := fposmod(roam/3.6,1.)
	var swell := smoothstep(0.,.30,f)*(1.-smoothstep(.30,1.,f))
	var squeeze := sin(PI*clampf(f/.36,0.,1.))*pace
	var arrive := smoothstep(0.,1.25,age)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.10,hurt),.10 if hurt > 0. else .32,dt)
	body.position.x = home.x+(.58 if alone else .25)*sin(roam*.72+.3*sin(roam*1.44))
	body.position.y = 1.95+.15*swell+2.4*(1.-arrive)
	body.rotation = Vector3(.16-.26*gather+.34*fling-.22*flinch,heading+.07*sin(age*.37),nerves.cock*.9+.05*sin(age*.45))
	body.scale = Vector3(1.-.06*squeeze+.04*gather,1.+.08*squeeze-.04*gather,1.-.06*squeeze+.04*gather)*maxf(.001,smoothstep(0.,.10,age))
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
	lure.rotation = Vector3(.10*sin(age*.8)-.12*swell+.22*fling,0.,.14*sin(age*.62+1.)-nerves.cock)
	# The lamp brightens while it takes aim, and the lights on its hood run along with it.
	hides["Lamp"].set_shader_parameter("power",.85+.10*sin(age*1.7)+1.1*gather+1.3*fling)
	hides["Skin"].set_shader_parameter("power",.55+.25*sin(age*1.7)+1.5*gather)
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	face.express(nerves,prey,flare()*.45)

func advance(dt: float, viewer: Vector3, _height: float, turn: bool) -> void:
	prey = viewer
	stalk(dt)
	if not striking:
		delay = maxf(0.,delay-dt)
		if delay > 0. or not turn:
			return
		striking = true
		origin = body.position+Vector3(0,-.28,.6)
		target = Vector3(viewer.x,1.29,viewer.z)
		line.aim_at(origin,target,.62)
		bubble.position = origin
		bubble.show()
		marked.emit()
		made.emit("blow")
	var before := clock
	clock += dt
	if clock < WINDUP:
		line.timing(clock/WINDUP)
		bubble.scale = Vector3.ONE*maxf(.01,clock/WINDUP)
		return
	if before < WINDUP:
		fired.emit()
		made.emit("bubble")
		line.hide()
	var start := bubble.position
	bubble.scale = Vector3.ONE
	bubble.position = origin.lerp(target,minf(1.,(clock-WINDUP)/FLIGHT))
	var chest := viewer-Vector3.UP*.71
	var hit := Geometry3D.get_closest_point_to_segment(chest,start,bubble.position).distance_to(chest) < .6
	if hit or clock >= WINDUP+FLIGHT:
		cancel()
		delay = PAUSE
		made.emit("pop")
		resolved.emit(hit)

func instruction(_viewer: Vector3) -> String:
	return "Bubble   ·   Sidestep now" if striking else "Aim for the squid"
