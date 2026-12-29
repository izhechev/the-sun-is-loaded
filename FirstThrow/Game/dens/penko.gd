extends "res://chief.gd"
# Bai Penko, who keeps the Green Room. Some days he has had enough of customers. He is a boss then, but none of the eight:
# you meet him in the middle of a floor, and afterwards he is so sorry that everything costs half.
#   receipt  he lets rolls of paper run over the floor, as wide as the room. Jump over each of them.
#   sale     three prices come up out of the floor, one in front of each lane. Where the discount is the biggest nothing falls on you. Later he changes the prices at the last moment.
#   drawer   the till shoots its drawer at you. Step out of the lane. A coin stays where it ends.
#   tags     price tags hang in the air and fly at you one by one. Hit one, and it goes back to him. That hurts him more than anything you could say.
#   smoke    he breathes in with his mouth wide open: throw it in. If you don't, he fills the room, and only next to the fan that turns you can breathe.
# At two thirds of his health his hat flies off, at one third he bites his cigar in two.
const TITLE := "Bai Penko"
const CRY := "Put out!"
const WAVE := "Receipt"
const GULLET := Vector3(.66,.52,.50)
const HOME := Vector3(0.,1.86,-1.25)
signal tossed(at: Vector3)           # a coin has fallen out of the drawer
enum { RECEIPT = 3, SALE, DRAWER, TAGS, SMOKE, PUFF }

const ROLLS := [2,3,4]
const GAP := [1.30,1.12,.98]
const ROLL := [4.6,5.2,5.8]
const START := -.55
const OVER := .44
const LANES := [-1.05,0.,1.05]
const SALES := [1,2,2]
const READ := [2.35,2.10,1.95]       # so long you have to read the signs
const SWAP := .40                    # and at this part of it he changes them, once he is angry enough
const FALL := .30
const AIM := [1.15,1.02,.92]
const STILL := .56                   # so long before it comes the drawer no longer follows you
const SHOTS := [2,3,4]
const HALF := .60
const OUT := .13
const BACK := .62
const MANY := [2,3,4]
const NEXT := [.80,.70,.62]
const HANG := .72                    # how long a tag hangs there before it flies
const FAST := 7.6
const SHARP := .50
const PULL := [.95,1.1,1.25]
const CLOUD := [1.65,1.45,1.28]      # so long the smoke needs to get to you
const FRESH := .42                   # this far to the side of the fan you can breathe
const LINGER := 1.0

var seat := HOME
var hands: Array[Node3D] = []
var arms: MultiMesh
var till: Node3D
var drawer: Node3D
var coils: MultiMesh
var rolls: Array[Node3D] = []
var paper: Array[MeshInstance3D] = []
var goods: Array[Node3D] = []
var tags: Array[Node3D] = []
var flying: Array[Dictionary] = []   # what each tag is doing
var rows: Array[Dictionary] = []
var lanes: Array[Lane] = []
var puffs := MultiMeshInstance3D.new()
var steam := MultiMeshInstance3D.new()
var signs := [0,1,2]                 # which lane each price stands in. The last one is the best
var signs_at := [0.,0.,0.]
var signs_up := 0.
var swapped := false
var done := 0
var spot := 0.
var deep := 5.75
var shot := 0.                       # how far out the drawer is
var fan := 1.                        # on which side a fan turns, and how fast
var fan_speed := 0.
var fog := 0.                        # how much smoke there is in the room
var fog_age := 0.
var bitten := 0
var dropped := 9.                    # since the goods came down
var purse := 0                       # so many coins can still fall out of the drawer
var rang := false                    # and whether one just has
var neck := Vector3.ZERO
var hinge := Vector3.ZERO
var tray := Vector3.ZERO

func _init() -> void:
	super()
	nerves = Nerves.new(43)
	cues = ["penko_inhale","penko_fan"]
	arrival = 3.2
	gulp = SMOKE
	breaths = [2.3,2.05,1.85]
	stunned = 2.2
	gloaming = .85

func voice(what: String) -> String:
	return "penko_"+what

