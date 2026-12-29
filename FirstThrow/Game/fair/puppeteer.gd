extends "res://chief.gd"
# The Puppeteer, the second boss of the Night Fair. Everybody on this stage hangs on his strings, and now it is your turn.
#   clap     his hands come from both sides and clap. Step out from between them.
#   threads  strings run toward you over the stage: jump over the red ones, and stay on your feet under the blue ones.
#   pull     he has you on his strings and pulls you toward a trapdoor, to one side or toward himself. Walk against it, or hit the cross in his hand
#            and you are free.
#   king     a wooden king comes to get you. Knock him back until he falls apart, or run around him.
#   laugh    his mouth is wide open: throw the sun in. If you don't, he drops a whole house front on you. Stand where the window is.
# At two thirds and at one third of his health a piece breaks out of his mask. With every heart the lights in the house go up a little.
const TITLE := "The Puppeteer"
const CRY := "Curtain!"
const WAVE := "String"
const GULLET := Vector3(.52,.44,.46)
const SIZE := .94
const HOME := Vector3(0.,2.28,-2.75)
enum { CLAP = 3, THREADS, PULL, KING, LAUGH, FACADE }

const AIM := [1.35,1.20,1.06]        # from one clap to the next
const STILL := .64                   # for so long his hands no longer follow you
const HALF := .70                    # half as wide as the place between his hands
const CLAPS := [2,3,4]
const COUNT := [4,5,6]
const GAP := [1.02,.94,.88]
const RUN := 6.2
const START := -1.1
const OVER := .36                    # jump higher than this over a red one
const UNDER := .22                   # and stay lower than this under a blue one
const OVERHEAD := 2.52
const DRAG := [1.30,1.40,1.50]       # how fast he pulls. You walk at 2
const LONG := [2.1,1.9,1.75]
const TURNS := [2,2,3]
const EDGE := .33                    # where the trapdoor at the side begins
const FRONT := 5.30                  # and where the one in front of him ends
const MARCH := [1.0,1.12,1.25]
const BLOWS := [2,3,3]
const PATIENCE := 8.
const BAR := 4.*PI/5.5               # four of his steps
const REACH := .82
const BACK := 1.25
const STAND := [2.05,1.80,1.60]      # so long the house stands before it falls
const TIP := .42
const HOUSES := [1,2,2]
const WINDOW := Vector2(.56,.66)     # half the size of the window
const HIGH := 2.6                    # and how high it is
const FAR := -.8                     # it comes down back there, and then he pushes it toward you
const STOP := .30                    # so long before it falls it no longer moves
const CORDS := 9

var seat := HOME
var hands: Array[Node3D] = []
var fingers: Array[Node3D] = []
var thumbs: Array[Node3D] = []
var cross: Node3D
var king: Node3D
var limbs := {}
var house: Node3D
var lane := Lane.new()
var doors: Array[Lane] = [Lane.new(),Lane.new()]
var lines: Array[Dictionary] = []
var cords: Array[MeshInstance3D] = []
var spot := 0.
var claps := 0
var sent := 0
var side := 1.
var rounds := 0
var forward := false                 # he pulls you toward himself
var front_first := false
var king_at := Vector3.ZERO
var king_left := 0
var king_dizzy := 0.
var king_out := false
var window_at := 0.
var house_z := 0.
var house_to := 0.
var hatch: MeshInstance3D            # the trapdoor, as it opens
var hatched := 9.
var neck := Vector3.ZERO
var hinge := Vector3.ZERO
var free := 0.                       # 1: his strings are cut, and the king stands on his own feet

func _init() -> void:
	super()
	nerves = Nerves.new(62)
	cues = ["pup_pull","pup_laugh","pup_march"]
	arrival = 3.2
	gulp = LAUGH
	breaths = [2.2,1.95,1.7]
	stunned = 2.2

func voice(what: String) -> String:
	return "pup_"+what

