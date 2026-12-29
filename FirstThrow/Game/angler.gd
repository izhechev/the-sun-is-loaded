extends "res://creature.gd"
# An anglerfish. It puts out the light, and all that is left are its eyes and its lantern. The lantern sways, blinks twice, and then the fish is there:
# step aside when it blinks. Or hit the lantern, and it is light again.
const DIM := .75
const LURK := 1.65
const STILL := .46       # it has blinked, and knows where it is going
const LUNGE := .34
const BACK := 1.0
const STUN := 1.9
const REACH := .64
const PAUSE := 1.45
const BULK := 1.06
enum Act { SWIM, DIM, LURK, LUNGE, BACK, STUN }
var model: Node3D = preload("res://art/angler.glb").instantiate()
var fish: Node3D
var jaw: Node3D
var tail: Node3D
var rod: Node3D
var fins: Array[Node3D] = []
var lamp: Node3D
var bulb := ShaderMaterial.new()
var shine := OmniLight3D.new()
var aura := MeshInstance3D.new()
var line := MeshInstance3D.new()     # the rod
var bow := ShaderMaterial.new()
var glimmer := ShaderMaterial.new()
var hide_: ShaderMaterial
var drops: Array[MeshInstance3D] = []
var act := Act.SWIM
var prey := Vector3(0,2.,5.75)
var pace := Vector3.ZERO
var target := Vector3.ZERO
var from := Vector3.ZERO
var delay := 2.2
var night := 0.
var heading := 0.
var hang := Vector3.ZERO     # where the lantern is
var burst := 9.

func _init(copy := 0) -> void:
	number = copy
	nerves = Nerves.new(47+copy*20)
	cues = ["angler_dim"]

func _ready() -> void:
	add_child(body)
	body.add_child(model)
	fish = model.find_child("Fish",true,false)
	jaw = model.find_child("Jaw",true,false)
	tail = model.find_child("Tail",true,false)
	rod = model.find_child("Rod",true,false)
	lamp = model.find_child("Lamp",true,false)
	hide_ = Decor.skin("angler",{"rim_tone":Vector3(.60,.80,1.),"cool":Vector3(.20,1.,.85),"hot":Vector3(.8,2.,1.8)})
	Decor.dress(model,{"Skin":hide_})
	for name in ["L","R"]:
		fins.append(model.find_child("Fin"+name,true,false))
		var socket: Node3D = model.find_child("Eye"+name,true,false)
		face.add_ball(socket,Vector3.ZERO,Vector3(.140,.134,.120))
		face.add_eye(socket,Vector3.ZERO,Vector3(.142,.136,.122),Color("c4ff3a"),face.eyelid(),Color("3a2aa8"),Color("0a0628"),Color("ffd21a"))
	lamp.reparent(self,false)
	bulb.shader = preload("res://ember.gdshader")
	for part: MeshInstance3D in lamp.find_children("*","MeshInstance3D",true,false):
		part.material_override = bulb
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var card := QuadMesh.new()
	card.size = Vector2.ONE*1.7
	aura.mesh = card
	glimmer.shader = preload("res://lantern.gdshader")
	aura.material_override = glimmer
	aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp.add_child(aura)
	aura.position.y = -.2
	shine.light_color = Color("ffd070")
	shine.omni_range = 3.4
	shine.position.y = -.2
	lamp.add_child(shine)
	var stick := CylinderMesh.new()
	stick.top_radius = .05
	stick.bottom_radius = .05
	stick.height = 1.
	stick.radial_segments = 12
	stick.rings = 18
	line.mesh = stick
	bow.shader = preload("res://rod.gdshader")
	line.material_override = bow
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	line.custom_aabb = AABB(Vector3(-9,-2,-9),Vector3(18,9,24))
	add_child(line)
	add_child(face)
	drops = Shapes.make_glints(self,16)
	hide()

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	home.y -= .46
	delay = 2.0
	pace = Vector3.ZERO
	heading = 0.
	night = 0.
	burst = 9.
	body.position = home
	body.rotation = Vector3.ZERO
	hang = home+Vector3(0,.9,.8)
	for item in drops:
		item.hide()

func cancel() -> void:
	act = Act.SWIM
	clock = 0.

func leave() -> void:
	super()
	night = 0.

func busy() -> bool:
	return act in [Act.DIM,Act.LURK,Act.LUNGE]

func eager() -> bool:
	return alive and act == Act.SWIM and delay <= 0.

# How dark it has made the room, from 0 to 1.
func gloom() -> float:
	return night if visible else 0.

func center() -> Vector3:
	return body.position+Vector3(0.,-.02,.05)*size*BULK

func radii() -> Vector3:
	return Vector3(.70,.62,.66)*size*BULK

