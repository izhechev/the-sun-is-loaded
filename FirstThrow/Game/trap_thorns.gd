extends "res://trap.gd"
# Two rows of thorns between you and the crystal. They shoot up, stand for a moment and sink. Wait, then walk.
# Like its door, the cursed room never takes your last heart: then they only push you back.
const ROWS := [5.55,4.72]
const REACH := .36        # half as thick as a row
const LATER := .45        # the second row comes this much after the first
const CYCLE := 4.4
const START := 7.5        # where you walk in, so you see them coming
# When it stirs, when it shoots up, when it sinks and when it is gone.
const BEAT := [0.,.60,1.85,2.30]
var rows: Array[Node3D] = []
var rise := [0.,0.]
var stung := [false,false]
var age := 0.
var sunk := 0.            # 1 once they are gone for good
var pushed := 1.          # which way out is shorter

func _init() -> void:
	card = "Mind the thorns"
	cues = ["thorns_stir","thorns_up"]

func _ready() -> void:
	for i in 2:
		var bed := Decor.place(self,preload("res://art/thorn_bed.glb"),{},{})
		bed.position = Vector3(0,.006,ROWS[i])
		var row := Decor.place(self,preload("res://art/thorn_row.glb"),{},{"Bark":{"glow":.10},"Petal":{"glow":.35}})
		row.position = Vector3(0,-2.4,ROWS[i])
		if i:
			bed.rotation.y = PI
			row.rotation.y = PI
		rows.append(row)
	hide()

func dress() -> void:
	age = CYCLE-.9
	rise = [0.,0.]
	stung = [false,false]
	sunk = 0. if armed else 1.

func retire() -> void:
	armed = false

func busy() -> bool:
	return false

func due() -> bool:
	return false

# How far a row is out of the floor, `t` seconds into its beat.
static func tall(t: float) -> float:
	return .13*smoothstep(BEAT[0],BEAT[0]+.22,t)*(1.-smoothstep(BEAT[2],BEAT[3],t))+.87*smoothstep(BEAT[1],BEAT[1]+.13,t)*(1.-smoothstep(BEAT[2],BEAT[3],t))

func advance(dt: float, viewer: Vector3, _height: float, _turn: bool) -> void:
	var before := age
	age += dt
	if not armed:
		sunk = minf(1.,sunk+dt*1.6)
	for i in 2:
		var t := fposmod(age-i*LATER,CYCLE)
		var was := fposmod(before-i*LATER,CYCLE)
		rise[i] = tall(t)*(1.-smoothstep(0.,1.,sunk))
		rows[i].position.y = lerpf(-2.4,0.,rise[i])
		if t < was:
			stung[i] = false
			if armed and i == 0:
				made.emit("thorns_stir")
		if armed:
			if was < BEAT[1] and t >= BEAT[1]:
				made.emit("thorns_up")
			if was < BEAT[2] and t >= BEAT[2] and i == 1:
				made.emit("thorns_down")
			if rise[i] > .5 and not stung[i] and absf(viewer.z-ROWS[i]) < REACH-.01:
				stung[i] = true
				pushed = 1. if viewer.z >= ROWS[i] else -1.
				resolved.emit(true)

# Thorns that stand are a wall.
func hold(from: float, to: float) -> float:
	for i in 2:
		if rise[i] > .35:
			if from >= ROWS[i]+REACH-.01:
				to = maxf(to,ROWS[i]+REACH)
			elif from <= ROWS[i]-REACH+.01:
				to = minf(to,ROWS[i]-REACH)
	return to

# Is there still a row between you and the crystal, and is it up?
func words(viewer: Vector3) -> String:
	if not armed or viewer.z < ROWS[1]-REACH:
		return ""
	for i in 2:
		if rise[i] > .04 and viewer.z > ROWS[i]-REACH:
			return "Wait until the thorns sink"
	return ""
