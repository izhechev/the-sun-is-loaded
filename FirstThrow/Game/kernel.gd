extends Node3D
# A corn kernel. You throw it, and it lies there until your sun touches it. Then it gets hot, swells and pops, and the bang hits everybody around it.
# The models are in Sculpt/rock.py.
signal popped(at: Vector3)
signal made(cue: String)
const Decor := preload("res://decor.gd")
const FLIGHT := .55
const HEAT := .52
const LAST := 3.2       # seconds until the last crumb is gone
const BITS := 30
enum State { FLY, LIE, HOT, POP }
var state := State.FLY
var clock := 0.
var from := Vector3.ZERO
var landing := Vector3.ZERO
var reach := 2.1        # how far the bang goes
var grain: Node3D
var puffed: Node3D
var skin: ShaderMaterial
var bits := MultiMeshInstance3D.new()
var ring := MeshInstance3D.new()
var wave := ShaderMaterial.new()
var flash := OmniLight3D.new()
var pool := MeshInstance3D.new()
var ways: Array[Vector3] = []

func setup(start: Vector3, to: Vector3, far: float) -> void:
	from = start
	landing = to
	reach = far
	position = from
	var paints := {}
	var tray := Decor.place(self,preload("res://art/popcorn.glb"),paints,{"Gloss":{"glow":.22,"velvet":.35},"Snow":{"glow":.16,"velvet":.30,"rough":.7}})
	grain = tray.find_child("Kernel",true,false)
	puffed = tray.find_child("Popped",true,false)
	skin = Decor.finish("Gloss",{"glow":.22,"velvet":.35})
	for mesh: MeshInstance3D in grain.find_children("*","MeshInstance3D",true,false):
		mesh.material_override = skin
	puffed.hide()
	var bit: Node3D = tray.find_child("Bit",true,false)
	bit.hide()
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = bit.find_children("*","MeshInstance3D",true,false).filter(func(part: MeshInstance3D) -> bool: return part.mesh.surface_get_material(0).resource_name == "Snow")[0].mesh
	many.instance_count = BITS
	bits.multimesh = many
	bits.material_override = paints["Snow"]
	bits.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bits.custom_aabb = AABB(Vector3(-6,-1,-6),Vector3(12,7,12))
	bits.top_level = true
	add_child(bits)
	bits.hide()
	var dice := RandomNumberGenerator.new()
	dice.seed = 21
	for i in BITS:
		var a := i*2.39996
		var out := dice.randf_range(.8,3.4)
		ways.append(Vector3(cos(a)*out,dice.randf_range(2.8,6.2),sin(a)*out))
	var disc := PlaneMesh.new()
	disc.size = Vector2.ONE*2.
	ring.mesh = disc
	wave.shader = preload("res://pop_ring.gdshader")
	ring.material_override = wave
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.top_level = true
	add_child(ring)
	ring.hide()
	flash.light_color = Color("ffd890")
	flash.omni_range = 5.
	flash.light_energy = 0.
	add_child(flash)
	var small := PlaneMesh.new()
	small.size = Vector2(.86,.86)
	pool.mesh = small
	var light := ShaderMaterial.new()
	light.shader = preload("res://halo.gdshader")
	light.set_shader_parameter("hue",Vector3(1.,.74,.20))
	pool.material_override = light
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool.top_level = true
	add_child(pool)
	pool.hide()
	made.emit("kernel_throw")

func waiting() -> bool:
	return state in [State.FLY,State.LIE]

func girth() -> Vector3:
	return Vector3.ONE*.36 if state == State.LIE or state == State.FLY and clock > .25 else Vector3.ZERO

func heat() -> void:
	if not waiting():
		return
	if state == State.FLY:
		landing = Vector3(position.x,0.,position.z)
	state = State.HOT
	clock = 0.
	made.emit("kernel_heat")

# True when nothing of it is left.
func advance(dt: float) -> bool:
	clock += dt
	match state:
		State.FLY:
			var t := minf(1.,clock/FLIGHT)
			position = from.lerp(landing+Vector3.UP*.20,t)+Vector3.UP*4.*.62*t*(1.-t)
			grain.rotation = Vector3(t*9.,t*3.,t*5.)
			grain.scale = Vector3.ONE*lerpf(.5,1.,t)
			if t >= 1.:
				state = State.LIE
				clock = 0.
				made.emit("kernel_land")
		State.LIE:
			# One bounce, and then it stands on its tip and turns.
			var b := minf(1.,clock/.36)
			position = landing+Vector3.UP*(.24+.22*4.*b*(1.-b)+.02*sin(clock*2.4))
			grain.rotation = Vector3(0.,clock*1.4,.30*sin(b*PI)*(1.-b))
			grain.scale = Vector3.ONE*1.05
			pool.show()
			pool.global_position = landing+Vector3.UP*.035
			pool.scale = Vector3.ONE*smoothstep(0.,.3,clock)
		State.HOT:
			var t := clock/HEAT
			pool.show()
			pool.global_position = landing+Vector3.UP*.035
			position = landing+Vector3.UP*(.26+.10*absf(sin(t*t*17.)))
			grain.scale = Vector3.ONE*(1.05+.75*t*t+.06*sin(t*t*40.))
			skin.set_shader_parameter("glow",.22+2.2*t*t)
			skin.set_shader_parameter("dye",Basis(Vector3(1.+.6*t,0,0),Vector3(0,1.-.45*t,0),Vector3(0,0,1.-.6*t)))
			flash.light_energy = 1.4*t
			if clock >= HEAT:
				state = State.POP
				clock = 0.
				grain.hide()
				pool.hide()
				puffed.show()
				bits.show()
				ring.show()
				ring.global_position = landing+Vector3.UP*.06
				made.emit("corn_pop")
				popped.emit(landing)
		State.POP:
			burst()
	return state == State.POP and clock >= LAST

func burst() -> void:
	position = landing+Vector3.UP*.55
	var t := clock/.42
	puffed.visible = t < 1.
	puffed.scale = Vector3.ONE*maxf(.001,(1.+.35*sin(PI*minf(1.,t*1.6)))*3.6*smoothstep(0.,.20,t)*(1.-smoothstep(.62,1.,t)))
	puffed.rotation = Vector3(t*.6,t*1.4,0.)
	flash.light_energy = 6.*(1.-smoothstep(0.,.5,t))+0.
	ring.visible = clock < .55
	ring.scale = Vector3.ONE*reach*1.12
	wave.set_shader_parameter("t",clock/.55)
	bits.visible = clock > .10
	for i in BITS:
		var v := ways[i]*(reach/2.1)
		var land := (v.y+sqrt(v.y*v.y+2.*10.5*.5))/10.5
		var u := minf(maxf(0.,clock-.10),land)
		var at := landing+Vector3.UP*.55+v*u-Vector3.UP*5.25*u*u
		at.y = maxf(at.y,.07)
		var size := (.62+.50*fposmod(i*.618,1.))*smoothstep(0.,.10,clock-.10)*(1.-smoothstep(2.2,LAST-.1,clock+.4*fposmod(i*.37,1.)))
		bits.multimesh.set_instance_transform(i,Transform3D(Basis.from_euler(Vector3(i+u*7.,i*2.,u*5.)).scaled(Vector3.ONE*maxf(.001,size)),at))
