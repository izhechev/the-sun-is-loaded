extends Node3D

const Shapes = preload("res://shapes.gd")
const Body := preload("res://art/jelly.glb")
const Decor := preload("res://decor.gd")
const Motion := preload("res://jelly_motion.gd")
const Nerves := preload("res://menace.gd")
static var hatched := 0
# One body, but it turns into what its room is made of. Colours are sRGB here; `hot` and `cool` are light.
const KINDS := {
	"Rose": {"dark":"48061c","middle":"d81742","light":"ff7f80","vein":"7a0c38","freckle":"ffeed6","cool":Vector3(.95,.16,.10),"hot":Vector3(2.5,1.05,.55),
		"inner":.40,"molten":0.,"rough":.18,"lid":"8e1c38","lips":"a81c3a","iris":Color(1.,.55,.02),"name":"ffa4ac"},
	"Blue": {"dark":"0a0f3c","middle":"2563cf","light":"b4ecff","vein":"1a1c78","freckle":"f4feff","cool":Vector3(.06,.42,1.1),"hot":Vector3(.75,1.9,2.6),
		"inner":.42,"molten":0.,"rough":.16,"lid":"223a92","lips":"1f3f9c","iris":Color(1.,.10,.16),"name":"79ebff"},
	"Ember": {"dark":"2a0703","middle":"8c1f0c","light":"f08a34","vein":"1a0605","freckle":"ffd08a","cool":Vector3(1.15,.085,.008),"hot":Vector3(2.7,.92,.11),
		"inner":.14,"molten":.80,"rough":.38,"lid":"5a1a10","lips":"4a120a","iris":Color(1.,.72,.05),"name":"ffb873"},
	"Ash": {"dark":"0c0a0d","middle":"3a363c","light":"a49a96","vein":"120c0e","freckle":"dcd0c4","cool":Vector3(1.0,.05,.02),"hot":Vector3(2.4,.55,.08),
		"inner":.06,"molten":.60,"rough":.62,"lid":"2c272c","lips":"1c1618","iris":Color(1.,.24,.03),"name":"c9bdb8"},
	"Tide": {"dark":"04222c","middle":"128a86","light":"c4ffd2","vein":"06414e","freckle":"f6ffe0","cool":Vector3(.10,.75,.30),"hot":Vector3(1.2,2.5,.95),
		"inner":.38,"molten":0.,"rough":.16,"lid":"145a5c","lips":"0f5c60","iris":Color(1.,.86,.10),"name":"8ff2d4"},
	"Glow": {"dark":"041a1c","middle":"0c5a58","light":"7affd8","vein":"3a0a4a","freckle":"ff7af0","cool":Vector3(.05,.90,.70),"hot":Vector3(.9,2.4,2.0),
		"inner":.36,"molten":.30,"rough":.20,"lid":"0e3c40","lips":"0a3034","iris":Color(1.,.35,.90),"name":"8affdc"},
	"Frost": {"dark":"285488","middle":"78bcea","light":"f4fcff","vein":"6a9cc8","freckle":"ffffff","cool":Vector3(.30,.65,1.1),"hot":Vector3(1.2,1.7,2.2),
		"inner":.30,"molten":0.,"rough":.10,"lid":"6e9cc2","lips":"6494bc","iris":Color(.10,.50,1.),"name":"cdeeff"},
	"Blood": {"dark":"140105","middle":"6a0612","light":"e24048","vein":"050103","freckle":"ffb09c","cool":Vector3(.90,.04,.03),"hot":Vector3(2.4,.50,.20),
		"inner":.34,"molten":.22,"rough":.15,"lid":"32050c","lips":"240307","iris":Color(1.,.80,.15),"name":"ff8a84"},
	"Blossom": {"dark":"b03a68","middle":"ff8cb8","light":"fff0f5","vein":"c04a78","freckle":"ffffff","cool":Vector3(1.,.42,.58),"hot":Vector3(1.9,1.1,1.3),
		"inner":.28,"molten":0.,"rough":.20,"lid":"c85c88","lips":"b84672","iris":Color(.90,.10,.22),"name":"ffc2d8"},
	"Ghost": {"dark":"04101f","middle":"12406e","light":"8fd8ff","vein":"04152a","freckle":"d8f4ff","cool":Vector3(.02,.30,1.15),"hot":Vector3(.6,1.9,2.8),
		"inner":.16,"molten":.80,"rough":.36,"lid":"12304e","lips":"0c2440","iris":Color(.55,.95,1.),"name":"9fdcff"},
	"Venom": {"dark":"0c1a04","middle":"3c7a10","light":"c8f060","vein":"2a0838","freckle":"f0ffb0","cool":Vector3(.22,.80,.03),"hot":Vector3(1.2,2.6,.5),
		"inner":.30,"molten":.42,"rough":.18,"lid":"34521a","lips":"32103e","iris":Color(.85,.25,1.),"name":"c4f46a"},
	"Abyss": {"dark":"02030c","middle":"141a4a","light":"5a7cff","vein":"0a0420","freckle":"5ff4ff","cool":Vector3(.10,.25,1.),"hot":Vector3(.5,1.6,2.6),
		"inner":.30,"molten":.25,"rough":.14,"lid":"10143c","lips":"0c0e2c","iris":Color(.30,1.,.95),"name":"9fb4ff"},
	"Amber": {"dark":"3a2604","middle":"b87c14","light":"fff0a0","vein":"5a3a08","freckle":"fffbe0","cool":Vector3(.90,.50,.05),"hot":Vector3(2.2,1.5,.4),
		"inner":.38,"molten":0.,"rough":.15,"lid":"72500f","lips":"62400e","iris":Color(.35,.85,.15),"name":"ffe08a"}}
