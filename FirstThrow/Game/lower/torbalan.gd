extends "res://chief.gd"
# Torbalan, the first boss of the Lower World. He comes for whoever is still awake, and he has a sack.
#   slam     the sack comes down on you on its long neck. Step aside. Then he drags it over to you: jump over the neck.
#   marbles  he shakes it out, and rows of marbles as big as you roll across the floor. There is always one missing: stand where it would have been.
#   bed      he climbs onto the bed and jumps around on it. Where the mattress comes down you had better not be.
#   dark     the light goes out, and there are eyes. Only one pair of them follows you. Hit it, or his hand finds you.
#   sack     its mouth is wide open and it sucks you in: walk back, and throw the sun into it. If you don't, it spits out what it has already got.
# At two thirds of his health he loses his hat, and at one third his sack gets a hole. With every heart it gets a little lighter behind the blanket.
const TITLE := "Torbalan"
const CRY := "Swallowed!"
const WAVE := "Sack"
const GULLET := Vector3(.95,.92,.60)
const HOME := Vector3(0.,1.80,-2.55)
enum { SLAM = 3, MARBLES, BED, DARK, SACK, SPIT }

const AIM := [1.25,1.10,.98]         # from the swing to the slam
const STILL := .52                   # for so long the lane no longer follows you
const HALF := .66
const SLAMS := [2,2,3]
const LIE := .40                     # so long the sack lies there before he drags it
const DRAG := 4.6                    # and so fast he does
const OVER := .40
const ROWS := [3,4,5]
const GAP := [1.22,1.08,.98]
const ROLL := 4.3
const START := -1.7
const COLUMNS := [-1.5,-.5,.5,1.5]
const ROUND := .57                   # so close to the middle of a marble it gets you
const JUMPS := [4,5,6]
const BEAT := [1.02,.92,.84]
const SPOT := .80
const CLIMB := .80
const STEPS := 2                     # so many jumps it takes him to get to you
const STEP := .46
const LOOK := [3.4,3.0,2.7]          # so long he looks for you in the dark
const FALSE := [2,3,3]               # and so many other eyes there are
const NIGHTS := [1,1,2]
const GRASP := .66
const PULL := [1.05,1.20,1.35]
const NEAR := 4.78                   # closer than this and you are in the sack
const TOYS := [3,4,5]
const TAKE := .66                    # from one toy to the next
const HOLD := .36
const FLY := .20
const WIDE := .46

var seat := HOME
var hands: Array[Node3D] = []
var arms: MultiMesh
var rope: MultiMesh
var sack: Node3D
var gullet: Node3D
var marbles: Array[Node3D] = []
var rows: Array[Dictionary] = []
var toys: Array[Node3D] = []
var bulge: Node3D
var lane := Lane.new()
var zone := Zone.new(SPOT)
var stares: Array[Dictionary] = []
var dark := 0.                       # how dark he has made it. His place reads this
var spot := 0.
var deep := 5.75
var done := 0
var side := 1.
var dragged := false
var drag_x := 0.
var passed := false
var gap_ := 1
var up := 0.                         # 1: he is on the bed
var mark := Vector3.ZERO
var dent := 9.                       # since the mattress came down
var dented := Vector3.ZERO           # and where
var near := 0                        # how many of the jumps on his way he has made
var nights := 0
var real := 0
var found := false
var open_ := 0.
var spat := 0
var toy_from := Vector3.ZERO
var neck := Vector3.ZERO
var hinge := Vector3.ZERO
var stuffed := 0.                    # how full of you he thinks the sack is

func _init() -> void:
	super()
	nerves = Nerves.new(71)
	cues = ["torb_suck","torb_dark","torb_marble"]
	arrival = 3.4
	gulp = SACK
	breaths = [2.4,2.15,1.95]
	stunned = 2.3

func voice(what: String) -> String:
	return "torb_"+what

