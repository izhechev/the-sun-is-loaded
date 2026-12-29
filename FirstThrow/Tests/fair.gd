# The ten monsters of the Night Fair.
extends "shared/duel.gd"

func folder() -> String:
	return "fair"

func names() -> Array:
	return ["gummy","floss","nutcracker","jack","pony","balloon","plush","hat","mirror","disco"]

func sure(name: String) -> float:
	return .5 if name == "hat" else 1.

func hop(name: String) -> Callable:
	if name != "gummy":
		return Callable()
	return func(it: Node3D, at: Vector3) -> bool:
		var eta: float = it.wave_eta(at)
		return eta >= 0. and eta < .42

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