func _ready() -> void:
	build("fair/puppeteer","puppeteer",["Body","Head","Jaw","Shard0","Shard1"],
		[["EyeL",.192,"3ae0ff","e8c8d8","4a1a5a"],["EyeR",.192,"3ae0ff","e8c8d8","4a1a5a"]],{"rim_tone":Vector3(.85,.80,1.)})
	model.scale = Vector3.ONE*SIZE
	for name in ["L","R"]:
		fingers.append(model.find_child("Fingers"+name,true,false))
		thumbs.append(model.find_child("Thumb"+name,true,false))
		hands.append(free_piece("Glove"+name))
	cross = free_piece("Cross")
	for name in ["KingHead","KingArmL","KingArmR","KingLegL","KingLegR","Sword"]:
		limbs[name] = model.find_child(name,true,false)
	king = free_piece("King")
	limbs.Sword.rotation.x = PI*.5
	neck = parts.Head.position
	hinge = parts.Jaw.position
	hatch = MeshInstance3D.new()
	var hole := BoxMesh.new()
	hole.size = Vector3(1.,.012,1.)
	hatch.mesh = hole
	var dark := StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.albedo_color = Color("08031a")
	hatch.material_override = dark
	hatch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(hatch)
	hatch.hide()
	house = Decor.place(self,preload("res://art/fair/facade.glb"),{},{"Glow":{"power":1.3}})
	house.hide()
	add_child(lane)
	for door in doors:
		add_child(door)
	var twine := CylinderMesh.new()
	twine.top_radius = 1.
	twine.bottom_radius = 1.
	twine.height = 1.
	twine.radial_segments = 8
	twine.rings = 1
	var pale := Decor.finish("Glow",{"power":1.0,"tint":Vector3(.95,.90,1.)})
	for i in CORDS:
		var cord := MeshInstance3D.new()
		cord.mesh = twine
		cord.material_override = pale
		cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cord)
		cords.append(cord)
	for i in 6:
		var line := Node3D.new()
		add_child(line)
		var paint := Decor.finish("Glow",{"power":1.7})
		var string_ := MeshInstance3D.new()
		string_.mesh = twine
		string_.material_override = paint
		string_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		string_.rotation.z = PI*.5
		string_.scale = Vector3(.045,6.4,.045)
		line.add_child(string_)
		for k in 9:
			var bead := Shapes.ball(line,Vector3((k-4)*.72,0.,0.),.105,"ffffff")
			bead.material_override = paint
			bead.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		line.hide()
		lines.append({"node":line,"paint":paint,"z":0.,"high":false,"live":false,"spent":true})

func settle() -> void:
	home = HOME
	seat = HOME
	free = 0.
	king_out = false
	king_at = Vector3(0.,0.,-.4)
	model.scale = Vector3.ONE*SIZE
	for thing in hands+[cross,king]:
		thing.show()

func leave() -> void:
	super()
	for thing in hands+[cross,king]:
		thing.hide()

func clear() -> void:
	if lane.is_inside_tree():
		lane.hide()
	for door in doors:
		door.hide()
	for line in lines:
		line.live = false
		line.spent = true
		line.node.hide()
	if house:
		house.hide()
	if hatch:
		hatch.hide()
	hatched = 9.
	king_out = false

func trim() -> void:
	for i in 2:
		if parts.has("Shard%d" % i):
			parts["Shard%d" % i].visible = stage <= i

func loses(index: int) -> Vector3:
	return parts["Shard%d" % index].global_position+Vector3(0,0,.3)

func center() -> Vector3:
	return body.position+Vector3(0.,.42,.22)*SIZE

func radii() -> Vector3:
	return Vector3(1.0,1.30,.80) if age > arrival-1.2 else Vector3.ZERO

func crest() -> Vector3:
	return body.position+Vector3(1.35,1.75,.4)

func mouth() -> Vector3:
	return parts.Head.to_global(Vector3(0.,-.46,.62))

func warning() -> float:
	match act:
		CLAP:
			return clampf(clock/AIM[stage],0.,1.)
		LAUGH:
			return breath_drawn()
		FACADE:
			return clampf(clock/STAND[stage],0.,1.) if clock < STAND[stage] else -1.
	return -1.

func deck() -> Array:
	return [CLAP,THREADS,PULL,KING,LAUGH]

func begin(viewer: Vector3) -> void:
	match act:
		CLAP:
			claps = 0
			spot = viewer.x
			made.emit("pup_hands")
		THREADS:
			sent = 0
			made.emit("pup_strum")
		PULL:
			rounds = 0
			front_first = rng.randf() < .4
			hook(viewer)
		KING:
			king_left = BLOWS[stage]
			king_dizzy = 0.
			king_out = true
			king_at = Vector3(clampf(viewer.x*.4,-.8,.8),0.,.2)
			side = 1. if rng.randf() < .5 else -1.
			made.emit("pup_march")
		LAUGH:
			made.emit("pup_laugh")

func perform(dt: float, viewer: Vector3, height: float) -> void:
	match act:
		CLAP:
			applaud(dt,viewer)
		THREADS:
			if sent < COUNT[stage]:
				if clock >= .40+sent*GAP[stage]:
					pluck()
			elif not lines.any(func(line: Dictionary) -> bool: return line.live):
				rest()
		PULL:
			haul(viewer)
		KING:
			march(dt,viewer)
		LAUGH:
			if clock >= breaths[stage]:
				go(FACADE)
				rounds = 0
				fired.emit()
				build_house(viewer)
		FACADE:
			topple(dt,viewer)

