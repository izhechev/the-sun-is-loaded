extends "res://guest.gd"
# Cotton candy. It throws three clouds of sugar, each at the place where you are standing at that moment, so keep moving.
# What lands stays on the floor for a while and sticks to your shoes.
const GAP := .55
const FLIGHT := .82
const REACH := .62
const STICKY := 2.8
const CLOUDS := 3
const Zone := preload("res://drop_zone.gd")
var clouds: Array[Dictionary] = []
var spin := 0.
var thrown := 0

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(82+copy*20)
	cues = ["floss_spin"]
	bulk = .98
	seat = 1.30
	girth = Vector3(.66,.64,.55)
	rise = .12
	tall = 1.42
	wind = .95
	cooling = 1.0

func _ready() -> void:
	build("fair/floss","floss",["Head","Jaw","ArmL","ArmR","Cone"],[["EyeL",.140,"ffe04a","d85ab8","6a1a7a"],["EyeR",.140,"ffe04a","d85ab8","6a1a7a"]],{"rim_tone":Vector3(1.,.80,1.),"inner":.22})
	var mould: Node3D = model.find_child("Fluff",true,false)
	for i in CLOUDS:
		var node: Node3D = mould.duplicate()
		add_child(node)
		var zone := Zone.new(REACH)
		add_child(zone)
		node.hide()
		clouds.append({"node":node,"zone":zone,"state":0,"clock":0.,"from":Vector3.ZERO,"spot":Vector3.ZERO,"turn":i*2.1})
	mould.hide()

func title() -> String:
	return "Cotton candy"

func clear() -> void:
	for cloud in clouds:
		if cloud.state == 1:
			cloud.state = 0
			cloud.node.hide()
		cloud.zone.hide()

func settle() -> void:
	for cloud in clouds:
		cloud.state = 0
		cloud.node.hide()
		cloud.zone.hide()

func leave() -> void:
	super()
	settle()

# In a cloud of sugar you only get on slowly.
func mire(viewer: Vector3) -> float:
	for cloud in clouds:
		if cloud.state == 2 and Vector2(viewer.x-cloud.spot.x,viewer.z-cloud.spot.z).length() < REACH+.10:
			return .42
	return 1.

func begin(_viewer: Vector3) -> void:
	made.emit("floss_spin")
	thrown = 0

func attack(dt: float, viewer: Vector3, height: float) -> void:
	if thrown < CLOUDS and clock >= thrown*GAP:
		toss(clouds[thrown],viewer)
		thrown += 1
	for cloud in clouds:
		if cloud.state != 1:
			continue
		cloud.clock += dt
		var t: float = cloud.clock/FLIGHT
		cloud.zone.timing(minf(1.,t),true)
		if t >= 1.:
			cloud.state = 2
			cloud.clock = 0.
			cloud.zone.hide()
			made.emit("floss_splat")
			if Vector2(viewer.x-cloud.spot.x,viewer.z-cloud.spot.z).length() < REACH and height < .9 and not hit():
				return
	if thrown == CLOUDS and not clouds.any(func(cloud: Dictionary) -> bool: return cloud.state == 1):
		finish()

func toss(cloud: Dictionary, viewer: Vector3) -> void:
	cloud.state = 1
	cloud.clock = 0.
	cloud.from = body.position+Vector3(.55 if thrown%2 == 0 else -.55,.75,.35)*size
	cloud.spot = Vector3(viewer.x,0.,viewer.z)
	cloud.zone.position = cloud.spot
	cloud.zone.show()
	cloud.node.show()
	made.emit("floss_throw")

func advice(_viewer: Vector3) -> String:
	return "!Keep moving!"

func bite() -> float:
	return .6 if act == Act.STRIKE and fposmod(clock,GAP) < .16 and thrown < CLOUDS else 0.

func gesture(dt: float, hot: float) -> void:
	var fast := 1. if act == Act.WARN else 0.
	var wild := nerves.ease_to("wild",fast,.25,dt)
	spin += dt*(.55+15.*wild)
	var hop := absf(sin(age*1.7+number))
	var swell := nerves.ease_to("swell",hot*float(act == Act.WARN),.2,dt)
	body.position = Vector3(home.x+.16*sin(age*.55)*float(alone),(seat*bulk+.09*hop+.10*swell)*size,home.z)
	body.scale = Vector3(1.+.10*swell,1.-.04*swell+.03*hop,1.+.10*swell)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(-.18*flinch,heading,.05*sin(age*1.7+number)+nerves.cock*.5)
	# The paper cone turns as if the machine still ran.
	parts.Cone.rotation.y = spin
	parts.Jaw.rotation.x = .08+.60*nerves.jaw+.04*sin(age*1.3)
	var throw := 0.
	if act == Act.STRIKE and thrown > 0 and thrown <= CLOUDS:
		throw = 1.-smoothstep(0.,.35,clock-(thrown-1)*GAP)
	for i in 2:
		var s := 1. if i == 0 else -1.
		var mine := throw if (thrown-1)%2 == i else 0.
		var arm: Node3D = parts.ArmR if i == 0 else parts.ArmL
		arm.rotation = Vector3(-.35*sin(age*1.1+i)-2.1*mine-1.2*swell,0.,s*(.10+.12*sin(age*1.3+i*2.)+.9*swell))
	for cloud in clouds:
		var node: Node3D = cloud.node
		if cloud.state == 1:
			var t: float = clampf(cloud.clock/FLIGHT,0.,1.)
			node.position = (cloud.from as Vector3).lerp(cloud.spot,t)+Vector3.UP*(3.4*t*(1.-t)+.12)
			node.scale = Vector3.ONE*size*lerpf(.7,1.15,t)
			node.rotation = Vector3(t*5.,cloud.turn+t*3.,0.)
		elif cloud.state == 2:
			cloud.clock += dt
			var wide := smoothstep(0.,.12,cloud.clock)*(1.-smoothstep(STICKY-.5,STICKY,cloud.clock))
			node.position = (cloud.spot as Vector3)+Vector3.UP*.02
			node.rotation = Vector3(0.,cloud.turn,0.)
			node.scale = Vector3(2.05,.42+.05*sin(age*3.+cloud.turn),2.05)*maxf(.001,wide)
			if cloud.clock >= STICKY:
				cloud.state = 0
				node.hide()

func fade(t: float) -> void:
	for cloud in clouds:
		cloud.node.scale *= .94
		if t > .6:
			cloud.state = 0
			cloud.node.hide()
