extends RefCounted
# Shared nerves for every creature: a predator with all the time in the world.
# Everything eases in and out. Nothing shakes, and nothing changes its mind halfway.
# This only drives poses and faces. Hit areas, paths and attack timing live in each creature's own script.

# A critically damped follower: it speeds up gently, slows down gently and never overshoots.
class Ease:
	var at := 0.
	var speed := 0.
	func _init(start := 0.) -> void:
		at = start
	func to(goal: float, time: float, dt: float) -> float:
		var w := 2./maxf(.001,time)
		var x := w*dt
		var k := 1./(1.+x+.48*x*x+.235*x*x*x)
		var gap := at-goal
		var push := (speed+w*gap)*dt
		speed = (speed-w*push)*k
		at = goal+(gap+push)*k
		return at
	func put(value: float) -> void:
		at = value
		speed = 0.

var rng := RandomNumberGenerator.new()
var age := 0.
var wait := 2.2
var hunger := 0.    # 1 when the player is down to the last heart
var rage := 0.      # 0 stalking, 1 about to strike
var laugh := 0.     # seconds of gloating left
var fury := 0.      # seconds of anger left after a miss or a hit
var pain := 0.
var cock := 0.      # sideways tilt of the head
var cock_to := 0.
var grin := 0.      # how far the smile has crept across the face
var grin_to := 0.
var jaw := 0.
var lids := .4      # 0 wide open, 1 shut
var squint := 0.    # lower lids
var scowl := .42    # slant of the upper lids
var slit := .46     # width of the pupils
var glow := 0.
var heave := 0.     # slow breathing, -1 to 1
var tracks := {}

func _init(number := 1) -> void:
	rng.seed = number
	age = number*1.7

func ease_to(name: String, goal: float, time: float, dt: float) -> float:
	if not tracks.has(name):
		tracks[name] = Ease.new(goal)
	return tracks[name].to(goal,time,dt)

func reset() -> void:
	tracks.clear()
	rage = 0.
	laugh = 0.
	fury = 0.
	pain = 0.
	jaw = 0.
	glow = 0.
	cock_to = 0.
	grin_to = 0.
	tracks["lids"] = Ease.new(1.)
	lids = 1.
	wait = 1.8

func gloat(seconds := 1.) -> void:
	laugh = maxf(laugh,seconds)
	fury = 0.

func seethe(seconds := .6) -> void:
	fury = maxf(fury,seconds)
	laugh = 0.

func wound() -> void:
	pain = .22
	seethe(1.1)
	# The blow turns the head once; it comes back slowly.
	if tracks.has("cock"):
		tracks["cock"].speed = 2.1*(1. if cock <= 0. else -1.)

func advance(dt: float, threat := 0., strike := 0.) -> void:
	age += dt
	laugh = maxf(0.,laugh-dt)
	fury = maxf(0.,fury-dt)
	pain = maxf(0.,pain-dt)
	heave = sin(age*1.05)
	rage = ease_to("rage",maxf(threat,strike),.12 if maxf(threat,strike) > rage else .42,dt)
	# Hold one pose for seconds at a time, then drift into the next.
	wait -= dt*(1.+.4*hunger)
	if wait <= 0.:
		cock_to = 0. if absf(cock_to) > .01 and rng.randf() < .55 else rng.randf_range(.10,.21)*(1. if rng.randf() < .5 else -1.)
		grin_to = rng.randf_range(.55,.95) if rng.randf() < .45+.35*hunger else 0.
		wait = rng.randf_range(2.4,4.6)
	cock = ease_to("cock",cock_to*(1.-rage),.62,dt)
	# A slow reptile blink every few seconds.
	var beat := fposmod(age,5.7)
	var blink := smoothstep(0.,.20,beat)*(1.-smoothstep(.30,.68,beat))*(1.-rage)
	var angry := maxf(threat,smoothstep(0.,.3,fury))
	var lid_to := .40-.05*hunger
	var squint_to := .12
	var scowl_to := .42
	if pain > 0.:
		lid_to = .06
		scowl_to = .10
	elif strike > 0.:
		lid_to = .20
		scowl_to = .62
	elif laugh > 0.:
		lid_to = .54
		squint_to = .55
		scowl_to = .30
	else:
		lid_to = lerpf(lid_to,.52,angry)
		squint_to = lerpf(squint_to,.40,angry)
		scowl_to = lerpf(scowl_to,.64,angry)
	var quick := .07 if pain > 0. or strike > 0. else .26
	lids = maxf(ease_to("lids",lid_to,quick,dt),blink)
	squint = ease_to("squint",squint_to,quick*1.2,dt)
	scowl = ease_to("scowl",scowl_to,quick*1.2,dt)
	slit = ease_to("slit",.95 if pain > 0. else lerpf(.46,.20,rage),.20,dt)
	glow = ease_to("glow",rage,.22,dt)
	var smile := maxf(maxf(grin_to,rage),maxf(smoothstep(0.,.3,laugh),.75*smoothstep(0.,.3,fury)))
	grin = ease_to("grin",smile,.14 if rage > .2 else (.38 if laugh > 0. or fury > 0. else .95),dt)
	# The jaw drops while it takes aim, gapes for the strike and closes without hurry.
	var bite := maxf(strike,.34*threat)
	if laugh > 0.:
		bite = maxf(bite,.20)
	jaw = ease_to("jaw",bite,.07 if strike > 0. else (.20 if threat > 0. else .36),dt)
