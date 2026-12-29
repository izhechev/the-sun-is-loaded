extends "res://guest.gd"
# Something green that came out of a jar. It spits three puddles around you, where walking is hard, and melts away.
# When one of them bubbles, it jumps out of that one and bites. It does that three times.
const Zone := preload("res://drop_zone.gd")
const POOLS := 3
const BITES := 3
const WIDE := .66            # how big a puddle is
const REACH := .80           # and how far the bite goes
const SLOW := .64
const SINK := .48
const BUBBLE := 1.06
const LEAP := .60
const FALL := .42            # how long a blob flies
var zone := Zone.new(REACH)
var puddles: Array[Node3D] = []
var blobs: Array[Node3D] = []
var beads: Array[Node3D] = []
var own: Node3D              # the one it stands in
var spots: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
var spat := 0
var splat := 0
var bites := 0
var pool := 0                # out of which one it comes next
var begun := 0.              # when the bubbling began
var bubbling := false
var under := 0.
var laid := 0.               # how much of the puddles is still there

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(126+copy*20)
	cues = ["glorp_bubble"]
	bulk = 1.02
	seat = .60
	girth = Vector3(.64,.74,.56)
	rise = .16
	tall = 1.45
	wind = 1.16
	cooling = 1.2

func _ready() -> void:
	build("sky/glorp","glorp",["Body","Jaw"],[["EyeL",.144,"ff5ac0","2ae07a","063a24"],["EyeM",.168,"ff5ac0","2ae07a","063a24"],["EyeR",.139,"ff5ac0","2ae07a","063a24"]],{"rim_tone":Vector3(.80,1.,.80),"rough":.20})
	own = model.find_child("Puddle",true,false)
	var ball: Node3D = model.find_child("Blob",true,false)
	own.reparent(self,false)
	for i in POOLS:
		var it: Node3D = own.duplicate()
		add_child(it)
		puddles.append(it)
		var b: Node3D = ball.duplicate()
		add_child(b)
		blobs.append(b)
	for i in 6:
		var b: Node3D = ball.duplicate()
		add_child(b)
		beads.append(b)
	ball.hide()
	add_child(zone)
	settle()

func title() -> String:
	return "Glorp"

func common() -> bool:
	return false

func clear() -> void:
	zone.hide()
	bubbling = false
	for b in beads+blobs:
		b.hide()

func settle() -> void:
	under = 0.
	laid = 0.
	for it in puddles+blobs+beads:
		it.hide()

func leave() -> void:
	super()
	settle()
	own.hide()

# As long as it is melted nobody can hit it.
func radii() -> Vector3:
	return Vector3.ZERO if under > .55 else super()

func mire(viewer: Vector3) -> float:
	if laid < .5:
		return 1.
	for i in splat:
		if Vector2(viewer.x-spots[i].x,viewer.z-spots[i].z).length() < WIDE:
			return SLOW
	return 1.

func begin(viewer: Vector3) -> void:
	spat = 0
	splat = 0
	laid = 1.
	# One where you stand and one on each side, one closer and one further away.
	var side := 1. if nerves.rng.randf() < .5 else -1.
	var near := 1. if nerves.rng.randf() < .5 else -1.
	spots[0] = Vector3(clampf(viewer.x,-1.35,1.35),0.,viewer.z)
	spots[1] = Vector3(side*1.20,0.,clampf(viewer.z-.95*near,4.5,9.1))
	spots[2] = Vector3(-side*1.20,0.,clampf(viewer.z+.95*near,4.5,9.1))
	for i in [1,2]:
		if Vector2(spots[i].x-spots[0].x,spots[i].z-spots[0].z).length() < 1.15:
			spots[i].z = clampf(spots[0].z+1.35*(1. if spots[i].z > spots[0].z and spots[0].z < 7.8 or spots[0].z < 5.6 else -1.),4.5,9.3)

func out_at(i: int) -> float:
	return .16+.24*i

func warn(_dt: float, viewer: Vector3, _height: float) -> void:
	if spat < POOLS and clock >= out_at(spat):
		if spat == 0:
			spots[0] = Vector3(clampf(viewer.x,-1.35,1.35),0.,viewer.z)
		spat += 1
		made.emit("glorp_spit")
	if splat < spat and clock >= out_at(splat)+FALL:
		splat += 1
		made.emit("glorp_splat")

func strike_at(_viewer: Vector3) -> void:
	splat = POOLS
	bites = 0
	bubbling = false
	made.emit("glorp_dive")

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	if not bubbling:
		if clock < SINK or bites > 0 and clock < begun+BUBBLE+LEAP:
			return
		if bites >= BITES or struck:
			finish()
			return
		# It comes out of the one that is closest to you.
		pool = 0
		for i in POOLS:
			if spots[i].distance_to(Vector3(viewer.x,0.,viewer.z)) < spots[pool].distance_to(Vector3(viewer.x,0.,viewer.z)):
				pool = i
		bubbling = true
		begun = clock
		zone.position = spots[pool]
		zone.show()
		made.emit("glorp_bubble")
		return
	var t := clock-begun
	zone.timing(clampf(t/BUBBLE,0.,1.),true)
	if t >= BUBBLE:
		bubbling = false
		bites += 1
		zone.hide()
		made.emit("glorp_bite")
		if Vector2(viewer.x-spots[pool].x,viewer.z-spots[pool].z).length() < REACH and height < 1.25 and not hit(true):
			return

