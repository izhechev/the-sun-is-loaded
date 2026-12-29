extends "res://weapon.gd"
# Yana's yo-yo. As long as you hold the button it stays out there, spins where you look and grinds away at whoever it touches.
# Let go, and it comes home and hits once more on the way.
enum { OUT, SPIN, HOME }
const OUTWARD := .30
const HOLD := 2.5           # longer than this it can't stay out
const HOMEWARD := .34
const TICK := .26           # it hits everybody it touches this often
const CHASE := 6.5          # how fast it follows your eyes
const THICK := .34
const FRONT := .62          # so far in front of where you look
var state := OUT
var clock := 0.
var held := true
var flier := Flier.new()
var waits := {}             # by seat, until it hurts again
var disc: Node3D
var light := OmniLight3D.new()
var grip := Vector3.ZERO
var start_at := Vector3.ZERO
var goal := Vector3.ZERO
var turned := 0.
var hum := 0.

func _ready() -> void:
	share = Vector2(.27,0.)
	share_back = Vector2(0.,.50)
	disc = thing("Yoyo")
	add_child(disc)
	light.light_color = Color("ff9ac8")
	light.light_energy = 1.2
	light.omni_range = 2.
	add_child(light)
	set_trail()
	hide()

func launch(hand: Vector3, aim: Vector3, _yaw := 0.) -> void:
	if active:
		return
	state = OUT
	clock = 0.
	elapsed = 0.
	held = true
	active = true
	out_hit = false
	back_hit = false
	flier.forget()
	waits.clear()
	grip = hand
	start_at = hand
	goal = near(aim)
	position = hand
	show()

func steer(aim: Vector3) -> void:
	if active:
		goal = near(aim)

# It spins in front of somebody, not inside of them, where you couldn't see it.
func near(aim: Vector3) -> Vector3:
	return aim.move_toward(grip,FRONT)

func let_go() -> void:
	held = false

func left() -> float:
	if not active:
		return 0.
	return ({OUT:OUTWARD-clock+HOMEWARD,SPIN:HOMEWARD+(HOLD-clock if held else 0.),HOME:HOMEWARD-clock}[state] as float)/pace

func advance(dt: float, hand: Vector3, from: Array, to: Array, sizes: Array) -> void:
	if not active:
		return
	var own := dt*pace
	clock += own
	elapsed += own
	grip = hand
	var start := position
	match state:
		OUT:
			var t := minf(1.,clock/OUTWARD)
			position = start_at.lerp(goal,1.-pow(1.-t,2.2))
			if t >= 1.:
				state = SPIN
				clock = 0.
				hum = 0.
		SPIN:
			position = position.move_toward(goal,CHASE*own)
			hum -= own
			if hum <= 0.:
				hum = .21
				made.emit("yoyo_spin")
			if not held or clock >= HOLD:
				state = HOME
				clock = 0.
				start_at = position
				flier.inside.clear()
				made.emit("yoyo_home")
		HOME:
			var t := minf(1.,clock/HOMEWARD)
			position = start_at.lerp(hand,t*t)
			if t >= 1.:
				active = false
				hide()
				caught.emit()
				return
	position.y = maxf(.26,position.y)
	turned += own*(26. if state == SPIN else 17.)
	disc.rotation = Vector3(0.,.55+.25*sin(turned*.21),turned)
	scale = Vector3.ONE*lerpf(.3,1.15*girth,smoothstep(0.,.18,elapsed) if state != HOME else 1.-pow(clock/HOMEWARD,2.))
	var heads := false       # one of a boss's seats has been hurt just now
	for seat in sizes.size():
		waits[seat] = maxf(0.,waits.get(seat,0.)-own)
	for seat in sizes.size():
		if sizes[seat] == Vector3.ZERO:
			continue
		var radii: Vector3 = sizes[seat]+Vector3.ONE*THICK*girth
		if state == HOME:
			graze(flier,start,position,from[seat],to[seat],radii,true,seat)
			continue
		var near := Geometry3D.get_closest_point_to_segment(Vector3.ZERO,(start-from[seat])/radii,(position-to[seat])/radii)
		if near.length_squared() > 1. or waits[seat] > 0. or seat in once and (heads or once.any(func(other: int) -> bool: return waits.get(other,0.) > 0.)):
			continue
		waits[seat] = TICK
		heads = heads or seat in once
		at = position
		touch(false,seat)

func draw_tail() -> void:
	trail.clear_surfaces()
	# The string, and what the spinning leaves in the air.
	var line := PackedVector3Array()
	for i in 13:
		var u := i/12.
		line.append(position.lerp(grip,u)+Vector3.UP*(.16*sin(PI*u)*(-1. if state == SPIN else .4)+.03*sin(u*22.+turned)*(1.-u)))
	stripe(line,.018,Color("fffbe8"),Color("ffe9c8"),1.4)
	if state == SPIN:
		for k in 2:
			var ring := PackedVector3Array()
			for i in 15:
				var a := turned*.7+k*PI-i*.16
				ring.append(position+Vector3(cos(a)*.40,sin(a)*.40,.12*sin(a*.5))*girth)
			stripe(ring,.045,Color("fff0b0"),Color("ff5a9a"),.8)
