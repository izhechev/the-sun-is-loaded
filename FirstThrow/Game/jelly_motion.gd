extends RefCounted

signal hopped
signal warned
signal lunged
signal resolved(connected: bool)

enum Phase { IDLE, WATCH, CROUCH, HOP, SETTLE, WARNING, LUNGE, RECOVER }

const Footwork := preload("res://footwork.gd")
const HOP_TIME := .78
const WARN_TIME := .55
const LUNGE_TIME := .28
const RETURN_TIME := .63
const REACH := 2.12
const HALF_WIDTH := .69

var phase := Phase.IDLE
var side := 0.
var home: Vector3
var position: Vector3
var origin: Vector3
var landing: Vector3
var locked: Vector3
var destination: Vector3
var age := .0
var duration := 1.
var hops := 0
var sign_x := 1.
var crouch := .0
var tilt := .0
var tension := .0
var dash := .0
var recovery_scale := 1.

func setup(start: Vector3, lane := 0.) -> void:
	side = lane
	phase = Phase.IDLE
	age = 0.
	hops = 0
	dash = 0.
	crouch = 0.
	tilt = 0.
	tension = 0.
	home = start
	position = home
	landing = home
	locked = home

func begin(aim: Vector3) -> void:
	# Leave the room peaceful until the player chooses to make a throw.
	if phase == Phase.IDLE:
		sign_x = -1. if aim.x > home.x+.18 else 1.
		enter(Phase.WATCH,.43)

func enter(state: Phase, length: float) -> void:
	phase = state
	age = .0
	duration = length
	origin = position

func progress() -> float:
	return clampf(age/duration,.0,1.)

func charging() -> bool:
	return phase == Phase.WARNING or phase == Phase.LUNGE

func advance(dt: float, viewer: Vector3, player_height: float) -> void:
	if phase == Phase.IDLE:
		return
	age += dt
	var t := progress()
	var eased := smoothstep(.0,1.,t)
	match phase:
		Phase.WATCH:
			crouch = .0
			if t >= 1.:
				enter(Phase.CROUCH,.18)
		Phase.CROUCH:
			crouch = eased
			position.y = origin.y-.21*eased
			tilt = -.10*sign_x*eased
			if t >= 1.:
				var spread := 1.16 if hops%3 != 1 else 1.01
				landing = home+Vector3(sign_x*spread,-.22,-1.47)
				if side != 0.:
					landing = home + Vector3(side*(.36 if hops%2==0 else -.24),-.18,-.82 if hops%2==0 else -.14)
				enter(Phase.HOP,HOP_TIME)
				hopped.emit()
		Phase.HOP:
			crouch = 1.-smoothstep(.0,.21,t)
			tilt = -.18*sign_x*sin(PI*t)
			position = origin.lerp(landing,eased)
			position.y += 4.*.99*t*(1.-t)
			if t >= 1.:
				hops += 1
				sign_x *= -1.
				position = landing
				enter(Phase.SETTLE,.53 if hops==1 else .31)
		Phase.SETTLE:
			crouch = .6*sin(t*PI)*exp(-t*2.7)
			position.y = landing.y-.18*crouch
			if t >= 1.:
				# Freeze the player's location while the warning is visible.
				locked = viewer
				destination = Vector3(locked.x,1.39,locked.z-REACH)
				enter(Phase.WARNING,WARN_TIME)
				warned.emit()
		Phase.WARNING:
			crouch = eased
			tension = minf(1.,t*3.)
			position = origin+Vector3(0.,-.23,-.27)*eased
			if t >= 1.:
				enter(Phase.LUNGE,LUNGE_TIME)
				lunged.emit()
		Phase.LUNGE:
			dash = smoothstep(.0,.94,t)
			crouch = 1.-smoothstep(.0,.54,t)
			position = origin.lerp(destination,t*t*(2.-t))
			position.y += .16*sin(PI*t)
			# One contact opportunity, even if the player walks into the charge.
			if position.z >= viewer.z-REACH or t >= 1.:
				var at_front := minf(viewer.z-REACH,destination.z)
				var fraction := clampf((at_front-origin.z)/(destination.z-origin.z),0.,1.)
				position.x = lerpf(origin.x,destination.x,fraction)
				position.z = at_front
				var close := viewer.z <= locked.z+.6
				var aligned := absf(viewer.x-position.x)<HALF_WIDTH
				recovery_scale = dash
				enter(Phase.RECOVER,RETURN_TIME)
				resolved.emit(close and aligned and player_height<Footwork.CLEARANCE)
		Phase.RECOVER:
			var retreat := 1.-pow(1.-t,2.1)
			position = origin.lerp(landing,retreat)
			position.y += .35*sin(PI*t)
			tension = 1.-smoothstep(.0,.43,t)
			dash = (1.-retreat)*recovery_scale
			if t >= 1.:
				position = landing
				enter(Phase.WATCH,[.92,.68,1.14,.77][hops%4])
