extends Node3D

signal booped(returning: bool, seat: int)
signal caught

const Shapes = preload("res://shapes.gd")
const OUT_SECONDS := 1.02
const BACK_SECONDS := .94
const DURATION := OUT_SECONDS + BACK_SECONDS

var active := false
var grip: Vector3
var center: Vector3
var turnaround: Vector3
var release_point: Vector3
var out_hit := false       # it has hit somebody on its way out
var back_hit := false      # and on its way back
var out_hits := {}         # whom, by seat. Everybody can be hit once on each way
var back_hits := {}
var touching := {}         # who it is inside of right now
var once := []             # it hits only one of these seats on each way: the boss's head, his open mouth, and his other heads
var girth := 1.            # how big it is
var pace := 1.             # how fast time runs for it
var elapsed := 0.0
var halo: MeshInstance3D
var trail := ImmediateMesh.new()
var ribbon := MeshInstance3D.new()

var hot := ShaderMaterial.new()
var rim := ShaderMaterial.new()
var fire := ShaderMaterial.new()
var light := OmniLight3D.new()

func _ready() -> void:
	var core := Shapes.ball(self,Vector3.ZERO,.235,"ffb824")
	core.mesh.radial_segments = 48
	core.mesh.rings = 24
	hot.shader = preload("res://sun_core.gdshader")
	core.material_override = hot
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := TorusMesh.new()
	ring.rings = 56
	ring.ring_segments = 14
	ring.inner_radius = .222
	ring.outer_radius = .318
	halo = Shapes.model(self,ring,Vector3.ZERO,"fff1a4")
	rim.shader = hot.shader
	rim.set_shader_parameter("brass",1.)
	halo.material_override = rim
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ray := CylinderMesh.new()
	ray.top_radius = .008
	ray.bottom_radius = .050
	ray.height = .13
	ray.radial_segments = 14
	for i in 10:
		var a := i*TAU/10.
		var spike := Shapes.model(halo,ray,Vector3(cos(a),0,sin(a))*(.358 if i%2 == 0 else .345),"ffc846")
		spike.scale.y = 1. if i%2 == 0 else .76
		spike.rotation = Vector3(0.,-a,-PI*.5)
		spike.material_override = rim
		spike.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gradient := QuadMesh.new()
	gradient.size = Vector2(1.59,1.59)
	var corona := Shapes.model(self,gradient,Vector3.ZERO,"ffc557")
	fire.shader = preload("res://corona.gdshader")
	corona.material_override = fire
	corona.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light.light_color = Color("ffac2d")
	light.light_energy = 2.
	light.omni_range = 2.12
	add_child(light)
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://contrail.gdshader")
	ribbon.top_level = true
	ribbon.mesh = trail
	ribbon.material_override = paint
	ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ribbon)
	hide()

func set_returning(back: bool) -> void:
	rim.set_shader_parameter("homebound",1. if back else 0.)
	fire.set_shader_parameter("homebound",1. if back else 0.)
	light.light_color = Color("6bfece") if back else Color("ffac2d")

var satellites: Array[MeshInstance3D] = []

func set_powered(powered: bool) -> void:
	if powered and satellites.is_empty():
		for side in [-1,1]:
			var bead := Shapes.ball(self,Vector3(side*.31,0,0),.078,"ffdd64")
			bead.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			bead.material_override.albedo_color = Color(2.4,.74,.18)
			satellites.append(bead)
	for bead in satellites:
		bead.visible = powered

func launch(hand: Vector3, aim: Vector3, yaw := 0.) -> void:
	if active:
		return
	grip = hand
	release_point = hand
	center = aim
	# The flight is committed on click. Only the return bends toward a moving hand.
	var lateral := (center-hand).rotated(Vector3.UP,-yaw).x
	turnaround = center + Vector3(lateral*.18,.18,-1.86).rotated(Vector3.UP,yaw)
	elapsed = 0.
	active = true
	out_hit = false
	back_hit = false
	out_hits.clear()
	back_hits.clear()
	touching.clear()
	set_returning(false)
	trail.clear_surfaces()
	position = grip
	scale = Vector3.ONE*.28
	show()

func distance_at(t: float) -> float:
	var remaining := (OUT_SECONDS-t)/OUT_SECONDS if t<OUT_SECONDS else (t-OUT_SECONDS)/BACK_SECONDS
	return 1.0 - pow(clampf(remaining,0.,1.),1.66)

func path_at(t: float) -> Vector3:
	var d := distance_at(t)
	var back := t >= OUT_SECONDS
	var crossing := center
	if back:
		crossing += (grip-release_point)*.35-Vector3.UP*.19
	var p: Vector3
	if d < .5:
		p = (grip if back else release_point).lerp(crossing,d*2.)
		p.y += sin(TAU*d)*(-.09 if back else .20)
	else:
		p = crossing.lerp(turnaround,d*2.-1.)
		p.y += sin(PI*(d*2.-1.))*(.12 if not back else -.12)
	p.y = maxf(.255,p.y)
	return p

