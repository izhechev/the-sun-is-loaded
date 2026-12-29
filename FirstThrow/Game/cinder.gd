extends "res://creature.gd"
# A coal that floats. It throws embers that follow you. Close to you they flare up and shoot at the place where you will be:
# turn around at that moment, or hit them with your sun and they fly back to where they came from.
const WIND := 1.0
const GAP := .72       # between two throws
const SPEED := 3.3
const LUNGE := 4.2     # once it has made up its mind
const NEAR := 2.5      # and that is this far from you
const PAUSE := 1.35
const REACH := .40
const WALL := 1.30     # it never aims deep into the wall, where you would turn around
const Forge := preload("res://forge.gd")
const EYES := [Color(1.,.80,.05),Color(.12,.86,1.),Color(.62,1.,.06)]
enum Act { FLOAT, WIND, THROW }
enum Ember { GONE, WAIT, HUNT, LUNGE, BACK }
var model: Node3D = preload("res://art/cinder.glb").instantiate()
var hair: Node3D
var fists: Array[Node3D] = []
var feet: Array[Node3D] = []
var embers: Array[Node3D] = []
var tails: Array[MeshInstance3D] = []
var flames: Array[ShaderMaterial] = []
var states: Array[Ember] = [Ember.GONE,Ember.GONE,Ember.GONE]
var speeds: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
var ages: Array[float] = [0.,0.,0.]
var drops: Array[MeshInstance3D] = []
var puffs: Array[MeshInstance3D] = []
var puff_age := 9.
var puff_at := Vector3.ZERO
var hides := {}
var act := Act.FLOAT
var prey := Vector3(0,2.,5.75)
var pace := Vector3.ZERO     # how fast you are walking, and where to
var many := 3
var thrown := 0
var delay := 2.
var heading := 0.
var roam := 0.
var swing: Array[float] = [9.,9.]         # how long ago each fist threw

func _init(copy := 0) -> void:
	number = copy
	nerves = Nerves.new(29+copy*20)
	cues = ["cinder_wind"]

func _ready() -> void:
	add_child(body)
	body.add_child(model)
	hair = model.find_child("Hair",true,false)
	hides = {"Skin":Decor.skin("cinder",{"rim_tone":Vector3(1.,.62,.40),"rim":.55,"cool":Vector3(1.5,.32,.02),"hot":Vector3(2.4,1.15,.16)}),
		"Hair":Decor.skin("cinder",{"rim_tone":Vector3(1.,.55,.15),"rim":.35,"inner":.42,"rough":.40,"puff":.45,"sway":.13,"cool":Vector3(1.1,.20,.01),"hot":Vector3(1.8,.70,.06)}),
		"Ember":Decor.skin("cinder",{"rim_tone":Vector3(1.,.70,.30),"rim":.50,"inner":.50,"cool":Vector3(1.5,.32,.02),"hot":Vector3(2.4,1.15,.16)})}
	Decor.dress(model,hides)
	for side in ["L","R"]:
		fists.append(model.find_child("Fist"+side,true,false))
		feet.append(model.find_child("Foot"+side,true,false))
		var socket: Node3D = model.find_child("Eye"+side,true,false)
		face.add_ball(socket,Vector3.ZERO,Vector3(.154,.150,.144))
		face.add_eye(socket,Vector3.ZERO,Vector3(.157,.153,.147),EYES[0],face.eyelid(),Color("8a4cc0"),Color("240c40"),Color(1.,.16,.01))
	face.add_mouth(model.find_child("CinderBody",true,false),preload("res://art/jaws_cinder.glb"),Vector2(0,-.165),.290,Vector3(.54,.50,.47),Vector3(0,0,.02),
		{"stand":.010,"gape":.52,"curve":.36,"rest":.80,"skin":Vector3(.110,.026,.24),"inner":Vector3(.55,.075,.004)})
	add_child(face)
	var ember: MeshInstance3D = model.find_child("Ember",true,false).find_children("*","MeshInstance3D",true,false)[0]
	ember.hide()
	for k in 3:
		var ball := Node3D.new()
		add_child(ball)
		var core := MeshInstance3D.new()
		core.mesh = ember.mesh
		core.material_override = hides["Ember"]
		core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ball.add_child(core)
		core.scale = Vector3.ONE*1.35
		var tail := Decor.flame(ball,Vector3(0,-.17,-.05),Vector2(.52,.86))
		tails.append(tail)
		flames.append(tail.material_override)
		ball.hide()
		embers.append(ball)
	drops = Shapes.make_glints(self,16)
	puffs = Shapes.make_glints(self,8)
	hide()