func _ready() -> void:
	build("lower/torbalan","torbalan",["Body","Head","Jaw","Hat"],
		[["EyeL",.182,"ffe03a","8a7af0","2a1478"],["EyeR",.182,"ffe03a","8a7af0","2a1478"]],{"rim_tone":Vector3(.80,.80,1.)})
	for name in ["L","R"]:
		hands.append(free_piece("Hand"+name))
	sack = free_piece("Sack")
	parts["Patch"] = sack.find_child("Patch",true,false)
	parts["Hole"] = sack.find_child("Hole",true,false)
	gullet = free_piece("Gullet")
	gullet.hide()
	arms = string("Sleeve",16)
	rope = string("Twist",30)
	marbles = copies("Marble",15)
	for name in ["Teddy","Duck","Block"]:
		toys.append_array(copies(name,3))
	bulge = free_piece("Bulge")
	bulge.hide()
	neck = parts.Head.position
	hinge = parts.Jaw.position
	add_child(lane)
	add_child(zone)
	for i in 6:
		rows.append({"z":0.,"gap":0,"live":false,"spent":true})
	var white := Decor.finish("Glow",{"power":2.2,"tint":Vector3(1.25,1.0,.18)})
	var slit := StandardMaterial3D.new()
	slit.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	slit.disable_fog = true
	slit.albedo_color = Color("0a0418")
	for i in 4:
		var pair := Node3D.new()
		add_child(pair)
		var pupils: Array[Node3D] = []
		for s: float in [-1.,1.]:
			var ball := Shapes.ball(pair,Vector3(s*.30,0.,0.),1.,"ffffff")
			ball.material_override = white
			ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ball.scale = Vector3(.235,.150,.06)
			ball.rotation.z = s*.32
			var pupil := Shapes.ball(pair,Vector3(s*.30,0.,.055),1.,"ffffff")
			pupil.material_override = slit
			pupil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pupil.scale = Vector3(.045,.125,.03)
			pupils.append(pupil)
		pair.hide()
		stares.append({"node":pair,"pupils":pupils,"at":Vector3.ZERO,"look":0.,"shut":0.,"live":false})

func settle() -> void:
	home = HOME
	seat = HOME
	up = 0.
	dark = 0.
	open_ = 0.
	stuffed = 0.
	for thing in hands+[sack]:
		thing.show()
	body.scale = Vector3.ONE

func leave() -> void:
	super()
	for thing in hands+[sack,gullet]:
		thing.hide()
	for many: MultiMesh in [arms,rope]:
		for i in many.instance_count:
			gone(many,i)

func clear() -> void:
	if lane.is_inside_tree():
		lane.hide()
		zone.hide()
	for row in rows:
		row.live = false
		row.spent = true
	for thing in marbles+toys:
		thing.hide()
	if bulge:
		bulge.hide()
	dent = 9.
	for stare in stares:
		stare.live = false
		stare.node.hide()

func trim() -> void:
	if parts.has("Hole"):
		parts.Hat.visible = stage < 1
		parts.Patch.visible = stage < 2
		parts.Hole.visible = stage >= 2

func loses(index: int) -> Vector3:
	return parts.Hat.global_position+Vector3(0,.4,0) if index == 0 else sack.to_global(Vector3(0,-.1,1.))

func center() -> Vector3:
	if act == DARK and dark > .5:
		return stares[real].at
	return body.position+Vector3(0.,.28,.18)

func radii() -> Vector3:
	if age < arrival-1.2 or up > .3:
		return Vector3.ZERO
	if act == DARK:
		return Vector3(.56,.34,.40) if dark > .5 and not found else Vector3.ZERO
	return Vector3(1.08,1.42,.80)

func crest() -> Vector3:
	return stares[real].at+Vector3(0,.6,0) if act == DARK else body.position+Vector3(-1.25,1.95,.4)

func mouth() -> Vector3:
	return gullet.position+Vector3(0.,0.,.34)

func warning() -> float:
	match act:
		SLAM:
			return clampf(clock/AIM[stage],0.,1.) if not dragged else -1.
		BED:
			return clampf((clock-CLIMB)/BEAT[stage],0.,1.) if zone.visible and done < JUMPS[stage] else -1.
		SACK:
			return breath_drawn()
	return -1.

func deck() -> Array:
	return [SLAM,MARBLES,BED,DARK,SACK]

func begin(viewer: Vector3) -> void:
	done = 0
	match act:
		SLAM:
			swing(viewer)
		MARBLES:
			gap_ = rng.randi_range(0,3)
			made.emit("torb_rattle")
		BED:
			near = 0
			side = 1. if rng.randf() < .5 else -1.
			made.emit("torb_jump")
		DARK:
			nights = 0
			put_out()
		SACK:
			made.emit("torb_suck")

func perform(dt: float, viewer: Vector3, height: float) -> void:
	match act:
		SLAM:
			pound(dt,viewer,height)
		MARBLES:
			if done < ROWS[stage]:
				if clock >= .62+done*GAP[stage]:
					pour()
			elif not rows.any(func(row: Dictionary) -> bool: return row.live):
				rest()
		BED:
			hop(dt,viewer)
		DARK:
			search(dt,viewer)
		SACK:
			if clock > .8 and viewer.z < NEAR:
				made.emit("torb_snap")
				land(true,true)
				if act == SACK and alive:
					broke.emit()
					rest()
				return
			if clock >= breaths[stage]:
				hushed.emit()
				go(SPIT)
				spat = 0
				fired.emit()
				load_toy(viewer)
		SPIT:
			spit(dt,viewer,height)

func meanwhile(dt: float, viewer: Vector3, height: float) -> void:
	for i in rows.size():
		if rows[i].live:
			roll(i,dt,viewer,height)
	dark = move_toward(dark,1. if act == DARK and not found and clock > .10 else 0.,dt*(3.6 if act == DARK else 2.4))
	dent += dt