# How long until it is back in your hand.
func left() -> float:
	return (DURATION-elapsed)/pace if active else 0.

func test_contact(start: Vector3, finish: Vector3, body_start: Vector3, body_end: Vector3, radii: Vector3, returning: bool, seat := 0) -> void:
	var hits := back_hits if returning else out_hits
	if hits.has(seat) or seat in once and once.any(func(one: int) -> bool: return hits.has(one)):
		return
	# Sweep in relative space to catch fast crossings of a moving, ellipsoidal body.
	var a := (start-body_start)/radii
	var b := (finish-body_end)/radii
	var nearest := b
	if a.distance_squared_to(b) > .000000001:
		nearest = Geometry3D.get_closest_point_to_segment(Vector3.ZERO,a,b)
	var contact := nearest.length_squared() <= 1.
	var already: bool = touching.get(seat,false)
	touching[seat] = b.length_squared() <= 1.
	if contact and not already:
		if returning:
			back_hit = true
			back_hits[seat] = true
		else:
			out_hit = true
			out_hits[seat] = true
		booped.emit(returning,seat)

# Where everybody was, where they are now, and how big they are, by seat. A size of zero can't be hit.
func advance(dt: float, hand: Vector3, from: Array, to: Array, sizes: Array) -> void:
	if not active:
		return
	grip = hand
	var before := elapsed
	var start := position
	elapsed = minf(elapsed+dt*pace,DURATION)
	position = path_at(elapsed)
	halo.rotation = Vector3(.54+.23*sin(elapsed*9.),elapsed*5.7,.32+.67*sin(4.*elapsed))
	scale = Vector3.ONE*lerpf(.28,girth,smoothstep(.0,.19*maxf(1.,girth),minf(elapsed,DURATION-elapsed)))
	var turning := before < OUT_SECONDS and elapsed >= OUT_SECONDS
	if turning:
		set_returning(true)
	for seat in sizes.size():
		if sizes[seat] != Vector3.ZERO:
			sweep(start,before,from[seat],to[seat],sizes[seat],turning,seat)
	if elapsed >= DURATION:
		active = false
		hide()
		caught.emit()

func sweep(start: Vector3, before: float, a: Vector3, b: Vector3, size: Vector3, turning: bool, seat: int) -> void:
	var radii := size+Vector3.ONE*.235*scale.x
	if turning:
		var mid := a.lerp(b,(OUT_SECONDS-before)/(elapsed-before))
		test_contact(start,turnaround,a,mid,radii,false,seat)
		touching[seat] = ((turnaround-mid)/radii).length_squared() <= 1.
		test_contact(turnaround,position,mid,b,radii,true,seat)
	else:
		test_contact(start,position,a,b,radii,before>=OUT_SECONDS,seat)

func draw_tail() -> void:
	trail.clear_surfaces()
	var returning := elapsed >= OUT_SECONDS
	var tip := Color("bdffe3") if returning else Color("fff3a1")
	var base := Color("18c8ad") if returning else Color("ff7114")
	var flight := minf(elapsed,.38)
	var taper := smoothstep(.0,.09,DURATION-elapsed)
	var to_camera := get_viewport().get_camera_3d().global_position
	# Two fine threads twist around the broader wake, all on the same flight path.
	for line in [0,-1,1]:
		trail.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 25:
			var u := i / 24.0
			var t := elapsed-flight*u
			var point := path_at(t)
			var slope := path_at(t+.001) - path_at(t-.001)
			var across := (to_camera-point).cross(slope).normalized()
			point += across * line * (.089+.064*sin(7.*u+elapsed*11.)) * sin(u*PI) * girth
			var width := (.094 if line == 0 else .024) * pow(1.0-u,.59) * taper * girth
			var tone := tip.lerp(base,u).srgb_to_linear()
			tone.a = (1.-u*u) * (.93 if line == 0 else .68)
			for side in [-1,1]:
				trail.surface_set_color(tone)
				trail.surface_set_uv(Vector2(.5*side+.5,u))
				trail.surface_add_vertex(point + across * side * width)
		trail.surface_end()
	# Short-lived glints are laid out in world space so they keep their depth.
	trail.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 16:
		var u := fposmod(elapsed*2.42+k*.61803,1.)
		var t := elapsed-u*.41
		var point := path_at(maxf(t,.0))
		var a := 8.86*k+u*.52
		point += Vector3(cos(a)*.26,sin(a)*.29+.17*u,cos(1.38*a)*.12)*(.53+u)
		var d := (.032+.008*(k%3))*sin(PI*u)*smoothstep(.0,.08,t)*taper
		var tint := tip.srgb_to_linear()
		tint.a = .92 * sin(PI*u)
		for i in 4:
			var dir := Vector3.RIGHT if i%2 == 0 else Vector3.UP
			if i>=2:
				dir = -dir
			var axis := Vector3(-dir.y,dir.x,0)
			for v in [dir,axis*.26,-axis*.26]:
				trail.surface_set_uv(Vector2(.5,0))
				trail.surface_set_color(tint)
				trail.surface_add_vertex(point+v*d)
	trail.surface_end()
