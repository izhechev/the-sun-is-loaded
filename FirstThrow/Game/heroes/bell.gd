extends "res://weapon.gd"
# Zvanko's bell. It flies in a high arc, rings where it lands, and everybody close to it feels it. Then the echo comes, and it goes further.
enum { FLY, RING, HOME }
const FLIGHT := .62
const ECHO := .40           # so long after it has rung
const REST := .58           # and then it comes home
const HOMEWARD := .44
const REACH := 1.05
const FURTHER := 1.25       # so much further goes the echo
const THICK := .25
var state := FLY
var clock := 0.
var echoed := false
var struck := -1            # whom it has hit in the air, if anybody
var gong: Node3D
var light := OmniLight3D.new()
var waves: Array[MeshInstance3D] = []
var from_hand := Vector3.ZERO
var landing := Vector3.ZERO
var spot := Vector3.ZERO    # where it has rung

func _ready() -> void:
	share = Vector2(.88,0.)
	share_back = Vector2(0.,.62)
	gong = thing("Bell")
	add_child(gong)
	light.light_color = Color("ffd27a")
	light.light_energy = 1.4
	light.omni_range = 2.4
	add_child(light)
	for i in 3:
		var hoop := TorusMesh.new()
		hoop.inner_radius = .955
		hoop.outer_radius = 1.
		hoop.rings = 56
		hoop.ring_segments = 10
		var wave := MeshInstance3D.new()
		wave.mesh = hoop
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://heroes/sound_wave.gdshader")
		wave.material_override = paint
		wave.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wave.top_level = true
		add_child(wave)
		wave.hide()
		waves.append(wave)
	set_trail()
	hide()

func launch(hand: Vector3, aim: Vector3, _yaw := 0.) -> void:
	if active:
		return
	from_hand = hand
	landing = aim
	state = FLY
	clock = 0.
	elapsed = 0.
	echoed = false
	struck = -1
	active = true
	out_hit = false
	back_hit = false
	position = hand
	show()
	gong.show()

func arc(t: float) -> Vector3:
	return from_hand.lerp(landing,t)+Vector3.UP*4.*(.35+.075*from_hand.distance_to(landing))*t*(1.-t)

func left() -> float:
	if not active:
		return 0.
	return ({FLY:FLIGHT-clock+REST+HOMEWARD,RING:REST-clock+HOMEWARD,HOME:HOMEWARD-clock}[state] as float)/pace

func advance(dt: float, hand: Vector3, from: Array, to: Array, sizes: Array) -> void:
	if not active:
		return
	clock += dt*pace
	elapsed += dt*pace
	match state:
		FLY:
			var start := position
			var t := minf(1.,clock/FLIGHT)
			position = arc(t)
			gong.rotation = Vector3(-7.*t,0.,.6*sin(t*9.))
			scale = Vector3.ONE*lerpf(.3,1.15*girth,smoothstep(0.,.3,t))
			for seat in sizes.size():
				if sizes[seat] == Vector3.ZERO:
					continue
				var radii: Vector3 = sizes[seat]+Vector3.ONE*THICK*girth
				var near := Geometry3D.get_closest_point_to_segment(Vector3.ZERO,(start-from[seat])/radii,(position-to[seat])/radii)
				if near.length_squared() <= 1.:
					struck = seat
					break
			if struck >= 0 or t >= 1.:
				state = RING
				clock = 0.
				spot = position
				made.emit("bell_ring")
				ring(false,to,sizes)
		RING:
			# It swings where it is and the air trembles.
			var swing := exp(-clock*3.4)
			gong.rotation = Vector3(.9*sin(clock*21.)*swing,0.,.35*sin(clock*17.)*swing)
			position = spot+Vector3.UP*.16*absf(sin(clock*9.))*swing
			if not echoed and clock >= ECHO:
				echoed = true
				made.emit("bell_echo")
				ring(true,to,sizes)
			if clock >= REST:
				state = HOME
				clock = 0.
				spot = position
		HOME:
			var t := minf(1.,clock/HOMEWARD)
			position = spot.lerp(hand,t*t)+Vector3.UP*.9*sin(PI*t)*(1.-t)
			gong.rotation = Vector3(t*9.,0.,0.)
			scale = Vector3.ONE*lerpf(1.15*girth,.28,t*t)
			if t >= 1.:
				active = false
				hide()
				caught.emit()
				return
	light.light_energy = 1.4+(5.*exp(-clock*7.) if state == RING else 0.)
	for i in waves.size():
		# Two rings run out of it when it rings, and one more with the echo.
		var u := (clock-(ECHO if i == 2 else .09*i))/.46 if state == RING else (clock+REST-ECHO)/.46 if state == HOME and i == 2 else -1.
		waves[i].visible = u >= 0. and u < 1.
		if waves[i].visible:
			var far := REACH*girth*(FURTHER if i == 2 else 1.)+.55
			waves[i].global_position = spot
			waves[i].scale = Vector3.ONE*maxf(.01,far*(1.-pow(1.-u,2.2)))
			waves[i].rotation = [Vector3.ZERO,Vector3(PI*.5,0.,0.),Vector3(.5,0.,.4)][i]
			waves[i].material_override.set_shader_parameter("fade",1.-u)
			waves[i].material_override.set_shader_parameter("echo",1. if i == 2 else 0.)

# Everybody who is close enough. A boss is hit only once, and if it flew straight into his mouth, then there.
func ring(again: bool, to: Array, sizes: Array) -> void:
	var reach := REACH*girth*(FURTHER if again else 1.)
	var gaps := {}
	for seat in sizes.size():
		if sizes[seat] != Vector3.ZERO:
			var gap: float = (to[seat]-spot).length()-maxf(sizes[seat].x,sizes[seat].z)
			if seat == struck or gap <= reach:
				gaps[seat] = -9. if seat == struck and not again else gap
	var heads := gaps.keys().filter(func(seat: int) -> bool: return seat in once and (seat != 1 or seat == struck and not again))
	heads.sort_custom(func(a: int, b: int) -> bool: return gaps[a] < gaps[b])
	for seat in gaps:
		if seat not in once or heads and seat == heads[0]:
			at = spot
			touch(again,seat)

func stop() -> void:
	super()
	for wave in waves:
		wave.hide()

func draw_tail() -> void:
	trail.clear_surfaces()
	if state != FLY:
		return
	var places := PackedVector3Array()
	var t := minf(1.,clock/FLIGHT)
	for i in 19:
		places.append(arc(maxf(0.,t-.34*i/18.)))
	stripe(places,.12*girth,Color("fff0c0"),Color("e8862a"),.85)