# It burns in the colour of its forge.
func wear(look: int) -> void:
	var turn: Basis = Forge.TURNS[look]
	for paint in hides.values():
		paint.set_shader_parameter("dye",turn)
	for paint in flames:
		paint.set_shader_parameter("hot",(turn*Vector3(2.2,1.45,.42)).max(Vector3.ZERO))
		paint.set_shader_parameter("cool",(turn*Vector3(1.45,.26,.03)).max(Vector3.ZERO))
	face.recolor(EYES[look])

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	home.y -= .56
	body.position = home
	body.rotation = Vector3.ZERO
	body.scale = Vector3.ONE*.01
	many = 3 if alone else 2
	heading = 0.
	roam = number*1.7
	delay = 1.8
	pace = Vector3.ZERO
	swing = [9.,9.]
	puff_age = 9.
	for item in drops+puffs:
		item.hide()

func cancel() -> void:
	act = Act.FLOAT
	clock = 0.
	for k in embers.size():
		vanish(k)

func vanish(k: int) -> void:
	states[k] = Ember.GONE
	embers[k].hide()

func loose() -> int:
	return embers.size()

func flying(k: int) -> bool:
	return states[k] in [Ember.HUNT,Ember.LUNGE]

func busy() -> bool:
	return act != Act.FLOAT

func eager() -> bool:
	return alive and act == Act.FLOAT and delay <= 0.

func radii() -> Vector3:
	return Vector3(.57,.56,.50)*size

func loose_at(k: int) -> Vector3:
	return embers[k].position

func loose_size(k: int) -> Vector3:
	return Vector3.ONE*.30 if flying(k) and ages[k] > .12 else Vector3.ZERO

# You have hit it with your sun: back to the sender.
func knock(k: int) -> void:
	states[k] = Ember.BACK
	ages[k] = 0.
	speeds[k] = embers[k].position

func crest() -> Vector3:
	return center()+Vector3.UP*1.32*size

func warning() -> float:
	return clock/WIND if act == Act.WIND else -1.

func instruction(_viewer: Vector3) -> String:
	if Ember.LUNGE in states:
		return "!Turn around!"
	if Ember.HUNT in states:
		return "Hit the ember with your sun"
	return "It throws embers" if act == Act.WIND else "Aim for the cinder"

func perish(t: float) -> void:
	for k in embers.size():
		vanish(k)
	body.rotation.z = -t*1.8
	body.position.y -= .02*t
	body.scale = Vector3.ONE*maxf(.001,1.-smoothstep(.0,.62,t))*size
	for j in drops.size():
		var glint := drops[j]
		glint.visible = t < 1.
		glint.position = body.position+Vector3(cos(j*2.4),sin(j*2.4),sin(j*1.8))*t*1.7+Vector3.UP*(t-t*t*1.4)
		glint.scale = Vector3.ONE*maxf(.001,.12*sin(t*PI))
	for item in puffs:
		item.hide()

func linger(dt: float, viewer: Vector3) -> void:
	if act != Act.FLOAT:
		cancel()
	prey = viewer
	hover(dt)
	pose(dt)

func go(next: Act) -> void:
	act = next
	clock = 0.