func _ready() -> void:
	build("dens/penko","penko",["Body","Head","Jaw","Hat","Cigar"],
		[["EyeL",.205,"ffe03a","ff5a34","8a1020"],["EyeR",.205,"ffe03a","ff5a34","8a1020"]],{"rim_tone":Vector3(.7,1.,.8)})
	for name in ["L","R"]:
		hands.append(free_piece("Hand"+name))
	till = free_piece("Till")
	drawer = free_piece("Drawer")
	arms = string("Sleeve",16)
	coils = string("Coil",22)
	rolls = copies("Roll",4)
	for name in ["Crate","Tin","Melon"]:
		goods.append_array(copies(name,3))
	tags = copies("Tag",4)
	neck = parts.Head.position
	hinge = parts.Jaw.position
	for i in 2:
		var lane := Lane.new()
		add_child(lane)
		lanes.append(lane)
	for i in 4:
		rows.append({"z":0.,"live":false,"spent":true,"from":0.})
		flying.append({"live":false,"age":0.,"at":Vector3.ZERO,"from":Vector3.ZERO,"way":Vector3.ZERO,"back":-1.})
		var sheet := PlaneMesh.new()
		sheet.size = Vector2(4.2,1.)
		var strip := MeshInstance3D.new()
		strip.mesh = sheet
		strip.material_override = Decor.finish("Snow",{"glow":.10})
		strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(strip)
		strip.hide()
		paper.append(strip)
	cloud(puffs,96,1.)
	cloud(steam,24,.35)

# Balls of cotton, for the smoke and for the steam from his ears.
func cloud(to: MultiMeshInstance3D, count: int, glow: float) -> void:
	var ball := SphereMesh.new()
	ball.radius = .5
	ball.height = 1.
	ball.radial_segments = 14
	ball.rings = 8
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = ball
	many.instance_count = count
	to.multimesh = many
	var paint := Decor.finish("Snow",{"glow":.10*glow})
	paint.set_shader_parameter("dye",Basis(Vector3(.62,.0,.0),Vector3(.0,.60,.0),Vector3(.0,.0,.74)) if count > 40 else Basis.IDENTITY)
	to.material_override = paint
	to.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	to.custom_aabb = AABB(Vector3(-9,-2,-9),Vector3(18,12,26))
	add_child(to)
	to.hide()

func settle() -> void:
	home = HOME
	seat = HOME
	signs_up = 0.
	fan_speed = 0.
	fog = 0.
	shot = 0.
	purse = 4
	body.scale = Vector3.ONE
	for thing in hands+[till,drawer]:
		thing.show()
		thing.scale = Vector3.ONE

func leave() -> void:
	super()
	for thing in hands+[till,drawer]:
		thing.hide()
	for many: MultiMesh in [arms,coils]:
		for i in many.instance_count:
			gone(many,i)
	puffs.hide()
	steam.hide()

func clear() -> void:
	for lane in lanes:
		if lane.is_inside_tree():
			lane.hide()
	for row in rows:
		row.live = false
		row.spent = true
	for tag in flying:
		tag.live = false
		tag.back = -1.
	for thing in rolls+goods+tags+paper:
		thing.hide()
	dropped = 9.
	shot = 0.

func trim() -> void:
	if parts.has("Hat"):
		parts.Hat.visible = stage < 1
		parts.Cigar.visible = stage < 2

func loses(index: int) -> Vector3:
	return parts.Hat.global_position+Vector3(0,.5,0) if index == 0 else parts.Cigar.global_position

func center() -> Vector3:
	return body.position+Vector3(0.,.42,.20)

func radii() -> Vector3:
	return Vector3(1.12,1.50,.86) if age >= arrival-1. else Vector3.ZERO

func crest() -> Vector3:
	return body.position+Vector3(-1.2,2.3,.4)

func mouth() -> Vector3:
	return parts.Head.to_global(Vector3(0.,-.62,.66))

func warning() -> float:
	match act:
		SALE:
			return clampf(clock/READ[stage],0.,1.) if done < SALES[stage] else -1.
		DRAWER:
			return clampf(clock/AIM[stage],0.,1.) if clock < AIM[stage] else -1.
		SMOKE:
			return breath_drawn()
		PUFF:
			return clampf(clock/CLOUD[stage],0.,1.) if clock < CLOUD[stage] else -1.
	return -1.

func deck() -> Array:
	return [RECEIPT,SALE,DRAWER,TAGS,SMOKE]

func begin(viewer: Vector3) -> void:
	done = 0
	match act:
		RECEIPT:
			made.emit("penko_tear")
		SALE:
			put_signs(viewer.x)
		DRAWER:
			spot = viewer.x
			rang = false
			made.emit("penko_crank")
		TAGS:
			made.emit("penko_grunt")
		SMOKE:
			made.emit("penko_inhale")

