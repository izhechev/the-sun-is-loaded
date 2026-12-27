extends RefCounted

signal jumped
signal landed

const EYE_HEIGHT := 2.0
const JUMP_HEIGHT := 1.12
const AIR_TIME := .96
const BUMP_DURATION := .30
const BUMP_DISTANCE := .64
const CLEARANCE := .34

var height := 0.
var airborne := false
var air_time := 0.
var buffer := 0.
var push_time := BUMP_DURATION
var push := Vector2.ZERO

func request_jump() -> void:
	if not airborne:
		launch()
	elif AIR_TIME-air_time < .095:
		buffer = .10

func launch() -> void:
	air_time = 0.
	buffer = 0.
	airborne = true
	jumped.emit()

# `back` is -1 to push you forward instead.
func bump(side: float, back := 1.) -> void:
	push_time = 0.
	push = Vector2(clampf(side,-.4,.4),back).normalized()*BUMP_DISTANCE

func advance(dt: float) -> Vector2:
	buffer = maxf(.0,buffer-dt)
	if airborne:
		air_time = minf(AIR_TIME,air_time+dt)
		var t := air_time/AIR_TIME
		height = 4.*JUMP_HEIGHT*t*(1.-t)
		if air_time >= AIR_TIME:
			height = 0.
			airborne = false
			landed.emit()
			if buffer > .0:
				launch()
	if push_time >= BUMP_DURATION:
		return Vector2.ZERO
	# Integrate the easing curve so a slower frame does not change the distance.
	var before := push_time/BUMP_DURATION
	push_time = minf(BUMP_DURATION,push_time+dt)
	var after := push_time/BUMP_DURATION
	return push*(pow(1.-before,3.)-pow(1.-after,3.))