func meanwhile(dt: float, viewer: Vector3, height: float) -> void:
	for line in lines:
		if line.live:
			roll(line,dt,viewer,height)

# --- Clap ---

func applaud(dt: float, viewer: Vector3) -> void:
	var wait: float = AIM[stage]
	if clock < wait-STILL:
		# He aims at the place you are walking to, or at you if you stand.
		spot = lerpf(spot,ahead(viewer,wait-clock).x if absf(pace.x) > .3 else viewer.x,1.-exp(-dt*13.))
	lane.aim_at(Vector3(spot*.5,0.,-.4),Vector3(spot,0.,viewer.z),HALF-.02)
	lane.timing(clock/wait)
	if clock < wait:
		return
	claps += 1
	clock = 0.
	made.emit("pup_clap")
	burst = 0.
	burst_at = Vector3(spot,1.35,viewer.z-2.1)
	land(absf(viewer.x-spot) < HALF,true)
	if act != CLAP or not alive:
		return
	if claps >= CLAPS[stage]:
		lane.hide()
		rest()
	else:
		marked.emit()

# --- Threads ---

func pluck() -> void:
	# Never three of a kind in a row, and always one of each.
	var high := rng.randf() < .45
	var before: Array = lines.filter(func(line: Dictionary) -> bool: return line.has("number") and line.number < sent and line.number >= sent-2)
	if sent == 0:
		high = false
	elif sent == 1:
		high = rng.randf() < .65
	elif before.size() == 2 and before[0].high == before[1].high:
		high = not before[0].high
	var line := lines[sent%lines.size()]
	line.number = sent
	line.high = high
	line.live = true
	line.spent = false
	line.z = START
	line.paint.set_shader_parameter("tint",Vector3(.08,.40,1.5) if high else Vector3(1.5,.03,.05))
	sent += 1
	made.emit("pup_high" if high else "pup_low")

func roll(line: Dictionary, dt: float, viewer: Vector3, height: float) -> void:
	line.z += RUN*dt
	var node: Node3D = line.node
	node.show()
	node.position = Vector3(0.,(OVERHEAD if line.high else .20)+.035*sin(age*31.+line.number),line.z)
	node.scale = Vector3(smoothstep(START-.3,START+1.2,line.z),1.,1.)
	if not line.spent and line.z >= viewer.z-.08:
		line.spent = true
		land(height > UNDER if line.high else height < OVER)
	if line.z > viewer.z+3.2:
		line.live = false
		node.hide()

func next_line() -> Dictionary:
	var best := {}
	for line in lines:
		if line.live and not line.spent and (best.is_empty() or line.z > best.z):
			best = line
	return best

func wave_eta(viewer: Vector3) -> float:
	var line := next_line()
	if line.is_empty() or line.high:
		return -1.
	return maxf(0.,(viewer.z-line.z)/RUN)

# --- Pull ---

# He always pulls you away from the wall you are at, and every other time toward himself.
func hook(viewer: Vector3) -> void:
	clock = 0.
	forward = (rounds%2 == 1) != front_first
	side = -signf(viewer.x) if absf(viewer.x) > .05 else (1. if rng.randf() < .5 else -1.)
	made.emit("pup_pull")

func haul(viewer: Vector3) -> void:
	var long: float = LONG[stage]
	var door := doors[0]
	if forward:
		door.aim_at(Vector3(0.,0.,FRONT),Vector3(0.,0.,1.5),1.9)
	else:
		door.aim_at(Vector3(side*(EDGE+.62),0.,-.2),Vector3(side*(EDGE+.62),0.,8.2),.61)
	door.timing(minf(1.,clock/long))
	if clock < long:
		return
	rounds += 1
	made.emit("pup_door")
	hatch.position = Vector3(0.,.084,FRONT-2.4) if forward else Vector3(side*(EDGE+.62),.084,3.6)
	hatch.scale = Vector3(3.7,1.,4.8) if forward else Vector3(1.16,1.,9.)
	hatched = 0.
	land(viewer.z < FRONT if forward else viewer.x*side > EDGE)
	if act != PULL or not alive:
		return
	if rounds >= TURNS[stage]:
		door.hide()
		hushed.emit()
		rest()
	else:
		hook(viewer)
		marked.emit()

