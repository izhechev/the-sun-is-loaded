extends "res://guest.gd"
# A mandrake. It takes a deep breath, and then it screams, and everybody knows what that does to you. Hit it while it breathes in, and it chokes on it.
# Otherwise three rings of noise run over the floor: jump over each of them.
const RINGS := 3
const GAP := 1.02
const PACE := 3.9
const LOW := .42
var rings: Array[MeshInstance3D] = []
var spent: Array[bool] = [true,true,true]
var gasp := 0.

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(103+copy*20)
	cues = ["mandrake_breath","mandrake_scream"]
	bulk = .98
	seat = .98
	girth = Vector3(.54,.98,.48)
	rise = .14
	tall = 1.55
	wind = 1.75
	cooling = 1.3

func _ready() -> void:
	build("lower/mandrake","mandrake",["Body","Jaw","Leaves","ArmL","ArmR","LegL","LegR"],[["EyeL",.120,"8aff3a","ffc07a","7a3a10"],["EyeR",.120,"8aff3a","ffc07a","7a3a10"]],{"rim_tone":Vector3(1.,.90,.65)})
	for i in RINGS:
		var ring := MeshInstance3D.new()
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://scream.gdshader")
		ring.mesh = Face.ribbon(180,10)
		ring.material_override = paint
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.custom_aabb = AABB(Vector3(-14,-1,-14),Vector3(28,3,28))
		add_child(ring)
		ring.hide()
		rings.append(ring)

func title() -> String:
	return "Mandrake"

func runner() -> String:
	return "Scream"

func clear() -> void:
	for ring in rings:
		ring.hide()
	spent = [true,true,true]

func settle() -> void:
	gasp = 0.

func begin(_viewer: Vector3) -> void:
	made.emit("mandrake_breath")

# A hit in the middle of the breath.
func strike() -> void:
	super()
	if act == Act.WARN and clock > .2:
		hushed.emit()
		made.emit("mandrake_choke")
		gasp = 1.
		cooling = 2.0
		finish()

func strike_at(_viewer: Vector3) -> void:
	cooling = 1.3
	made.emit("mandrake_scream")
	spent = [false,false,false]

func far(viewer: Vector3) -> float:
	return Vector2(viewer.x-home.x,viewer.z-home.z).length()

func attack(dt: float, viewer: Vector3, height: float) -> void:
	for i in RINGS:
		var r := PACE*(clock-i*GAP)+.4
		if not spent[i] and r >= far(viewer):
			spent[i] = true
			if height < LOW and not hit():
				return
	if clock >= (RINGS-1)*GAP+(far(viewer)+.6)/PACE:
		finish()

func wave_eta(viewer: Vector3) -> float:
	if act != Act.STRIKE:
		return -1.
	for i in RINGS:
		if not spent[i]:
			return maxf(0.,(far(viewer)-.4)/PACE+i*GAP-clock)
	return -1.

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "!Hit it before it screams!"
	var eta := wave_eta(viewer)
	return "" if eta < 0. else ("!Jump now!" if eta < .44 else "Get ready to jump")

func bite() -> float:
	return 1. if act == Act.STRIKE and clock < RINGS*GAP else 0.

func gesture(dt: float, hot: float) -> void:
	var swell := nerves.ease_to("swell",smoothstep(0.,.95,hot) if act == Act.WARN else 0.,.12,dt)
	var cry := nerves.ease_to("cry",1. if act == Act.STRIKE and clock < RINGS*GAP else 0.,.07,dt)
	gasp = maxf(0.,gasp-dt*.7)
	var cough := gasp*maxf(0.,sin(age*13.))
	var sway := sin(age*1.2+number)
	body.position = Vector3(home.x+.02*sway,(seat*bulk+.10*swell-.05*cough)*size,home.z-.08*swell)
	body.scale = Vector3(1.+.17*swell,1.+.06*swell-.08*cough,1.+.17*swell)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(-.22*swell+.26*cry+.45*gasp-.16*flinch,heading,.05*sway+nerves.cock*.5)
	parts.Leaves.rotation = Vector3(.10*sin(age*1.6)-.30*swell+.5*cry*sin(age*21.)*.15,.4*sin(age*.4),.08*sway)
	parts.Leaves.scale = Vector3.ONE*(1.+.15*swell+.10*cry)
	parts.Jaw.rotation.x = .04+.75*nerves.jaw*(1.-gasp*.5)+.22*swell+.5*cough
	for i in 2:
		var s := -1. if i == 0 else 1.
		(parts.ArmL if i == 0 else parts.ArmR).rotation = Vector3(-.4*swell-1.0*cry-1.6*gasp+.15*sin(age*1.4+i),0.,s*(.10+.75*swell+.95*cry))
		(parts.LegL if i == 0 else parts.LegR).rotation.x = .10*sin(age*1.4+i*PI)*(1.-hot)
	for i in RINGS:
		var r := PACE*(clock-i*GAP)+.4
		var ring := rings[i]
		ring.visible = act == Act.STRIKE and clock > i*GAP and r < 13. and visible
		if ring.visible:
			ring.position = Vector3(home.x,0.,home.z)
			ring.material_override.set_shader_parameter("radius",r)
			ring.material_override.set_shader_parameter("life",smoothstep(.4,1.1,r)*(1.-smoothstep(9.,12.,r)))