func tug() -> Vector2:
	if not alive or act != SACK:
		return Vector2.ZERO
	return Vector2(0.,-1.)*PULL[stage]*smoothstep(.30,.65,clock)

# --- Slam ---

func swing(viewer: Vector3) -> void:
	clock = 0.
	dragged = false
	passed = false
	spot = viewer.x
	made.emit("torb_swing")

func pound(dt: float, viewer: Vector3, height: float) -> void:
	var wait: float = AIM[stage]
	if clock < wait:
		if clock < wait-STILL:
			spot = lerpf(spot,ahead(viewer,wait-clock).x if absf(pace.x) > .3 else viewer.x,1.-exp(-dt*13.))
			deep = viewer.z
		lane.aim_at(Vector3(HOME.x,0.,-1.4),Vector3(spot,0.,deep),HALF-.03)
		lane.timing(clock/wait)
		return
	if lane.visible:
		lane.hide()
		made.emit("torb_slam")
		burst = 0.
		burst_at = Vector3(spot*.7,.3,deep-2.6)
		land(absf(viewer.x-spot) < HALF,true)
		if act != SLAM or not alive:
			return
		side = signf(viewer.x-spot) if absf(viewer.x-spot) > .02 else 1.
		drag_x = spot
	var t := clock-wait
	if t < LIE:
		return
	if not dragged:
		dragged = true
		made.emit("torb_drag")
	var before := drag_x
	drag_x += side*DRAG*dt
	if not passed and (viewer.x-before)*side >= 0. and (viewer.x-drag_x)*side <= 0.:
		passed = true
		land(height < OVER)
		if act != SLAM or not alive:
			return
	if absf(drag_x-spot) > 3.3:
		done += 1
		if done >= SLAMS[stage]:
			rest()
		else:
			swing(viewer)
			marked.emit()

# When the neck of the sack gets to you.
func wave_eta(viewer: Vector3) -> float:
	if act != SLAM or passed or clock < AIM[stage]:
		return -1.
	var left := maxf(0.,AIM[stage]+LIE-clock)
	return left+maxf(0.,(viewer.x-drag_x)*side)/DRAG

# --- Marbles ---

func pour() -> void:
	# The gap moves, but never further than you can walk.
	if done > 0:
		var near := range(4).filter(func(c: int) -> bool: return c != gap_ and absi(c-gap_) <= 2)
		gap_ = near[rng.randi_range(0,near.size()-1)]
	var row := rows[done%rows.size()]
	row.z = START
	row.gap = gap_
	row.live = true
	row.spent = false
	done += 1
	made.emit("torb_marble")

func roll(i: int, dt: float, viewer: Vector3, height: float) -> void:
	var row := rows[i]
	row.z += ROLL*dt
	var k := 0
	for c in 4:
		if c == row.gap:
			continue
		var it := marbles[(i%5)*3+k]
		k += 1
		var fall := clampf((row.z-START)/1.5,0.,1.)
		it.visible = visible
		it.position = Vector3(COLUMNS[c]*smoothstep(-.25,.8,fall),.5+2.3*(1.-fall*fall)+.10*absf(sin(row.z*2.1+c))*float(fall >= 1.),row.z)
		it.rotation = Vector3(row.z/.5+c*1.3,c*.7,0.)
		it.scale = Vector3.ONE*(.45+.55*fall)
		if not row.spent and row.z >= viewer.z-.05 and absf(viewer.x-COLUMNS[c]) < ROUND and height < .95:
			row.spent = true
			land(true)
			if not alive or act != MARBLES:
				return
	if not row.spent and row.z >= viewer.z:
		row.spent = true
		land(false)
	if row.z > viewer.z+2.6:
		row.live = false
		for j in 3:
			marbles[(i%5)*3+j].hide()

func next_row() -> Dictionary:
	var best := {}
	for row in rows:
		if row.live and not row.spent and (best.is_empty() or row.z > best.z):
			best = row
	return best

# --- The bed ---

func hop(dt: float, viewer: Vector3) -> void:
	if done >= JUMPS[stage]:
		if clock >= .85:
			rest()
		return
	if clock < CLIMB:
		return
	if near < STEPS:
		# You hear him come, and you see where he is.
		mark = Vector3(lerpf(.9*side,viewer.x,near/float(STEPS-1)),0.,[-.2,2.3][near])
		if clock >= CLIMB+STEP:
			near += 1
			dent = 0.
			dented = mark
			made.emit("torb_boing")
			clock = CLIMB if near < STEPS else CLIMB+dt*.5
			if near < STEPS:
				made.emit("torb_spring")
		if near < STEPS:
			return
	var t: float = clock-CLIMB
	if t-dt < 0.:
		mark = Vector3(viewer.x,0.,viewer.z)
		zone.position = mark
		zone.show()
		made.emit("torb_spring")
	zone.timing(clampf(t/BEAT[stage],0.,1.),true)
	if t < BEAT[stage]:
		return
	done += 1
	made.emit("torb_boing")
	dent = 0.
	dented = mark
	land(Vector2(viewer.x-mark.x,viewer.z-mark.z).length() < SPOT,true)
	if act != BED or not alive:
		return
	if done >= JUMPS[stage]:
		zone.hide()
		clock = 0.
		return
	clock = CLIMB
	mark = Vector3(viewer.x,0.,viewer.z)
	zone.position = mark
	made.emit("torb_spring")

