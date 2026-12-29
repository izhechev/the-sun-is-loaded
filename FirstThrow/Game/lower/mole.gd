extends "res://guest.gd"
# A mole with a miner's helmet. It digs itself in, and three heaps of earth rise in front of you. The lamp on its helmet shines through one of them.
# That is where it comes out, and it comes out fast: leave that row.
const DIG := .55         # so long it takes to disappear
const GLOW := .80        # and so long you see the light before it comes
const FLY := .30
const HALF := .52
const ROWS := [-1.04,0.,1.04]
const DIVES := 2
const FRONT := 2.55      # where the heaps are
var lane := Lane.new()
var heaps: Array[Node3D] = []
var claws: Array[Node3D] = []
var ember := MeshInstance3D.new()
var lamp := OmniLight3D.new()
var row := 1
var lit := false
var dives := 0
var under := 0.          # how deep it is in the ground
var popped := false

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(102+copy*20)
	cues = ["mole_dig"]
	bulk = 1.02
	seat = .62
	girth = Vector3(.56,.80,.50)
	rise = .18
	tall = 1.22
	wind = DIG+.55+GLOW
	cooling = 1.1

func _ready() -> void:
	build("lower/mole","mole",["Body","Head","Jaw","ClawL","ClawR"],[["EyeL",.118,"ffe04a","6a52cc","1a0a4a"],["EyeR",.118,"ffe04a","6a52cc","1a0a4a"]],{"rim_tone":Vector3(.85,.80,1.)})
	var mould: Node3D = model.find_child("Mound",true,false)
	for i in 4:
		var heap: Node3D = mould.duplicate()
		add_child(heap)
		heap.hide()
		heaps.append(heap)
	mould.hide()
	add_child(lane)
	ember = dot(.20,Decor.finish("Glow",{"power":2.2,"tint":Vector3(1.4,1.1,.45)}))
	lamp.light_color = Color("ffd86a")
	lamp.omni_range = 2.6
	add_child(lamp)
	settle()

func title() -> String:
	return "Mole"

func clear() -> void:
	lane.hide()
	lit = false
	ember.hide()
	lamp.hide()

func settle() -> void:
	under = 0.
	popped = false
	for heap in heaps:
		heap.hide()

func leave() -> void:
	super()
	settle()

# In the ground nobody can hit it.
func radii() -> Vector3:
	return Vector3.ZERO if under > .5 else super()

func begin(_viewer: Vector3) -> void:
	dives = 0
	dig()

func dig() -> void:
	lit = false
	popped = false
	made.emit("mole_dig")

func warn(_dt: float, viewer: Vector3, _height: float) -> void:
	look_out(clock,viewer)

# From the moment it is under the floor. `t` runs from the start of a dive.
func look_out(t: float, viewer: Vector3) -> void:
	if t < wind-GLOW:
		return
	if not lit:
		lit = true
		var goal := ahead(viewer,GLOW*.55)
		row = 0
		for i in 3:
			if absf(ROWS[i]-goal) < absf(ROWS[row]-goal):
				row = i
		hushed.emit()
		made.emit("mole_lamp")
	if t > wind-.42:
		lane.aim_at(Vector3(ROWS[row],0.,FRONT-.4),Vector3(ROWS[row],0.,viewer.z),HALF-.02)
		lane.timing(clampf((t-wind+.42)/.42,0.,1.))

func strike_at(_viewer: Vector3) -> void:
	popped = true
	made.emit("mole_burst")

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	# After the first dive it goes straight into the ground again.
	var t := clock-dives*(wind+.75) if dives == 0 else clock-.75-(dives-1)*(wind+.75)
	if dives > 0 and not popped:
		if t >= 0.:
			look_out(t,viewer)
		if t < wind:
			return
		strike_at(viewer)
	var out := t if dives == 0 else t-wind
	if lane.visible and out >= FLY*.72:
		lane.hide()
		if absf(viewer.x-ROWS[row]) < HALF and height < 1.25 and not hit(true):
			return
	if out >= .75:
		dives += 1
		if dives >= DIVES or struck:
			finish()
			return
		dig()

func warning() -> float:
	return clampf((clock-wind+GLOW)/GLOW,0.,1.)*.75+.25*float(lit) if act == Act.WARN else -1.

func crest() -> Vector3:
	return Vector3(ROWS[row],1.35,FRONT) if under > .5 and lit else super()

func advice(viewer: Vector3) -> String:
	if not lit:
		return "One of the heaps will light up"
	return "!Out of the row with the light!" if absf(viewer.x-ROWS[row]) < HALF else "Stay here"