func perform(dt: float, viewer: Vector3, height: float) -> void:
	match act:
		RECEIPT:
			if done < ROLLS[stage]:
				if clock >= .70+done*GAP[stage]:
					unroll()
			elif not rows.any(func(row: Dictionary) -> bool: return row.live):
				rest()
		SALE:
			sell(viewer)
		DRAWER:
			ring_up(dt,viewer)
		TAGS:
			if done < MANY[stage]:
				if clock >= .45+done*NEXT[stage]:
					throw_tag()
			elif not flying.any(func(tag: Dictionary) -> bool: return tag.live or tag.back >= 0.):
				rest()
		SMOKE:
			if clock >= breaths[stage]:
				hushed.emit()
				go(PUFF)
				bitten = 0
				# The fan that turns is the one that is farther away.
				fan = -signf(viewer.x) if absf(viewer.x) > .3 else (1. if rng.randf() < .5 else -1.)
				fog_age = 0.
				made.emit("penko_blow")
				made.emit("penko_fan")
				marked.emit()
		PUFF:
			breathe_out(viewer)

func meanwhile(dt: float, viewer: Vector3, height: float) -> void:
	for i in rows.size():
		if rows[i].live:
			run(i,dt,viewer,height)
	for i in flying.size():
		if flying[i].live or flying[i].back >= 0.:
			fly(i,dt,viewer,height)
	dropped += dt
	signs_up = move_toward(signs_up,1. if act == SALE and done < SALES[stage] else 0.,dt*(3.4 if act == SALE else 1.8))
	for i in 3:
		signs_at[i] = lerpf(signs_at[i],LANES[signs[i]],1.-exp(-dt*11.))
	fan_speed = move_toward(fan_speed,1. if act == PUFF else 0.,dt*(4. if act == PUFF else .8))
	fog = move_toward(fog,1. if act == PUFF and clock < CLOUD[stage]+LINGER else 0.,dt*(.95 if act == PUFF else 1.5))
	fog_age += dt

func tug() -> Vector2:
	if not alive or act != SMOKE:
		return Vector2.ZERO
	return Vector2(0.,-1.)*PULL[stage]*smoothstep(.25,.6,clock)

# --- The receipt ---

func unroll() -> void:
	var i := done%4
	rows[i] = {"z":START,"live":true,"spent":false,"from":START}
	done += 1
	made.emit("penko_roll")

func run(i: int, dt: float, viewer: Vector3, height: float) -> void:
	var row := rows[i]
	row.z += ROLL[stage]*dt
	var it := rolls[i]
	var fall := clampf((row.z-START)/1.3,0.,1.)
	it.visible = visible
	it.position = Vector3(0.,.36+1.5*(1.-fall)*(1.-fall)+.08*absf(sin(row.z*3.))*float(fall >= 1.),row.z)
	it.rotation = Vector3(row.z/.36,0.,.05*(1.-fall))
	it.scale = Vector3.ONE*(.55+.45*fall)
	# The paper it leaves behind.
	var strip := paper[i]
	strip.visible = visible and row.z > START+1.2
	var tail := maxf(START+1.2,row.z-5.5)
	strip.position = Vector3(0.,.030+.004*i,(row.z+tail)*.5)
	strip.scale = Vector3(1.,1.,maxf(.001,row.z-tail))
	if not row.spent and row.z >= viewer.z-.10:
		row.spent = true
		land(height < OVER)
		if not alive or act != RECEIPT:
			return
	if row.z > viewer.z+3.2:
		row.live = false
		it.hide()
		strip.hide()

func wave_eta(viewer: Vector3) -> float:
	if act != RECEIPT:
		return -1.
	var best := -1.
	for row in rows:
		if row.live and not row.spent:
			var left: float = maxf(0.,viewer.z-row.z)/ROLL[stage]
			best = left if best < 0. else minf(best,left)
	return best

# --- The sale ---

# The best price is never where you already are.
func put_signs(x: float) -> void:
	signs = [0,1,2]
	signs.erase(lane_of(x))
	if rng.randf() < .5:
		signs.reverse()
	signs.insert(rng.randi_range(0,1),lane_of(x))
	for i in 3:
		signs_at[i] = LANES[signs[i]]
	swapped = stage == 0
	clock = 0.
	made.emit("penko_sale")