# --- In the dark ---

func put_out() -> void:
	clock = 0.
	found = false
	made.emit("torb_dark")
	var places := [Vector3(-2.7,2.75,-1.3),Vector3(-1.25,1.45,-.9),Vector3(1.35,1.55,-.8),Vector3(2.75,2.85,-1.2),Vector3(.10,3.05,-1.9)]
	for i in range(places.size()-1,0,-1):
		var j := rng.randi_range(0,i)
		var held: Vector3 = places[i]
		places[i] = places[j]
		places[j] = held
	real = rng.randi_range(0,FALSE[stage])
	for i in stares.size():
		var stare := stares[i]
		stare.at = places[i]
		stare.live = i <= FALSE[stage]
		stare.shut = 1.
		stare.look = rng.randf_range(-1.,1.)

func search(dt: float, viewer: Vector3) -> void:
	if found:
		return
	var wait: float = LOOK[stage]
	if clock > wait-GRASP*2.2:
		if clock < wait-GRASP:
			mark = Vector3(viewer.x,0.,viewer.z).lerp(ahead(viewer,GRASP*.60),clampf(pace.length()-.3,0.,1.))
		elif clock-dt < wait-GRASP:
			made.emit("torb_reach")
		zone.position = mark
		zone.show()
		zone.timing(clampf((clock-wait+GRASP*2.2)/(GRASP*2.2),0.,1.),clock > wait-GRASP)
	if clock < wait:
		return
	zone.hide()
	made.emit("torb_grab")
	land(Vector2(viewer.x-mark.x,viewer.z-mark.z).length() < SPOT,true)
	if act != DARK or not alive:
		return
	nights += 1
	if nights >= NIGHTS[stage]:
		hushed.emit()
		rest()
	else:
		put_out()
		marked.emit()

# You have hit him in the dark.
func strike() -> void:
	super()
	if act == DARK and not found and clock > .3:
		found = true
		broke.emit()
		burst = 0.
		burst_at = stares[real].at
		clear()
		made.emit("torb_ow")
		rest()
		pause = 1.7
		backfired.emit()

func loose() -> int:
	return 3

func other(k: int) -> int:
	return k if k < real else k+1

func loose_at(k: int) -> Vector3:
	return stares[other(k)].at

func loose_size(k: int) -> Vector3:
	return Vector3(.52,.32,.36) if act == DARK and dark > .5 and stares[other(k)].live else Vector3.ZERO

func knock(k: int) -> void:
	if act == DARK:
		stares[other(k)].live = false
		made.emit("torb_blink")

func parry() -> String:
	return "Not these!"

# --- What is in the sack ---

func load_toy(viewer: Vector3) -> void:
	clock = 0.
	spot = viewer.x
	marked.emit()

func spit(dt: float, viewer: Vector3, height: float) -> void:
	if spat >= TOYS[stage]:
		if clock >= .35:
			rest()
		return
	if clock < TAKE:
		if clock < TAKE-HOLD:
			spot = lerpf(spot,ahead(viewer,TAKE-clock+FLY*.7).x if absf(pace.x) > .3 else viewer.x,1.-exp(-dt*16.))
			deep = viewer.z
		lane.aim_at(Vector3(gullet.position.x,0.,-.6),Vector3(spot,0.,deep),WIDE-.03)
		lane.timing(clampf(clock/TAKE,0.,1.))
		return
	if clock-dt < TAKE:
		made.emit("torb_spit")
		toy_from = mouth()
	var t := (clock-TAKE)/FLY
	var toy := toys[(spat*3+spat/3)%toys.size()]
	toy.visible = visible
	toy.position = toy_from.lerp(Vector3(spot,1.15,deep),t)+Vector3(0,.35*sin(PI*minf(1.,t)),0)
	toy.rotation += Vector3(9.,5.,3.)*dt
	toy.scale = Vector3.ONE*1.5
	if t >= 1.:
		lane.hide()
		toy.hide()
		spat += 1
		land(absf(viewer.x-spot) < WIDE and height < 1.2)
		if act != SPIT or not alive:
			return
		if spat < TOYS[stage]:
			load_toy(viewer)
		else:
			clock = 0.

# --- What it tells you ---