# The floor there is gone for a moment.
func gape(dt: float) -> void:
	hatched += dt
	var open := smoothstep(0.,.09,hatched)*(1.-smoothstep(.38,.62,hatched))
	hatch.visible = visible and open > .01
	hatch.position.y = .084
	if hatch.scale.x > 2.:
		hatch.scale.z = 4.8*open+.001
	else:
		hatch.scale.x = 1.16*open+.001

func tug() -> Vector2:
	if not alive or act != PULL:
		return Vector2.ZERO
	return (Vector2(0.,-1.) if forward else Vector2(side,0.))*DRAG[stage]*smoothstep(.25,.55,clock)

# --- The king ---

func march(dt: float, viewer: Vector3) -> void:
	king_dizzy = maxf(0.,king_dizzy-dt)
	# Four steps, and again.
	if king_left > 0 and fmod(clock,BAR) < fmod(clock-dt,BAR):
		made.emit("pup_march")
	var gap := Vector3(viewer.x-king_at.x,0.,viewer.z-king_at.z)
	if king_dizzy <= 0. and king_left > 0:
		king_at += gap.normalized()*MARCH[stage]*dt*(1.+.5*sin(clock*11.))
		if gap.length() < REACH:
			made.emit("pup_slash")
			king_dizzy = .8
			king_at -= gap.normalized()*.9
			king_left = -1
			clock = maxf(clock,PATIENCE-.8)
			land(true,true)
			return
	if king_left == 0 and king_dizzy <= 0. or clock >= PATIENCE:
		king_out = false
		hushed.emit()
		rest()

func loose() -> int:
	return 2

func loose_at(k: int) -> Vector3:
	return cross.position if k == 0 else king.position+Vector3(0,.12,0)

func loose_size(k: int) -> Vector3:
	if k == 0:
		return Vector3(.78,.46,.62) if act == PULL else Vector3.ZERO
	return Vector3(.44,.86,.42) if act == KING and king_left > 0 and king_dizzy < .25 else Vector3.ZERO

func knock(k: int) -> void:
	if k == 0:
		if act != PULL:
			return
		# Cut loose, and it hurts him.
		broke.emit()
		clear()
		made.emit("pup_snap")
		burst = 0.
		burst_at = cross.position
		rest()
		pause = 1.5
		backfired.emit()
		return
	if act != KING or king_left <= 0:
		return
	king_left -= 1
	king_dizzy = .62
	var away := Vector3(king_at.x-prey.x,0.,king_at.z-prey.z).normalized()
	king_at += away*BACK
	king_at.z = maxf(king_at.z,-.6)
	burst = 0.
	burst_at = king.position+Vector3(0,.3,.3)
	made.emit("pup_tok")
	if king_left == 0:
		king_dizzy = 1.1
		made.emit("pup_clatter")
		backfired.emit()

func parry() -> String:
	return "Cut loose!" if act != KING else ("He falls apart!" if king_left == 0 else "Knocked back!")

# --- The house ---

func build_house(viewer: Vector3) -> void:
	clock = 0.
	# The window is somewhere else than where you stand.
	var places := [-1.,0.,1.].filter(func(x: float) -> bool: return absf(x-viewer.x) > .72)
	window_at = places[rng.randi_range(0,places.size()-1)]
	house_z = FAR
	house_to = clampf(viewer.z,4.75,9.2)-HIGH
	made.emit("pup_house")

func topple(dt: float, viewer: Vector3) -> void:
	var stand: float = STAND[stage]
	house.show()
	# It comes from above, he pushes it toward you, it creaks, and then it falls. As long as it moves it goes where you go.
	if clock < stand-STOP:
		house_to = clampf(viewer.z,4.75,9.2)-HIGH
	house_z = lerpf(FAR,house_to,smoothstep(.46,stand-STOP,clock))
	var come := smoothstep(0.,.42,clock)
	var lean := .07*smoothstep(stand-STOP,stand,clock)
	var fall := clampf((clock-stand)/TIP,0.,1.)
	house.position = Vector3(window_at,lerpf(6.5,0.,come*come),house_z)
	house.rotation = Vector3(lean+(PI*.5-lean)*fall*fall,0.,.012*sin(clock*21.)*exp(-maxf(0.,clock-.42)*4.)+.006*sin(clock*13.)*(1.-fall))
	house.scale = Vector3.ONE
	if clock >= .42 and clock-dt < .42:
		made.emit("pup_thump")
	if clock >= stand and clock-dt < stand:
		made.emit("pup_fall_house")
	if fall >= 1. and clock-dt < stand+TIP:
		rounds += 1
		made.emit("pup_crash")
		burst = 0.
		burst_at = Vector3(viewer.x,.10,viewer.z-3.6)
		land(not in_window(viewer),true)
		if act != FACADE or not alive:
			return
	if clock >= stand+TIP:
		house.scale = Vector3(1.,1.,1.-smoothstep(stand+TIP+.25,stand+TIP+.6,clock)*.98)
		house.position.y = -.10*smoothstep(stand+TIP+.25,stand+TIP+.6,clock)
	if clock >= stand+TIP+.62:
		house.hide()
		if rounds >= HOUSES[stage]:
			rest()
		else:
			build_house(viewer)
			marked.emit()