# Alone or next to somebody else, and as one of two. By place (places.gd).
const NATIVE := {1:["Rose","Rose","Blue"],2:["Blue","Rose","Blue"],5:["Ember","Ember","Ash"],7:["Tide","Tide","Blue"],
	11:["Glow","Glow","Rose"],21:["Frost","Frost","Blue"],12:["Blood","Blood","Ash"],22:["Blossom","Blossom","Blue"],
	15:["Ghost","Ghost","Ash"],25:["Venom","Venom","Ash"],17:["Abyss","Abyss","Tide"],27:["Amber","Amber","Tide"]}
var kind := ""

var nerves: Nerves
var face := preload("res://evil_face.gd").new()
var simple_mouth: Node3D
var whites := ShaderMaterial.new()
var lids := ShaderMaterial.new()
var prowl := Node3D.new()
var held := false
var stoop := .17
var tip := 0.
var drop := -.07
var near := 0.
var girth := Vector3.ONE
var spread := .04
var crest := -.45
var fan := 0.
var rise := Node3D.new()
var sparks: Array[MeshInstance3D]
var target := Node3D.new()
var model: Node3D
var burst := preload("res://jelly_burst.gd").new()
var feet: Array[Node3D] = []
var petals: Array[Node3D] = []
var eyes: Array[Node3D] = []
var ticks: Array[MeshInstance3D] = []
var skin: ShaderMaterial
var bell: ShaderMaterial
var age := 0.0
var since_boop := 1.0
var lean := 1.0

func _init() -> void:
	# Rose and Blue tilt their heads at different moments.
	nerves = Nerves.new(3+hatched%2)
	hatched += 1

