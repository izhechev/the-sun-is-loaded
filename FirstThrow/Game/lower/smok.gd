extends "res://guest.gd"
# A smok, a snake that has grown old enough for a crown. It comes through the room sideways, in high arches, like a sea serpent.
# Where its body touches the floor it crushes you, but under an arch there is room for you. Two waves, and the second one is shifted.
const WIDE := 1.46           # from one foot of an arch to the next
const HIGH := 2.95
const CLEAR := .42           # so far from the middle of an arch you are safe
const PACE := 2.8
const GAP := 1.15
const OUT := 1.1
const WAVES := 2
const LINKS := 132
const CURVE := 48
var rows: Array[MultiMesh] = []
var waves: Array[Dictionary] = []
var tail: Node3D
var arc: Array[Vector2] = [] # one arch, and how long it is up to each point
var miles: Array[float] = []
var gone_ := 0.
var side := 1.
var sent := 0

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(109+copy*20)
	cues = ["smok_slide"]
	bulk = 1.0
	seat = 1.32
	girth = Vector3(.56,.62,.56)
	rise = .10
	tall = 1.18
	wind = 1.25
	cooling = 1.0

func _ready() -> void:
	build("lower/smok","smok",["Head","Jaw"],[["EyeL",.122,"ffd23a","2ab86a","0a4a3a"],["EyeR",.122,"ffd23a","2ab86a","0a4a3a"]],{"rim_tone":Vector3(.85,1.,.70),"rough":.26})
	for i in 3:
		rows.append(string("Bead%d" % i,LINKS/3))
	tail = model.find_child("Tail",true,false)
	tail.reparent(self,false)
	for i in WAVES:
		waves.append({"z":0.,"foot":0.,"live":false,"spent":true})
	var far := 0.
	for i in CURVE+1:
		var x := i/float(CURVE)
		var p := Vector2(x*WIDE,HIGH*pow(sin(PI*x),.62))
		far += p.distance_to(arc[-1]) if arc else 0.
		arc.append(p)
		miles.append(far)

func title() -> String:
	return "Smok"

func clear() -> void:
	for wave in waves:
		wave.live = false
		wave.spent = true

func settle() -> void:
	gone_ = 0.

func leave() -> void:
	super()
	tail.hide()
	for row in rows:
		for i in row.instance_count:
			row.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))

func begin(viewer: Vector3) -> void:
	sent = 0
	side = 1. if viewer.x < 0. else -1.
	made.emit("smok_hiss")

func radii() -> Vector3:
	return super() if gone_ < .5 else Vector3.ZERO

func attack(dt: float, viewer: Vector3, _height: float) -> void:
	if sent < WAVES and clock >= sent*GAP:
		var wave := waves[sent]
		sent += 1
		wave.z = OUT
		wave.live = true
		wave.spent = false
		# A foot of it comes down where you stand.
		wave.foot = viewer.x
		made.emit("smok_slide")
	for wave in waves:
		if not wave.live:
			continue
		wave.z += PACE*dt
		if not wave.spent and wave.z >= viewer.z-.05:
			wave.spent = true
			if off(viewer.x,wave.foot) > CLEAR:
				if not struck:
					made.emit("smok_crush")
				if not hit(true):
					return
		if wave.z > viewer.z+1.8:
			wave.live = false
	if sent == WAVES and not waves.any(func(wave: Dictionary) -> bool: return wave.live):
		finish()

# How far you are from the middle of the nearest arch.
func off(x: float, foot: float) -> float:
	return absf(fposmod(x-foot,WIDE)-WIDE*.5)

func coming() -> Dictionary:
	for wave in waves:
		if wave.live and not wave.spent:
			return wave
	return {}

func advice(viewer: Vector3) -> String:
	var wave := coming()
	if act == Act.WARN or wave.is_empty():
		return "Its arches are high enough for you"
	return "Under the arch   ·   Stay here" if off(viewer.x,wave.foot) < CLEAR-.04 else "!Under an arch!"

func warning() -> float:
	return super()

func bite() -> float:
	return .9 if act == Act.STRIKE else 0.