# The lane where nothing falls.
func best() -> int:
	return signs[2]

func lane_of(x: float) -> int:
	return clampi(roundi(x/1.05)+1,0,2)

func safe(x: float) -> bool:
	return absf(x-LANES[best()]) < .525

func sell(viewer: Vector3) -> void:
	if done >= SALES[stage]:
		if clock >= .7:
			rest()
		return
	var wait: float = READ[stage]
	if not swapped and clock >= wait*SWAP:
		# Not today.
		swapped = true
		var free := [0,1].filter(func(i: int) -> bool: return signs[i] != lane_of(viewer.x))
		var other: int = free[rng.randi_range(0,free.size()-1)]
		var held: int = signs[2]
		signs[2] = signs[other]
		signs[other] = held
		made.emit("penko_swap")
	if clock > wait-.55:
		var k := 0
		for lane in 3:
			if lane != best():
				lanes[k].aim_at(Vector3(LANES[lane],0.,1.4),Vector3(LANES[lane],0.,viewer.z),.50)
				lanes[k].timing(clampf((clock-wait+.55)/.55,0.,1.))
				k += 1
	if clock < wait:
		if clock > wait-FALL:
			drop_goods((clock-wait+FALL)/FALL,viewer.z)
		return
	drop_goods(1.,viewer.z)
	for lane in lanes:
		lane.hide()
	dropped = 0.
	done += 1
	made.emit("penko_crash")
	land(not safe(viewer.x))
	if act != SALE or not alive:
		return
	clock = 0.
	if done < SALES[stage]:
		put_signs(viewer.x)
		marked.emit()

# Three things for each of the two bad lanes, close to you.
func drop_goods(t: float, z: float) -> void:
	var k := 0
	for lane in 3:
		if lane == best():
			continue
		for i in 3:
			var it := goods[(i*3+k)%9]
			it.visible = visible
			it.position = Vector3(LANES[lane]+.10*sin(i*2.4+k),lerpf(6.2+.5*i,.50,t*t),z-2.6+1.5*i)
			it.rotation = Vector3(t*2.+i,i*1.3+k,t*1.4*(1. if i%2 else -1.))
			it.scale = Vector3.ONE*.92
		k += 1

# --- The drawer ---

func ring_up(dt: float, viewer: Vector3) -> void:
	var wait: float = AIM[stage]
	if clock < wait:
		shot = 0.
		if clock < wait-STILL:
			spot = lerpf(spot,ahead(viewer,wait-clock).x if absf(pace.x) > .3 else viewer.x,1.-exp(-dt*15.))
			deep = viewer.z
		lanes[0].aim_at(Vector3(till.position.x,0.,.6),Vector3(spot,0.,deep),HALF-.03)
		lanes[0].timing(clock/wait)
		return
	if lanes[0].visible:
		lanes[0].hide()
		made.emit("penko_drawer")
		land(absf(viewer.x-spot) < HALF,true)
		if done == 0 and purse:
			purse -= 1
			rang = true
			tossed.emit(Vector3(spot,1.1,deep-.8))
		if act != DRAWER or not alive:
			return
	var t := clock-wait
	shot = minf(1.,t/OUT)*(1.-smoothstep(.26,BACK,t))
	if t >= BACK+.10:
		done += 1
		if done >= SHOTS[stage]:
			rest()
		else:
			clock = 0.
			spot = viewer.x
			made.emit("penko_crank")
			marked.emit()

# --- The tags ---

func throw_tag() -> void:
	var i := done%4
	var side := -1. if i%2 else 1.
	flying[i] = {"live":true,"age":0.,"at":hands[1].position,"from":hands[1].position,"way":Vector3.ZERO,"back":-1.,
		"hang":Vector3(side*(.70+.55*float(i/2)),2.15+.40*float(i%3),.75+.25*float(i%2))}
	done += 1
	made.emit("penko_throw")