func in_window(viewer: Vector3) -> bool:
	return absf(viewer.x-window_at) < WINDOW.x and absf(viewer.z-house_to-HIGH) < WINDOW.y

# --- What it tells you ---

func instruction(viewer: Vector3) -> String:
	match act:
		CHOKE:
			return "He chokes on the sun   ·   Keep throwing"
		CLAP:
			return "!Out from between his hands!" if absf(viewer.x-spot) < HALF else "Stay here"
		THREADS:
			var line := next_line()
			if line.is_empty():
				return "Red: jump   ·   Blue: stay down"
			return "!Stay down!" if line.high else "!Jump over the red one!"
		PULL:
			return "!Walk back, or hit the cross!" if forward else "!Walk to the %s, or hit the cross!" % ("left" if side > 0. else "right")
		KING:
			return "Knock the king back" if king_left > 0 else ""
		LAUGH:
			return "Throw the sun into his mouth!"
		FACADE:
			if clock > STAND[stage]+TIP:
				return ""
			if in_window(viewer):
				return "Stay under the window"
			return "!Under the window!   ·   To the %s" % ("right" if window_at > viewer.x else "left") if absf(viewer.x-window_at) >= WINDOW.x else ("!Under the window!   ·   "+("Forward" if viewer.z > house_to+HIGH else "Back"))
	return "Aim for the Puppeteer" if age > arrival-.4 else ""

# --- What you see ---

func string_up(i: int, a: Vector3, b: Vector3, fat := .010) -> void:
	var cord := cords[i]
	var way := b-a
	cord.visible = visible and way.length() > .01
	if cord.visible:
		var y := way.normalized()
		var x := y.cross(Vector3.BACK if absf(y.z) < .9 else Vector3.RIGHT).normalized()
		cord.transform = Transform3D(Basis(x*fat,way,x.cross(y)*fat),(a+b)*.5)

func cut(from := 0) -> void:
	for i in range(from,CORDS):
		cords[i].hide()

