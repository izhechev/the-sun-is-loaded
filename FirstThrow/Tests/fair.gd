# The ten monsters of the Night Fair. Somebody who just stands there gets hit by all of them, and somebody who reads the attack never does.
extends SceneTree

const DT := 1./60.
const WALK := 2.
const SIDE := 1.55
const Health := preload("res://health.gd")
const Guest := preload("res://guest.gd")
const RUNS := 60
const NAMES := ["gummy","floss","nutcracker","jack","pony","balloon","plush","hat","mirror","disco"]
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
	var it: Node3D = load("res://fair/%s.gd" % name).new()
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
		viewer.x = clampf(viewer.x+step.x,-SIDE,SIDE)
		viewer.z = clampf(viewer.z+step.y,4.55,9.4)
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

func share(name: String, wish: Callable, jump := Callable(), deep := 5.75) -> float:
	var it := beast(name)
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

# What a player with a clear head does. It takes a fifth of a second to notice anything.
func clever(name: String) -> Callable:
	match name:
		"gummy": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			if it.act == Guest.Act.WARN and it.clock < it.wind-it.STILL+.18:
				return stroll(it,at,way)
			return Vector2(away(at.x,it.spot,.62),0.) if it.act == Guest.Act.WARN or it.act == Guest.Act.STRIKE and it.clock < it.BITE else Vector2.ZERO
		"floss": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			# Round and round: every cloud comes down where you have been.
			if it.act == Guest.Act.REST:
				return Vector2.ZERO
			var middle := Vector2(0.,clampf(at.z,5.6,8.3))
			if it.has_meta("middle"):
				middle = it.get_meta("middle")
			it.set_meta("middle",middle)
			var out := Vector2(at.x,at.z)-middle
			if out.length() < .05:
				return Vector2.RIGHT
			return (out.normalized().orthogonal()+out.normalized()*clampf((.95-out.length())*2.,-1.,1.)).normalized()
		"nutcracker": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			var late: bool = it.act == Guest.Act.STRIKE and fposmod(it.clock,it.BEAT) < .18
			return Vector2(to(at.x,-it.side*.5),0.) if not late else way
		"jack": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			if it.act == Guest.Act.WARN and it.clock < it.wind-it.HUSH+.20:
				return stroll(it,at,way)
			return Vector2(away(at.x,it.spot,.66),0.)
		"pony": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			if not it.busy() or it.act == Guest.Act.WARN and it.clock < .2 or it.run > 2:
				return Vector2.ZERO
			# Where the floor is not lit, and to the side that is nearer.
			var lit: Array = range(it.run,3).filter(func(n: int) -> bool: return it.lanes[it.route[n]].visible).map(func(n: int) -> int: return it.route[n])
			if 1 in lit:
				return Vector2(0. if absf(at.x) > .72 else (signf(at.x) if at.x else 1.),0.)
			return Vector2(to(at.x,0.) if absf(at.x) > .3 else 0.,0.)
		"balloon": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			var left: float = it.wind-it.clock+it.BITE*.45
			if it.act != Guest.Act.WARN or it.clock < it.FILL+it.WHIZ+it.AIM*.35+.18:
				return Vector2.ZERO
			return flee(at,way,func(p: Vector2, t: float) -> float:
				var gap := p-Vector2(it.post.x,it.post.z)
				var line := Vector2(it.line.x,it.line.z)
				return (gap-line*gap.dot(line)).length()-it.HALF if t > left-.10 else 9.,left)
		"plush": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			return Vector2(0.,-1. if it.behind else 1.) if it.act == Guest.Act.WARN and it.clock > .25 and it.inside(at) or it.act == Guest.Act.STRIKE and it.inside(at) else Vector2.ZERO
		"hat": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			return Vector2(to(at.x,it.safe_x()),0.) if it.act == Guest.Act.WARN and it.clock > it.SHOW else Vector2.ZERO
		"mirror": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			if it.act == Guest.Act.WARN and it.clock < it.wind-it.STILL+.22:
				return Vector2.ZERO
			var near: float = it.spot if absf(at.x-it.spot) < absf(at.x-it.twin) else it.twin
			var far: float = it.twin if near == it.spot else it.spot
			if absf(at.x-near) > .52 and absf(at.x-far) > .52:
				return Vector2.ZERO
			# Outside or between the two lanes, whatever is nearer and wide enough.
			var best := 9.
			for goal in [near-.56,near+.56,far-.56,far+.56]:
				if absf(goal) <= SIDE and absf(goal-near) > .5 and absf(goal-far) > .5 and absf(goal-at.x) < absf(best-at.x):
					best = goal
			return Vector2(to(at.x,best),0.) if best < 9. else way
		"disco": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			if it.act == Guest.Act.WARN and it.clock < .2 or it.act == Guest.Act.STRIKE and (fposmod(it.clock,it.BEAT) < .18 or it.done >= it.BEATS) or it.act == Guest.Act.COOL:
				return Vector2.ZERO
			var here: int = it.row_of(at.x)
			var best := 9.
			for row in 4:
				if it.lit[row] == 0 and absf(it.middle_of(row)-at.x) < absf(best-at.x):
					best = it.middle_of(row)
			return Vector2(to(at.x,best),0.) if it.lit[here] == 1 or absf(at.x-it.middle_of(here)) > .25 else Vector2.ZERO
	return stand

func _initialize() -> void:
	await process_frame
	var only := OS.get_cmdline_user_args()
	for name in NAMES:
		if only and name not in only:
			continue
		var jump := Callable()
		if name == "gummy":
			jump = func(it: Node3D, at: Vector3) -> bool:
				var eta: float = it.wave_eta(at)
				return eta >= 0. and eta < .42
		var results := []
		for deep in [4.8,5.75,8.6]:
			results.append([share(name,stand,Callable(),deep),share(name,stroll,Callable(),deep),share(name,clever(name),jump,deep)])
		print("%-11s standing %s   strolling %s   clever %s" % [name,results.map(func(r): return "%.2f" % r[0]),results.map(func(r): return "%.2f" % r[1]),results.map(func(r): return "%.2f" % r[2])])
		for r in results:
			check(r[0] >= (.5 if name == "hat" else 1.),"%s misses somebody who stands still: %.2f" % [name,r[0]])
			check(r[2] == 0.,"%s can't be avoided: %.2f" % [name,r[2]])
	await create_timer(.2).timeout
	print("Fair — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 else 1)
