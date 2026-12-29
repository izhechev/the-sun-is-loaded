extends "res://guest.gd"
# A mirror ball. When its beat starts, the floor turns into four rows of glass tiles. Two rows light up and burn on the beat, yours is always one of them,
# and right after that it is the turn of two others: step onto a dark row, again and again, or jump on the beat.
const BEAT := .95
const BEATS := 3
const SQUARE := .8
const LOW := .42
var floor_ := ShaderMaterial.new()
var ground := MeshInstance3D.new()
var cord := MeshInstance3D.new()
var lit := [0,0,0,0]     # which rows light up next
var shown := 0.
var done := 0
var flash := 0.
var spin := 0.
var drop := 0.

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(90+copy*20)
	cues = ["disco_rise"]
	bulk = 1.0
	seat = 1.94
	girth = Vector3(.60,.60,.60)
	tall = 1.12
	wind = 1.30
	cooling = .8

func _ready() -> void:
	build("fair/disco","disco",["Upper","Lower"],[["EyeL",.138,"3affd8","8a8ad8","2a1a6a"],["EyeR",.138,"3affd8","8a8ad8","2a1a6a"]],{},preload("res://disco.gdshader"))
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(3.34,11.8)
	ground.mesh = sheet
	floor_.shader = preload("res://dance.gdshader")
	floor_.set_shader_parameter("square",SQUARE)
	ground.material_override = floor_
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.position = Vector3(0.,.068,4.6)
	ground.hide()
	add_child(ground)
	var line := CylinderMesh.new()
	line.top_radius = .022
	line.bottom_radius = .022
	line.height = 7.
	line.radial_segments = 8
	cord.mesh = line
	cord.material_override = Decor.finish("Gilt")
	cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cord)

func title() -> String:
	return "Mirror ball"

func enter(at: Vector3, living: bool, single := true) -> void:
	super(at,living,single)
	home.y = at.y

func clear() -> void:
	ground.hide()

func settle() -> void:
	flash = 0.
	cord.visible = alive

func leave() -> void:
	super()
	cord.hide()

static func row_of(x: float) -> int:
	return clampi(floori(x/SQUARE)+2,0,3)

static func middle_of(row: int) -> float:
	return (row-1.5)*SQUARE

# Your row and one more, but never both rows next to yours.
func choose(viewer: Vector3) -> void:
	var here := row_of(viewer.x)
	var others: Array = [0,1,2,3].filter(func(row: int) -> bool: return row != here and not (here == 0 and row == 1 or here == 3 and row == 2))
	var second: int = others[nerves.rng.randi_range(0,others.size()-1)]
	lit = [0,1,2,3].map(func(row: int) -> int: return int(row == here or row == second))

func begin(viewer: Vector3) -> void:
	made.emit("disco_rise")
	choose(viewer)
	done = 0

func warn(_dt: float, _viewer: Vector3, _height: float) -> void:
	light(clock/wind)

func light(much: float) -> void:
	ground.visible = true
	floor_.set_shader_parameter("on",Vector4(lit[0],lit[1],lit[2],lit[3]))
	floor_.set_shader_parameter("much",clampf(much,0.,1.))

func attack(dt: float, viewer: Vector3, height: float) -> void:
	flash = maxf(0.,flash-dt*3.6)
	if done < BEATS and clock >= done*BEAT:
		done += 1
		flash = 1.
		made.emit("disco_beat")
		floor_.set_shader_parameter("burnt",Vector4(lit[0],lit[1],lit[2],lit[3]))
		var caught: bool = lit[row_of(viewer.x)] == 1 and height < LOW
		choose(viewer)
		if caught and not hit():
			return
	floor_.set_shader_parameter("flash",flash)
	if done < BEATS:
		light((clock-(done-1)*BEAT)/BEAT)
	else:
		floor_.set_shader_parameter("much",0.)
		floor_.set_shader_parameter("on",Vector4.ZERO)
		if clock >= (BEATS-1)*BEAT+.40:
			finish()

func advice(viewer: Vector3) -> String:
	return "!Onto a dark row!" if lit[row_of(viewer.x)] == 1 and done < BEATS else "Dark is safe"

func bite() -> float:
	return .75*flash if act == Act.STRIKE else 0.

func gesture(dt: float, hot: float) -> void:
	var beat := absf(sin(clock*PI/BEAT)) if act == Act.STRIKE else .5+.5*sin(age*1.5+number)
	drop = nerves.ease_to("drop",.22*hot if act == Act.WARN else (.22*beat if act == Act.STRIKE else 0.),.12,dt)
	var swing := .14*sin(age*1.1+number*1.3)
	body.position = Vector3(home.x+swing,home.y+(-.05+.06*sin(age*1.5+number)+drop)*size,home.z)
	body.scale = Vector3.ONE*maxf(.001,born)*size*bulk*(1.+.05*flash)
	body.rotation = Vector3(-.12*flinch+.06*hot,heading,-swing*.5+nerves.cock*.9+.10*sin(clock*PI/BEAT)*float(act == Act.STRIKE))
	parts.Lower.rotation.x = .06+.50*nerves.jaw+.03*sin(age*1.6)
	hide_.set_shader_parameter("beat",nerves.ease_to("glitter",hot,.2,dt))
	shown = nerves.ease_to("shown",1. if busy() else 0.,.10,dt)
	floor_.set_shader_parameter("shown",shown)
	cord.visible = visible and alive
	cord.position = body.position+Vector3(-swing*.12,3.5+.84*size,0.)
	cord.rotation.z = -swing*.035

func fade(t: float) -> void:
	cord.hide()
	# The string breaks.
	body.position.y = lerpf(body.position.y,.4,t*.14)