func hover(dt: float) -> void:
	roam += dt*nerves.ease_to("roam",0. if act == Act.WIND else 1.,.35,dt)
	body.position = home+Vector3((.46 if alone else .18*size)*sin(roam*.62),.09*sin(roam*1.3),0.)+Vector3.DOWN*2.2*size*(1.-smoothstep(0.,1.0,age))

func advance(dt: float, viewer: Vector3, height: float, turn: bool) -> void:
	# Your speed over the last quarter of a second tells it where you will be.
	var step := (viewer-prey)*rush/maxf(dt,.0001)
	step.y = 0.
	pace = pace.lerp(step.limit_length(4.),1.-exp(-dt*9.))
	prey = viewer
	clock += dt
	hover(dt)
	match act:
		Act.FLOAT:
			delay = maxf(0.,delay-dt)
			if delay <= 0. and turn:
				go(Act.WIND)
				thrown = 0
				for k in many:
					states[k] = Ember.WAIT
				marked.emit()
				made.emit("cinder_wind")
		Act.WIND:
			if clock >= WIND:
				go(Act.THROW)
				fired.emit()
		Act.THROW:
			if thrown < many and clock >= thrown*GAP:
				toss(thrown)
				thrown += 1
			if thrown == many and not states.any(func(s: Ember) -> bool: return s != Ember.GONE):
				go(Act.FLOAT)
				delay = PAUSE
	for k in many:
		fly(k,dt,height)
	pose(dt)

# Where an ember waits until it is thrown.
func over(k: int) -> Vector3:
	var a := age*1.6+k*TAU/many
	return body.position+Vector3(cos(a)*.50,1.10+.08*sin(a*1.3),sin(a)*.24+.10)*size

func toss(k: int) -> void:
	states[k] = Ember.HUNT
	ages[k] = 0.
	speeds[k] = Vector3((2.4 if k%2 else -2.4)*size,2.3,1.2)
	swing[k%2] = 0.
	made.emit("cinder_lob")

func fly(k: int, dt: float, height: float) -> void:
	var ball := embers[k]
	var chest := prey-Vector3.UP*.56
	ages[k] += dt
	match states[k]:
		Ember.GONE:
			return
		Ember.WAIT:
			# They grow over its head.
			var rise := smoothstep(.10+.18*k,.52+.18*k,clock) if act == Act.WIND else 1.
			ball.visible = rise > 0.
			ball.position = over(k)
			ball.scale = Vector3.ONE*maxf(.001,rise)*size
		Ember.HUNT:
			ball.scale = Vector3.ONE*lerpf(size,1.,minf(1.,ages[k]*2.))
			var way := (chest-ball.position).normalized()
			speeds[k] = speeds[k].lerp(way*SPEED,1.-exp(-dt*3.4))
			ball.position += speeds[k]*dt
			if Vector2(chest.x-ball.position.x,chest.z-ball.position.z).length() < NEAR:
				# Now it flares up and goes for the place where you will be. From here on it flies straight.
				states[k] = Ember.LUNGE
				ages[k] = 0.
				var spot := chest+pace*(NEAR/LUNGE)
				spot.x = clampf(spot.x,-WALL,WALL)
				speeds[k] = (spot-ball.position).normalized()*LUNGE
				made.emit("cinder_flare")
		Ember.LUNGE:
			var before := ball.position
			ball.position += speeds[k]*dt
			var me := Vector2(prey.x,prey.z)
			var near := Geometry2D.get_closest_point_to_segment(me,Vector2(before.x,before.z),Vector2(ball.position.x,ball.position.z))
			var hit := near.distance_to(me) < REACH and height < ball.position.y-.1
			if hit or ages[k] > (NEAR+.75)/LUNGE:
				burst(k,"cinder_burst" if hit else "fizzle")
				if hit:
					# One is enough. The others go out.
					thrown = many
					for other in many:
						vanish(other)
				resolved.emit(hit)
		Ember.BACK:
			var t := minf(1.,ages[k]/.34)
			ball.position = speeds[k].lerp(center(),t*t)+Vector3.UP*.5*sin(PI*t)
			if t >= 1.:
				burst(k,"cinder_burst")
				backfired.emit()
	var angry := 1. if states[k] == Ember.LUNGE else (.6 if states[k] == Ember.BACK else 0.)
	tails[k].scale = Vector3(.52+.20*angry,.86+.42*angry+.06*sin(ages[k]*17.+k),1.)

