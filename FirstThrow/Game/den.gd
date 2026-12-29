extends "res://stage.gd"
# A secret room. There are seven of them: Popcorn Palace (cinema.gd) and the six in dens/, whose sets are modelled in Sculpt/dens.py.
# Which one hides on a floor comes from the seed, and none of them comes back before you could have seen all the others.
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Seed := preload("res://seed.gd")
signal made(cue: String)
const STANDS := [Vector3(-.42,0.,1.75),Vector3(.56,0.,1.59),Vector3(1.54,0.,1.75)]
const SHUT := .99          # as close as you get to a wall
const CUE := "chest"       # what you hear when you get what is in here
var game: Node3D           # first_throw.gd
var age := 0.

func h() -> Health:
	return game.health

# The dice of this room today. They fall the same way however often you come back.
func dice(more := 0) -> RandomNumberGenerator:
	return Seed.dice(h().seed_text,4000+40*h().day+more)

# You have come in. What lies here from before is in the game's own list.
func enter() -> void:
	show()
	age = 0.

func leave() -> void:
	hide()

func animate(dt: float) -> void:
	age += dt

# How close you can walk, for each place from left to right. The portal back is on the left.
func near(_x: float) -> float:
	return SHUT

# You stand in front of what is in the middle.
func reach() -> void:
	pass

# You have taken one of the treasures on show.
func taken(_kind: int) -> void:
	pass

# E was pressed.
func use() -> bool:
	return false

# What the hint says as long as you have something to do here.
func words() -> String:
	return ""

# Something flies out of here and lands in front of you.
func toss(kind: int, from: Vector3, to: Vector3, pill := -1) -> void:
	game.make_pickup(kind,from,to,false,pill if pill >= 0 else game.health.substance)

# The other treasures leave when you have taken one.
func clear_stands() -> void:
	for pick in game.loot:
		if pick.on_show and pick.trip == Health.SECRET:
			pick.part_ways()

# Three treasures on three stands, and you may have one.
func offer(kinds: Array) -> void:
	for i in kinds.size():
		game.make_pickup(kinds[i],STANDS[i]+Vector3.UP*.85,STANDS[i],true)
	settle()

# On a stand a treasure doesn't float as high as over a chest.
func settle() -> void:
	for pick in game.loot:
		if pick.on_show and pick.trip == Health.SECRET:
			pick.high = 1.46
