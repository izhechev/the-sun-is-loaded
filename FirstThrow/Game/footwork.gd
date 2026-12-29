extends RefCounted

signal jumped
signal landed

const EYE_HEIGHT := 2.0
const JUMP_HEIGHT := 1.12
const AIR_TIME := .96
const BUMP_DURATION := .30
const BUMP_DISTANCE := .64
const CLEARANCE := .34
const TOP := 1.9            # the ceiling

var springs := 0           # how many more times you can jump while you are in the air
var glide := 0.            # how much slower you fall while you hold the key, with a feather
var hold := 1.             # how much of a push reaches you
var bounces := 0           # and how many of them you have used
var lift := 0.             # how high you were when you last jumped
var height := 0.
var airborne := false
var air_time := 0.
var buffer := 0.
var push_time := BUMP_DURATION
var push := Vector2.ZERO

func request_jump() -> void:
	if not airborne:
		bounces = 0
		launch()
	elif lift == 0. and AIR_TIME-air_time < .095:
		buffer = .10
	elif bounces < springs:
		bounces += 1
		launch(height)

func launch(from := 0.) -> void:
	lift = from
	air_time = 0.
	buffer = 0.
	airborne = true
	jumped.emit()

# Both feet on the ground, in a new room.
func reset() -> void:
	airborne = false
	buffer = 0.
	height = 0.
	lift = 0.
	push_time = BUMP_DURATION

# `back` is -1 to push you forward instead.
func bump(side: float, back := 1.) -> void:
	push_time = 0.
	push = Vector2(clampf(side,-.4,.4),back).normalized()*BUMP_DISTANCE*hold

func advance(dt: float) -> Vector2:
	buffer = maxf(.0,buffer-dt)
	if airborne:
		air_time += dt/(1.+glide if air_time > AIR_TIME*.5 else 1.)
		var t := air_time/AIR_TIME
		height = minf(TOP,lift+4.*JUMP_HEIGHT*t*(1.-t))
		# From up in the air it takes longer to come down.
		if t >= 1. and height <= .0001:
			height = 0.
			lift = 0.
			airborne = false
			landed.emit()
			if buffer > .0:
				bounces = 0
				launch()
	if push_time >= BUMP_DURATION:
		return Vector2.ZERO
	# Integrate the easing curve so a slower frame does not change the distance.
	var before := push_time/BUMP_DURATION
	push_time = minf(BUMP_DURATION,push_time+dt)
	var after := push_time/BUMP_DURATION
	return push*(pow(1.-before,3.)-pow(1.-after,3.))