func fly(i: int, dt: float, viewer: Vector3, height: float) -> void:
	var tag := flying[i]
	var it := tags[i]
	tag.age += dt
	it.visible = visible
	it.scale = Vector3.ONE*1.05
	if tag.back >= 0.:
		# Back to where it came from.
		tag.back += dt/.34
		it.position = tag.at.lerp(center()+Vector3(0,.3,.6),minf(1.,tag.back))
		it.rotation.z += dt*22.
		if tag.back >= 1.:
			tag.back = -1.
			tag.live = false
			it.hide()
			made.emit("penko_ow")
			backfired.emit()
		return
	var u := minf(1.,tag.age/.30)
	if tag.age < .30+HANG:
		tag.at = tag.from.lerp(tag.hang,1.-pow(1.-u,3.))+Vector3(0.,.05*sin(tag.age*7.+i),0.)
		it.rotation = Vector3(-.15,clampf((viewer.x-tag.at.x)*.18,-.5,.5),.25*sin(tag.age*5.+i)+TAU*(1.-u))
		if tag.age+dt >= .30+HANG:
			var goal := ahead(viewer,.30) if pace.length() > .3 else viewer
			tag.way = (Vector3(goal.x,1.55,goal.z)-tag.at).normalized()*FAST
			made.emit("penko_whizz")
	else:
		tag.at += tag.way*dt
		it.rotation.z += dt*26.
		if tag.at.z >= viewer.z-.12:
			tag.live = false
			it.hide()
			land(absf(viewer.x-tag.at.x) < SHARP and height < 1.02)
			return
	it.position = tag.at

func loose() -> int:
	return 4

func loose_at(k: int) -> Vector3:
	return flying[k].at

func loose_size(k: int) -> Vector3:
	return Vector3(.56,.56,.42) if flying[k].live and flying[k].back < 0. and flying[k].age > .22 else Vector3.ZERO

func knock(k: int) -> void:
	if flying[k].live and flying[k].back < 0.:
		flying[k].back = 0.
		flying[k].live = false
		made.emit("parry")

func parry() -> String:
	return "Sent back!"

# --- The smoke ---

func fresh(x: float) -> bool:
	return x*fan > FRESH

func breathe_out(viewer: Vector3) -> void:
	var wait: float = CLOUD[stage]
	if bitten < 2 and clock >= wait+LINGER*.8*bitten:
		bitten += 1
		if bitten == 1 or not fresh(viewer.x):
			made.emit("penko_cough" if not fresh(viewer.x) else "penko_whizz")
			land(not fresh(viewer.x))
			if act != PUFF or not alive:
				return
	if clock >= wait+LINGER+.35:
		hushed.emit()
		rest()

# --- What it tells you ---

func instruction(viewer: Vector3) -> String:
	match act:
		CHOKE:
			return "He coughs   ·   Keep throwing"
		RECEIPT:
			return "!Jump over the roll!" if wave_eta(viewer) >= 0. and wave_eta(viewer) < .75 else "Paper is coming. Get ready to jump"
		SALE:
			if done >= SALES[stage]:
				return ""
			if clock > READ[stage]-.55 and not safe(viewer.x):
				return "!Out of here!"
			return "Go to the biggest discount"
		DRAWER:
			return "!Out of the lane!" if clock < AIM[stage] and absf(viewer.x-spot) < HALF else "A coin fell out of it" if rang else ""
		TAGS:
			return "Hit the tags   ·   They fly back to him"
		SMOKE:
			return "Throw it into his mouth!"
		PUFF:
			return "Here you can breathe" if fresh(viewer.x) else "!To the fan on the %s!" % ("right" if fan > 0. else "left")
	return "Aim for Bai Penko" if age > arrival-.4 else ""

# --- What you see ---

