# What the tests of the monsters from the other dimensions share. Somebody who just stands there gets hit by all of them,
# and somebody who reads the attack never does.
extends SceneTree

const DT := 1./60.
const WALK := 2.
const SIDE := 1.55
const Health := preload("res://health.gd")
const Guest := preload("res://guest.gd")
const RUNS := 60
const SEATS: Array[Vector2] = [Vector2(-1.25,.05),Vector2(2.35,-.8)]
var failed := 0
var passed := 0
var hits: Array = []
var trace := false

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func beast(name: String, at := Vector3(0.,1.94,.89)) -> Node3D:
	var it: Node3D = load("res://%s/%s.gd" % [folder(),name]).new()
	root.add_child(it)
	it.resolved.connect(func(hit: bool) -> void: hits.append(hit))
	it.enter(at,true,true)
	return it

# One attack against somebody who starts here and walks where `wish(beast, viewer, way)` says, to the side and back. They were hit so often.
func duel(it: Node3D, from: Vector2, way: Vector2, wish: Callable, jump := Callable()) -> int:
	var viewer := Vector3(from.x,2.,from.y)
	var height := 0.
	var air := -1.
	it.enter(it.home if it.home != Vector3.ZERO else Vector3(0.,1.94,.89),true,true)
	it.age = 3.
	it.delay = 0.
	hits.clear()
	var before := false
	for i in 900:
		way = wish.call(it,viewer,way)
		var speed: float = WALK*it.mire(viewer)
		var step := way.limit_length(1.)*speed*DT
		var pull: Vector2 = it.tug()
		viewer.x = clampf(viewer.x+step.x+pull.x*DT,-SIDE,SIDE)
		viewer.z = clampf(viewer.z+step.y+pull.y*DT,4.55,9.4)
		if jump.is_valid() and air < 0. and jump.call(it,viewer):
			air = 0.
		if air >= 0.:
			air += DT
			height = maxf(0.,4.*1.12*(air/.96)*(1.-air/.96))
			if air >= .96:
				air = -1.
		viewer.y = 2.+height
		it.advance(DT,viewer,height,i > 20)
		if before and not it.busy():
			break
		before = it.busy()
	return hits.count(true)

func stand(_it: Node3D, _at: Vector3, _way: Vector2) -> Vector2:
	return Vector2.ZERO

# From wall to wall, whatever happens.
func stroll(_it: Node3D, at: Vector3, way: Vector2) -> Vector2:
	var go := way.x if way.x != 0. else 1.
	return Vector2(-go if absf(at.x) >= SIDE-.001 and signf(at.x) == go else go,0.)

func away(x: float, spot: float, far: float) -> float:
	if absf(x-spot) > far:
		return 0.
	if x >= spot:
		return 1. if spot+far < SIDE else -1.
	return -1. if spot-far > -SIDE else 1.

func to(x: float, goal: float) -> float:
	return 0. if absf(goal-x) < .05 else signf(goal-x)

# The direction in which there is most room after so many seconds. If it is fine to stay, you stay.
func flee(at: Vector3, way: Vector2, room: Callable, left: float) -> Vector2:
	var best := Vector2.ZERO
	var most := -9.
	for k in 9:
		var go := Vector2.ZERO if k == 8 else Vector2.from_angle(k*PI/4.)
		var p := Vector2(at.x,at.z)
		var least := 9.
		for i in 12:
			p = (p+go*WALK*left/12.).clamp(Vector2(-SIDE,4.55),Vector2(SIDE,9.4))
			least = minf(least,room.call(p,left*(i+1)/12.))
		least = minf(least,.22)+(.01 if go == way.limit_length(1.) else 0.)+(.02 if k == 8 else 0.)
		if least > most:
			most = least
			best = go
	return best

# How often one attack hits somebody who starts anywhere between the walls. `seat` is where the monster stands: in a crowd some are at the side.
func share(name: String, wish: Callable, jump := Callable(), deep := 5.75, seat := Vector2.ZERO) -> float:
	var it := beast(name,Vector3(seat.x,1.94,.89+seat.y))
	var struck := 0
	for i in RUNS:
		var way := Vector2(1. if i%2 else -1.,0.)
		var x := lerpf(-SIDE,SIDE,(i*.618)-floorf(i*.618))
		var times := duel(it,Vector2(x,deep),way,wish,jump)
		check(times < 2,"%s: one attack costs %d hearts" % [name,times]) if times > 1 else null
		check(hits.size() == 1,"%s: an attack ends %d times" % [name,hits.size()]) if hits.size() != 1 else null
		struck += int(times > 0)
	it.free()
	return struck/float(RUNS)

# --- What each dimension fills in ---

# Where its scripts are, and who lives there.
func folder() -> String:
	return ""

func names() -> Array:
	return []

# What a player with a clear head does. It takes a fifth of a second to notice anything.
func clever(_name: String) -> Callable:
	return stand

# And when he jumps.
func hop(_name: String) -> Callable:
	return Callable()

# How often it has to hit somebody who just stands there.
func sure(_name: String) -> float:
	return 1.

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	var only := OS.get_cmdline_user_args()
	for name: String in names():
		if only and name not in only:
			continue
		var results := []
		for deep in [4.8,5.75,8.6]:
			results.append([share(name,stand,Callable(),deep),share(name,stroll,Callable(),deep),share(name,clever(name),hop(name),deep)])
		for seat: Vector2 in SEATS:
			results.append([share(name,stand,Callable(),5.75,seat),share(name,stroll,Callable(),5.75,seat),share(name,clever(name),hop(name),5.75,seat)])
		print("%-11s standing %s   strolling %s   clever %s" % [name,results.map(func(r): return "%.2f" % r[0]),results.map(func(r): return "%.2f" % r[1]),results.map(func(r): return "%.2f" % r[2])])
		for r in results:
			check(r[0] >= sure(name),"%s misses somebody who stands still: %.2f" % [name,r[0]])
			check(r[2] == 0.,"%s can't be avoided: %.2f" % [name,r[2]])
	await create_timer(.2).timeout
	print("%s — %d passed, %d failed" % [folder().capitalize(),passed,failed])
	quit(0 if failed == 0 else 1)
