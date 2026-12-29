extends Node3D
const Goods := preload("res://goods.gd")
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Pills := preload("res://pills.gd")
const RELEASE := .47   # when it comes flying out
const SHOWN := 1.75    # when a treasure has finished rising out of its chest
var trip := 1
var kind := 0
var pill := 0          # which one, if it is one
var on_show := false   # a treasure: it floats over the chest and waits until you walk into it
var origin: Vector3
var landing: Vector3
var age := 0.
var item := Node3D.new()
var high := 1.95       # how far up a treasure rises
var going := -1.       # seconds since you have chosen something else. It flies up and is gone
var label: Label3D
# A dark copy right behind the letters. They have no depth of their own, so the camera would blur them together with whatever is far behind them.
var backing: Label3D
var pool := MeshInstance3D.new()

func setup(level: int, type: int, at: Vector3, to: Vector3, which: int, showing := false) -> void:
	pill = which
	trip = level
	kind = type
	on_show = showing
	origin = at
	landing = to
	position = at
	add_child(item)
	item.add_child(Goods.make(kind,pill))
	var hue := Goods.cap(pill) if kind == Items.PILL else Goods.hue(kind)
	if not on_show and kind not in [Items.COIN,Items.HEART]:
		var text := Label3D.new()
		text.text = Pills.short(pill) if kind == Items.PILL else Items.ALL[kind].name
		text.font = preload("res://art/type/fredoka_name.tres")
		text.font_size = 44
		text.pixel_size = .0028
		text.outline_size = 16
		# Drawn after the portals, which would otherwise cover the dark edge.
		text.outline_render_priority = 4
		text.render_priority = 5
		text.outline_modulate = Color("1d1747")
		text.modulate = hue.lerp(Color.WHITE,.55)
		text.position.y = .43
		text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(text)
		label = text
		if RenderingServer.get_current_rendering_method() != "gl_compatibility":
			backing = text.duplicate()
			backing.modulate = text.outline_modulate
			backing.outline_size = 13
			backing.alpha_cut = Label3D.ALPHA_CUT_DISCARD
			backing.render_priority = 0
			backing.outline_render_priority = -1
			add_child(backing)
	var disc := PlaneMesh.new()
	disc.size = Vector2(.78,.78)
	pool.mesh = disc
	var light := ShaderMaterial.new()
	light.shader = preload("res://halo.gdshader")
	light.set_shader_parameter("hue",Vector3(hue.r,hue.g,hue.b))
	pool.material_override = light
	pool.position.y = .035
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pool)
	pool.visible = not on_show

# `pull` is how far away a magnet starts to draw it in.
func advance(dt: float, viewer: Vector3, walked: bool, pull := 0.) -> bool:
	age += dt
	if going >= 0.:
		going += dt
		item.position.y += dt*(1.2+5.*going)
		item.rotation.y += dt*9.
		item.scale = Vector3.ONE*maxf(.001,1.12*smoothstep(.62,.12,going))
		return false
	if on_show:
		return show_off(viewer,walked)
	var t := smoothstep(RELEASE,1.04,age)
	var delta := Vector2(viewer.x-landing.x,viewer.z-landing.z)
	var drawn := t >= 1. and delta.length() < pull
	if drawn:
		var step := delta.normalized()*minf(delta.length(),dt*lerpf(5.5,1.6,delta.length()/pull))
		landing += Vector3(step.x,0.,step.y)
		delta -= step
	position = origin.lerp(landing,t)
	item.position.y = sin(t*PI)*.74 + t*(1.17+.045*sin(1.9*age))
	# A slow, full turn, so every side gets seen.
	item.rotation.y = age*1.25 if kind != Items.HEART else .62*sin(age*1.3)
	if label:
		label.position.y = item.position.y+.36
	var near := delta.length()
	var size := .85*smoothstep(.43,.64,age)*clampf(near*.64,.22,1.)
	scale = Vector3.ONE*maxf(.001,size)
	return (walked or drawn) and t >= 1. and near < (1.18 if trip >= 3 else 1.02)

func part_ways() -> void:
	on_show = false
	going = 0.

func ready_to_take() -> bool:
	return age >= SHOWN

# It comes up out of the chest, spins, slows down and turns in the light, so that you can see what it is before it is yours.
func show_off(viewer: Vector3, walked: bool) -> bool:
	var t := smoothstep(.32,SHOWN,age)
	position = landing
	item.position.y = lerpf(origin.y,high,t)+.035*sin(1.7*age)*t
	item.rotation.y = -.35+.9*(age-SHOWN)*smoothstep(SHOWN-.4,SHOWN+1.2,age)-9.*pow(1.-t,2.)
	item.scale = Vector3.ONE*maxf(.001,1.12*smoothstep(.30,1.0,age))
	return walked and ready_to_take() and Vector2(viewer.x-landing.x,viewer.z-landing.z).length() < 1.14

# At the bottom edge of the screen the hint needs the room, and the thing itself is out of sight by then.
# A name doesn't stick out from behind the card either, and as long as a treasure shows itself, nothing else has a name.
func quiet_name(camera: Camera3D, hushed := false, card := Rect2()) -> void:
	if not label:
		return
	if backing:
		backing.hide()
	if hushed:
		label.modulate.a = 0.
		label.outline_modulate.a = 0.
		return
	var spot := camera.unproject_position(label.global_position)
	var room := camera.get_viewport().get_visible_rect().size.y-80.-spot.y
	if card.has_area() and absf(spot.x-card.get_center().x) < card.size.x*.5+80.:
		room = minf(room,card.position.y-spot.y)
	label.modulate.a = smoothstep(14.,60.,room)
	label.outline_modulate.a = label.modulate.a
	if backing and label.modulate.a > .97:
		backing.global_position = label.global_position+camera.global_position.direction_to(label.global_position)*.012
		backing.show()