func figure(dt: float) -> void:
	var angry := .35
	var bite := 0.
	var at := HOME+Vector3(.08*sin(age*.8),.04*sin(age*1.4),0.)
	var time := .30
	var lean := .05
	var gape := 0.
	var puff := 0.
	# On his hips, one of them pointing at the door.
	var goal: Array[Vector3] = [at+Vector3(-1.42,-.36+.04*sin(age*1.4),.42),at+Vector3(1.38,.30+.16*sin(age*2.3),.85)]
	var twist_: Array[Vector3] = [Vector3(.2,.3,-.5),Vector3(-.5,.4,.12*sin(age*4.6))]
	var quick := .13
	var box := Vector3(1.95,.58,-.9)
	var box_turn := -.35
	var box_time := .16
	var arrived := smoothstep(0.,arrival-1.2,age)
	match act:
		RECEIPT:
			angry = .7
			var beat: float = fposmod(clock-.70,GAP[stage])/GAP[stage] if clock > .70 and done < ROLLS[stage] else clampf((clock/.70),0.,1.)
			var wind := smoothstep(.45,.85,beat)*(1.-smoothstep(.92,1.,beat)) if done < ROLLS[stage] else 0.
			lean = -.12*wind+.26*(1.-wind)
			goal[0] = at+Vector3(-.95,.10+1.5*wind,.95-.6*wind)
			goal[1] = at+Vector3(.95,.10+1.5*wind,.95-.6*wind)
			bite = .5*wind
			quick = .08
		SALE:
			angry = .8
			if done < SALES[stage]:
				var u := clampf(clock/READ[stage],0.,1.)
				var clap := smoothstep(.90,1.,u)
				lean = -.10+.30*clap
				# Up with the hands, everything must go! And then he claps.
				goal[0] = at+Vector3(-1.25+1.05*clap,1.75+.10*sin(age*9.)-1.2*clap,.7+.45*clap)
				goal[1] = at+Vector3(1.25-1.05*clap,1.75+.10*sin(age*9.+1.)-1.2*clap,.7+.45*clap)
				bite = .35+.4*absf(sin(age*7.))
				quick = .07
			else:
				goal[0] = at+Vector3(-.25,.45,1.15)
				goal[1] = at+Vector3(.25,.45,1.15)
		DRAWER:
			angry = .85
			var u := clampf(clock/AIM[stage],0.,1.)
			var kick := smoothstep(0.,.05,clock-AIM[stage])*(1.-smoothstep(.10,.5,clock-AIM[stage]))
			box = Vector3(clampf(spot*.35,-.5,.5),1.42+.03*sin(age*23.)*u,.42-.30*kick)
			box_turn = atan2(spot-box.x,deep-box.z)
			box_time = .05
			lean = .10-.25*kick
			goal[0] = box+Vector3(-.92,-.05,.0)
			goal[1] = box+Vector3(.92,.12+.20*sin(clock*17.)*float(u < .7),.0)
			bite = kick
			quick = .05
		TAGS:
			angry = .75
			var beat: float = fposmod(clock-.45,NEXT[stage])/NEXT[stage] if clock > .45 and done < MANY[stage] else 0.
			var throw := smoothstep(.55,1.,beat) if done < MANY[stage] else 0.
			goal[1] = at+Vector3(1.25-.4*throw,.75+.9*throw,.6+.2*throw)
			goal[0] = at+Vector3(-1.2,.35,.75)
			lean = .12
			quick = .07
		SMOKE:
			angry = .6
			gape = smoothstep(.08,.36,clock)
			var full := smoothstep(.2,breaths[stage],clock)
			lean = -.20*gape
			puff = .10*full
			goal[0] = at+Vector3(-1.15-.2*full,.10+.05*sin(age*19.)*full,.75)
			goal[1] = at+Vector3(1.15+.2*full,.10+.05*sin(age*19.+1.)*full,.75)
		PUFF:
			angry = .8
			var out := 1.-smoothstep(.25,1.1,clock)
			gape = .55*out
			lean = .34*out
			puff = .10*out
			goal[0] = at+Vector3(-.75,.62,1.0)
			goal[1] = at+Vector3(.75,.62,1.0)
			quick = .07
		CHOKE:
			var cough := absf(sin(clock*6.4))*exp(-clock*.45)
			lean = .10+.34*cough
			gape = .75*cough
			goal[0] = at+Vector3(-.42,.62,.95)
			goal[1] = at+Vector3(.42,.62,.95)
			at.y += .10*cough
			quick = .06
		ROAR:
			var lift := smoothstep(0.,.22,clock)*(1.-smoothstep(1.10,1.45,clock))
			at.y += .26*lift
			lean = -.24*lift
			bite = lift
			gape = .8*lift
			angry = 1.
			goal[0] = at+Vector3(-1.45,1.35*lift+.1,.45)
			goal[1] = at+Vector3(1.45,1.35*lift+.1,.45)
	nerves.advance(dt,angry*.9,bite)
	if act == CHOKE:
		nerves.pain = .12
	# He comes through the shutter, one step at a time, and every step shakes the shelves.
	var tip := 1.-arrived
	at += Vector3(0.,.20*absf(sin(age*3.4))*tip,-3.4*tip)
	seat = follow("seat",at,time,dt)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.12,hurt),.09 if hurt > 0. else .34,dt)
	var to := prey-seat
	var heading := nerves.ease_to("heading",clampf(atan2(to.x,maxf(.6,to.z)),-.55,.55),.26,dt)
	var bow := nerves.ease_to("lean",lean,.09,dt)
	var fat := nerves.ease_to("fat",puff,.10,dt)
	var open_ := nerves.ease_to("open",gape,.07,dt)
	var breath := sin(age*1.6)
	body.position = seat+Vector3(0.,0.,-.12*flinch)
	body.scale = Vector3(1.+.012*breath+fat,1.-.008*breath,1.+.012*breath+fat)
	body.rotation = Vector3(bow*.5-.08*flinch,heading*.5,.02*sin(age*.9)+.07*sin(age*3.4)*tip)
	# When he is really angry his head shakes a little, slowly, like somebody who can't believe it.
	parts.Head.rotation = Vector3(-bow*.25-.16*flinch-.22*open_*float(act == SMOKE),heading*.45+.05*sin(age*2.1)*nerves.rage,nerves.cock*1.1*(1.-.6*nerves.rage)+.04*sin(age*.8))
	parts.Head.position = neck+Vector3(0.,.02*breath,.03*bow)
	parts.Jaw.rotation.x = .02+.42*nerves.jaw+.98*open_+.02*sin(age*1.6)
	parts.Jaw.position = hinge+Vector3(0.,-.10*open_,.02*open_)
	parts.Hat.rotation = Vector3(-.08*nerves.jaw-.18*open_,0.,.06*sin(age*1.1)+.2*flinch)
	parts.Hat.position.y = .52+.10*nerves.rage*absf(sin(age*5.))
	parts.Cigar.rotation = Vector3(.10-.25*nerves.jaw,.55,0.)
	for i in 2:
		hands[i].position = follow("hand%d" % i,goal[i]+Vector3(0.,0.,-3.4*tip*float(act == REST)),quick,dt)
		hands[i].rotation = follow("turn%d" % i,twist_[i],.12,dt)
	till.position = follow("till",box+Vector3(0.,0.,-1.5*tip*float(act == REST)),box_time,dt)
	till.rotation.y = nerves.ease_to("tillturn",box_turn,.08,dt)
	pull_out()
	limbs()
	boil(dt)
	fill(dt)
	if dropped < .75:
		# What has fallen jumps once and lies still, and then it is swept away.
		for i in 9:
			if goods[i].visible:
				goods[i].position.y = .50+.35*maxf(0.,sin(dropped*9.))*exp(-dropped*5.)
				goods[i].scale = Vector3.ONE*maxf(.001,.92*(1.-smoothstep(.45,.75,dropped)))
	elif act != SALE or clock < READ[stage]-FALL:
		for it in goods:
			it.hide()