func instruction(viewer: Vector3) -> String:
	match act:
		CHOKE:
			return "The sack has the sun in it   ·   Keep throwing"
		SLAM:
			if clock < AIM[stage]:
				return "!Out of the lane!" if absf(viewer.x-spot) < HALF else "Get ready to jump"
			return "!Jump over it!" if not passed else ""
		MARBLES:
			var row := next_row()
			if row.is_empty():
				return "One marble is always missing"
			var way: float = COLUMNS[row.gap]-viewer.x
			return "Stay in the gap" if absf(way) < .40 else "!To the %s, into the gap!" % ("right" if way > 0. else "left")
		BED:
			if done >= JUMPS[stage] or not zone.visible:
				return "He is on the bed"
			return "!Away from here!" if Vector2(viewer.x-mark.x,viewer.z-mark.z).length() < SPOT else "Keep moving"
		DARK:
			return "!Away from here!" if clock > LOOK[stage]-GRASP and Vector2(viewer.x-mark.x,viewer.z-mark.z).length() < SPOT else "One pair of eyes follows you   ·   Hit it"
		SACK:
			return "!Walk back!   ·   Throw the sun into the sack!" if viewer.z < 5.4 else "Throw the sun into the sack!"
		SPIT:
			return "!Step aside!" if absf(viewer.x-spot) < WIDE and spat < TOYS[stage] else ""
	return "Aim for Torbalan" if age > arrival-.4 else ""

# --- What you see ---

