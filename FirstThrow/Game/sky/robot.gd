extends "res://guest.gd"
# A robot. The arrows on its chest show you where it is going to shoot: left, right or in the middle. It shows them only once.
# Then it does exactly that, in the same order, and you had better remember.
const SHOW := .60            # how long an arrow is on
const FIRST := .30
const BEAT := .98            # from one shot to the next
const TELL := .20            # so long before a shot you see it
const ROWS := [-1.04,0.,1.04]
const HALF := .53
const FLASH := .20
const NOTES := ["robot_left","robot_middle","robot_right"]
var lane := Lane.new()
var arrow: Node3D
var point: Node3D
var bolt := MeshInstance3D.new()
var glow := ShaderMaterial.new()
var plan := [0,1,2]
var shown := 0
var shots := 0
var aim := [0.,0.]

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(129+copy*20)
	bulk = .98
	seat = .96
	girth = Vector3(.60,.98,.46)
	rise = .24
	tall = 1.66
	wind = FIRST+3.*SHOW+.25
	cooling = 1.15

func _ready() -> void:
	build("sky/robot","robot",["Body","Head","Jaw","ArmL","ArmR","LegL","LegR"],[["EyeL",.142,"fff06a","ff8a6a","3a0418"],["EyeR",.142,"fff06a","ff8a6a","3a0418"]],{"rim_tone":Vector3(.85,1.,1.),"rough":.30})
	arrow = model.find_child("Arrow",true,false)
	point = model.find_child("Dot",true,false)
	add_child(lane)
	var bar := CylinderMesh.new()
	bar.top_radius = .12
	bar.bottom_radius = .12
	bar.height = 1.
	bar.cap_top = false
	bar.cap_bottom = false
	bar.radial_segments = 24
	bar.rings = 1
	bolt.mesh = bar
	glow.shader = preload("res://ray.gdshader")
	glow.set_shader_parameter("tint",Vector3(.10,1.10,1.0))
	bolt.material_override = glow
	bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bolt)
	clear()

func title() -> String:
	return "Robot"

func clear() -> void:
	lane.hide()
	bolt.hide()

func settle() -> void:
	screen(-1)

# What its chest shows: a row, or nothing below zero.
func screen(row: int) -> void:
	arrow.visible = row == 0 or row == 2
	arrow.rotation.z = PI if row == 0 else 0.
	point.visible = row == 1

func begin(viewer: Vector3) -> void:
	shown = 0
	# Every row comes once, the one where you stand not always first.
	plan = [0,1,2]
	for i in [2,1]:
		var j := nerves.rng.randi_range(0,i)
		var it: int = plan[i]
		plan[i] = plan[j]
		plan[j] = it
	if alone:
		plan.append((int(plan[2])+nerves.rng.randi_range(1,2))%3)
	wind = FIRST+plan.size()*SHOW+.25
	made.emit("robot_on")
	prey = viewer

func warn(_dt: float, _viewer: Vector3, _height: float) -> void:
	var now := floori((clock-FIRST)/SHOW)
	if now >= shown and shown < plan.size():
		shown += 1
		made.emit(NOTES[plan[shown-1]])

func strike_at(_viewer: Vector3) -> void:
	shots = 0

func due(i: int) -> float:
	return .55+i*BEAT


func attack(_dt: float, viewer: Vector3, height: float) -> void:
	if shots < plan.size():
		var left := due(shots)-clock
		if left < TELL:
			lane.aim_at(Vector3(home.x,0.,home.z+.4),Vector3(ROWS[plan[shots]],0.,viewer.z),HALF-.02)
			lane.timing(1.)
		if left <= 0.:
			shots += 1
			lane.hide()
			made.emit("robot_shot")
			if absf(viewer.x-ROWS[plan[shots-1]]) < HALF and height < 1.30 and not hit():
				return
	if shots >= plan.size() and clock > due(shots-1)+.45:
		finish()

func advice(_viewer: Vector3) -> String:
	if act == Act.WARN:
		return "Remember where the arrows point"
	return "Same order, without the arrows" if shots < plan.size() else ""

func bite() -> float:
	return .8 if act == Act.STRIKE else 0.

func gesture(dt: float, hot: float) -> void:
	var row := -1
	if act == Act.WARN and clock >= FIRST:
		var t := (clock-FIRST)/SHOW
		if int(t) < plan.size() and t-floorf(t) < .78:
			row = plan[int(t)]
	screen(row)
	# It moves like something with gears: a step, and a stop.
	var tick := floorf(age*2.2+number)
	var gear := smoothstep(0.,.35,age*2.2+number-tick)
	var sway := lerpf(sin(tick*2.4),sin((tick+1.)*2.4),gear)
	body.position = Vector3(home.x,(seat*bulk+.02*absf(sin(age*2.2*PI)))*size,home.z)
	body.scale = Vector3.ONE*maxf(.001,born)*size*bulk
	var since := clock-due(shots-1) if act == Act.STRIKE and shots > 0 else 9.
	var kick := 1.-smoothstep(0.,.25,since)
	body.rotation = Vector3(-.10*kick-.15*flinch,heading*.75,.03*sway)
	parts.Head.rotation = Vector3(.05*sway,.12*sway*(1.-hot),nerves.cock*.8)
	parts.Jaw.rotation.x = .02+.45*nerves.jaw+.02*sin(age*1.5)
	for i in 2:
		# Whichever arm is closer to the row lifts itself for the shot.
		var s := -1. if i == 0 else 1.
		var up := 0.
		if act == Act.STRIKE and shots < plan.size() or since < .3:
			var next: int = plan[mini(shots,plan.size()-1) if since >= .3 else shots-1]
			var mine: bool = (ROWS[next] < 0.) == (i == 0) if ROWS[next] != 0. else true
			up = float(mine)*(1. if since < .3 else smoothstep(.45,.10,due(shots)-clock))
		aim[i] = nerves.ease_to("arm%d" % i,up,.05,dt)
		(parts.ArmL if i == 0 else parts.ArmR).rotation = Vector3(-1.45*aim[i]-.10*sway*s,0.,s*(.06+.08*absf(sway))*(1.-aim[i]))
		(parts.LegL if i == 0 else parts.LegR).rotation.x = .05*sway*s
	bolt.visible = visible and act == Act.STRIKE and since < FLASH and fallen == 0.
	if bolt.visible:
		var arm := 0. if ROWS[plan[shots-1]] == 0. else signf(ROWS[plan[shots-1]])*.47
		var a := Vector3(home.x+arm*size,1.16*size,home.z+.72)
		# Through its row where you stand, and on to the wall.
		var b := a+(Vector3(ROWS[plan[shots-1]],1.20,prey.z)-a)*1.7
		var way := (b-a).normalized()
		var thick := maxf(.01,1.15*(1.-smoothstep(.05,FLASH,since)))
		bolt.transform = Transform3D(Basis(Quaternion(Vector3.UP,way)).scaled_local(Vector3(thick,a.distance_to(b),thick)),(a+b)*.5)

func fade(_t: float) -> void:
	clear()
	screen(-1)