# The drawer: in the till, or at the end of its spring.
func pull_out() -> void:
	var from := till.to_global(Vector3(0.,-.24,.62))
	var way := Vector3(spot,1.05,deep+.35)-from
	drawer.visible = till.visible
	drawer.position = from+way*shot
	drawer.rotation.y = till.rotation.y
	drawer.scale = Vector3.ONE*till.scale.x*(.86+.30*shot)
	var far := way.length()*shot
	var count := clampi(ceili(far/.24),0,22) if shot > .02 else 0
	for k in 22:
		if k >= count:
			gone(coils,k)
	if count:
		thread(coils,0,count,from,from+way*shot*.5+Vector3(.05*sin(age*40.),-.10*(1.-shot),0.),from+way*shot-way.normalized()*.8,1.,.30)

func limbs() -> void:
	for i in 2:
		var s := -1. if i == 0 else 1.
		var root := body.to_global(Vector3(s*.98,.16,.02))
		var wrist := hands[i].to_global(Vector3(.04*s,-.42,0.))
		var elbow := (root+wrist)*.5+Vector3(s*.36,-.24,-.10)
		thread(arms,i*8,8,root,elbow,wrist,1.,.27)

# Steam comes out of his ears, more of it the angrier he is.
func boil(_dt: float) -> void:
	steam.visible = visible and age > arrival*.5
	var much := .25+.75*nerves.rage+(.4 if stage > 0 else 0.)
	for i in 24:
		var s := -1. if i%2 else 1.
		var u := fposmod(age*(.85+.05*(i%5))+i/24.*2.,1.)
		var from: Vector3 = parts.Head.to_global(Vector3(s*.92,.08,0.))
		if stage > 0 and i%3 == 0:
			from = parts.Head.to_global(Vector3(.12*s,.86,0.))
		var at := from+Vector3(s*(.75*u+.15*sin(i*2.1)),.35*u+1.1*u*u,-.1-.2*u)
		var size_ := .30*much*sin(PI*pow(u,.7))*(.7+.3*sin(i*1.7))
		steam.multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*maxf(.001,size_)),at))

