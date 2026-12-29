extends "res://chief.gd"
# The Big Top, the first boss of the Night Fair: a circus tent that has pulled up its pegs and walks. It wants the show to go on forever.
#   lights   a drum roll, and round lights look for you. When the drum stops, something heavy comes down in each of them.
#   clubs    juggling clubs rain down in rows to your left and to your right, but never on the row where you are standing. Don't move.
#   ball     it shoots a heavy ball in a high arc. Hit it back, or get out from under it.
#   rope     a skipping rope as wide as the ring. Jump every time it comes around.
#   parade   the curtain opens. Throw the sun in, or cars drive out, two next to each other: stand where there is none.
# It loses a flag at two thirds and at one third of its health, and gets faster each time. With every heart the morning comes closer.
const TITLE := "The Big Top"
const CRY := "Down the hatch!"
const WAVE := "Rope"
const GULLET := Vector3(.60,.62,.50)
const SIZE := .92
const FOOT := 2.40*SIZE              # from its middle down to the ground
const HOME := Vector3(0.,FOOT,-2.15)
enum { LIGHTS = 3, CLUBS, BALL, SKIP, OPEN, PARADE }

const ROLL := [2.5,2.2,1.9]          # how long the drum rolls
const STOP := .74                    # for so long the lights no longer move
const FALL := .16
const LIT := .64
const ROUNDS := [2,2,3]
const BEAMS := [2,3,3]
const TOSS := [1.25,1.12,1.0]        # from one shower of clubs to the next
const SPREAD := .92                  # so far from you the nearest rows are
const CLUB := .47                    # and so wide to both sides
const SHOWERS := [3,3,4]
const ROWS_OF := [-1,1,-2,2]
const DEEP := 4                      # clubs in a row. The first ones come down in front of it, the last ones next to you
const PATTER := .12
const SHOTS := [2,3,4]
const SHOT_GAP := [1.05,.95,.86]
const FLIGHT := [1.62,1.50,1.38]
const HEAVY := .80
const ARC := 2.05                    # any higher, and you would lose sight of it on the way
const WIND := 1.35                   # before the rope comes around for the first time
const TURN := [1.32,1.20,1.10]       # and from there to the next
const TURNS := [3,4,5]
const CLEAR := .30
const COLUMN := [-1.05,0.,1.05]
const HALF := .525
const ROWS := [3,4,5]
const ROW_GAP := [1.05,.96,.88]
const DRIVE := 7.4
const DOOR := -1.0                   # where the cars come from
const ROPE_LINKS := 44
const ARM_LINKS := 8

var seat := HOME
var round_ := 0
var lights: Array[Dictionary] = []
var showers: Array[Dictionary] = []  # clubs in the air
var strips: Array[Lane] = []
var balls: Array[Dictionary] = []
var weights: Array[Node3D] = []
var row: Array[Dictionary] = []      # cars on their way
var free := 1
var turned := 0
var shot := 0
var arms: MultiMesh
var rope: MultiMesh
var pegs: Array[Node3D] = []
var steps := 0.
var stride := 0.
var where := 0.                      # it strolls up and down in front of you
var way := 1.
var show_ := 0.                      # how much of the rope is there
var stood := Vector3.ZERO            # where you stood when the clubs went up
var step_side := 1

func _init() -> void:
	super()
	nerves = Nerves.new(61)
	cues = ["top_roll","top_open","top_whistle"]
	arrival = 3.2
	gulp = OPEN
	breaths = [2.1,1.85,1.6]

func voice(what: String) -> String:
	return "top_"+what