func figure(dt: float) -> void:
	var angry := 0.
	var bite := 0.
	var at := HOME+Vector3(.16*sin(age*.6),.07*sin(age*1.1),0.)
	var time := .40
	var lean := .05
	var turn := 0.
	var idle := 1. if act == REST else 0.
	var agape := 0.
	var goal: Array[Vector3] = []
	var roll_: Array[Vector3] = [Vector3(0,0,0),Vector3(0,0,0)]     # how the hands are turned
	var grip: Array[float] = [.15,.15]                             # how far the fingers are bent
	var quick := .26
	for i in 2:
		var s := -1. if i == 0 else 1.
		goal.append(Vector3(s*(1.95+.08*sin(age*.9+i*2.)),1.90+.16*sin(age*1.2+i*1.9),-1.0))
		roll_[i] = Vector3(-.25,s*.5,-s*(.30+.12*sin(age*.8+i)))
	# The cross with the king on it hangs in his left hand, as long as he has nothing better to do with it.
	var plank := Vector3.ZERO
	var tilt := Vector3.ZERO
	match act:
		REST:
			grip[0] = 1.15
			roll_[0] = Vector3(-1.25,0.,0.)
			goal[0] += Vector3(-.10,.42,.15)
		CLAP:
			angry = .9
			var wait: float = AIM[stage]
			var u := clampf(clock/wait,0.,1.)
			var shut := smoothstep(.88,1.,u)
			var opened := 1.-smoothstep(0.,.25,clock) if claps > 0 else 0.
			quick = .07 if shut > 0. or opened > 0. else .14
			for i in 2:
				var s := -1. if i == 0 else 1.
				var wide := lerpf(1.12,.13,maxf(shut,opened))
				goal[i] = Vector3(spot+s*wide,1.30,prey.z-lerpf(2.05,1.15,shut))
				roll_[i] = Vector3(-.12,0.,-s*.10)
				grip[i] = .05
			lean = .16
			bite = .3+.5*shut
		THREADS:
			angry = .6
			var since: float = clock-.40-(sent-1)*GAP[stage]
			var hit_ := exp(-maxf(0.,since)*6.)*float(sent > 0)
			for i in 2:
				var s := -1. if i == 0 else 1.
				goal[i] = Vector3(s*1.55,1.25+.55*float(sent%2 == i)*(1.-hit_)-.30*hit_*float(sent%2 != i),-.5)
				roll_[i] = Vector3(-1.1,s*.2,0.)
				grip[i] = .5+.6*hit_
			quick = .10
			bite = .25+.4*hit_
		PULL:
			angry = 1.
			turn = side*.26*float(not forward)
			lean = .08
			at.x -= side*(.75 if forward else .45)
			# He holds the cross out to the side he pulls you to, big and in front of him, and gives it a tug.
			var tug_ := maxf(0.,sin(clock*4.6))
			plank = Vector3(side*(1.42+.24*tug_),2.02+.16*tug_,.15) if not forward else Vector3(side*.62,1.90+.22*tug_,.25-.35*tug_)
			tilt = Vector3(.55,0.,-side*(.20+.26*tug_)) if not forward else Vector3(.75-.35*tug_,0.,0.)
			var near_ := 0 if side < 0. else 1
			goal[near_] = plank+Vector3(0.,.24,-.16)
			roll_[near_] = Vector3(-1.35,0.,0.)
			grip[near_] = 1.25
			goal[1-near_] = Vector3(-side*1.75,1.55-.20*tug_,-.7)
			roll_[1-near_] = Vector3(-.6,-side*.5,side*.4)
			grip[1-near_] = .9
			quick = .12
			bite = .5
		KING:
			angry = .7
			lean = .14
			at.x += side*1.05
			plank = Vector3(clampf(king_at.x*.7,-1.2,1.2),3.05+.10*absf(sin(clock*5.5)),minf(king_at.z-.4,1.2))
			tilt = Vector3(.15+.10*sin(clock*5.5),0.,.16*sin(clock*5.5))
			goal[0] = plank+Vector3(-.05,.14,-.1)
			roll_[0] = Vector3(-1.4,0.,0.)
			grip[0] = 1.25
			goal[1] = Vector3(1.9,1.7,-.8)
			quick = .14
			bite = .3+.2*absf(sin(clock*5.5))
		LAUGH:
			# His head comes up out of the ruff, and his chin falls down to it.
			var drawn := smoothstep(0.,.35,clock)
			var ha := absf(sin(clock*9.5))
			angry = drawn
			bite = drawn*(.30+.20*ha)
			agape = drawn*(.78+.22*ha)
			lean = .07*drawn-.05*ha
			at += Vector3(0.,-.10+.08*ha,.30)*drawn
			for i in 2:
				var s := -1. if i == 0 else 1.
				goal[i] = Vector3(s*(1.62-.10*ha),1.45+.10*ha,-.85)
				roll_[i] = Vector3(-.5,s*.7,-s*.5)
				grip[i] = .5
			quick = .12
		FACADE:
			angry = 1.
			bite = .35
			var stand: float = STAND[stage]
			for i in 2:
				var s := -1. if i == 0 else 1.
				# He holds it, and then he gives it a push.
				goal[i] = Vector3(window_at*.5+s*1.45,2.6+.10*sin(clock*5.+i),house_z-.55) if clock < stand else Vector3(s*1.6,1.7,-.4)
				roll_[i] = Vector3(-.2,0.,s*.05)
				grip[i] = 1.0 if clock < stand else 0.
			quick = .16
		CHOKE:
			var cough := maxf(0.,sin(clock*7.4))*exp(-clock*.6)
			lean = .30+.22*cough
			at += Vector3(0,-.28-.10*cough,.15)
			bite = .35+.6*cough
			for i in 2:
				var s := -1. if i == 0 else 1.
				goal[i] = Vector3(s*.62,1.75+.10*cough,-1.35)
				roll_[i] = Vector3(-.4,s*1.2,-s*.6)
				grip[i] = .7
			quick = .18
		ROAR:
			var up := smoothstep(0.,.22,clock)*(1.-smoothstep(1.10,1.45,clock))
			at.y += .30*up
			lean = -.24*up
			bite = up
			angry = 1.
			for i in 2:
				var s := -1. if i == 0 else 1.
				goal[i] += Vector3(s*.35,1.25*up,.4*up)
				grip[i] = -.1
	nerves.advance(dt,angry*.85,bite)
	if act == CHOKE:
		nerves.pain = .1
	# He rises from behind the scenery, his hands first.
	var come := smoothstep(.15,arrival-1.5,age)
	var first := smoothstep(0.,arrival-2.1,age)
	seat = follow("seat",at,time,dt)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.12,hurt),.09 if hurt > 0. else .34,dt)
	var to := prey-seat
	var heading := nerves.ease_to("heading",clampf(atan2(to.x,maxf(.6,to.z)),-.6,.6)+turn,.32,dt)
	var bow := nerves.ease_to("lean",lean,.18,dt)
	# When he leans back the hem of his cloak would come forward through the scenery, so all of him goes back a little.
	body.position = seat+Vector3(0.,-4.6*(1.-come),-.14*flinch-2.1*maxf(0.,-bow))
	body.rotation = Vector3(bow-.10*flinch,heading*.45,nerves.cock*.25*idle+.03*sin(age*.9))
	parts.Head.rotation = Vector3(-bow*.6-.16*flinch+.04*sin(age*1.2),heading*.6,nerves.cock*1.5*(1.-.6*nerves.rage)+.05*sin(age*.7))
	var wide := nerves.ease_to("agape",agape,.09,dt)
	parts.Head.position = neck+Vector3(0.,.40*wide,.06*wide)
	parts.Jaw.position = hinge+Vector3(0.,-.30*wide,.02*wide)
	parts.Jaw.rotation.x = .02+.72*nerves.jaw*(1.-.45*wide)
	for i in 2:
		var s := -1. if i == 0 else 1.
		var hand := hands[i]
		var p := follow("hand%d" % i,goal[i],quick,dt)
		hand.position = p+Vector3(0.,-3.6*(1.-first),0.)
		var r := follow("roll%d" % i,roll_[i],.14,dt)
		hand.rotation = r
		hand.scale = Vector3.ONE*(1.22 if act == CLAP else 1.02)
		var bent := nerves.ease_to("grip%d" % i,grip[i],.10,dt)
		fingers[i].rotation = Vector3(0.,0.,s*bent)
		thumbs[i].rotation = Vector3(.4*bent,0.,s*.5*bent)
	string_work(dt,plank,tilt,first)
	gape(dt)

