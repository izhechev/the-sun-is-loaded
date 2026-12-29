extends "res://guest.gd"
# A hedgehog. It rolls itself up and spins, and its spikes fly out in four rows that swing through the room like the light of a lighthouse.
# Stay in the gap where you stand, and go with it, there and back again.
const ROWS := 4
const APART := 1.86          # from one row to the next, where you stand
const HALF := .43
const FAR := 1.35            # so far they swing
const SWING := 2.9           # there and back
const TIMES := 1.5
const SPIKES := 20           # in each row
const SPEED := 9.
var lanes: Array[Lane] = []
var spikes := MultiMesh.new()
var ball: Node3D
var middle := 0.             # where the gap is that you stand in
var deep := 5.75
var side := 1.
var curl := 0.
var spin := 0.
var fast := 0.

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(107+copy*20)
	cues = ["hedge_spin"]
	bulk = 1.02
	seat = .59
	girth = Vector3(.66,.66,.56)
	rise = .08
	tall = 1.28
	wind = 1.35
	cooling = 1.2

func _ready() -> void:
	build("lower/hedgehog","hedgehog",["Body","Jaw","Apple"],[["EyeL",.112,"ff5a3a","ffd0a0","5a1a5a"],["EyeR",.112,"ff5a3a","ffd0a0","5a1a5a"]],{"rim_tone":Vector3(1.,.80,.95)})
	ball = model.find_child("Ball",true,false)
	ball.reparent(self,false)
	ball.hide()
	for i in ROWS:
		var lane := Lane.new()
		add_child(lane)
		lanes.append(lane)
	var thorn := CylinderMesh.new()
	thorn.top_radius = 0.
	thorn.bottom_radius = .065
	thorn.height = .46
	thorn.radial_segments = 8
	thorn.rings = 1
	spikes.transform_format = MultiMesh.TRANSFORM_3D
	spikes.mesh = thorn
	spikes.instance_count = ROWS*SPIKES
	var cloud := MultiMeshInstance3D.new()
	cloud.multimesh = spikes
	cloud.material_override = Decor.finish("Glow",{"power":1.5,"tint":Vector3(1.25,.45,1.45)})
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cloud.custom_aabb = AABB(Vector3(-9,-1,-3),Vector3(18,5,20))
	add_child(cloud)
	put_away()

func title() -> String:
	return "Hedgehog"

func put_away() -> void:
	for i in spikes.instance_count:
		spikes.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))

func clear() -> void:
	for lane in lanes:
		lane.hide()
	put_away()

func settle() -> void:
	curl = 0.
	fast = 0.
	ball.hide()

func leave() -> void:
	super()
	ball.hide()

func begin(viewer: Vector3) -> void:
	made.emit("hedge_curl")
	aim(viewer)

func aim(viewer: Vector3) -> void:
	middle = viewer.x
	deep = viewer.z
	side = -signf(viewer.x) if absf(viewer.x) > .05 else (1. if nerves.rng.randf() < .5 else -1.)

func strike_at(_viewer: Vector3) -> void:
	made.emit("hedge_spin")

func warn(_dt: float, viewer: Vector3, _height: float) -> void:
	if clock < wind-.62:
		aim(viewer)
	lay(0.,clock/wind)

# How far the gap has moved after so long.
func swing(t: float) -> float:
	return side*FAR*.5*(1.-cos(TAU*t/SWING))

# Where row number i crosses the depth you stand at.
func across(i: int, t: float, z: float) -> float:
	var x := middle+swing(t)+(i-(ROWS-1)*.5)*APART
	return home.x+(x-home.x)*(z-home.z)/(deep-home.z)

func lay(t: float, heat: float) -> void:
	for i in ROWS:
		lanes[i].aim_at(Vector3(home.x,0.,home.z+.4),Vector3(across(i,t,deep),0.,deep),HALF-.04)
		lanes[i].timing(heat)

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	lay(clock,1.)
	if height < 1.0:
		for i in ROWS:
			if absf(viewer.x-across(i,clock,viewer.z)) < HALF:
				if not struck:
					made.emit("hedge_prick")
				if not hit():
					return
	if clock >= SWING*TIMES or struck and clock > .8:
		hushed.emit()
		finish()

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "Stay between the rows, and go with them"
	var goal := home.x+(middle+swing(clock+.25)-home.x)*(viewer.z-home.z)/(deep-home.z)
	return "Stay in the gap" if absf(goal-viewer.x) < .22 else "!To the %s, with the gap!" % ("right" if goal > viewer.x else "left")

func bite() -> float:
	return 0.

func gesture(dt: float, hot: float) -> void:
	curl = nerves.ease_to("curl",1. if act == Act.WARN and clock > .30 or act == Act.STRIKE else 0.,.07,dt)
	fast = lerpf(fast,(24. if act == Act.STRIKE else 14.*hot) if curl > .5 else 0.,1.-exp(-dt*5.))
	spin += dt*fast
	var sniff := sin(age*1.7+number)
	var hop := .22*sin(PI*curl)
	body.position = Vector3(home.x,(seat*bulk+.02*sniff+hop)*size,home.z)
	body.scale = Vector3.ONE*maxf(.001,born*(1.-curl))*size*bulk
	body.rotation = Vector3(-.16*flinch+1.2*curl,heading,.04*sin(age*.9)+nerves.cock*.6)
	parts.Jaw.rotation.x = .04+.60*nerves.jaw+.04*sin(age*1.5)
	parts.Apple.rotation = Vector3(.08*sniff,.3*sin(age*.5),.10*sin(age*1.3))
	ball.visible = visible and curl > .02 and fallen == 0.
	if ball.visible:
		ball.position = Vector3(home.x,(.66+.05*sin(age*23.)*float(act == Act.STRIKE)+hop)*size*bulk,home.z)
		ball.rotation = Vector3(.12*sin(age*3.),spin,.12*cos(age*3.))
		ball.scale = Vector3.ONE*maxf(.001,born*curl)*size*bulk*(1.+.05*sin(age*19.)*float(act == Act.STRIKE))
	if act != Act.STRIKE:
		return
	for i in ROWS:
		var a := Vector3(home.x,.95,home.z)
		var b := Vector3(across(i,clock,deep),.85,deep)
		var way := (b-a).normalized()
		var long := 11.
		var y := way
		var x := y.cross(Vector3.UP).normalized()
		var frame := Basis(x,y,x.cross(y))
		for k in SPIKES:
			var s := fposmod((k+.37*i)/SPIKES*long+clock*SPEED,long)
			var wobble := x*.16*sin(k*5.1+i)+Vector3.UP*.18*sin(k*3.7+i*2.)
			spikes.set_instance_transform(i*SPIKES+k,Transform3D(frame.scaled_local(Vector3.ONE*(size*smoothstep(0.,.8,s)*minf(1.,clock*4.)+.001)),a+way*(s+.4)+wobble))

func center() -> Vector3:
	return super() if curl < .5 else Vector3(home.x,.66*size*bulk,home.z)

func fade(_t: float) -> void:
	ball.hide()
	put_away()