func _ready() -> void:
	build("fair/big_top","bigtop",["Body","Roof","FlapL","FlapR","LegFL","LegFR","LegBL","LegBR","Flag0","Flag1","Flag2"],
		[["EyeL",.272,"b8ff2a","c80a34","5a0424"],["EyeR",.272,"b8ff2a","c80a34","5a0424"]],{"rim_tone":Vector3(1.,.80,.60),"rough":.34})
	model.scale = Vector3.ONE*SIZE
	arms = string("Link",ARM_LINKS*2)
	rope = string("Link",ROPE_LINKS)
	pegs = copies("Peg",2)
	weights = copies("Ball",3)
	for ball in copies("Ball",4):
		var zone := Zone.new(HEAVY)
		add_child(zone)
		balls.append({"node":ball,"zone":zone,"state":0,"clock":0.,"from":Vector3.ZERO,"to":Vector3.ZERO,"at":Vector3.ZERO})
	for club in copies("Club",ROWS_OF.size()*DEEP*2):
		showers.append({"node":club,"left":-1.,"to":Vector3.ZERO,"turn":0.})
	for i in ROWS_OF.size():
		var strip := Lane.new()
		add_child(strip)
		strips.append(strip)
	for car in copies("Car",10):
		row.append({"node":car,"z":99.,"x":0.,"live":false,"spent":true})
	for i in 3:
		var zone := Zone.new(LIT)
		add_child(zone)
		var cone := CylinderMesh.new()
		cone.top_radius = .10
		cone.bottom_radius = LIT
		cone.height = 1.
		cone.cap_top = false
		cone.cap_bottom = false
		cone.radial_segments = 40
		cone.rings = 1
		var ray := MeshInstance3D.new()
		ray.mesh = cone
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://beam.gdshader")
		ray.material_override = paint
		ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ray.custom_aabb = AABB(Vector3(-2,-1,-2),Vector3(4,2,4))
		add_child(ray)
		ray.hide()
		lights.append({"zone":zone,"ray":ray,"paint":paint,"at":Vector3.ZERO,"to":Vector3.ZERO,"phase":0.})

func settle() -> void:
	home = HOME
	seat = HOME
	where = 0.
	show_ = 0.
	model.scale = Vector3.ONE*SIZE
	for peg in pegs:
		peg.show()

func clear() -> void:
	for light in lights:
		light.zone.hide()
		light.ray.hide()
	for weight in weights:
		weight.hide()
	for ball in balls:
		ball.state = 0
		ball.node.hide()
		ball.zone.hide()
	for club in showers:
		club.left = -1.
		club.node.hide()
	for strip in strips:
		strip.hide()
	for car in row:
		car.live = false
		car.spent = true
		car.node.hide()

func trim() -> void:
	for i in 2:
		if parts.has("Flag%d" % (i+1)):
			parts["Flag%d" % (i+1)].visible = stage <= i

func loses(index: int) -> Vector3:
	return parts["Flag%d" % (index+1)].global_position+Vector3(0,.5,.3)

func center() -> Vector3:
	return body.position+Vector3(0.,.10,.25)*SIZE

func radii() -> Vector3:
	return Vector3(1.28,1.62,1.05) if age > arrival-1.1 else Vector3.ZERO

func crest() -> Vector3:
	return body.position+Vector3(1.75,1.55,.4)

func mouth() -> Vector3:
	return body.position+body.basis.orthonormalized()*Vector3(0.,-.66,1.30)*SIZE

func warning() -> float:
	match act:
		LIGHTS:
			return clampf(clock/(ROLL[stage]+STOP),0.,1.) if clock < ROLL[stage]+STOP else -1.
		OPEN:
			return breath_drawn()
	return -1.

func deck() -> Array:
	return [LIGHTS,CLUBS,BALL,SKIP,OPEN]

func begin(viewer: Vector3) -> void:
	round_ = 0
	match act:
		LIGHTS:
			roll_on(viewer)
		CLUBS:
			made.emit("top_whistle")
			toss(viewer)
		BALL:
			shot = 0
		SKIP:
			turned = 0
			made.emit("top_rope")
		OPEN:
			made.emit("top_open")