func warning() -> float:
	if act == Act.STRIKE and bubbling:
		return clampf((clock-begun)/BUBBLE,0.,1.)
	return super()

func crest() -> Vector3:
	if act == Act.STRIKE and bubbling:
		# If it is the one you stand in, the sign hangs in front of you.
		return Vector3(spots[pool].x,1.55,minf(spots[pool].z,prey.z-2.2))
	return super()

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "It will dive into one puddle and bite out of another"
	if bubbling:
		return "!Away from the puddle that bubbles!" if Vector2(viewer.x-spots[pool].x,viewer.z-spots[pool].z).length() < REACH+.05 else "Stay out of there"
	return "Which puddle will bubble?" if bites < BITES else ""

func bite() -> float:
	return 1. if act == Act.STRIKE and not bubbling and bites > 0 else 0.

func gesture(dt: float, hot: float) -> void:
	var jelly := sin(age*2.2+number)
	var rest := Vector3(home.x,seat*bulk*size,home.z)
	var at := rest
	var spit := 0.
	for i in spat:
		spit = maxf(spit,(1.-smoothstep(0.,.20,clock-out_at(i)))*float(act == Act.WARN))
	var tall_ := 1.
	if act == Act.STRIKE:
		var since := clock-begun-BUBBLE
		if bites > 0 and since < LEAP and not bubbling:
			# Out of the puddle, a bite, and back into it.
			var u := clampf(since/LEAP,0.,1.)
			at = spots[pool]+Vector3(0.,lerpf(-.9,.78,sin(PI*minf(1.,u*1.08)))*size,-.10)
			under = 1. if u > .86 else 0.
			tall_ = 1.+.30*sin(PI*u)
		else:
			under = smoothstep(0.,SINK,clock) if bites == 0 else 1.
			at = (rest if bites == 0 else spots[pool])-Vector3(0.,1.7*under*size,0.)
			tall_ = 1.-.55*under
	elif act == Act.COOL:
		under = 1.-smoothstep(.12,.60,clock)
		at = rest-Vector3(0.,1.7*under*size,0.)
		tall_ = 1.-.4*under
	else:
		under = 0.
	body.position = at+Vector3(0.,.03*jelly*size,0.)
	body.scale = Vector3(1.+.03*jelly+.16*spit+.4*(1.-minf(1.,tall_)),(1.-.03*jelly-.16*spit)*tall_,1.+.03*jelly+.16*spit)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(-.22*spit-.14*flinch,heading*.85,.05*sin(age*1.1)+nerves.cock*.5)
	parts.Jaw.rotation.x = .03+.36*nerves.jaw+.30*spit+.02*sin(age*1.5)
	laid = move_toward(laid,1. if busy() else 0.,dt*1.6)
	own.visible = visible and fallen == 0.
	own.position = Vector3(home.x,.05,home.z)
	own.scale = Vector3(1.+.04*sin(age*1.9),1.,1.+.04*cos(age*1.7))*maxf(.001,born)*size*bulk
	for i in POOLS:
		var t := clock-out_at(i)
		var flying := act == Act.WARN and i < spat and t < FALL
		blobs[i].visible = visible and flying
		if flying:
			var u := t/FALL
			blobs[i].position = (rest+Vector3(0.,.1,.5)*size).lerp(spots[i],u)+Vector3.UP*1.5*4.*u*(1.-u)
			blobs[i].rotation = Vector3(u*5.,u*3.,0.)
			blobs[i].scale = Vector3.ONE*(1.2+.2*sin(t*40.))
		var it := puddles[i]
		it.visible = visible and i < splat and laid > .01 and fallen == 0.
		if it.visible:
			var grown := smoothstep(0.,.18,t-FALL) if act == Act.WARN else 1.
			var stir := .06*sin(age*19.)*float(bubbling and pool == i)
			it.position = Vector3(spots[i].x,.055,spots[i].z)
			it.rotation.y = i*2.1
			it.scale = Vector3(WIDE/.80*(1.+stir),1.2+6.*absf(stir),WIDE/.80*(1.-stir))*maxf(.001,grown*laid)
	for i in beads.size():
		var b := beads[i]
		b.visible = visible and bubbling and fallen == 0.
		if b.visible:
			var u := fposmod(age*1.7+i*.37,1.)
			b.position = spots[pool]+Vector3(cos(i*2.1)*.42,.05+.75*u,sin(i*2.1)*.42)
			b.scale = Vector3.ONE*(.30+.45*sin(PI*u))*smoothstep(0.,.2,clock-begun)

func fade(t: float) -> void:
	settle()
	own.scale = Vector3.ONE*maxf(.001,1.-smoothstep(.2,.9,t))*size*bulk
	own.visible = t < .9
