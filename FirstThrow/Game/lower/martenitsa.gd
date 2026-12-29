extends "res://guest.gd"
# Pizho and Penda, two dolls of white and red wool. They hold a thread between them, one of them up in the air and the other one down on the floor,
# and let it fly at you. On the high side you walk under it, on the low side you can jump over it, and in the middle it cuts you in two.
const THROWS := 3
const GAP := 1.55
const PACE := 3.7
const OUT := 1.5
const LOW := .06
const HIGH := 3.5
const EDGE := 1.9
const LINKS := 34
var thread_: Array[MultiMesh] = []
var lines: Array[Dictionary] = []
var dolls: Array[Node3D] = []
var jaws: Array[Node3D] = []
var sent := 0
var up := 1.                 # the side on which the next thread is high
var apart := 0.
var height_ := [0.,0.]

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(108+copy*20)
	bulk = .98
	seat = 1.28
	girth = Vector3(.98,.74,.44)
	rise = -.08
	tall = 1.0
	wind = 1.25
	cooling = 1.0

func _ready() -> void:
	build("lower/martenitsa","martenitsa",["Pizho","Penda","PizhoJaw","PendaJaw"],[["EyeL",.088,"ff3a4a","ffd8d8","8a0a2a"],["EyeR",.088,"ff3a4a","ffd8d8","8a0a2a"],
		["EyeL2",.088,"ff3a4a","ffd8d8","8a0a2a"],["EyeR2",.088,"ff3a4a","ffd8d8","8a0a2a"]],{"rim_tone":Vector3(1.,.85,.88),"rough":.75,"puff":.35})
	dolls = [parts.Pizho,parts.Penda]
	jaws = [parts.PizhoJaw,parts.PendaJaw]
	for i in THROWS+1:
		thread_.append(string("Twist",LINKS))
	for i in THROWS:
		lines.append({"z":0.,"side":1.,"live":false,"spent":true})
	model.find_child("Pompom",true,false).hide()

func title() -> String:
	return "Dolls"

func runner() -> String:
	return "Thread"

func clear() -> void:
	for line in lines:
		line.live = false
		line.spent = true

func settle() -> void:
	apart = 0.

func begin(viewer: Vector3) -> void:
	sent = 0
	up = -signf(viewer.x) if absf(viewer.x) > .05 else (1. if nerves.rng.randf() < .5 else -1.)
	made.emit("mart_jingle")

func attack(dt: float, viewer: Vector3, height: float) -> void:
	if sent < THROWS and clock >= sent*GAP:
		var line := lines[sent]
		line.z = OUT
		line.side = up
		line.live = true
		line.spent = false
		sent += 1
		made.emit("mart_throw")
		# The next one is high on the other side, most of the time.
		up = -up if nerves.rng.randf() < .8 else up
	for line in lines:
		if not line.live:
			continue
		line.z += PACE*dt
		if not line.spent and line.z >= viewer.z:
			line.spent = true
			var h := over(viewer.x,line.side)
			if h < 2.14+height and height < h+.10:
				if not struck:
					made.emit("mart_cut")
				if not hit():
					return
		if line.z > viewer.z+2.:
			line.live = false
	if sent == THROWS and not lines.any(func(line: Dictionary) -> bool: return line.live):
		finish()

# How high the thread is at x.
func over(x: float, side: float) -> float:
	return lerpf(LOW,HIGH,(x*side+EDGE)/(2.*EDGE))

func coming() -> Dictionary:
	for line in lines:
		if line.live and not line.spent:
			return line
	return {}

func advice(viewer: Vector3) -> String:
	var line := coming()
	var side: float = line.side if not line.is_empty() else up
	if act == Act.WARN or line.is_empty():
		return "Go to the side where the thread is high"
	var h := over(viewer.x,side)
	return "Walk under it" if h > 2.14 else "!To the %s, there it is high!" % ("right" if side > 0. else "left")

func bite() -> float:
	return .8 if act == Act.STRIKE and fposmod(clock,GAP) < .25 else 0.

func center() -> Vector3:
	# When they are apart you can hit the one that is down on the floor.
	return super() if apart < .5 else dolls[0 if up > 0. else 1].global_position

func radii() -> Vector3:
	return super() if apart < .5 else Vector3(.46,.72,.42)*size*bulk

func gesture(dt: float, hot: float) -> void:
	apart = nerves.ease_to("apart",1. if busy() else 0.,.13,dt)
	var dance := sin(age*2.1+number)
	body.position = Vector3(home.x,(seat*bulk+.05*sin(age*1.05))*size,home.z)
	body.scale = Vector3.ONE*maxf(.001,born)*size*bulk
	body.rotation = Vector3(-.12*flinch,heading*.6*(1.-apart),.02*dance)
	var k := maxf(.001,born)*size*bulk
	# While the thread is in the air they already change places for the next one.
	var pull := 1.-smoothstep(0.,.3,fposmod(clock,GAP)) if act == Act.STRIKE and sent > 0 else 0.
	for i in 2:
		var s := -1. if i == 0 else 1.
		var rest := Vector3(s*.52,.06*sin(age*2.1+i*PI),0.)
		height_[i] = nerves.ease_to("high%d" % i,1. if s*up > 0. else 0.,.12,dt)
		var goal := Vector3(s*2.15,lerpf(.86*size,3.15,height_[i]),OUT-.15)
		var local := (goal-body.position)/k
		var doll := dolls[i]
		doll.position = rest.lerp(local,apart)
		doll.rotation = Vector3(.10*sin(age*1.7+i)+.55*pull,(-s*.35)*apart+.25*sin(age*1.1+i*2.)*(1.-apart),.12*dance*s+s*.25*apart)
		jaws[i].rotation.x = .04+.60*nerves.jaw+.04*sin(age*1.5+i)
	for i in thread_.size():
		draw_(i)

# The threads that fly, and the one they hold between them.
func draw_(i: int) -> void:
	var many := thread_[i]
	var shown := false
	var a := Vector3.ZERO
	var b := Vector3.ZERO
	if i < THROWS:
		var line := lines[i]
		shown = line.live and visible
		if shown:
			a = Vector3(-EDGE-.5,over(-EDGE-.5,line.side),line.z)
			b = Vector3(EDGE+.5,over(EDGE+.5,line.side),line.z)
	else:
		shown = visible and fallen == 0. and born > .3
		a = dolls[0].to_global(Vector3(.48,.12,.13))
		b = dolls[1].to_global(Vector3(-.48,.12,.13))
	var way := b-a
	for k in LINKS:
		if not shown or way.length() < .02:
			many.set_instance_transform(k,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))
			continue
		var t := (k+.5)/LINKS
		var sag := Vector3.DOWN*4.*t*(1.-t)*(.10 if i < THROWS else .22*size)
		var fat := (1.25 if i < THROWS else .55*size)
		var z := way.normalized()
		var x := z.cross(Vector3.UP).normalized()
		many.set_instance_transform(k,Transform3D(Basis(x*fat,z.cross(x)*fat,z*way.length()/LINKS/.24).rotated(z,age*3.),a+way*t+sag))

func fade(_t: float) -> void:
	for i in thread_.size():
		draw_(i)