func perform(dt: float, viewer: Vector3, height: float) -> void:
	match act:
		LIGHTS:
			search(dt,viewer)
		CLUBS:
			rain(viewer)
		BALL:
			if shot < SHOTS[stage]:
				if clock >= .35+shot*SHOT_GAP[stage]:
					shoot(viewer)
			elif not balls.any(func(ball: Dictionary) -> bool: return ball.state > 0):
				rest()
		SKIP:
			skip(viewer,height)
		OPEN:
			if clock >= breaths[stage]:
				go(PARADE)
				round_ = 0
				free = column_of(viewer.x)
				fired.emit()
				made.emit("top_honk")
		PARADE:
			if round_ < ROWS[stage]:
				if clock >= round_*ROW_GAP[stage]:
					start_row()
			elif not row.any(func(car: Dictionary) -> bool: return car.live):
				rest()

func meanwhile(dt: float, viewer: Vector3, height: float) -> void:
	fly(dt,viewer,height)
	drive(dt,viewer)

# --- Lights ---

func roll_on(viewer: Vector3) -> void:
	clock = 0.
	made.emit("top_roll")
	for i in lights.size():
		lights[i].phase = rng.randf()*TAU
		lights[i].at = Vector3([-1.6,1.6,0.][i],0.,viewer.z-[.4,.4,1.6][i])

func search(dt: float, viewer: Vector3) -> void:
	var long: float = ROLL[stage]
	var many: int = BEAMS[stage]
	if clock < long:
		# One of them always ends where you are going to be, the others next to it.
		var u := clock/long
		var close := smoothstep(.35,.95,u)
		var goal := ahead(viewer,maxf(0.,long-clock)*.5+STOP*.62)
		for i in many:
			var light := lights[i]
			var roam := Vector3(1.45*sin(clock*2.3+light.phase),0.,viewer.z+.95*sin(clock*1.7+light.phase*1.7))
			var end := goal
			if i > 0:
				var side := 1. if i == 1 else -1.
				if absf(goal.x+side*1.24) > SIDE+.25:
					side = -side*(1. if many == 2 else 2.)
				end = goal+Vector3(side*1.24,0.,.25*side)
			light.at = (light.at as Vector3).lerp(roam.lerp(end,close),.10)
			beam(light,0.,smoothstep(0.,.35,clock))
		return
	if clock-dt < long:
		# Silence.
		hushed.emit()
	var t := (clock-long)/STOP
	for i in many:
		beam(lights[i],minf(1.,t),1.)
		if clock >= long+STOP-FALL:
			var weight := weights[i]
			weight.visible = true
			weight.scale = Vector3.ONE*1.15
			weight.position = lights[i].at+Vector3.UP*lerpf(5.2,.50,clampf((clock-long-STOP+FALL)/FALL,0.,1.))
			weight.rotation = Vector3(.3,i*2.,0.)
	if t < 1.:
		return
	made.emit("top_crash")
	var caught := range(many).any(func(i: int) -> bool: return flat(viewer,lights[i].at) < LIT)
	for i in many:
		lights[i].zone.hide()
		lights[i].ray.hide()
	round_ += 1
	land(caught)
	if act != LIGHTS or not alive:
		return
	if round_ < ROUNDS[stage]:
		roll_on(viewer)
		marked.emit()
	else:
		rest()

func beam(light: Dictionary, locked: float, shown: float) -> void:
	var at: Vector3 = light.at
	light.zone.position = at
	light.zone.show()
	light.zone.timing(locked,locked > 0.,shown*(.55 if locked == 0. else 1.))
	var top := at+Vector3(-at.x*.7+(1.2 if at.x > 0. else -1.2),7.6,-5.)
	var ray: MeshInstance3D = light.ray
	ray.show()
	var axis := (top-at).normalized()
	ray.transform = Transform3D(Basis(Quaternion(Vector3.UP,axis))*Basis.from_scale(Vector3(1.,top.distance_to(at),1.)),(top+at)*.5)
	light.paint.set_shader_parameter("tint",Vector3(1.,.86,.45).lerp(Vector3(1.,.12,.06),minf(1.,locked*5.)))
	light.paint.set_shader_parameter("power",.55*shown)

static func flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x-b.x,a.z-b.z).length()