# The cross, the king, and everything that hangs on strings.
func string_work(dt: float, plank: Vector3, tilt: Vector3, first: float) -> void:
	if plank == Vector3.ZERO:
		plank = hands[0].position+Vector3(.02,-.22,.22)
	var p := follow("plank",plank,.10,dt)
	cross.position = p
	cross.rotation = follow("tilt",tilt,.12,dt)
	cross.scale = Vector3.ONE*nerves.ease_to("big",1.55 if act == PULL else .95,.10,dt)
	cross.visible = act not in [CLAP,THREADS,LAUGH,FACADE,CHOKE,ROAR]
	var shown: bool = act in [REST,KING]
	king.visible = visible and shown and first > .5
	var dizzy := king_dizzy > 0. and king_out
	var dead := king_out and king_left == 0
	var hop := absf(sin(clock*5.5))*.16*float(king_out and not dizzy)
	var hang := p+Vector3(0.,-1.32,.0)
	var stand := Vector3(king_at.x,.86*1.15+hop,king_at.z)
	var out := nerves.ease_to("out",1. if king_out else 0.,.16,dt)
	king.position = hang.lerp(stand,out)+(Vector3(0,-.5*smoothstep(1.1,.6,king_dizzy),0.) if dead else Vector3.ZERO)
	king.scale = Vector3.ONE*lerpf(.80,1.15,out)
	var face_ := atan2(prey.x-king_at.x,prey.z-king_at.z) if king_out else 0.
	king.rotation = Vector3((-.55*sin(minf(1.,king_dizzy/.62)*PI) if dizzy and not dead else 0.)-(1.35*smoothstep(1.1,.55,king_dizzy) if dead else 0.),face_+.10*sin(age*1.4)*(1.-out),.10*sin(clock*5.5)*out+.14*sin(age*1.7)*(1.-out))
	var swing := sin(clock*5.5) if king_out else .35*sin(age*1.9)
	limbs.KingLegL.rotation.x = .7*swing
	limbs.KingLegR.rotation.x = -.7*swing
	limbs.KingArmL.rotation = Vector3(-.5*swing,0.,-.5-.3*absf(swing)-.9*float(dizzy))
	limbs.KingArmR.rotation = Vector3(-1.35-.35*sin(clock*5.5+.6) if king_out else -.4+.2*swing,0.,.25+.9*float(dizzy))
	limbs.KingHead.rotation = Vector3(.06*swing,.2*sin(age*1.3),.16*swing)
	if not cross.visible or not visible:
		cut()
		return
	var arms := [cross.to_global(Vector3(-.5,0,0)),cross.to_global(Vector3(.5,0,0)),cross.to_global(Vector3(0,0,.5)),cross.to_global(Vector3(0,0,-.5))]
	if act == PULL:
		# They are tied to your wrists and to your shoulders.
		var you := [Vector3(-.62,.55,-1.2),Vector3(.62,.55,-1.2),Vector3(-.30,1.15,-1.5),Vector3(.30,1.15,-1.5)]
		var taut := smoothstep(0.,.30,clock)
		for i in 4:
			var end: Vector3 = Vector3(prey.x,0.,prey.z)+you[i]
			string_up(i,arms[i],(arms[i] as Vector3).lerp(end,taut),.016)
		cut(4)
	elif king.visible and not dead:
		string_up(0,arms[2],limbs.KingHead.to_global(Vector3(0,.55,0)))
		string_up(1,arms[0],limbs.KingArmL.to_global(Vector3(0,-.36,0)))
		string_up(2,arms[1],limbs.KingArmR.to_global(Vector3(0,-.36,0)))
		string_up(3,arms[3],king.to_global(Vector3(0,.15,-.25)))
		cut(4)
	else:
		cut()