func _ready() -> void:
	# The animated model can leave the moving hit volume on the final hit.
	target.name = "Jelly body"
	add_child(target)
	model = Body.instantiate()
	# The stalking pose sits between the hit volume and the model, so it never moves the target.
	target.add_child(prowl)
	prowl.add_child(rise)
	rise.add_child(model)
	sparks = Shapes.make_glints(self,12)
	respawn(1.)
	bell = gel()
	skin = gel()
	whites.shader = preload("res://sclera.gdshader")
	lids.shader = preload("res://lid.gdshader")
	var ink := StandardMaterial3D.new()
	ink.albedo_color = Color("1d0815")
	ink.roughness = .3
	for part in model.find_children("*","MeshInstance3D",true,false):
		var id := String(part.get_parent().name)
		if id.begins_with("Eye"):
			part.material_override = whites
		elif id == "Mouth":
			part.material_override = ink
		else:
			part.material_override = bell if id == "Bell" else skin
	for i in 7:
		feet.append(model.find_child("Frond%d" % i,true,false))
	for i in 5:
		petals.append(model.find_child("Petal%d" % i,true,false))
	for suffix in ["L","R"]:
		var eye: Node3D = model.find_child("Eye"+suffix,true,false)
		eyes.append(eye)
		face.add_eye(eye,Vector3(0,.004,-.004),Vector3(.172,.198,.128),Color(1.,.55,.02),lids,Color("ffffff"),Color("453a40"))
	face.add_mouth(model,preload("res://art/jaws_rose.glb"),Vector2(0,-.140),.285,Vector3(.70,.857,.75),Vector3(0,-.235,.009),
		{"gape":.70,"curve":.36,"chin":Vector3(-.16,-.27,.046)})
	simple_mouth = model.find_child("Mouth",true,false)
	simple_mouth.hide()
	become("Rose")
	add_child(face)
	add_child(burst)
	burst.setup(model,eyes)
	for i in 3:
		var tick := Shapes.ball(self,Vector3.ZERO,.031,"fff1a4")
		tick.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tick.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		tick.hide()
		ticks.append(tick)

# What a jelly in this place is made of. `seat` is 0 for one that is alone or with another creature, 1 and 2 for a pair.
static func native(place: int, seat: int) -> String:
	return NATIVE.get(place,NATIVE[1])[seat]

func become(what: String) -> void:
	kind = what
	var looks: Dictionary = KINDS[what]
	for material in [bell,skin]:
		for key in ["dark","middle","light","vein","freckle"]:
			var c := Color(looks[key]).srgb_to_linear()
			material.set_shader_parameter(key,Vector3(c.r,c.g,c.b))
		for key in ["cool","hot","inner","molten","rough"]:
			material.set_shader_parameter(key,looks[key])
	var lid := Color(looks.lid).srgb_to_linear()
	lids.set_shader_parameter("tint",Vector3(lid.r,lid.g,lid.b))
	var lip := Color(looks.lips).srgb_to_linear()
	face.lips.set_shader_parameter("skin",Vector3(lip.r,lip.g,lip.b))
	face.lips.set_shader_parameter("inner",Vector3(lip.r,lip.g,lip.b)*.22)
	face.recolor(looks.iris)
	burst.recolor(Color(looks.dark),Color(looks.middle),Color(looks.light),looks.molten)

func gel() -> ShaderMaterial:
	var material := Decor.hide("jelly")
	material.shader = preload("res://gel.gdshader")
	return material

func respawn(t: float) -> void:
	# Rise out of a crouch in one slow movement, with the eyes shut until the end.
	var low := 1.-smoothstep(.06,.94,t)
	rise.position.y = -.44*low
	rise.rotation.z = .08*low
	rise.scale = Vector3(1.+.17*low,1.-.55*low,1.+.17*low)
	if t < .58:
		nerves.lids = 1.
		nerves.grin = 0.
	for i in sparks.size():
		var star := sparks[i]
		star.visible = t < 1.
		if star.visible:
			var u := clampf((t-.05*(i%4))/.83,0.,1.)
			var a := i*2.4+u*.88
			star.position = Vector3(cos(a)*(.67+.48*u),sin(a)*.69+u-.35,.42)
			star.rotation.z = a+u
			star.scale = Vector3.ONE*maxf(.001,.12*sin(PI*u))

func begin_death() -> void:
	respawn(1.)
	face.mouth.hide()
	simple_mouth.show()
	model.transform = Transform3D.IDENTITY
	for material in [bell,skin]:
		material.set_shader_parameter("hit",0.)
	burst.begin(model,lean)

func play_death(t: float) -> void:
	burst.pose(t,model,eyes,petals,feet)
	for material in [bell,skin]:
		material.set_shader_parameter("charge",0.)

func end_death() -> void:
	face.mouth.show()
	simple_mouth.hide()
	if model.top_level:
		burst.finish(model,eyes)

func sidelight(source: Vector3, glowing: bool) -> void:
	var local_source := model.to_local(source)
	var light := 1. - smoothstep(.44,2.1,local_source.length()) if glowing else 0.
	for material in [bell,skin]:
		material.set_shader_parameter("light_up",light)
		material.set_shader_parameter("source",local_source)

