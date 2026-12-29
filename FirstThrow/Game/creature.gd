extends Node3D
# What all monsters but the jelly have in common. A fight puts between one and four of them on stage.
# Each has its own attacks and timing. `turn` in advance() says whether it may start a new attack now.
signal marked
signal fired
signal made(sound: String)
signal resolved(hit: bool)
signal backfired     # what you hit back has reached it
signal hushed        # what its sounds told you about is over

const Shapes = preload("res://shapes.gd")
const Decor := preload("res://decor.gd")
const Nerves := preload("res://menace.gd")
const Face := preload("res://evil_face.gd")
const SORE := .24

var nerves: Nerves
var face := Face.new()
var body := Node3D.new()
var home := Vector3.ZERO
var alone := true
var size := 1.        # in a crowd they are smaller
var number := 0       # the second and third of a kind move at their own pace
var alive := false
var age := 0.
var clock := 0.       # time in the current attack
var hurt := 0.        # time left to feel the last hit
var fallen := 0.      # 0 to 1 while it falls apart
var shoves := false   # its last attack was its own body, so it pushes you back
var cues: Array[String] = []   # the sounds of an attack that is on its way; they stop when it falls

# Step on stage. `living` is false in a room that is already cleared.
func enter(at: Vector3, living: bool, single := true) -> void:
	home = at
	alive = living
	alone = single
	visible = living
	age = 0.
	clock = 0.
	hurt = 0.
	fallen = 0. if living else 1.
	nerves.reset()
	cancel()

# Its room has three versions, and some monsters burn in the colour of theirs.
func wear(_look: int) -> void:
	pass

func leave() -> void:
	alive = false
	hide()
	cancel()

# Something is on its way to you.
func busy() -> bool:
	return false

# It has caught its breath and only waits for its turn.
func eager() -> bool:
	return false

func cancel() -> void:
	pass

# How fast time runs for it. Whoever wants to know how fast you walk has to take that into account.
var rush := 1.

# Its rest is shorter by so much. A warning never is, and a boss takes his time to come in.
func hurry(much: float) -> void:
	if busy():
		return
	if "delay" in self:
		set("delay",maxf(0.,float(get("delay"))-much))
	elif "pause" in self and age > 3.8:
		set("pause",maxf(0.,float(get("pause"))-much))

func strike() -> void:
	hurt = SORE
	nerves.wound()

# A hit lights it up at once and is gone in a tenth of a second. The body takes longer to get over it.
func flare() -> float:
	return pow(hurt/SORE,3.)

func defeat() -> void:
	alive = false
	cancel()

func center() -> Vector3:
	return body.position

# Where the exclamation mark goes, and how far along the warning is. Below zero there is none.
func crest() -> Vector3:
	return center()+Vector3.UP*1.22*size

func warning() -> float:
	return -1.

func wave_eta(_viewer: Vector3) -> float:
	return -1.

func instruction(_viewer: Vector3) -> String:
	return ""

func radii() -> Vector3:
	return Vector3.ONE

# Up to three things it has thrown that you can hit back. A boss says himself how many. A size of zero can't be hit.
func loose() -> int:
	return 0

# Whether loose thing number `k` is a part of its body, like another head. And which of them you have just hit; 0 is where it has its middle.
func part(_k: int) -> bool:
	return false

func hit_on(_seat: int) -> void:
	pass

# In the last dimension somebody you have beaten comes back: the same body, burnt as black as the sun.
var burnt := false

func haunt(on: bool) -> void:
	if on == burnt:
		return
	burnt = on
	for part: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		if part.material_override is ShaderMaterial:
			part.material_override.set_shader_parameter("burnt",1. if on else 0.)

# Whether it catches what you throw right now, and what it then does with it.
func catches() -> bool:
	return false

func keep() -> void:
	pass

# Where you should be, and what you had better stay away from: [place, whether it is good]. Arrows around the crosshair point there.
func points(_viewer: Vector3) -> Array:
	return []

# What pulls at you, in meters per second to the side and back.
func tug() -> Vector2:
	return Vector2.ZERO

# How fast you can still walk where you stand: 1 is as always. And whether left is right for you now.
func mire(_viewer: Vector3) -> float:
	return 1.

func twist() -> bool:
	return false

# What runs over the floor, for the countdown that tells you when to jump.
func runner() -> String:
	return "Wave"

func loose_at(_k: int) -> Vector3:
	return Vector3.ZERO

func loose_size(_k: int) -> Vector3:
	return Vector3.ZERO

func knock(_k: int) -> void:
	pass

# The word for it when you do.
func parry() -> String:
	return "Hit back!"

# How dark it has made the room, from 0 to 1.
func gloom() -> float:
	return 0.

func advance(_dt: float, _viewer: Vector3, _height: float, _turn: bool) -> void:
	pass

# Nothing left to aim at. Stay and enjoy it.
func linger(_dt: float, _viewer: Vector3) -> void:
	pass

# Fall apart. `t` runs from 0 to 1.
func perish(_t: float) -> void:
	pass
