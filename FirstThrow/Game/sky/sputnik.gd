extends "res://guest.gd"
# Sputnik. It flies once around you, and wherever it goes "beep" it leaves a mine in the air. They stand in a ring around you, with one gap:
# out through there before all of them go off.
const MINES := 8
const ROUND := 1.15          # how far away from you they are
const LAP := 1.15            # how long it takes to lay them
const FUSE := 1.30           # and how long they then wait
const BLAST := 1.22          # so far away from one of them you have to be
const OPEN := 1.75           # how wide the gap is, in radians
const FREE := 1.80           # so far you have to go
const HIGH := 1.52
var mines: Array[Node3D] = []
var flashes: Array[MeshInstance3D] = []
var burst := ShaderMaterial.new()
var middle := Vector3.ZERO
var gap := 0.                # where it is: 0 is behind you, PI in front of you
var laid := 0
var blown := false
var ticks := 0
var legs: Array[Node3D] = []

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(130+copy*20)
	cues = ["sputnik_lap","sputnik_tick"]
	bulk = 1.0
	seat = 1.12
	girth = Vector3(.60,.60,.58)
	rise = .02
	tall = 1.12
	wind = .85
	cooling = 1.1

func _ready() -> void:
	build("sky/sputnik","sputnik",["Body","Jaw"],[["EyeL",.140,"ff6a4a","a4b2ff","2a2a7a"],["EyeR",.140,"ff6a4a","a4b2ff","2a2a7a"]],{"rim_tone":Vector3(.85,.92,1.),"rough":.18})
	var leg: Node3D = model.find_child("Leg",true,false)
	var mine: Node3D = model.find_child("Bomb",true,false)
	for i in 4:
		var it: Node3D = leg.duplicate()
		model.add_child(it)
		var a := PI*.25+i*PI*.5
		it.position = Vector3(sin(a)*.30,-.22+.10*cos(a),-.34)
		it.rotation = Vector3(.95+.30*cos(a),0.,sin(a)*.42)
		legs.append(it)
	leg.hide()
	burst.shader = preload("res://rays.gdshader")
	burst.set_shader_parameter("hue",Vector3(1.,.42,.08))
	var card := QuadMesh.new()
	card.size = Vector2.ONE*2.
	for i in MINES:
		var it: Node3D = mine.duplicate()
		add_child(it)
		mines.append(it)
		var flash := MeshInstance3D.new()
		flash.mesh = card
		flash.material_override = burst
		flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(flash)
		flashes.append(flash)
	mine.hide()
	clear()

func title() -> String:
	return "Sputnik"

func common() -> bool:
	return false

func clear() -> void:
	for it in mines:
		it.hide()
	for it in flashes:
		it.hide()

func begin(_viewer: Vector3) -> void:
	made.emit("sputnik_beep")

func strike_at(viewer: Vector3) -> void:
	middle = Vector3(viewer.x,0.,viewer.z)
	laid = 0
	ticks = 0
	blown = false
	# The gap is where you have room to run.
	var free := []
	for a in [0.,PI,PI*.5,-PI*.5]:
		var goal := middle+Vector3(sin(a),0.,cos(a))*FREE
		if absf(goal.x) <= SIDE and goal.z >= 4.6 and goal.z <= 9.35:
			free.append(a)
	gap = free[nerves.rng.randi_range(0,free.size()-1)] if free else (PI if viewer.z > 7. else 0.)
	made.emit("sputnik_lap")

# Where mine number i hangs.
func at(i: int) -> Vector3:
	var a := gap+OPEN*.5+(TAU-OPEN)*i/(MINES-1.)
	return middle+Vector3(sin(a),0.,cos(a))*ROUND

func due(i: int) -> float:
	return LAP*(i+.5)/MINES

func attack(_dt: float, viewer: Vector3, _height: float) -> void:
	if laid < MINES and clock >= due(laid):
		laid += 1
		made.emit("sputnik_mine")
	if clock > LAP and ticks < 4 and clock >= LAP+ticks*FUSE*.25:
		ticks += 1
		made.emit("sputnik_tick")
	if not blown and clock >= LAP+FUSE:
		blown = true
		made.emit("sputnik_boom")
		for i in MINES:
			if Vector2(viewer.x-at(i).x,viewer.z-at(i).z).length() < BLAST:
				if not hit():
					return
				break
	if clock >= LAP+FUSE+.45:
		finish()

func safe(viewer: Vector3) -> bool:
	for i in MINES:
		if Vector2(viewer.x-at(i).x,viewer.z-at(i).z).length() < BLAST+.03:
			return false
	return true

func warning() -> float:
	return clampf(clock/(LAP+FUSE),0.,1.) if act == Act.STRIKE and not blown else super()

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "It will put mines around you, with one gap"
	if blown:
		return ""
	if safe(viewer):
		return "Stay here"
	return "!Out through the gap, %s!" % {0:"backward",2:"forward",1:"to the right",3:"to the left"}[posmod(roundi(gap/(PI*.5)),4)]

func bite() -> float:
	return .9 if act == Act.STRIKE and not blown else 0.

func gesture(dt: float, hot: float) -> void:
	var bob := sin(age*1.5+number)
	var rest := Vector3(home.x,(seat*bulk+.05*bob+.12*hot*float(act == Act.WARN))*size,home.z)
	var out := nerves.ease_to("out",1. if act == Act.STRIKE and clock < LAP else 0.,.16,dt)
	var goal := rest
	var look := heading
	var roll := 0.
	if act == Act.STRIKE:
		var a := gap+OPEN*.5+(TAU-OPEN)*clampf(clock/LAP,0.,1.)
		goal = middle+Vector3(sin(a),0.,cos(a))*(ROUND+.62)+Vector3.UP*1.95
		look = lerp_angle(heading,a+PI*.5,out)
		roll = -.35*out
	body.position = rest.lerp(goal,out)
	body.rotation = Vector3(-.16*flinch+.10*out,look,.06*bob+roll+nerves.cock*.6)
	body.scale = Vector3.ONE*(1.+.03*sin(age*27.)*hot*float(act == Act.WARN))*maxf(.001,born)*size*bulk
	parts.Jaw.rotation.x = .04+.60*nerves.jaw+.03*sin(age*1.5)
	for i in legs.size():
		legs[i].rotation.y = .06*sin(age*2.3+i*1.4)
	for i in MINES:
		var it := mines[i]
		var t := clock-due(i)
		it.visible = visible and act == Act.STRIKE and i < laid and not blown and fallen == 0.
		if it.visible:
			var hurry := smoothstep(LAP,LAP+FUSE,clock)
			it.position = at(i)+Vector3.UP*(lerpf(1.95,HIGH,smoothstep(0.,.25,t))+.03*sin(age*3.+i))
			it.rotation = Vector3(age*.9+i,age*1.3,0.)
			it.scale = Vector3.ONE*(.62+.40*smoothstep(0.,.18,t)+.16*hurry*maxf(0.,sin(clock*lerpf(12.,40.,hurry))))
		var boom := flashes[i]
		var s := clock-LAP-FUSE
		boom.visible = visible and act == Act.STRIKE and blown and s < .30
		if boom.visible:
			boom.position = at(i)+Vector3.UP*HIGH
			boom.scale = Vector3.ONE*lerpf(.35,1.5,1.-pow(1.-s/.30,3.))
			burst.set_shader_parameter("power",1.15*(1.-smoothstep(.06,.30,s)))

func fade(_t: float) -> void:
	clear()