func boop(returning: bool) -> void:
	since_boop = 0.0
	nerves.wound()
	lean = -1.0 if returning else 1.0
	for tick in ticks:
		tick.material_override.albedo_color = Color("acffdb") if returning else Color("fff1a4")

func body_center() -> Vector3:
	return target.to_global(Vector3(0,.085,0))

func body_radii() -> Vector3:
	return target.scale*Vector3(.699,.565,.671)

func advance(dt: float, focus: Vector3, motion: RefCounted) -> void:
	age += dt
	since_boop += dt
	var pulse := exp(-7.3 * since_boop) * sin(since_boop * 23.0)
	var bounce := sin(clampf(since_boop / .52, 0.0, 1.0) * PI)
	var size_y: float = clampf(1.-pulse*.32+.014*sin(age*2.85+.9)-.23*motion.crouch,.63,1.27)
	target.scale = Vector3(1.0/sqrt(size_y),size_y,1.0/sqrt(size_y))*(1.-.32*motion.dash)
	for material in [bell,skin]:
		material.set_shader_parameter("charge",motion.tension)
	target.position.y = .056*sin(age*2.85)+.21*bounce
	# Recoil only the visible body so the sun still follows the same collision path.
	if not model.top_level:
		var snap := smoothstep(0.,.045,since_boop)*(1.-smoothstep(.055,.185,since_boop))
		var spring := smoothstep(.105,.205,since_boop)*(1.-smoothstep(.205,.34,since_boop))
		var kick := snap - .36*spring
		model.position = Vector3(.075*lean*kick,0.,-.13*lean*kick)
		model.rotation = Vector3(-.25*lean*kick,0.,.16*lean*kick)
		model.scale = Vector3(1.+.115*kick,1.-.18*kick,1.+.05*kick)
	var flash := 0. if model.top_level else 1.-smoothstep(.027,.18,since_boop)
	for material in [bell,skin]:
		material.set_shader_parameter("hit",flash)
	var viewer := get_viewport().get_camera_3d()
	var heading := .07
	if viewer:
		var delta := viewer.global_position - global_position
		heading = atan2(delta.x,delta.z)
	target.rotation = Vector3(-.055, heading+.038*sin(age*1.7), .042*sin(age*2.6)+lean*.3*bounce+motion.tilt)
	stalk(dt,focus,motion,viewer,pulse,flash)

	var reach := clampf(since_boop / .29, 0.0, 1.0)
	for i in ticks.size():
		var tick := ticks[i]
		tick.visible = reach < 1.0
		if tick.visible:
			var angle := .065 + .43*i
			var direction := Vector3(lean*cos(angle),sin(angle),0)
			tick.position = target.position + direction * (.87 + .34 * (1.0 - pow(1.0-reach,2.0)))
			tick.rotation.z = atan2(direction.y,direction.x)
			tick.scale = Vector3(4.7 if i==1 else 3.2, 1, 1) * (1.0-reach*reach)

