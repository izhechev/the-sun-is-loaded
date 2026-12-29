extends "res://guest.gd"
# A magician's hat. It plays with you: three small hats, a star under one of them, and they change places. Then all but one of them go off.
# Follow the star and stand in front of its hat.
const COLUMN := [-1.06,0.,1.06]
const SHOW := .40        # the star floats over its hat, and slips under it
const HIDE := 1.05
const SWAPS := 3
const SWAP := .46
const CALM := .42        # they stand still before they go off
const HALF := .53
const FRONT := 1.62
var minis: Array[Node3D] = []
var lanes: Array[Lane] = [Lane.new(),Lane.new(),Lane.new()]
var star: Node3D
var place := [0,1,2]     # in which column each hat stands
var plan: Array = []
var winner := 0          # the hat with the star
var bolts: Array[MeshInstance3D] = []

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(88+copy*20)
	cues = ["hat_star","hat_swap"]
	bulk = 1.0
	seat = .44
	girth = Vector3(.62,.58,.56)
	rise = .22
	tall = 1.62
	wind = HIDE+SWAPS*SWAP+CALM
	cooling = 1.1
	pause = 1.1

func _ready() -> void:
	build("fair/hat","hat",["Crown","Brim","EarL","EarR"],[["EyeL",.128,"ffb02a","4a2a9a","1a0a4a"],["EyeR",.128,"ffb02a","4a2a9a","1a0a4a"]],{"rim_tone":Vector3(.80,.70,1.)})
	star = model.find_child("Star",true,false)
	star.reparent(self,false)
	star.hide()
	for i in 3:
		var small := Node3D.new()
		add_child(small)
		for name in ["Crown","Brim"]:
			var piece: Node3D = parts[name].duplicate()
			for ear in ["EarL","EarR","EyeL","EyeR"]:
				var gone := piece.find_child(ear,true,false)
				if gone:
					gone.free()
			small.add_child(piece)
		small.hide()
		minis.append(small)
		add_child(lanes[i])
	var hot := Decor.finish("Glow",{"power":2.0,"tint":Vector3(1.,.30,.75)})
	for i in 12:
		bolts.append(dot(.085+.03*(i%3),hot))
		bolts[i].hide()

func title() -> String:
	return "Hat"

func clear() -> void:
	for lane in lanes:
		lane.hide()

func settle() -> void:
	put_away()

func put_away() -> void:
	star.hide()
	for small in minis:
		small.hide()
	for bolt in bolts:
		bolt.hide()

func leave() -> void:
	super()
	put_away()

func begin(_viewer: Vector3) -> void:
	place = [0,1,2]
	winner = nerves.rng.randi_range(0,2)
	plan.clear()
	var last := -1
	for i in SWAPS:
		# Which two change places: never the same two twice in a row.
		var pick := nerves.rng.randi_range(0,2)
		while pick == last:
			pick = nerves.rng.randi_range(0,2)
		last = pick
		plan.append([[0,1],[1,2],[0,2]][pick])
	made.emit("hat_star")

func warn(dt: float, _viewer: Vector3, _height: float) -> void:
	var t := clock-HIDE
	var turn := floori(t/SWAP)
	if t >= 0. and turn < SWAPS and floori((t-dt)/SWAP) != turn or t >= 0. and t-dt < 0.:
		made.emit("hat_swap")

# Where every small hat stands by now, as the number of its column.
func column(k: int) -> float:
	var where := [0,1,2]
	var t := (clock-HIDE)/SWAP if act == Act.WARN else 99.
	var x := COLUMN[k] as float
	for i in SWAPS:
		if t < i:
			break
		var a := where.find(plan[i][0])
		var b := where.find(plan[i][1])
		var from: float = COLUMN[where[k]]
		if k == a or k == b:
			where[a] = plan[i][1]
			where[b] = plan[i][0]
		else:
			where[a] = plan[i][1]
			where[b] = plan[i][0]
		x = lerpf(from,COLUMN[where[k]],smoothstep(0.,1.,minf(1.,t-i)))
	return x

func safe_x() -> float:
	return column(winner)

func strike_at(viewer: Vector3) -> void:
	made.emit("hat_bang")
	for k in 3:
		if k != winner:
			lanes[k].aim_at(Vector3(column(k),0.,FRONT),Vector3(column(k),0.,viewer.z),HALF)
			lanes[k].timing(1.)
	if absf(viewer.x-safe_x()) > HALF+.04:
		hit()