# --- Clubs ---

func toss(viewer: Vector3) -> void:
	clock = 0.
	stood = Vector3(clampf(viewer.x,-SIDE,SIDE),0.,viewer.z)
	made.emit("top_toss")
	for i in ROWS_OF.size():
		var x: float = stood.x+ROWS_OF[i]*SPREAD
		strips[i].set_meta("x",x)
		if absf(x) > SIDE+CLUB:
			strips[i].hide()
			continue
		strips[i].aim_at(Vector3(x,0.,1.3),Vector3(x,0.,viewer.z+.2),CLUB-.02)
		for k in DEEP:
			var club := showers[(i+(round_%2)*ROWS_OF.size())*DEEP+k]
			club.to = Vector3(x+.16*sin(k*2.6+i),0.,lerpf(1.9,viewer.z-.1,k/(DEEP-1.)))
			club.left = TOSS[stage]-(DEEP-1-k)*PATTER
			club.turn = rng.randf()*TAU

func in_row(viewer: Vector3) -> bool:
	return strips.any(func(strip: Lane) -> bool: return strip.visible and absf(viewer.x-strip.get_meta("x")) < CLUB)

func rain(viewer: Vector3) -> void:
	var u := clampf(clock/TOSS[stage],0.,1.)
	for strip in strips:
		if strip.visible:
			strip.timing(u)
	if u < 1.:
		return
	made.emit("top_club")
	round_ += 1
	land(in_row(viewer))
	if act != CLUBS or not alive:
		return
	if round_ < SHOWERS[stage]:
		toss(viewer)
		marked.emit()
	else:
		for strip in strips:
			strip.hide()
		rest()

# --- The ball ---

func muzzle() -> Vector3:
	return mouth()+Vector3(0,.10,.2)

func shoot(viewer: Vector3) -> void:
	shot += 1
	for ball in balls:
		if ball.state == 0:
			ball.state = 1
			ball.clock = 0.
			ball.from = muzzle()
			ball.to = ahead(viewer,FLIGHT[stage]*.55)
			ball.at = ball.from
			ball.zone.position = ball.to
			break
	marked.emit()
	made.emit("top_boom")

func fly(dt: float, viewer: Vector3, height: float) -> void:
	for ball in balls:
		if ball.state == 0:
			continue
		ball.clock += dt
		var node: Node3D = ball.node
		if ball.state == 2:
			# Back where it came from.
			var t := minf(1.,ball.clock/.34)
			ball.at = (ball.from as Vector3).lerp(center()+Vector3(0,.2,.5),t)+Vector3.UP*.7*sin(PI*t)
			node.position = ball.at
			node.rotation.x -= dt*16.
			if t >= 1.:
				ball.state = 0
				node.hide()
				burst = 0.
				burst_at = ball.at
				backfired.emit()
			continue
		var u: float = ball.clock/FLIGHT[stage]
		# You see it land right in front of you.
		ball.at = (ball.from as Vector3).lerp(ball.to+Vector3(0,.50,-.85),minf(1.,u))+Vector3.UP*ARC*4.*u*maxf(0.,1.-u)
		node.visible = true
		node.position = ball.at
		node.scale = Vector3.ONE*1.25*smoothstep(0.,.10,u)
		node.rotation.x += dt*5.
		ball.zone.show()
		ball.zone.timing(minf(1.,u),true,smoothstep(.05,.2,u))
		if u >= 1.:
			ball.state = 0
			node.hide()
			ball.zone.hide()
			burst = 0.
			burst_at = ball.to+Vector3(0,.2,0)
			made.emit("top_bounce")
			land(flat(viewer,ball.to) < HEAVY and height < 1.0)
			if not alive:
				return

func loose() -> int:
	return balls.size()

func loose_at(k: int) -> Vector3:
	return balls[k].at

func loose_size(k: int) -> Vector3:
	return Vector3.ONE*.66 if balls[k].state == 1 and balls[k].clock > .15 else Vector3.ZERO