func bite() -> float:
	return 1. if act == Act.STRIKE and popped else 0.

# Where it is in its dive: 0 on its place, 1 under the floor, 2 in the air, 3 on the way home.
func gesture(dt: float, hot: float) -> void:
	var t := clock
	var stage := 0
	if act == Act.STRIKE and dives > 0:
		t = clock-.75-(dives-1)*(wind+.75)
	if act == Act.WARN or act == Act.STRIKE and dives > 0 and not popped:
		stage = 1
	elif act == Act.STRIKE and popped:
		stage = 2
		if dives > 0:
			t -= wind
	var rest := Vector3(home.x,(seat*bulk+.02*sin(age*1.8+number))*size,home.z)
	var scrape := sin(age*(17. if stage == 1 else 1.7)+number)
	if stage == 1:
		under = smoothstep(0.,DIG,t) if dives == 0 else 1.
		body.position = rest+Vector3(.03*scrape*(1.-under),-2.3*size*under,0.)
		body.rotation = Vector3(.35*sin(PI*minf(1.,t/DIG)),heading*.5,.05*scrape*(1.-under))
	elif stage == 2:
		# Out of the heap, over your head or into you, and back into the floor behind you.
		under = 0.
		var u := clampf(t/FLY,0.,1.)
		var v := clampf((t-FLY)/.40,0.,1.)
		body.position = Vector3(ROWS[row],lerpf(.2,1.25,sin(PI*.62*u))-3.*v*v,lerpf(FRONT,prey.z+1.2,u)+.9*v)
		body.rotation = Vector3(-.55+1.3*u+1.2*v,0.,0.)
		under = 1. if v > .8 else 0.
	else:
		# It comes up again where it was.
		under = nerves.ease_to("under",0.,.16,dt) if act != Act.COOL else 1.-smoothstep(.15,.55,clock)
		body.position = rest-Vector3(0.,2.3*size*under,0.)
		body.rotation = Vector3(-.14*flinch,heading,.04*sin(age*1.1+number)+nerves.cock*.4)
	if act in [Act.WARN,Act.STRIKE]:
		nerves.tracks.erase("under")
	body.scale = Vector3.ONE*maxf(.001,born)*size*bulk
	parts.Head.rotation = Vector3(-.10*flinch+.07*sin(age*1.4),heading*.3,nerves.cock*1.2+.05*sin(age*.8))
	parts.Jaw.rotation.x = .04+.60*nerves.jaw+.03*sin(age*1.6)
	parts.ClawL.rotation = Vector3(-.5+.55*scrape*float(stage == 1)-1.1*float(stage == 2)+.12*sin(age*1.3),.25,.15)
	parts.ClawR.rotation = Vector3(-.5-.55*scrape*float(stage == 1)-1.1*float(stage == 2)+.12*sin(age*1.3+1.),-.25,-.15)
	soil(t,stage)

# Three heaps in front of you, and one where it has gone down.
func soil(t: float, stage: int) -> void:
	for i in 4:
		var heap := heaps[i]
		var up := 0.
		if stage == 1:
			up = smoothstep(DIG*.7+.10*i,DIG+.22+.10*i,t) if i < 3 else smoothstep(.1,DIG*.6,t)*(1.-smoothstep(wind-.5,wind,t))
		elif stage == 2 and i < 3:
			up = 1.-smoothstep(.10,.55,t)
		heap.visible = visible and up > .01 and fallen == 0.
		if heap.visible:
			var shake := .035*sin(age*31.+i*2.)*up*(1. if stage == 1 else 0.)
			var burst_ := 1.35 if stage == 2 and i == row else 1.
			heap.position = Vector3((ROWS[i] if i < 3 else home.x)+shake,0.,FRONT if i < 3 else home.z)
			heap.rotation.y = i*1.7
			heap.scale = Vector3(1.*burst_,maxf(.02,1.15*up*(1.+.12*sin(age*13.+i))),1.*burst_)*maxf(.05,up)
	ember.visible = lit and stage == 1 and visible
	lamp.visible = ember.visible
	if ember.visible:
		var flick := .75+.25*sin(age*23.)*sin(age*9.)
		ember.position = Vector3(ROWS[row],.34,FRONT+.20)
		ember.scale = Vector3.ONE*(.8+.5*smoothstep(0.,GLOW,t-wind+GLOW)+.12*flick)
		lamp.position = ember.position+Vector3(0,.35,.5)
		lamp.light_energy = 3.2*flick

func fade(_t: float) -> void:
	for heap in heaps:
		heap.hide()
