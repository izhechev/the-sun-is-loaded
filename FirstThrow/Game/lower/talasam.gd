extends "res://guest.gd"
# A talasam, somebody's shadow that was walled up in a bridge. When it lifts its lantern, your own shadow steps out of the dark and comes toward you,
# three times. It walks where you walked a moment ago: keep going one way while it passes, and don't turn back into it.
const DELAY := .85
const PACE := 2.1
const REACH := .56
const SHADOWS := 3
const GAP := 1.05
const OUT := 1.5             # where they step out
var ghosts: Array[Dictionary] = []
var steps: Array[float] = [] # where you were, sixty times a second
var lantern: Node3D
var glow := OmniLight3D.new()
var sent := 0

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(105+copy*20)
	cues = ["tal_whisper"]
	bulk = 1.0
	seat = 1.42
	girth = Vector3(.52,.78,.46)
	rise = .12
	tall = 1.20
	wind = 1.1
	cooling = 1.0

func _ready() -> void:
	build("lower/talasam","talasam",["Body","ArmL","ArmR"],[["EyeL",.092,"6affea","2a1478","0a0428"],["EyeR",.092,"6affea","2a1478","0a0428"]],{"rim_tone":Vector3(.65,.60,1.),"rough":.50})
	lantern = model.find_child("Lantern",true,false)
	lantern.reparent(self,false)
	glow.light_color = Color("ffd25a")
	glow.omni_range = 3.2
	add_child(glow)
	var mould: Node3D = model.find_child("Echo",true,false)
	for i in SHADOWS:
		var it: Node3D = mould.duplicate()
		add_child(it)
		it.hide()
		ghosts.append({"node":it,"z":0.,"x":0.,"live":false,"spent":false,"age":0.})
	mould.hide()

func title() -> String:
	return "Talasam"

func clear() -> void:
	for ghost in ghosts:
		ghost.live = false
		ghost.node.hide()

func settle() -> void:
	steps.clear()

func leave() -> void:
	super()
	lantern.hide()
	glow.hide()

func advance(dt: float, viewer: Vector3, height: float, turn: bool) -> void:
	# It remembers your steps.
	steps.append(viewer.x)
	if steps.size() > 90:
		steps.pop_front()
	super(dt,viewer,height,turn)

# Where you were a moment ago.
func once(viewer: Vector3) -> float:
	var i := steps.size()-1-roundi(DELAY*60.)
	return steps[i] if i >= 0 else viewer.x

func begin(_viewer: Vector3) -> void:
	sent = 0
	made.emit("tal_whisper")

func attack(dt: float, viewer: Vector3, _height: float) -> void:
	if sent < SHADOWS and clock >= sent*GAP:
		var ghost := ghosts[sent]
		sent += 1
		ghost.live = true
		ghost.spent = false
		ghost.z = OUT
		ghost.age = 0.
		made.emit("tal_step")
	for ghost in ghosts:
		if not ghost.live:
			continue
		ghost.age += dt
		ghost.z += PACE*dt
		ghost.x = once(viewer)
		if not ghost.spent and absf(ghost.z-viewer.z) < .30 and absf(ghost.x-viewer.x) < REACH:
			ghost.spent = true
			made.emit("tal_touch")
			if not hit():
				return
		if ghost.z > viewer.z+.9 or ghost.z > 10.2:
			ghost.live = false
			ghost.node.hide()
	if sent == SHADOWS and not ghosts.any(func(ghost: Dictionary) -> bool: return ghost.live):
		finish()

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "Your shadow walks where you walked"
	for ghost in ghosts:
		if ghost.live and ghost.z < viewer.z+.3 and viewer.z-ghost.z < 1.9:
			return "!Keep going, don't turn back!"
	return "It walks where you walked   ·   Keep moving"

func bite() -> float:
	return .5 if act == Act.STRIKE and clock < .4 else 0.

func gesture(dt: float, hot: float) -> void:
	var lift := nerves.ease_to("lift",1. if busy() else 0.,.22,dt)
	var drift := Vector3(.12*sin(age*.6+number),.09*sin(age*1.15),.05*sin(age*.8))
	body.position = Vector3(home.x,(seat*bulk+.12*lift)*size,home.z)+drift*size
	body.scale = Vector3(1.-.03*sin(age*2.1),1.+.03*sin(age*2.1),1.)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(.10+.05*sin(age*.9)-.16*flinch+.10*lift,heading,.06*sin(age*.75+number)+nerves.cock*.6)
	parts.ArmL.rotation = Vector3(-.25-1.75*lift+.08*sin(age*1.3),.1,-.12-.25*lift)
	parts.ArmR.rotation = Vector3(-.35+.14*sin(age*1.1),0.,.25+.10*sin(age*.9)+.5*lift)
	# The lantern hangs in its left hand and swings.
	var hand: Vector3 = parts.ArmL.to_global(Vector3(-.21,-.62,.22))
	lantern.visible = visible and born > .1 and fallen < .4
	glow.visible = lantern.visible
	lantern.position = hand+Vector3(0,-.05*size,0)
	lantern.rotation = Vector3(.14*sin(age*1.7),body.rotation.y,.20*sin(age*1.4+number))
	lantern.scale = Vector3.ONE*size*bulk*maxf(.001,born)
	glow.position = lantern.position+Vector3(0,-.3*size,.25)
	glow.light_energy = (1.1+1.5*lift)*(.9+.1*sin(age*11.))*maxf(0.,born)
	for i in SHADOWS:
		var ghost := ghosts[i]
		var it: Node3D = ghost.node
		it.visible = ghost.live and visible
		if it.visible:
			# It walks the way you do, with its feet barely on the floor.
			it.position = Vector3(ghost.x,.05+.06*absf(sin(ghost.age*7.)),ghost.z)
			it.rotation = Vector3(.10,.14*sin(ghost.age*3.5),.07*sin(ghost.age*7.))
			it.scale = Vector3(1.05,1.05,1.05)*smoothstep(0.,.25,ghost.age)*(1.-.0*ghost.age)

func fade(_t: float) -> void:
	lantern.hide()
	glow.hide()