func knock(k: int) -> void:
	var ball := balls[k]
	if ball.state != 1:
		return
	ball.state = 2
	ball.clock = 0.
	ball.from = ball.at
	ball.zone.hide()
	made.emit("parry")

# --- The rope ---

# When it comes around for the nth time.
func pass_at(n: int) -> float:
	return WIND+n*TURN[stage]

func skip(_viewer: Vector3, height: float) -> void:
	if turned < TURNS[stage]:
		if clock >= pass_at(turned):
			turned += 1
			if turned < TURNS[stage]:
				made.emit("top_rope")
			land(height < CLEAR)
	elif clock >= pass_at(TURNS[stage]-1)+.55:
		rest()

func wave_eta(_viewer: Vector3) -> float:
	return maxf(0.,pass_at(turned)-clock) if act == SKIP and turned < TURNS[stage] else -1.

# --- The parade ---

static func column_of(x: float) -> int:
	return clampi(roundi(x/1.05)+1,0,2)

func start_row() -> void:
	# The gap moves by one place, so there is always time to get there.
	free = [1,[0,2][rng.randi_range(0,1)],1][free]
	round_ += 1
	for x in 3:
		if x == free:
			continue
		for car in row:
			if not car.live:
				car.live = true
				car.spent = false
				car.z = DOOR
				car.x = COLUMN[x]
				car.gap = free
				break
	made.emit("top_car")

func drive(dt: float, viewer: Vector3) -> void:
	var passed := false
	var caught := false
	for car in row:
		if not car.live:
			continue
		car.z += DRIVE*dt
		var out := smoothstep(DOOR,DOOR+2.4,car.z)
		var node: Node3D = car.node
		node.show()
		node.position = Vector3(lerpf(seat.x,car.x,out),.05+.05*absf(sin(car.z*5.+car.x)),car.z)
		node.scale = Vector3.ONE*lerpf(.45,1.06,out)
		node.rotation = Vector3(0.,atan2(car.x-seat.x,3.)*(1.-out),.05*sin(car.z*7.+car.x*3.))
		if not car.spent and car.z >= viewer.z-.35:
			car.spent = true
			passed = true
			caught = caught or absf(viewer.x-car.x) < HALF
		if car.z > 13.5:
			car.live = false
			node.hide()
	if passed:
		land(caught,caught)

# --- What it tells you ---

func parry() -> String:
	return "Return to sender!"

func instruction(viewer: Vector3) -> String:
	match act:
		CHOKE:
			return "It chokes on the sun   ·   Keep throwing"
		LIGHTS:
			if clock < ROLL[stage]:
				return "They look for you   ·   Be out of the light when the drum stops"
			for i in BEAMS[stage]:
				if flat(viewer,lights[i].at) < LIT:
					return "!Out of the light!"
			return "Stay here"
		CLUBS:
			return "!Out of the red row!" if in_row(viewer) else "!Don't move!"
		BALL:
			for ball in balls:
				if ball.state == 1 and flat(viewer,ball.to) < HEAVY:
					return "!Hit it back, or get out from under it!"
			return "Hit the ball back"
		SKIP:
			return "!Jump!" if wave_eta(viewer) >= 0. and wave_eta(viewer) < .42 else "Skip   ·   Jump when the rope comes down"
		OPEN:
			return "Throw the sun into the tent!"
		PARADE:
			return "Stay here" if column_of(viewer.x) == free else "!Where no car is!"
	return "Aim for the Big Top" if age > arrival-.4 else ""

# --- What you see ---