func attack(_dt: float, _viewer: Vector3, _height: float) -> void:
	if clock > .16:
		for lane in lanes:
			lane.hide()
	if clock >= .55:
		finish()

func advice(viewer: Vector3) -> String:
	if act != Act.WARN:
		return ""
	if clock < HIDE:
		return "Watch the star   ·   It hides under one of them"
	return "!Stand in front of the star!" if clock < HIDE+SWAPS*SWAP else ("!Now!" if absf(viewer.x-safe_x()) > HALF else "Stay here")

func bite() -> float:
	return .8 if act == Act.STRIKE else 0.

func gesture(dt: float, hot: float) -> void:
	var sway := sin(age*1.25+number)
	# While it plays, it floats over the small ones.
	var up := nerves.ease_to("up",1. if act in [Act.WARN,Act.STRIKE] else 0.,.30,dt)
	body.position = Vector3(home.x+.06*sway,(seat*bulk+(.80+.06*sin(age*2.4))*up+.02*sway)*size,home.z)
	body.scale = Vector3.ONE*maxf(.001,born)*size*bulk
	body.rotation = Vector3(-.14*flinch,heading+.10*sin(age*.8),nerves.cock*.7+.03*sway)
	# The hat is its upper jaw.
	parts.Crown.rotation.x = -.05-.50*nerves.jaw-.03*sin(age*1.6)
	parts.Crown.position.y = .04+.03*sin(age*1.6)
	parts.EarL.rotation = Vector3(.10*sin(age*1.1)-.35*hot,0.,.12+.10*sin(age*1.9)+.4*flinch)
	parts.EarR.rotation = Vector3(.10*sin(age*1.3+1.)-.35*hot,0.,-.12-.10*sin(age*1.7+.6)-.4*flinch)
	var on := act in [Act.WARN,Act.STRIKE] or act == Act.COOL and clock < .35
	for k in 3:
		var small := minis[k]
		small.visible = on and alive
		if not small.visible:
			continue
		var out := smoothstep(0.,.30,clock) if act == Act.WARN else 1.
		var gone := smoothstep(0.,.35,clock) if act == Act.COOL else 0.
		var x := column(k)
		var t := (clock-HIDE)/SWAP
		var depth := 0.
		if act == Act.WARN and t >= 0. and t < SWAPS:
			# One passes in front, the other behind.
			var i := floori(t)
			var where := column(k)
			var speed := sin(PI*fposmod(t,1.))
			depth = .42*speed*(1. if (k+i)%2 == 0 else -1.)*float(absf(where-(COLUMN[roundi(where/1.06)+1] as float)) > .001)
		var wait := .05*absf(sin(clock*13.+k)) if act == Act.WARN and clock > HIDE+SWAPS*SWAP else 0.
		small.position = Vector3(home.x,.30,home.z+.3).lerp(Vector3(x,.17+wait,FRONT+depth),out)
		small.position.y += .55*sin(PI*out)
		small.scale = Vector3.ONE*.46*maxf(.001,out*(1.-gone))
		# They flip up when they go off, and the last one lifts itself and shows what was under it.
		var lift := 0.
		if act == Act.WARN and k == winner:
			lift = 1.-smoothstep(HIDE-.35,HIDE-.12,clock)
		elif act != Act.WARN:
			lift = 1.
		var crown: Node3D = small.get_child(0)
		crown.rotation.x = -.95*lift*float(act != Act.WARN)
		crown.position.y = .9*lift*float(k == winner)
	star.visible = on and alive
	if star.visible:
		var under := smoothstep(SHOW,HIDE-.15,clock) if act == Act.WARN else 0.
		star.position = minis[winner].position+Vector3(0,lerpf(1.02,.16,under),.10)
		star.scale = Vector3.ONE*(1.05*smoothstep(.12,.34,clock) if act == Act.WARN else 1.25)*lerpf(1.,.45,under)
		star.rotation = Vector3(0.,age*3.,.2*sin(age*3.))
	for i in bolts.size():
		var bolt := bolts[i]
		bolt.visible = act == Act.STRIKE and clock < .34 and alive
		if bolt.visible:
			var k := (winner+1+i%2)%3
			var t := clampf(clock/.24-.05*floorf(i/2.),0.,1.)
			bolt.position = Vector3(column(k)+.16*sin(i*2.6),.55+.25*cos(i*1.9),lerpf(FRONT,prey.z+1.6,t))

func fade(_t: float) -> void:
	put_away()