func figure(dt: float) -> void:
	var angry := 0.
	var bite := 0.
	var at := HOME+Vector3(.10*sin(age*.7),.05*sin(age*1.25),0.)
	var time := .34
	var lean := .06
	var turn := 0.
	var tuck := 0.
	var idle := 1. if act == REST else 0.
	# In his right hand he holds the neck of the sack, over his shoulder.
	var goal: Array[Vector3] = [at+Vector3(-1.34,-.50+.08*sin(age*1.1),.62),at+Vector3(1.06,.60+.04*sin(age*1.25),.66)]
	var twist_: Array[Vector3] = [Vector3(.10,.25,.20+.08*sin(age*.9)),Vector3(-.55,.35,-.25)]
	var quick := .16
	var load := at+Vector3(1.46,.52+.05*sin(age*1.25+.6),-.72)
	var load_turn := Vector3(.62+.04*sin(age*1.25),0.,.22)
	var load_size := Vector3.ONE*(1.+.012*sin(age*3.1))
	var haste := .20                                               # how quickly the sack goes where it should
	var agape := 0.
	var arrived := smoothstep(.2,arrival-1.3,age)
	match act:
		REST:
			# Now and then somebody kicks inside the sack.
			var kick := maxf(0.,sin(age*1.9))*maxf(0.,sin(age*13.))
			load_size += Vector3(.03,.02,.05)*kick
		SLAM:
			angry = .85
			var wait: float = AIM[stage]
			var u := clampf(clock/wait,0.,1.)
			if clock < wait:
				var back := smoothstep(0.,.55,u)
				var throw := smoothstep(.86,1.,u)
				lean = -.22*back+.62*throw
				bite = .2+.6*throw
				goal[0] = at+Vector3(-.35,1.35*back+.2-1.3*throw,.55+.3*throw)
				goal[1] = at+Vector3(.35,1.45*back+.2-1.3*throw,.50+.3*throw)
				var top := at+Vector3(.35,2.55,-.55)
				load = load.lerp(top,back).lerp(Vector3(spot,.55,deep-.15),throw)
				load_turn = Vector3(.62,0.,.22).lerp(Vector3(2.7,0.,0.),back).lerp(Vector3(-1.5,0.,0.),throw)
				haste = .16 if throw == 0. else .015
				quick = .10
			else:
				var t := clock-wait
				lean = .52
				bite = .5
				var low := lerpf(.36,.50,smoothstep(0.,.3,t))
				goal[0] = at+Vector3(-.20+(drag_x-spot)*.10,-.35,1.25)
				goal[1] = at+Vector3(.25+(drag_x-spot)*.10,-.30,1.20)
				turn = clampf((drag_x-seat.x)*.10,-.35,.35)
				load = Vector3(drag_x,low,deep-.15)
				load_turn = Vector3(-1.5,0.,.12*sin(clock*30.)*float(dragged))
				load_size = Vector3(1.12,1.05,.46+.14*smoothstep(0.,.3,t))
				haste = .02
				quick = .05
		MARBLES:
			angry = .5
			bite = .35+.25*absf(sin(clock*9.))
			lean = .16
			# He holds it upside down and shakes it.
			var shake := absf(sin(clock*9.))
			goal[0] = Vector3(-.80,3.30+.24*shake,-1.95)
			goal[1] = Vector3(.80,3.30+.24*shake,-1.95)
			twist_[0] = Vector3(-.2,0.,-.5)
			twist_[1] = Vector3(-.2,0.,.5)
			load = Vector3(0.,3.95+.26*shake,-1.75)
			load_turn = Vector3(PI-.35,0.,.06*sin(clock*18.))
			load_size = Vector3.ONE*(.95-.35*clampf(done/float(ROWS[stage]),0.,1.))
			haste = .08
			quick = .08
		BED:
			angry = .6
			bite = .7
			if done < JUMPS[stage]:
				up = smoothstep(.25,CLIMB-.12,clock)
				tuck = sin(PI*clampf(clock/.50,0.,1.))
				at += Vector3(0.,-.42*smoothstep(0.,.2,clock)*(1.-smoothstep(.2,.34,clock))+6.4*up,0.)
			else:
				up = 1.-smoothstep(.18,.40,clock)
				at += Vector3(0.,6.4*up*up-.40*sin(PI*clampf((clock-.40)/.35,0.,1.)),0.)
				if clock >= .40 and clock-dt < .40:
					made.emit("torb_land")
			time = .02
			goal[0] = at+Vector3(-1.2,.7,.4)
			goal[1] = at+Vector3(1.1,.75,.4)
			load = at+Vector3(1.46,.8,-.72)
			quick = .03
			haste = .03
		DARK:
			angry = .8
		SACK:
			angry = .7
			bite = .3
			agape = smoothstep(.10,.40,clock)
			lean = -.10+.05*sin(clock*23.)*agape
			at += Vector3(0.,.10,-.95)
			goal[0] = Vector3(-1.10,1.95+.05*sin(clock*21.),-.62)
			goal[1] = Vector3(1.10,1.95+.05*sin(clock*21.+1.),-.62)
			twist_[0] = Vector3(0.,-.5,-.35)
			twist_[1] = Vector3(0.,.5,.35)
			load = Vector3(0.,1.66,-.9)
			load_turn = Vector3(1.35,0.,0.)
			haste = .10
			quick = .09
		SPIT:
			angry = .9
			agape = 1.
			var puff := smoothstep(TAKE-.30,TAKE-.05,clock)*(1.-smoothstep(TAKE,TAKE+.10,clock)) if spat < TOYS[stage] else 0.
			bite = .3+.5*puff
			lean = -.08*puff
			stuffed = lerpf(stuffed,puff,1.-exp(-dt*24.))
			at += Vector3(0.,.10,-.95)
			goal[0] = Vector3(-1.12-.12*puff,1.92,-.65)
			goal[1] = Vector3(1.12+.12*puff,1.92,-.65)
			twist_[0] = Vector3(0.,-.5,-.35)
			twist_[1] = Vector3(0.,.5,.35)
			load = Vector3(0.,1.66,-.9)
			load_turn = Vector3(1.35,0.,0.)
			quick = .06
		CHOKE:
			# The sack jumps around with the sun in it, and he can hardly hold it.
			var hop_ := absf(sin(clock*8.5))*exp(-clock*.5)
			lean = .20+.15*sin(clock*8.5)*exp(-clock*.5)
			bite = .5+.4*hop_
			load = at+Vector3(.75*sin(clock*5.1),-.55+.55*hop_,1.05)
			load_turn = Vector3(.2,sin(clock*6.)*.4,.35*sin(clock*8.5))
			load_size = Vector3(1.+.16*hop_,1.-.12*hop_,1.+.16*hop_)
			goal[0] = load+Vector3(-.72,.72,.35)
			goal[1] = load+Vector3(.72,.72,.35)
			haste = .05
			quick = .05
		ROAR:
			var lift := smoothstep(0.,.22,clock)*(1.-smoothstep(1.10,1.45,clock))
			at.y += .22*lift
			lean = -.28*lift
			bite = lift
			angry = 1.
			goal[0] = at+Vector3(-1.35,1.05*lift+.1,.55)
			goal[1] = at+Vector3(1.20,1.10*lift+.3,.55)
	if act != BED:
		up = 0.
	if act != SPIT:
		stuffed = lerpf(stuffed,0.,1.-exp(-dt*8.))
	nerves.advance(dt,angry*.85,bite)
	if act == CHOKE:
		nerves.pain = .1
	open_ = nerves.ease_to("open",agape,.08,dt)
	# He steps out of the dark behind the bed, on tiptoe.
	var tip := 1.-arrived
	at += Vector3(.25*sin(age*3.2)*tip,.18*absf(sin(age*4.6))*tip,-4.4*tip)
	seat = follow("seat",at,time,dt)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.12,hurt),.09 if hurt > 0. else .34,dt)
	var to := prey-seat
	var heading := nerves.ease_to("heading",clampf(atan2(to.x,maxf(.6,to.z)),-.6,.6)+turn,.28,dt)
	var bow := nerves.ease_to("lean",lean,.10,dt)
	var breath := sin(age*1.25)
	body.position = seat+Vector3(0.,0.,-.12*flinch)
	body.scale = Vector3(1.+.012*breath,1.-.010*breath-.16*tuck,1.+.012*breath)
	body.rotation = Vector3(bow*.55-.10*flinch,heading*.55,nerves.cock*.25*idle+.025*sin(age*.9)+.10*sin(age*4.6)*tip)
	parts.Head.rotation = Vector3(-bow*.30-.18*flinch+.04*sin(age*1.1),heading*.5,nerves.cock*1.4*(1.-.6*nerves.rage)+.05*sin(age*.7))
	parts.Head.position = neck+Vector3(0.,.03*breath,.04*bow)
	parts.Jaw.rotation.x = .04+.62*nerves.jaw+.03*sin(age*1.6)
	parts.Hat.rotation = Vector3(-.10*nerves.jaw+.05*sin(age*1.4),0.,.08*sin(age*.95)+.25*flinch)
	var away := act == DARK and dark > .85
	body.visible = visible and not away
	face.visible = body.visible
	for i in 2:
		var hand := hands[i]
		hand.position = follow("hand%d" % i,goal[i]+Vector3(0.,0.,-4.4*tip*float(act == REST)),quick,dt)
		hand.rotation = follow("turn%d" % i,twist_[i],.12,dt)
		hand.visible = body.visible
	carry(dt,load+Vector3(0.,0.,-4.4*tip*float(act == REST)),load_turn,load_size,haste,away)
	limbs(away)
	mattress(dt)
	watch(dt)
	draught()

