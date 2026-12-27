extends Node3D
# What the five traps have in common. A trap belongs to a room, not to a monster. It takes its turn between two attacks,
# warns you, strikes and goes home, and it sleeps for good once the room is cleared. The seed says which rooms have one (health.gd).
signal made(sound: String)
signal resolved(hit: bool)

const Decor := preload("res://decor.gd")
const FIRST := 3.4      # seconds of fighting before it wakes up
const EVERY := 5.5      # and between two attacks
enum Phase { REST, WARN, STRIKE, HOME }

var phase := Phase.REST
var clock := 0.         # time in this phase
var times := [0.,1.3,1.5,.8]   # how long each phase lasts; it rests until its turn comes
var wait := FIRST
var armed := false
var struck := false     # it has already touched you in this attack
var held := false       # an eclipse has stopped it
var look := 0           # the look of its room
var crowded := false    # two monsters in the room instead of one
var card := ""          # what the title card says about it
var cues: Array[String] = []   # its sounds; they stop when you leave
var rng := RandomNumberGenerator.new()

# You walk in. In a room that is already cleared it lies there and does nothing.
func arm(face: int, awake := true, pair := false) -> void:
	look = face
	crowded = pair
	armed = awake
	struck = false
	held = false
	wait = FIRST
	dress()
	show()
	go(Phase.REST)
	pose(0.,Vector3.ZERO)

func leave() -> void:
	armed = false
	phase = Phase.REST
	hide()

# Nobody is left to catch, or nobody to fight. An attack that is on its way breaks off.
func retire() -> void:
	armed = false
	if busy():
		go(Phase.HOME)

func busy() -> bool:
	return phase == Phase.WARN or phase == Phase.STRIKE

func due() -> bool:
	return armed and phase == Phase.REST and wait <= 0.

func warning() -> float:
	return clock/times[Phase.WARN] if phase == Phase.WARN else -1.

func go(next: Phase) -> void:
	phase = next
	clock = 0.
	begin(next)

# Time stands still for it, or runs again.
func halt(frozen: bool) -> void:
	if held and not frozen:
		thaw()
	held = frozen

# `turn` says whether it may start now: nothing else is on its way to you.
func advance(dt: float, viewer: Vector3, height: float, turn: bool) -> void:
	if armed:
		wait = maxf(0.,wait-dt)
	clock += dt
	match phase:
		Phase.REST:
			if due() and turn:
				struck = false
				aim(viewer)
				go(Phase.WARN)
		Phase.WARN:
			if clock >= times[Phase.WARN]:
				go(Phase.STRIKE)
		Phase.STRIKE:
			if not struck and touches(viewer,height,dt):
				struck = true
				resolved.emit(true)
			if phase == Phase.STRIKE and clock >= times[Phase.STRIKE]:
				if not struck:
					resolved.emit(false)
				go(Phase.HOME)
		Phase.HOME:
			if clock >= times[Phase.HOME]:
				wait = EVERY+rng.randf_range(-1.,1.5)
				go(Phase.REST)
	pose(dt,viewer)

# --- What each trap fills in ---

# Put on the colours of the room.
func dress() -> void:
	pass

# It has decided to strike, and you stand here.
func aim(_viewer: Vector3) -> void:
	pass

# A phase begins.
func begin(_next: Phase) -> void:
	pass

# Does it reach you in this step of its strike? `height` is how high you are in a jump.
func touches(_viewer: Vector3, _height: float, _dt: float) -> bool:
	return false

func pose(_dt: float, _viewer: Vector3) -> void:
	pass

# Where the exclamation mark goes, what the hint says, and how long until you must jump. Below zero there is nothing to jump over.
func crest() -> Vector3:
	return position

func words(_viewer: Vector3) -> String:
	return ""

func wave_eta(_viewer: Vector3) -> float:
	return -1.

func thaw() -> void:
	pass

# How much of its light falls on you, from 0 to 1.
func glare() -> float:
	return 0.

# How far you get from one place to another. Only thorns are a wall.
func hold(_from: float, to: float) -> float:
	return to
