extends "res://trap.gd"
# Three iron gutters in the floor of the forge, from the furnace to behind you. Two of them fill with fire; stand on the one that stays dark.
const Lane := preload("res://charge_lane.gd")
const Forge := preload("res://forge.gd")
const LANES := [-1.05,0.,1.05]
const HALF := .50         # the fire reaches this far to both sides of its gutter
const MIDDLE := 5.9       # where the gutters have their middle
const NEAREST := 1.5      # the first burner that burns
const STEP := .8
const BURNERS := 11
const RUN := .020         # the fire needs this long for every meter
const HOT := Vector3(1.40,.62,.12)
const COOL := Vector3(1.00,.13,.012)
var gutters: Array[Node3D] = []
var coals: Array[ShaderMaterial] = []
var fires := [[],[],[]]
var paints: Array[ShaderMaterial] = []
var marks: Array[Lane] = []
var lights: Array[OmniLight3D] = []
var dark := 1             # the gutter that stays cold

func _init() -> void:
	times = [0.,1.75,1.10,.55]
	card = "Mind the fire"
	cues = ["fire_hiss","fire_burst"]

func _ready() -> void:
	var iron := {}
	for i in 3:
		var gutter := Decor.place(self,preload("res://art/fire_lane.glb"),iron,{"Iron":{"rough":.42},"Gilt":{"rough":.28}})
		gutter.position = Vector3(LANES[i],.004,MIDDLE)
		gutters.append(gutter)
		var heat := {}
		var bed := Decor.place(self,preload("res://art/fire_coals.glb"),heat,{"Glow":{"power":0.,"flicker":.22}})
		bed.position = gutter.position
		coals.append(heat["Glow"])
		for k in BURNERS:
			var z := NEAREST+STEP*k
			for card_at in [Vector3(-.09,.03,-.05),Vector3(.10,.03,.12)]:
				var fire := Decor.flame(self,Vector3(LANES[i],0.,z)+card_at,Vector2(.9,1.),HOT,COOL)
				fire.set_meta("z",z)
				fire.set_meta("tall",1.75+.45*sin(k*2.3+i+card_at.x*9.))
				fire.material_override.set_shader_parameter("thin",1.)
				fires[i].append(fire)
				paints.append(fire.material_override)
		var light := Decor.lamp(self,Vector3(LANES[i],1.0,4.4),"ff7a24",0.,5.5)
		lights.append(light)
		var lane := Lane.new()
		add_child(lane)
		marks.append(lane)
	for name in iron:
		coals.append(iron[name])
	hide()

func dress() -> void:
	var turn: Basis = Forge.TURNS[look]
	for paint in coals:
		paint.set_shader_parameter("dye",turn)
	for paint in paints:
		paint.set_shader_parameter("hot",(turn*HOT).max(Vector3.ZERO))
		paint.set_shader_parameter("cool",(turn*COOL).max(Vector3.ZERO))
	for light in lights:
		light.light_color = [Color("ff7a24"),Color("4aa8ff"),Color("8dff3a")][look]

func aim(_viewer: Vector3) -> void:
	# Not twice in a row the same one.
	dark = (dark+rng.randi_range(1,2))%3
	for i in 3:
		if i != dark:
			marks[i].aim_at(Vector3(LANES[i],0.,1.2),Vector3(LANES[i],0.,8.8),HALF)
			marks[i].timing(0.)

func begin(next: Phase) -> void:
	match next:
		Phase.WARN:
			made.emit("fire_hiss")
		Phase.STRIKE:
			made.emit("fire_burst")
		Phase.HOME,Phase.REST:
			for lane in marks:
				lane.hide()

# How high the fire stands at this distance, from 0 to 1.
func heat(z: float) -> float:
	if phase != Phase.STRIKE:
		return 0.
	var t := clock-(z-NEAREST)*RUN
	return smoothstep(0.,.10,t)*(1.-smoothstep(times[Phase.STRIKE]-.20,times[Phase.STRIKE],clock))

func touches(viewer: Vector3, _height: float, _dt: float) -> bool:
	if heat(viewer.z) < .5:
		return false
	for i in 3:
		if i != dark and absf(viewer.x-LANES[i]) < HALF:
			return true
	return false

func pose(_dt: float, _viewer: Vector3) -> void:
	var t := maxf(0.,warning())
	for i in 3:
		var lit := i != dark and phase != Phase.REST
		var glow := 0.
		if lit:
			glow = {Phase.WARN:.25+2.3*t*t,Phase.STRIKE:3.,Phase.HOME:3.*(1.-smoothstep(0.,1.,clock/times[Phase.HOME]))}[phase]
		coals[i].set_shader_parameter("power",glow)
		if phase == Phase.WARN and lit:
			marks[i].timing(t)
		elif phase == Phase.STRIKE and lit:
			marks[i].timing(1.)
		var pilot := .16*smoothstep(.25,.9,t) if phase == Phase.WARN else 0.
		for fire: MeshInstance3D in fires[i]:
			var rise := maxf(pilot,heat(fire.get_meta("z"))) if lit else 0.
			fire.visible = rise > .01
			fire.scale = Vector3(.34+.62*rise,float(fire.get_meta("tall"))*maxf(rise,.01),1.)
		lights[i].visible = lit
		lights[i].light_energy = 3.6*maxf(heat(4.4),pilot*1.4) if lit else 0.

# Over the gutter that will stay cold there is no mark. The mark hangs over the nearer of the other two.
func crest() -> Vector3:
	return Vector3(LANES[0 if dark == 2 else 2] if dark != 1 else 1.05,.85,1.6)

func words(viewer: Vector3) -> String:
	if absf(viewer.x-LANES[dark]) < .55 and safe(viewer.x):
		return "Stay here"
	return "Stand on the dark gutter"

func safe(x: float) -> bool:
	for i in 3:
		if i != dark and absf(x-LANES[i]) < HALF:
			return false
	return true