# The sack: over his shoulder, at the end of its long neck, or open in front of him.
func carry(dt: float, at: Vector3, turn: Vector3, size_: Vector3, haste: float, away: bool) -> void:
	sack.position = follow("sack",at,haste,dt)
	sack.rotation = follow("sackturn",turn,maxf(.02,haste*.8),dt)
	sack.scale = follow("sacksize",size_,.06,dt)*maxf(.001,1.-smoothstep(.35,.75,open_))
	sack.visible = visible and not away and open_ < .74
	gullet.visible = visible and open_ > .02 and not away
	if gullet.visible:
		var shake := .035*sin(age*37.)*float(act == SACK)
		var puff := 1.+.20*stuffed
		gullet.position = Vector3(shake,1.68+.03*sin(age*29.),-.50-.25*stuffed)
		gullet.rotation = Vector3(-.06+.03*sin(age*17.),.05*sin(age*3.),.06*sin(age*9.))
		gullet.scale = Vector3(puff,puff,1.+.35*stuffed)*maxf(.001,smoothstep(.10,.85,open_)*1.02)

func limbs(away: bool) -> void:
	for i in 2:
		var s := -1. if i == 0 else 1.
		var root := body.to_global(Vector3(s*.86,.16,.02))
		var wrist := hands[i].to_global(Vector3(.04*s,-.38,0.))
		if away or not visible:
			for k in 8:
				gone(arms,i*8+k)
			continue
		var elbow := (root+wrist)*.5+Vector3(s*.32,-.22,-.10)
		thread(arms,i*8,8,root,elbow,wrist,1.,.26)
	# The neck, as long as it has to be.
	var top := sack.to_global(Vector3(0.,1.02,0.))
	var fist := (hands[0].position+hands[1].position)*.5 if act == SLAM else hands[1].position
	var far := top.distance_to(fist)
	var many := clampi(ceili(far/.26),0,30) if sack.visible and act in [SLAM,REST,CHOKE,ROAR,BED] else 0
	for k in 30:
		if k >= many:
			gone(rope,k)
	if many > 0:
		var sag := Vector3.DOWN*(.35 if act == SLAM and clock > AIM[stage] else .05)
		thread(rope,0,many,fist,(fist+top)*.5+sag,top,1.05,.30)

# Where he comes down on the bed, the mattress comes down with him.
func mattress(_dt: float) -> void:
	var long: float = STEP if near < STEPS else BEAT[stage]
	var coming: bool = act == BED and clock > CLIMB and done < JUMPS[stage]
	var warn := clampf((clock-CLIMB)/long,0.,1.) if coming else 0.
	var after: bool = dent < .16 or not coming
	bulge.visible = visible and act == BED and (coming or dent < .40)
	if not bulge.visible:
		return
	var at := dented if after else mark
	var down := 1.-smoothstep(.05,.36,dent) if after else maxf(.22*smoothstep(.15,.6,warn),smoothstep(.88,1.,warn))
	bulge.position = Vector3(at.x,lerpf(6.9,1.30,down),at.z)
	bulge.scale = Vector3(1.15,1.25,1.15)

