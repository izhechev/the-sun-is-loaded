extends "res://weapon.gd"
# The microphone. Every word is a note that flies straight on. There is a beat, and whoever hits it hits five times as hard:
# note after note on the beat makes a flow, and a flow makes them stronger still.
const BEAT := .52           # seconds between two beats
const LATE := .095          # so far away from it is still on the beat
const SPEED := 13.5
const LIFE := .95
const COOL := .24
const THICK := .20
const MOST := 14            # notes in the air
const FLOW := 8             # the flow doesn't get longer than this
const STRONG := .24
const WEAK := .09
class Note extends Flier:
	var at := Vector3.ZERO
	var way := Vector3.ZERO
	var age := 9.
	var loud := false
	var might := 0.
	var model: Node3D
var notes: Array[Note] = []
var cool := 0.
var clock := 0.             # it always runs
var beats := 0
var flow := 0
var streak := 0             # like the flow, but without an end
var last := -9              # the last beat you have hit
var since := 9.             # seconds since the last note
var loud := false           # the note you have just sung was on the beat
var second := false

func _ready() -> void:
	for i in MOST:
		var note := Note.new()
		note.model = thing("Note",{"Glow":{"power":1.35}})
		note.model.top_level = true
		add_child(note.model)
		note.model.hide()
		notes.append(note)
	set_trail()
	show()

func ready_() -> bool:
	return cool <= 0.

# How far it is to the closest beat, and how far we are between two of them, from 0 to 1.
func off() -> float:
	var t := fposmod(clock,BEAT)
	return minf(t,BEAT-t)

func phase() -> float:
	return fposmod(clock,BEAT)/BEAT

func might() -> float:
	return 1.+.05*flow

func follow(first: Node3D) -> void:
	second = true
	clock = first.clock
	beats = first.beats
	flow = first.flow
	last = first.last
	since = 9. if first.loud else 0.

func launch(hand: Vector3, aim: Vector3, _yaw := 0.) -> void:
	if cool > 0.:
		return
	cool = COOL
	# One note on each beat. Whoever sings all the time is never on it.
	loud = off() <= LATE and since > .34
	since = 0.
	var beat := roundi(clock/BEAT)
	if loud:
		streak = streak+1 if beat-last in [1,2] else 1
		flow = mini(FLOW,streak-1)
		last = beat
	else:
		flow = 0
		streak = 0
	for note in notes:
		if note.age < LIFE:
			continue
		note.forget()
		note.at = hand
		note.way = (aim-hand).normalized()*SPEED
		note.age = 0.
		note.loud = loud
		note.might = (STRONG if loud else WEAK)*might()
		note.model.show()
		break
	elapsed = 0.
	out_hit = false
	back_hit = false
	active = true

# The beat goes on, whatever happens.
func idle(dt: float, fighting: bool) -> void:
	cool = maxf(0.,cool-dt*pace)
	since += dt
	clock += dt
	var now := floori(clock/BEAT)
	if now != beats:
		beats = now
		if beats-last > 2:
			flow = 0
			streak = 0
		if fighting and not second:
			made.emit("mic_clap" if beats%2 else "mic_beat")

func left() -> float:
	var most := 0.
	for note in notes:
		most = maxf(most,LIFE-note.age)
	return most/pace if active else 0.

func advance(dt: float, _hand: Vector3, from: Array, to: Array, sizes: Array) -> void:
	if not active:
		return
	elapsed += dt*pace
	active = false
	for note in notes:
		if note.age >= LIFE:
			continue
		note.age += dt*pace
		var start := note.at
		note.at += note.way*dt*pace
		var big := (1.35 if note.loud else .62)*girth
		for seat in sizes.size():
			if sizes[seat] == Vector3.ZERO:
				continue
			share = Vector2.ONE*note.might
			if graze(note,start,note.at,from[seat],to[seat],sizes[seat]+Vector3.ONE*THICK*big,false,seat):
				note.age = LIFE
				break
		if note.at.y < .06:
			note.age = LIFE
		note.model.visible = note.age < LIFE
		note.model.position = note.at
		note.model.scale = Vector3.ONE*maxf(.01,big*smoothstep(0.,.08,note.age)*smoothstep(LIFE,LIFE-.12,note.age))
		note.model.rotation = Vector3(0.,.5*sin(note.age*8.),.30*sin(note.age*19.))
		active = active or note.age < LIFE

func stop() -> void:
	active = false
	trail.clear_surfaces()
	cool = 0.
	for note in notes:
		note.age = LIFE
		note.model.hide()

func draw_tail() -> void:
	trail.clear_surfaces()
	for note in notes:
		if note.age < LIFE and note.age > .02:
			var big := (1.35 if note.loud else .62)*girth
			var tip := Color("fff0a0") if note.loud else Color("ffd0f0")
			stripe(PackedVector3Array([note.at,note.at-note.way*.03,note.at-note.way*minf(.085,note.age)]),.10*big,tip,Color("ff6ab8") if note.loud else Color("9a7aff"),.8)