# All his strings break at once. The cloak is empty, the mask lies on the floor, and the king makes a bow.
func perish(t: float) -> void:
	fallen = t
	clear()
	cut()
	var dt := 1./60.
	age += dt
	burst += dt
	var reel := 1.-smoothstep(.0,.30,t)
	var sink := smoothstep(.16,.58,t)
	var gone_ := smoothstep(.82,1.,t)
	free = smoothstep(.30,.42,t)
	seat = seat.lerp(HOME,.05)
	body.position = Vector3(seat.x,lerpf(seat.y,.50,sink*sink),lerpf(seat.z,-1.2,sink))
	body.rotation = Vector3(.10*sin(age*7.)*reel-1.05*smoothstep(.40,.62,t),body.rotation.y*.95,.18*sin(age*9.)*reel)
	body.scale = Vector3.ONE*(1.-gone_)+Vector3.ONE*.001
	parts.Head.rotation = parts.Head.rotation.lerp(Vector3(.25,0.,.5*smoothstep(.45,.62,t)),.08)
	parts.Jaw.rotation.x = lerpf(parts.Jaw.rotation.x,.6,.1)
	parts.Head.position = parts.Head.position.lerp(neck,.1)
	parts.Jaw.position = parts.Jaw.position.lerp(hinge,.1)
	for i in 2:
		var s := -1. if i == 0 else 1.
		var hand := hands[i]
		var drop := smoothstep(.08,.34,t)
		hand.position = hand.position.lerp(Vector3(s*1.75,.24,.1),.09*drop+.01)
		hand.rotation = hand.rotation.lerp(Vector3(-1.45,0.,s*.5),.09*drop)
		hand.scale = Vector3.ONE*(1.-gone_)+Vector3.ONE*.001
		fingers[i].rotation.z = lerpf(fingers[i].rotation.z,s*.7,.05)
	cross.show()
	cross.position = cross.position.lerp(Vector3(-.9,.08,.9),.08)
	cross.rotation = cross.rotation.lerp(Vector3.ZERO,.08)
	cross.scale = Vector3.ONE*.95*(1.-gone_)+Vector3.ONE*.001
	king.show()
	var bow := smoothstep(.50,.62,t)*(1.-smoothstep(.76,.86,t))
	king.position = king.position.lerp(Vector3(.75,.98,1.2),.07)
	king.scale = Vector3.ONE*1.15*(1.-gone_)+Vector3.ONE*.001
	king.rotation = Vector3(.85*bow,atan2(prey.x-king.position.x,prey.z-king.position.z),0.)
	limbs.KingLegL.rotation.x = 0.
	limbs.KingLegR.rotation.x = .35*bow
	limbs.KingArmR.rotation = Vector3(.3,0.,.3+.9*bow)
	limbs.KingArmL.rotation = Vector3(-1.1*bow,0.,-.3)
	limbs.KingHead.rotation = Vector3(.2*bow,0.,0.)
	nerves.advance(dt,0.,reel)
	nerves.pain = .1
	for paint in hides.values():
		paint.set_shader_parameter("hit",flare())
	face.express(nerves,prey,0.)
	if burst > 1. and t < .7:
		burst = 0.
		burst_at = body.position+Vector3(rng.randf_range(-.8,.8),.9,.7)
	sparkle()