# Only what you see. The sun, the marked lane and the lunge all follow `target` and the motion script.
func stalk(dt: float, focus: Vector3, motion: RefCounted, viewer: Camera3D, pulse: float, flash: float) -> void:
	var t: float = motion.progress()
	var phase: int = motion.phase
	var threat := smoothstep(0.,.55,t) if phase == Motion.Phase.WARNING else 0.
	var strike := 1. if phase == Motion.Phase.LUNGE else 0.
	if not held:
		nerves.advance(dt,threat,strike)
	var clock := nerves.age
	# Stalking: head low, eyes up, drifting from side to side while the stare stays put.
	var goal := {"stoop":.19+.02*nerves.heave,"tip":0.,"drop":-.07+.012*nerves.heave,"near":0.,
		"wide":1.+.012*nerves.heave,"tall":1.-.018*nerves.heave,"spread":.05,"crest":-.46,"fan":0.}
	var time := .55
	var glide := 0.
	match phase:
		Motion.Phase.CROUCH:
			goal.merge({"stoop":.29,"drop":-.12,"wide":1.06,"tall":.93},true)
			time = .16
		Motion.Phase.HOP:
			# Flatten the bounce into a low, leaning glide.
			var way := signf(motion.landing.x-motion.origin.x)
			glide = -.27*4.*t*(1.-t)
			goal.merge({"tip":-.26*way*sin(PI*t),"stoop":.30,"wide":1.06,"tall":.93,"spread":-.16,"crest":-.68},true)
			time = .22
		Motion.Phase.SETTLE:
			goal.merge({"stoop":.28,"drop":-.13,"wide":1.05,"tall":.94,"spread":.26},true)
			time = .20
		Motion.Phase.WARNING:
			# One long, steady rise. It spreads out over you, then leans in.
			var rear := smoothstep(0.,.55,t)*(1.-smoothstep(.72,1.,t))
			var coil := smoothstep(.72,1.,t)
			goal.merge({"stoop":-.30*rear+.12*coil,"drop":.13*rear-.05*coil,"near":-.14*rear-.10*coil,
				"wide":1.-.03*rear+.05*coil,"tall":1.+.11*rear-.08*coil,"spread":.72*rear+.36*coil,"crest":.08,"fan":1.},true)
			time = .15
		Motion.Phase.LUNGE:
			goal.merge({"stoop":-.28,"drop":.05,"near":.08,"wide":1.01,"tall":1.06,"spread":.92,"crest":-.30,"fan":1.},true)
			time = .06
		Motion.Phase.RECOVER:
			time = .34
	if nerves.laugh > 0. and strike == 0. and threat == 0.:
		# Chin up, looking down on you.
		goal.merge({"stoop":-.15,"drop":.03,"spread":.24,"crest":-.14},true)
		time = .45
	elif nerves.pain > 0.:
		goal.stoop = -.20
		time = .09
	stoop = nerves.ease_to("stoop",goal.stoop,time,dt)
	tip = nerves.ease_to("tip",goal.tip,time,dt)
	drop = nerves.ease_to("drop",goal.drop,time,dt)
	near = nerves.ease_to("near",goal.near,time,dt)
	spread = nerves.ease_to("spread",goal.spread,time*1.2,dt)
	crest = nerves.ease_to("crest",goal.crest,time*1.4,dt)
	fan = nerves.ease_to("fan",goal.fan,time*1.4,dt)
	var wide := nerves.ease_to("wide",goal.wide,time,dt)
	girth = Vector3(wide,nerves.ease_to("tall",goal.tall,time,dt),wide)
	# Take the friendly bob and wobble back out of the visible body.
	var still := -.048*sin(age*2.85)
	prowl.position = Vector3(.07*sin(clock*.62)*(1.-nerves.rage),still+glide+drop,near)
	prowl.rotation = Vector3(stoop,.12*sin(clock*.31)*(1.-nerves.rage),tip+nerves.cock-.038*sin(age*2.6))
	prowl.scale = girth
	for i in feet.size():
		var a := PI*.50 + TAU*i/feet.size()
		# Arms drift like weed in a slow current, one after another, then open like a hand.
		var drift := .12*sin(clock*.95-i*.95)*(1.-nerves.rage)
		# The one under the chin stays low so it never hides the mouth.
		var reach := .22 if i == 0 and spread > .3 else 1.
		var curl := spread*reach*(1.+.22*sin(a)*nerves.rage)+drift+.17*pulse
		feet[i].rotation = Vector3(-sin(a)*curl,.18*sin(clock*.5+i*1.7),cos(a)*curl+.07*lean*pulse)
	for i in petals.size():
		petals[i].rotation.z = .16*fan*(2-i)+pulse*.08
		petals[i].rotation.x = crest+.045*sin(clock*.9-i*.7)
	for eye in eyes:
		eye.scale.y = 1.
		eye.rotation.z = 0.
	whites.set_shader_parameter("hollow",.97*smoothstep(.12,.75,nerves.rage))
	if viewer and not model.top_level:
		# It only looks away from you when the sun is about to hit it.
		var prey := viewer.global_position
		if focus.distance_squared_to(target.global_position) < 1.9:
			prey = focus
		face.express(nerves,prey,flash*.5)