func gesture(dt: float, hot: float) -> void:
	gone_ = nerves.ease_to("gone",1. if act == Act.STRIKE or act == Act.WARN and hot > .72 else 0.,.09,dt)
	var sway := sin(age*.95+number)
	var rear := nerves.ease_to("rear",smoothstep(0.,.6,hot) if act == Act.WARN else 0.,.12,dt)
	var rest := Vector3(home.x+.20*sway*float(alone),(seat*bulk+.05*sin(age*1.9)+.28*rear)*size,home.z+(.22-.35*rear)*size)
	var first := coming()
	if act == Act.STRIKE and waves[0].live:
		# Its head looks at you from the side while its body comes toward you.
		body.position = Vector3(side*2.15,1.25+.12*sin(age*5.),waves[0].z+.25)
		body.rotation = Vector3(.10,-side*.75,nerves.cock)
		body.scale = Vector3.ONE*size*bulk*1.1
	else:
		body.position = rest.lerp(Vector3(home.x+side*2.6,.5,home.z+.2),gone_)
		body.rotation = Vector3(.10-.20*flinch-.25*rear+.05*sin(age*1.2),heading*(1.-gone_)+side*1.2*gone_,nerves.cock*1.3+.10*sway)
		body.scale = Vector3.ONE*maxf(.001,born*(1.-gone_))*size*bulk
	parts.Jaw.rotation.x = .05+.70*nerves.jaw+.22*rear+.03*sin(age*1.5)
	lay()

# `back` is where its green side goes.
func place(k: int, at: Vector3, way: Vector3, fat: float, long: float, back := Vector3.UP) -> void:
	var row := rows[k%3]
	var i := k/3
	if not visible or fat < .01 or fallen > .5:
		row.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))
		return
	var z := way.normalized()
	var x := back.cross(z).normalized()
	row.set_instance_transform(i,Transform3D(Basis(x*fat,z.cross(x)*fat,z*long),at))

# At home it lies in a coil and holds its head up. On its way it is a row of arches.
func lay() -> void:
	var k := maxf(.001,born)*size*bulk*(1.-gone_)
	var each := LINKS/WAVES
	tail.visible = false
	if act == Act.STRIKE and waves.any(func(wave: Dictionary) -> bool: return wave.live):
		for w in WAVES:
			var wave := waves[w]
			for i in each:
				if not wave.live:
					place(w*each+i,Vector3.ZERO,Vector3.UP,0.,0.)
					continue
				# Three arches from one wall to the other, the feet where `foot` says.
				var total: float = miles[-1]*3.
				var s := (i+.5)/each*total
				var n := floori(s/miles[-1])
				var u := s-n*miles[-1]
				var j := miles.bsearch(u)
				j = clampi(j,1,CURVE)
				var t: float = (u-miles[j-1])/maxf(.001,miles[j]-miles[j-1])
				var p := arc[j-1].lerp(arc[j],t)
				var way := arc[j]-arc[j-1]
				var first := (wave.foot as float)-WIDE*roundf(((wave.foot as float)+WIDE*1.5)/WIDE)
				var wind_ := .07*sin(age*7.-s*1.3)
				place(w*each+i,Vector3(first+n*WIDE+p.x,p.y+.16,wave.z+wind_),Vector3(way.x,way.y,0.),.74,1.25*total/each/.40,Vector3(-way.y,way.x,.0))
		return
	var tip := body.position+body.basis.orthonormalized()*Vector3(0.,-.10,-.36)*size*bulk
	var neck := 9
	for i in LINKS:
		if i >= 34 or k < .02:
			place(i,Vector3.ZERO,Vector3.UP,0.,0.)
			continue
		if i < neck:
			var t := (i+.5)/neck
			var foot := Vector3(home.x,.24*size,home.z-.15)
			var a := foot+Vector3(.55*sin(age*.95+number),.55*size,-.30)
			var at := tip*(1.-t)*(1.-t)+a*2.*t*(1.-t)+foot*t*t
			var way := (a-tip)*2.*(1.-t)+(foot-a)*2.*t
			place(i,at,way,.95*k,maxf(1.,way.length()/neck/.40)*size,Vector3(0.,.25,-1.))
		else:
			# Two rounds on the floor, and slowly turning.
			var t := (i-neck+.5)/(34-neck)
			var a := t*TAU*1.75+.10*sin(age*.6)
			var r := lerpf(.34,.98,t)*size
			var at := Vector3(home.x+r*sin(a),(.21+.03*sin(age*1.4-t*9.))*size*(1.-.35*t),home.z-.15+r*cos(a)*.85)
			place(i,at,Vector3(cos(a),0.,-sin(a)*.85),lerpf(1.,.50,t)*k,1.05*k)
			if i == 33:
				tail.visible = visible and fallen < .5
				tail.position = at+Vector3(cos(a),0.,-sin(a)*.85)*.12*size
				tail.basis = Basis.looking_at(Vector3(cos(a),.35,-sin(a)*.85).normalized(),Vector3.UP).scaled(Vector3.ONE*.8*k)

func fade(t: float) -> void:
	born = maxf(.001,1.-smoothstep(.05,.45,t))
	lay()
	tail.hide()