func figure(dt: float) -> void:
	var angry := 0.
	var bite := 0.
	var at := HOME
	var time := .34
	var lean := 0.
	var squash := 0.
	var open := .05                      # the curtain
	var lift := 0.                       # the roof goes up when it shouts
	var walk := 0.
	var hold: Array[Vector3] = []
	var idle := 1. if act == REST else 0.
	where = nerves.ease_to("where",.62*sin(age*.52)*idle,.8,dt)
	at.x += where
	for i in 2:
		var s := -1. if i == 0 else 1.
		hold.append(Vector3(s*1.95+at.x,1.00+.10*sin(age*1.3+i*2.),at.z+.95+.12*sin(age*.9+i)))
	show_ = nerves.ease_to("rope",1. if act == SKIP and (turned < TURNS[stage] or clock < pass_at(TURNS[stage]-1)+.25) else 0.,.18,dt)
	match act:
		REST:
			walk = 1.
		LIGHTS:
			angry = .6
			walk = .2
			lift = .10+.05*sin(clock*28.)*float(clock < ROLL[stage])
			# It beats the ground with both mallets as long as the drum rolls.
			for i in 2:
				hold[i].y = .62+.42*absf(sin(clock*11.+i*PI*.5))*float(clock < ROLL[stage])
		CLUBS:
			angry = .7
			var up := 1.-smoothstep(.10,.45,clock)
			lift = .28*up
			for i in 2:
				hold[i] += Vector3(0.,1.9*up,.4*up)
		BALL:
			angry = 1.
			var since: float = clock-.35-(shot-1)*SHOT_GAP[stage]
			var kick := exp(-maxf(0.,since)*7.)*float(shot > 0)
			open = .75
			bite = .5+.5*kick
			at.z -= .34*kick
			lean = -.16*kick
			lift = .22*kick+.10
			time = .10
		SKIP:
			angry = .7
			walk = .35
			# The mallets turn the rope.
			var a := phase()
			for i in 2:
				var s := -1. if i == 0 else 1.
				hold[i] = Vector3(s*2.75,1.55+.34*cos(a),prey.z-.55+.34*sin(a)).lerp(hold[i],1.-smoothstep(0.,.5,clock))
			squash = .06*cos(a)
		OPEN:
			var drawn := smoothstep(0.,.9,breath_drawn())
			angry = drawn
			bite = 1.
			open = 1.
			lift = .16+.30*drawn
			lean = -.10*drawn
			squash = -.05*drawn
		PARADE:
			angry = 1.
			bite = .9
			open = 1.
			lift = .30+.10*absf(sin(clock*6.))
			squash = .07*sin(clock*12.)
			time = .16
		CHOKE:
			var cough := maxf(0.,sin(clock*7.4))*exp(-clock*.6)
			open = .15+.5*cough
			squash = .16*cough
			lift = .4*cough
			lean = .10
			at.y -= .16
			for i in 2:
				hold[i] += Vector3(0.,-.42,.1)
		ROAR:
			var up := smoothstep(0.,.22,clock)*(1.-smoothstep(1.10,1.45,clock))
			lift = .62*up+.05*sin(clock*40.)*up
			open = up
			bite = up
			angry = 1.
			squash = -.10*up
			for i in 2:
				hold[i] += Vector3(0.,1.2*up,0.)
	nerves.advance(dt,angry*.85,bite)
	if act == CHOKE:
		nerves.pain = .1
	# It drops out of the sky, and the ground feels it.
	var come := clampf(age/(arrival-1.75),0.,1.)
	var drop := (1.-come*come)*6.5
	var thud := exp(-maxf(0.,age-arrival+1.75)*5.)*float(come >= 1.)
	if come >= 1. and age-dt < arrival-1.75 and dt > 0.:
		made.emit("top_land")
		burst = 0.
		burst_at = Vector3(0.,.2,at.z+1.2)
	squash += .22*thud
	seat = follow("seat",at,time,dt)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.12,hurt),.09 if hurt > 0. else .34,dt)
	var to := prey-seat
	var heading := nerves.ease_to("heading",clampf(atan2(to.x,maxf(.6,to.z)),-.5,.5),.32,dt)
	var tilt := nerves.ease_to("lean",lean,time,dt)
	var flat_ := nerves.ease_to("squash",squash,.09,dt)
	# Four shoes, one after another. Each of them lifts, swings and slaps down.
	var before := stride
	stride += dt*(4.2*walk+7.*absf(nerves.tracks["where"].speed))
	if floorf(stride/PI) != floorf(before/PI) and walk > .5 and dt > 0. and age > arrival:
		made.emit("top_step")
	var bob := absf(sin(stride))*.05*walk
	body.position = seat+Vector3(0.,drop+bob-flat_*.9,-.12*flinch)
	body.rotation = Vector3(tilt-.10*flinch,heading*.55,nerves.cock*.3*idle+.035*sin(stride)*walk)
	body.scale = Vector3(1.+flat_*.5,1.-flat_,1.+flat_*.5)
	for i in 4:
		var leg: Node3D = parts[["LegFL","LegFR","LegBR","LegBL"][i]]
		var p := stride+(0. if i%2 == 0 else PI)
		leg.position.y = -1.42+maxf(0.,sin(p))*.26*walk+flat_*1.05+(.35 if come < 1. else 0.)
		leg.rotation = Vector3(-.42*maxf(0.,sin(p))*walk-(.5 if come < 1. else 0.),0.,-tilt*.2)
	var up_ := nerves.ease_to("lift",lift+.10*flinch,.09,dt)
	parts.Roof.position.y = .16+.62*up_
	parts.Roof.rotation = Vector3(-.10*up_-.10*flinch,heading*.40,nerves.cock*.5*(1.-.7*nerves.rage)-.03*sin(stride)*walk)
	parts.Roof.scale = Vector3(1.-.05*flat_,1.+.10*up_+.35*flat_,1.-.05*flat_)
	var wide := nerves.ease_to("open",open,.12,dt)
	for i in 2:
		var s := -1. if i == 0 else 1.
		var flap: Node3D = parts[["FlapL","FlapR"][i]]
		flap.rotation = Vector3(-.10*wide,s*.25*wide,s*(1.18*wide+.05*sin(age*1.4+i)))
	for i in 3:
		var flag: Node3D = parts["Flag%d" % i]
		flag.rotation = Vector3(.05*sin(age*1.3+i),.45*sin(age*1.7+i*1.3)+.25*sin(age*4.1+i),.06*sin(age*1.1+i*2.))
	# Its arms are ropes, and mallets hang on them.
	for i in 2:
		var s := -1. if i == 0 else 1.
		var goal := follow("peg%d" % i,hold[i],.10 if act in [LIGHTS,SKIP] else .22,dt)+Vector3(0.,drop,0.)
		var from := body.position+body.basis*Vector3(s*1.22,-.18,.18)*SIZE
		var peg := pegs[i]
		var top := goal+Vector3(0,.56,0)*SIZE
		peg.position = goal
		peg.scale = Vector3.ONE*SIZE*.92
		peg.rotation = Vector3(.12*sin(age*1.7+i),0.,s*.18+.10*sin(age*1.2+i*2.))
		thread(arms,i*ARM_LINKS,ARM_LINKS,from,from.lerp(top,.5)+Vector3(s*.25,-.42,.12),top,SIZE,.26)
	skipping()
	juggle(dt)

