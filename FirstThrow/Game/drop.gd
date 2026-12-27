extends Node3D
const Goods := preload("res://goods.gd")
const Health := preload("res://health.gd")
const RELEASE := .47   # when it comes flying out
var trip := 1
var kind := 0
var origin: Vector3
var landing: Vector3
var age := 0.
var item := Node3D.new()
var label: Label3D

func setup(level: int, type: int, at: Vector3, to: Vector3, pill_name: String) -> void:
	trip = level
	kind = type
	origin = at
	landing = to
	position = at
	add_child(item)
	item.add_child(Goods.make(kind,Health.NAMES.find(pill_name)+1))
	if kind >= 2:
		var text := Label3D.new()
		text.text = ["Twinflare","Shield",pill_name][kind-2]
		text.font = preload("res://art/type/fredoka_name.tres")
		text.font_size = 44
		text.pixel_size = .0028
		text.outline_size = 16
		# Drawn after the portals, which would otherwise cover the dark edge.
		text.outline_render_priority = 4
		text.render_priority = 5
		text.outline_modulate = Color("1d1747")
		text.modulate = Goods.HUES[kind].lerp(Color.WHITE,.55)
		text.position.y = .43
		text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(text)
		label = text
	var pool := MeshInstance3D.new()
	var disc := PlaneMesh.new()
	disc.size = Vector2(.78,.78)
	pool.mesh = disc
	var light := ShaderMaterial.new()
	light.shader = preload("res://halo.gdshader")
	var hue: Color = Goods.HUES[kind]
	light.set_shader_parameter("hue",Vector3(hue.r,hue.g,hue.b))
	pool.material_override = light
	pool.position.y = .035
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pool)

func advance(dt: float, viewer: Vector3, walked: bool) -> bool:
	age += dt
	var t := smoothstep(RELEASE,1.04,age)
	position = origin.lerp(landing,t)
	item.position.y = sin(t*PI)*.74 + t*(1.17+.045*sin(1.9*age))
	# A slow, full turn, so every side gets seen.
	item.rotation.y = age*1.25 if kind != 1 else .62*sin(age*1.3)
	if label:
		label.position.y = item.position.y+.36
	var delta := Vector2(viewer.x-landing.x,viewer.z-landing.z)
	var near := delta.length()
	var size := .85*smoothstep(.43,.64,age)*clampf(near*.64,.22,1.)
	scale = Vector3.ONE*maxf(.001,size)
	return walked and t >= 1. and near < (1.18 if trip >= 3 else 1.02)

# At the bottom edge of the screen the hint needs the room, and the thing itself is out of sight by then.
func quiet_name(camera: Camera3D) -> void:
	if not label:
		return
	var room := camera.get_viewport().get_visible_rect().size.y-80.-camera.unproject_position(label.global_position).y
	label.modulate.a = smoothstep(14.,60.,room)
	label.outline_modulate.a = label.modulate.a