func crest() -> Vector3:
	return hang+Vector3.UP*.45

func warning() -> float:
	return clampf((clock-LURK+STILL)/STILL,0.,1.) if act == Act.LURK and clock > LURK-STILL else -1.

func loose() -> int:
	return 1

func loose_at(_k: int) -> Vector3:
	return hang-Vector3(0,.2,0)*size*BULK

func loose_size(_k: int) -> Vector3:
	return Vector3.ONE*.38*maxf(.8,size) if act in [Act.DIM,Act.LURK] and clock > .15 else Vector3.ZERO

func parry() -> String:
	return "Lights on!"

func knock(_k: int) -> void:
	go(Act.STUN)
	burst = 0.
	made.emit("angler_ow")
	resolved.emit(false)

func instruction(_viewer: Vector3) -> String:
	match act:
		Act.DIM:
			return "It puts out the light   ·   Watch its lantern"
		Act.LURK:
			return "!Step aside!" if clock > LURK-STILL else "Hit the lantern, or step aside when it blinks"
		Act.LUNGE:
			return "!Step aside!"
		Act.STUN:
			return "It sees stars   ·   Keep throwing"
	return "Aim for the anglerfish"

func go(next: Act) -> void:
	act = next
	clock = 0.

func ahead(viewer: Vector3, seconds: float) -> Vector3:
	var goal := viewer+pace*(seconds+.05)
	return Vector3(clampf(goal.x,-1.55,1.55),1.36,viewer.z)

func swim() -> Vector3:
	return home+Vector3(.22*sin(age*.8+number*2.),.12*sin(age*1.3+number),.08*sin(age*.6))*size

func advance(dt: float, viewer: Vector3, _height: float, turn: bool) -> void:
	var step := (viewer-prey)*rush/maxf(dt,.0001)
	step.y = 0.
	pace = pace.lerp(step.limit_length(4.),1.-exp(-dt*8.))
	prey = viewer
	clock += dt
	match act:
		Act.SWIM:
			delay = maxf(0.,delay-dt)
			body.position = body.position.lerp(swim(),1.-exp(-dt*4.))
			if delay <= 0. and turn and age > 1.2:
				go(Act.DIM)
				marked.emit()
				made.emit("angler_dim")
		Act.DIM:
			body.position = body.position.lerp(swim(),1.-exp(-dt*4.))
			if clock >= DIM:
				go(Act.LURK)
				target = ahead(viewer,.5)
		Act.LURK:
			# In the dark it moves to where you are not looking for it.
			var there := swim()+Vector3(.85*sin(clock*2.3+number*2.)*(1. if alone else .45),.10,.35)
			body.position = body.position.lerp(there,1.-exp(-dt*3.))
			if clock < LURK-STILL:
				target = target.lerp(ahead(viewer,LURK-clock+LUNGE),1.-exp(-dt*11.))
			elif clock-dt < LURK-STILL:
				made.emit("angler_blink")
				marked.emit()
			if clock >= LURK:
				go(Act.LUNGE)
				from = body.position
				fired.emit()
				made.emit("angler_lunge")
		Act.LUNGE:
			var u := minf(1.,clock/LUNGE)
			body.position = from.lerp(target+Vector3(0,0,-.55),u*u*(3.-2.*u))
			if clock >= LUNGE:
				var hit := absf(viewer.x-target.x) < REACH
				shoves = true
				go(Act.BACK)
				from = body.position
				made.emit("angler_snap")
				resolved.emit(hit)
		Act.BACK:
			var u := minf(1.,maxf(0.,clock-.22)/(BACK-.22))
			body.position = from.lerp(swim(),u*u*(3.-2.*u))
			if clock >= BACK:
				go(Act.SWIM)
				delay = PAUSE
		Act.STUN:
			body.position = body.position.lerp(home+Vector3(0,-.25,.1),1.-exp(-dt*3.))
			if clock >= STUN:
				go(Act.SWIM)
				delay = PAUSE
	pose(dt)

func linger(dt: float, viewer: Vector3) -> void:
	if act != Act.SWIM:
		cancel()
	prey = viewer
	body.position = body.position.lerp(swim(),1.-exp(-dt*4.))
	pose(dt)