# How far around the rope is: 0 when it is under your feet.
func phase() -> float:
	return (clock-pass_at(0))/TURN[stage]*TAU if act == SKIP else 0.

func skipping() -> void:
	if show_ < .02 or act != SKIP and show_ < .10:
		for i in ROPE_LINKS:
			gone(rope,i)
		return
	var a := phase()
	var left := pegs[0].position+Vector3(0,.4,0)
	var right := pegs[1].position+Vector3(0,.4,0)
	var last := left
	for i in ROPE_LINKS:
		var u := (i+.5)/ROPE_LINKS
		# It comes down in front of you, goes under your feet, and up behind your back.
		var belly := pow(sin(PI*u),.62)*show_
		var middle := left.lerp(right,u)
		var low := Vector3(0.,-(middle.y-.07)*cos(a) if cos(a) > 0. else -2.15*cos(a),2.0*sin(a))
		var at := middle+low*belly+Vector3(0.,0.,(prey.z-middle.z)*belly*maxf(0.,cos(a)))
		var way := at-last if i > 0 else Vector3.RIGHT
		rope.set_instance_transform(i,Transform3D(along(way)*Basis.from_scale(Vector3(.80,.80,maxf(.8,way.length()/.27))),at))
		last = at

func juggle(dt: float) -> void:
	for club in showers:
		if club.left <= -.35:
			club.node.hide()
			continue
		club.left -= dt
		var node: Node3D = club.node
		var t: float = 1.-club.left/(TOSS[stage]-PATTER)
		node.show()
		if t < 1.:
			# Up from its hands, and down from high above.
			var up := smoothstep(0.,.30,t)
			node.position = (seat+Vector3(0.,2.4,.4)).lerp(club.to,smoothstep(.18,.55,t))+Vector3.UP*(6.4*up*(1.-smoothstep(.62,1.,t))+.50)
			node.rotation = Vector3(t*13.+club.turn,club.turn,0.).lerp(Vector3(TAU*2.,club.turn,0.),smoothstep(.80,1.,t))
			node.scale = Vector3.ONE*.92
		else:
			var gone_ := clampf(-club.left/.35,0.,1.)
			node.position = club.to+Vector3.UP*(.50+.5*sin(PI*gone_))
			node.scale = Vector3.ONE*.92*(1.-gone_*gone_)+Vector3.ONE*.001