# The eyes in the dark. His follow you, the others look at something else.
func watch(dt: float) -> void:
	for i in stares.size():
		var stare := stares[i]
		var node: Node3D = stare.node
		stare.shut = move_toward(stare.shut,0. if stare.live and dark > .75 else 1.,dt*5.)
		node.visible = visible and act == DARK and stare.shut < .98
		if not node.visible:
			continue
		var blink := 1.-pow(maxf(0.,sin(age*(.9+.13*i)+i*2.1)),60.)
		node.position = stare.at+Vector3(.05*sin(age*.9+i),.04*sin(age*1.3+i*2.),0.)
		node.scale = Vector3(1.12,1.12*maxf(.04,(1.-stare.shut)*blink),1.12)
		var goal: float = clampf((prey.x-node.position.x)*.42,-1.,1.) if i == real else stare.look*(1. if sin(age*.7+i*1.7) > 0. else -1.)
		stare["now"] = lerpf(stare.get("now",0.),goal,1.-exp(-dt*(14. if i == real else 5.)))
		for k in 2:
			(stare.pupils[k] as Node3D).position.x = (-.30 if k == 0 else .30)+.125*float(stare.now)

# Whatever lies around flies into the open sack.
func draught() -> void:
	if act != SACK:
		return
	for i in toys.size():
		var toy := toys[i]
		var t := fposmod(clock*.85+i/float(toys.size()),1.)
		toy.visible = visible and clock > .3 and clock*.85+i/float(toys.size()) > .55
		var a := i*2.4
		var from := Vector3(3.1*cos(a),.5+1.9*absf(sin(a*1.7)),3.4+1.6*sin(a))
		toy.position = from.lerp(mouth()+Vector3(0,0,-.5),t*t)+Vector3(cos(t*9.+a),sin(t*9.+a),0.)*.35*(1.-t)
		toy.rotation = Vector3(t*7.+a,t*5.,a)
		toy.scale = Vector3.ONE*lerpf(.95,.35,t*t)*smoothstep(0.,.12,t)

# The sack has had enough. It opens once more, and this time it takes him.
func perish(t: float) -> void:
	fallen = t
	clear()
	var dt := 1./60.
	age += dt
	burst += dt
	dark = move_toward(dark,0.,dt*3.)
	body.show()
	face.show()
	var pull := smoothstep(.18,.52,t)
	var shut := smoothstep(.50,.58,t)
	var pop := smoothstep(.80,.88,t)
	var trap := Vector3(.35,1.05,-1.35)
	var reel := (1.-pull)*.16
	seat = seat.lerp(HOME,.05)
	body.position = seat.lerp(trap+Vector3(0.,.15,.1),pull*pull)+Vector3(reel*sin(age*17.),0.,0.)
	body.rotation = Vector3(-.35*pull,2.4*pull*pull,.16*sin(age*11.)*(1.-pull)+.9*pull)
	body.scale = Vector3.ONE*maxf(.001,1.-smoothstep(.30,.54,t))
	parts.Jaw.rotation.x = lerpf(parts.Jaw.rotation.x,.75,.12)
	parts.Head.rotation = parts.Head.rotation.lerp(Vector3(-.3,0.,.2*sin(age*13.)),.1)
	for i in 2:
		var s := -1. if i == 0 else 1.
		hands[i].show()
		hands[i].position = hands[i].position.lerp(body.position+Vector3(s*1.0,.9,.5)*body.scale.x,.14)
		hands[i].scale = Vector3.ONE*maxf(.001,body.scale.x)
	for k in 16:
		gone(arms,k)
	for k in 30:
		gone(rope,k)
	# First its mouth is open, then it is a sack again, hops twice and bursts.
	gullet.visible = shut < 1. and pop == 0.
	gullet.position = trap
	gullet.rotation = Vector3(-.10,0.,.08*sin(age*19.))
	gullet.scale = Vector3.ONE*maxf(.001,smoothstep(.02,.16,t)*(1.-shut)*1.12)
	sack.visible = shut > 0.
	var hop_ := absf(sin((t-.56)*TAU*3.4))*smoothstep(.56,.60,t)*(1.-smoothstep(.76,.80,t))
	sack.position = trap+Vector3(0.,.05+.45*hop_,0.)
	sack.rotation = Vector3(.05,.0,.18*sin(t*60.)*(1.-pop))
	sack.scale = Vector3(1.+.20*(1.-hop_)*shut,1.-.12*(1.-hop_),1.+.20*(1.-hop_)*shut)*maxf(.001,shut*(1.+.35*pop)*(1.-smoothstep(.86,.90,t)))
	if t > .85 and t-dt < .86 and burst > .3:
		burst = 0.
		burst_at = trap
	for i in toys.size():
		var toy := toys[i]
		var u := clampf((t-.86)/.14,0.,1.)
		toy.visible = u > 0.
		var a := i*2.4
		toy.position = trap+Vector3(cos(a)*3.1,2.7-1.2*u,1.4+sin(a)*1.7)*u
		toy.rotation = Vector3(u*8.,a,u*5.)
		toy.scale = Vector3.ONE*1.2*(1.-smoothstep(.75,1.,u)*.4)
	sparkle()