func pose(dt: float) -> void:
	age += dt
	hurt = maxf(0.,hurt-dt)
	burst += dt
	var dark := act in [Act.DIM,Act.LURK] or act == Act.LUNGE
	night = nerves.ease_to("night",1. if dark else 0.,.34 if dark else .22,dt)
	var bite := 1. if act == Act.LUNGE else (.30 if act == Act.LURK else 0.)
	nerves.advance(dt,1. if act == Act.LURK else (.4 if act == Act.DIM else 0.),bite)
	if act == Act.STUN:
		nerves.pain = .1
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.10,hurt),.10 if hurt > 0. else .32,dt)
	var to := prey-body.position
	heading = lerp_angle(heading,clampf(atan2(to.x,maxf(.25,to.z)),-.9,.9),1.-exp(-dt*5.))
	var born := smoothstep(0.,.5,age)
	var dash := 1. if act == Act.LUNGE else 0.
	var roll := nerves.ease_to("roll",2.6 if act == Act.STUN and clock < STUN-.35 else 0.,.22,dt)
	body.scale = Vector3(1.-.08*dash,1.-.06*dash,1.+.14*dash)*maxf(.001,born)*size*BULK
	body.rotation = Vector3(-.16*flinch+.04*sin(age*1.1),heading,nerves.cock*.4+roll)
	var beat := age*(5.+9.*dash+3.*float(act == Act.BACK))
	fish.rotation.y = .07*sin(beat)
	tail.rotation.y = .45*sin(beat-.9)
	for i in 2:
		var s := -1. if i == 0 else 1.
		fins[i].rotation = Vector3(.25*sin(age*3.1+i),s*(.20+.28*sin(age*3.1)),s*.12)
	jaw.rotation.x = .06+.80*nerves.jaw+.04*sin(age*1.4)+.30*float(act == Act.STUN)
	hide_.set_shader_parameter("hit",flare())
	face.express(nerves,prey,flare()*.45)
	dangle(dt,born)
	for j in drops.size():
		var glint := drops[j]
		var t := burst/.8
		glint.visible = t < 1.
		if glint.visible:
			glint.position = hang+Vector3(cos(j*2.4),sin(j*2.4),sin(j*1.8))*sqrt(t)*1.1
			glint.scale = Vector3.ONE*maxf(.001,.11*sin(PI*t))
			glint.rotation.z = j+t*4.

# The lantern hangs from a rod that bends after it.
func dangle(dt: float, born: float) -> void:
	var root := rod.global_position
	var front := body.basis.orthonormalized()
	var goal := root+front*Vector3(.05*sin(age*1.3),.62,.72)*size*BULK
	if act == Act.LURK:
		# It holds it out to one side and to the other, and looks at you beside it.
		goal = root+front*Vector3(.62*sin(clock*3.1+number),.50,.95)*size*BULK
	elif act == Act.LUNGE:
		goal = root+front*Vector3(0,.80,-.30)*size*BULK
	elif act == Act.STUN:
		goal = body.position+Vector3(.25*sin(age*5.),-.55,.55)*size
	hang = hang.lerp(goal,1.-exp(-dt*7.)) if dt > 0. else goal
	lamp.position = hang
	lamp.scale = Vector3.ONE*maxf(.001,born)*size*BULK
	lamp.rotation.z = clampf((hang.x-goal.x)*1.2,-.6,.6)
	# Twice it goes out for a moment.
	var on := 1.
	if act == Act.LURK and clock > LURK-STILL:
		on = .12 if fposmod(clock-LURK+STILL,.22) < .10 else 1.35
	elif act == Act.STUN:
		on = .10+.25*float(fposmod(age,.3) < .06)
	bulb.set_shader_parameter("power",1.35*on)
	bulb.set_shader_parameter("tint",Vector3(1.,.74,.34) if on < 1.2 else Vector3(1.,.36,.20))
	aura.scale = Vector3.ONE*(1.+.05*sin(age*3.)+.75*night)
	glimmer.set_shader_parameter("power",on*(.55+.65*night))
	glimmer.set_shader_parameter("tint",Vector3(1.,.62,.20) if on < 1.2 else Vector3(1.,.30,.14))
	shine.light_energy = 1.6*on
	lamp.visible = alive
	var bend := root+front*Vector3(0,.55,.10)*size*BULK
	line.visible = alive
	for point in [["root",root],["bend",bend],["tip",hang],["thick",maxf(.001,born)*size]]:
		bow.set_shader_parameter(point[0],point[1])

func perish(t: float) -> void:
	night = lerpf(night,0.,.2)
	lamp.visible = t < .4
	lamp.position.y -= .02
	line.hide()
	body.rotation.z = t*2.1
	body.scale = Vector3(1.+.3*sin(PI*minf(1.,t*3.)),1.,1.)*maxf(.001,1.-smoothstep(.0,.62,t))*size*BULK
	for j in drops.size():
		var glint := drops[j]
		glint.visible = t < 1.
		glint.position = body.position+Vector3(cos(j*2.4),sin(j*2.4),sin(j*1.8))*t*1.7-Vector3.UP*t*t
		glint.scale = Vector3.ONE*maxf(.001,.12*sin(t*PI))