# The air goes out of it. It sinks to the ground, and all that is left is a big cloth with two eyes, and then not even that.
func perish(t: float) -> void:
	fallen = t
	clear()
	var dt := 1./60.
	age += dt
	burst += dt
	var up := smoothstep(0.,.10,t)*(1.-smoothstep(.10,.30,t))
	var flat_ := smoothstep(.16,.66,t)
	var gone_ := smoothstep(.80,1.,t)
	seat = seat.lerp(HOME,.05)
	body.position = Vector3(seat.x,seat.y*(1.-.62*flat_)+.35*up,seat.z)
	body.rotation = Vector3(.08*sin(age*5.)*(1.-flat_),body.rotation.y*.96,.10*sin(age*6.3)*(1.-flat_))
	body.scale = Vector3(1.+.42*flat_+.05*up,1.-.80*flat_+.10*up,1.+.42*flat_+.05*up)*(1.-gone_)+Vector3.ONE*.001
	parts.Roof.position.y = .16+.7*up
	parts.Roof.rotation = Vector3(.12*sin(age*4.)*(1.-flat_),0.,.22*sin(age*3.1)*(1.-flat_))
	for i in 4:
		var leg: Node3D = parts[["LegFL","LegFR","LegBR","LegBL"][i]]
		leg.rotation = Vector3(0.,0.,(1. if i in [1,2] else -1.)*1.25*flat_)
	for i in 2:
		var s := -1. if i == 0 else 1.
		parts[["FlapL","FlapR"][i]].rotation = Vector3(0.,0.,s*(.9*up+.3*flat_))
		pegs[i].position = pegs[i].position.lerp(Vector3(s*2.3,.35,seat.z+1.),.08)
		pegs[i].rotation.z = lerpf(pegs[i].rotation.z,s*1.5,.06)
		pegs[i].scale = Vector3.ONE*SIZE*.92*(1.-gone_)+Vector3.ONE*.001
		var from := body.position+body.basis*Vector3(s*1.22,-.18,.18)*SIZE
		thread(arms,i*ARM_LINKS,ARM_LINKS,from,from.lerp(pegs[i].position,.5)+Vector3(0,-.2,0),pegs[i].position,SIZE*(1.-gone_)+.001,.26)
	for i in ROPE_LINKS:
		gone(rope,i)
	nerves.advance(dt,0.,1.-flat_)
	nerves.pain = .1
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	face.express(nerves,prey,0.)
	if burst > .9 and t < .78:
		burst = 0.
		burst_at = body.position+Vector3(rng.randf_range(-1.2,1.2),1.2*(1.-flat_),.8)
	sparkle()
