extends "res://guest.gd"
# A nutcracker with a drum in his belly. He marches on the spot and shoots left, right, left, always at half of the room:
# change sides on every beat.
const BEAT := 1.0
const SHOTS := 3
const FLIGHT := .13
var lane := Lane.new()
var nut: Node3D
var side := 1.
var shot := 0
var stamp := 9.          # how long ago he put his foot down
var chips: Array[Dictionary] = []

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(83+copy*20)
	cues = ["nut_drum"]
	bulk = 1.0
	seat = 1.02
	girth = Vector3(.46,.95,.42)
	rise = .22
	tall = 1.62
	wind = 1.25
	cooling = 1.0

func _ready() -> void:
	build("fair/nutcracker","nutcracker",["Body","Head","Jaw","ArmL","ArmR","LegL","LegR"],[["EyeL",.112,"6ae0ff","e89a70","6a2a3a"],["EyeR",.112,"6ae0ff","e89a70","6a2a3a"]],{"rim_tone":Vector3(1.,.85,.70)})
	nut = model.find_child("Nut",true,false)
	nut.reparent(self,false)
	nut.hide()
	add_child(lane)
	for i in 10:
		var chip: Node3D = nut.duplicate()
		add_child(chip)
		chip.hide()
		chips.append({"node":chip,"way":Vector3.ZERO,"life":0.})

func title() -> String:
	return "Nutcracker"

func clear() -> void:
	lane.hide()
	nut.hide()

func settle() -> void:
	for chip in chips:
		chip.life = 0.
		chip.node.hide()

func begin(viewer: Vector3) -> void:
	made.emit("nut_drum")
	side = signf(viewer.x) if absf(viewer.x) > .05 else (1. if nerves.rng.randf() < .5 else -1.)
	shot = 0

func warn(_dt: float, _viewer: Vector3, _height: float) -> void:
	paint(side,clock/wind)

# Half of the room lights up.
func paint(s: float, much: float) -> void:
	lane.aim_at(Vector3(s*.85,0.,home.z+.9),Vector3(s*.85,0.,8.2),.85)
	lane.timing(minf(1.,much))

func attack(_dt: float, viewer: Vector3, _height: float) -> void:
	if shot < SHOTS and clock >= shot*BEAT:
		shot += 1
		stamp = 0.
		made.emit("nut_shot")
		burst(Vector3(side*.86,.9,viewer.z-.4))
		var caught := viewer.x*side > -.04
		side = -side
		if caught and not hit():
			return
		if shot == SHOTS:
			lane.hide()
	if shot < SHOTS:
		paint(side,(clock-(shot-1)*BEAT)/BEAT)
	elif clock >= (SHOTS-1)*BEAT+.35:
		finish()

func burst(at: Vector3) -> void:
	for i in chips.size():
		var chip := chips[i]
		chip.life = .55+.03*i
		chip.node.position = at
		var a := i*2.4
		chip.way = Vector3(cos(a)*2.2,1.4+1.6*absf(sin(a*1.7)),sin(a)*1.6+1.)

func advice(viewer: Vector3) -> String:
	return "!Change sides!" if viewer.x*side > .02 and shot < SHOTS else "Stay here   ·   The other side is next"

func bite() -> float:
	# The jaw opens before each beat and snaps shut on it.
	if act == Act.WARN:
		return smoothstep(.45,.95,clock/wind)
	return smoothstep(.35,.9,fposmod(clock,BEAT)/BEAT) if act == Act.STRIKE and shot < SHOTS else 0.

func gesture(dt: float, hot: float) -> void:
	stamp += dt
	var marching := nerves.ease_to("march",1. if act != Act.COOL else 0.,.3,dt)
	var tempo := PI/BEAT if act == Act.STRIKE else (TAU/.62 if act == Act.WARN else 2.2)
	var phase := clock*tempo+(0. if act == Act.STRIKE else number*1.)
	var left := maxf(0.,sin(phase))*marching
	var right := maxf(0.,-sin(phase))*marching
	var thud := exp(-stamp*9.)
	body.position = Vector3(home.x+.03*sin(phase),(seat*bulk+.035*absf(sin(phase))-.05*thud)*size,home.z)
	body.scale = Vector3(1.+.06*thud,1.-.08*thud,1.+.06*thud)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(-.10*thud-.18*flinch,heading+.10*sin(phase)*marching,.03*sin(phase)+nerves.cock*.25)
	parts.LegL.rotation.x = -.75*left
	parts.LegR.rotation.x = -.75*right
	parts.ArmL.rotation = Vector3(-.9*right+.25*left,0.,-.08)
	parts.ArmR.rotation = Vector3(-.9*left+.25*right,0.,.08)
	parts.Head.scale = Vector3.ONE*1.16
	parts.Head.rotation = Vector3(-.14*nerves.jaw-.10*flinch,-body.rotation.y*.3,nerves.cock*.5)
	parts.Jaw.position.y = -.07-.17*nerves.jaw
	parts.Jaw.rotation.x = .16*nerves.jaw
	# The nut on its way.
	var t := (clock-(shot-1)*BEAT)/FLIGHT
	nut.visible = act == Act.STRIKE and shot > 0 and t < 1.
	if nut.visible:
		var from := body.position+Vector3(0.,.46,.35)*size
		nut.position = from.lerp(Vector3(-side*.86,.9,prey.z-.4),t)
		nut.rotation = Vector3(age*30.,age*17.,0.)
	for chip in chips:
		if chip.life > 0.:
			chip.life -= dt
			chip.way.y -= 9.*dt
			chip.node.position += chip.way*dt
			chip.node.rotation += Vector3(9.,7.,5.)*dt
			chip.node.scale = Vector3.ONE*.42*clampf(chip.life*3.,.01,1.)
			chip.node.visible = chip.life > 0. and chip.node.position.y > .02