# A handful of sparks where it ended.
func burst(k: int, sound: String) -> void:
	# In front of your eyes, not in them.
	puff_at = embers[k].position
	puff_at.z = minf(puff_at.z,prey.z-1.3)
	puff_age = 0.
	made.emit(sound)
	vanish(k)

# Everything you see besides where it is.
func pose(dt: float) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	puff_age += dt*2.4
	for j in puffs.size():
		var glint := puffs[j]
		glint.visible = puff_age < 1.
		glint.position = puff_at+Vector3(cos(j*2.4),sin(j*2.4),.4)*puff_age*.75
		glint.scale = Vector3.ONE*maxf(.001,.11*sin(minf(1.,puff_age)*PI))
	var to := prey-body.position
	heading = lerp_angle(heading,clampf(atan2(to.x,maxf(.3,to.z)),-.75,.75),1.-exp(-dt*3.))
	var wind := clampf(clock/WIND,0.,1.) if act == Act.WIND else 0.
	var throwing: bool = swing[0] < .35 or swing[1] < .35
	nerves.advance(dt,maxf(wind,.45 if act == Act.THROW else 0.),1. if throwing else 0.)
	var lift := nerves.ease_to("lift",1. if act == Act.WIND or act == Act.THROW and thrown < many else 0.,.20,dt)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.10,hurt),.10 if hurt > 0. else .32,dt)
	body.rotation = Vector3(.06-.20*lift-.28*flinch,heading+.05*sin(age*.45),nerves.cock*.8)
	body.scale = Vector3.ONE*maxf(.001,smoothstep(0.,.14,age))*size
	hair.rotation = Vector3(-.10-.10*sin(age*1.1),0.,.10*sin(age*1.45)-nerves.cock*.6)
	hair.scale = Vector3(1.+.05*sin(age*2.7),1.+.09*sin(age*3.4)+.34*lift+.20*flinch,1.+.05*sin(age*2.7+1.))
	for i in 2:
		var side := 1. if i else -1.
		swing[i] += dt
		var fling := nerves.ease_to("fling%d" % i,sin(PI*clampf(swing[i]/.34,0.,1.)),.05,dt)
		var rest := Vector3(side*.70,-.14+.05*sin(age*1.6+i*2.),.22+.03*sin(age*1.1+i))
		var high := Vector3(side*.52,.70+.04*sin(age*3.+i),.14)
		var out := Vector3(side*.30,.10,.86)
		fists[i].position = rest.lerp(high,lift).lerp(out,fling)
		fists[i].rotation = Vector3(.15*sin(age*1.2+i)-1.1*lift+1.6*fling,-side*.25,side*(.12*sin(age*.9+i)-.35*lift))
		feet[i].position = Vector3(side*.24,-.57+.035*sin(age*1.9+i*1.6)-.05*lift,.08+.02*sin(age*1.3+i))
		feet[i].rotation = Vector3(.30+.12*sin(age*1.5+i*1.2),side*.12,0.)
	hides["Skin"].set_shader_parameter("glow",.70+.12*sin(age*2.1)+.9*lift)
	hides["Hair"].set_shader_parameter("glow",.50+.06*sin(age*3.)+.40*lift)
	for name in ["Skin","Hair"]:
		hides[name].set_shader_parameter("hit",flare())
	face.express(nerves,prey,flare()*.45)