# The smoke: out of his mouth, all over the floor, and into the fan. Next to the fan there is none.
func fill(_dt: float) -> void:
	puffs.visible = visible and fog > .01
	if not puffs.visible:
		return
	var from := mouth()
	for i in 96:
		var a := i*2.399963
		var u := (i+.5)/96.
		var x := lerpf(-3.4,FRESH-.55,fposmod(i*.618034,1.))*fan
		var z := 1.0+8.6*u
		var rest_ := Vector3(x+.25*sin(age*.9+a),.35+2.0*fposmod(i*.3819,1.)+.14*sin(age*1.3+a*2.),z)
		var way := clampf(fog*1.55-.55*u,0.,1.)
		var at := from.lerp(rest_,1.-pow(1.-way,2.))
		var drain := 1.-smoothstep(0.,.75,fog) if act != PUFF or clock > CLOUD[stage]+LINGER else 0.
		at = at.lerp(Vector3(5.4*fan,2.55,5.),drain*drain)
		var size_ := (.62+.55*fposmod(i*.77,1.))*smoothstep(0.,.35,way)*(1.-.8*drain)
		# Not right into your eyes: you have to see what comes next.
		size_ *= smoothstep(.35,1.35,at.distance_to(prey))*.85+.15
		puffs.multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(size_*1.15,size_,size_*1.1).max(Vector3.ONE*.001)),at))

# He swells up like a balloon, and then the air goes out of him.
func perish(t: float) -> void:
	fallen = t
	clear()
	var dt := 1./60.
	age += dt
	burst += dt
	fog = move_toward(fog,0.,dt*2.)
	fan_speed = move_toward(fan_speed,0.,dt)
	signs_up = move_toward(signs_up,0.,dt*2.)
	var swell := smoothstep(0.,.30,t)
	var loose_ := smoothstep(.34,.40,t)
	var fly_ := clampf((t-.36)/.50,0.,1.)
	var end := Vector3(.55,1.35,.35)
	var path := Vector3(2.3*sin(fly_*TAU*1.6)*(1.-fly_),1.9+1.6*absf(sin(fly_*TAU*1.3))*(1.-fly_*.6),-.6+1.3*cos(fly_*TAU*1.1)*(1.-fly_))
	var at := seat.lerp(HOME+Vector3(0.,.35*swell,0.),.1)
	seat = at
	body.position = at.lerp(path.lerp(end,fly_*fly_),loose_)
	var size_ := (1.+.42*swell)*lerpf(1.,.30,smoothstep(.36,.86,t))*(1.-smoothstep(.90,.97,t))
	body.scale = Vector3(size_*(1.+.10*swell*sin(age*21.)*(1.-loose_)),size_,size_*(1.+.12*swell)).max(Vector3.ONE*.001)
	body.rotation = Vector3(.3*sin(fly_*9.),fly_*TAU*2.*(1.-smoothstep(.8,1.,fly_)),fly_*TAU*1.5*(1.-smoothstep(.75,1.,fly_)))
	parts.Jaw.rotation.x = lerpf(parts.Jaw.rotation.x,.2+.7*loose_,.2)
	parts.Head.rotation = parts.Head.rotation.lerp(Vector3.ZERO,.1)
	for i in 2:
		var s := -1. if i == 0 else 1.
		hands[i].position = hands[i].position.lerp(body.to_global(Vector3(s*1.35,.25,.35)),.25)
		hands[i].scale = Vector3.ONE*maxf(.001,minf(1.,size_))
	for k in 16:
		gone(arms,k)
	for k in 22:
		gone(coils,k)
	shot = 0.
	till.position = till.position.lerp(Vector3(1.95,.58,-.9),.1)
	drawer.position = till.to_global(Vector3(0.,-.24,.62))
	drawer.rotation.y = till.rotation.y
	fill(dt)
	boil(dt)
	steam.visible = visible and t < .9
	if t > .34 and t-dt/3.6 < .345 and burst > .3:
		burst = 0.
		burst_at = body.position
	sparkle()
