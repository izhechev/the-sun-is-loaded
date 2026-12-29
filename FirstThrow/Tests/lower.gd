# The ten monsters of the Lower World.
extends "shared/duel.gd"

func folder() -> String:
	return "lower"

func names() -> Array:
	return ["shroom","mole","mandrake","karakondzhul","talasam","owl","hedgehog","martenitsa","smok","geode"]

func hop(name: String) -> Callable:
	if name != "mandrake":
		return Callable()
	return func(it: Node3D, at: Vector3) -> bool:
		var eta: float = it.wave_eta(at)
		return eta >= 0. and eta < .42

func clever(name: String) -> Callable:
	match name:
		"shroom": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			# Lead it to the side where it is not, and step to the other side when it is close.
			var side: float = it.get_meta("side",1. if at.x >= 0. else -1.)
			if it.act == Guest.Act.REST:
				it.remove_meta("side")
				return Vector2.ZERO
			it.set_meta("side",side)
			if it.act == Guest.Act.STRIKE and at.z-it.tip.z < 1.9:
				return Vector2(-side,0.)
			return Vector2(to(at.x,side*1.35),0.) if it.act in [Guest.Act.WARN,Guest.Act.STRIKE] else way
		"mole": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			if not it.lit or it.popped or it.act == Guest.Act.WARN and it.clock < it.wind-it.GLOW+.2:
				return Vector2.ZERO
			return Vector2(away(at.x,it.ROWS[it.row],it.HALF+.05),0.)
		"karakondzhul": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			if it.act == Guest.Act.WARN and it.clock < it.wind-it.STILL+.18:
				return stroll(it,at,way)
			return Vector2(away(at.x,it.spot,it.HALF+.10),0.) if it.busy() else Vector2.ZERO
		"talasam": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			# Turn around when one has gone through, and be on your way again when the next one comes.
			if not it.busy():
				return Vector2.ZERO
			var left := 9.
			for ghost in it.ghosts:
				if ghost.live and ghost.z < at.z+.32:
					left = minf(left,(at.z-.30-ghost.z)/it.PACE)
			for i in range(it.sent,it.SHADOWS):
				left = minf(left,maxf(0.,i*it.GAP-(it.clock if it.act == Guest.Act.STRIKE else it.clock-it.wind))+(at.z-.30-it.OUT)/it.PACE)
			if left > 8.:
				return Vector2.ZERO
			var go: float = it.get_meta("go",0.)
			if left < 0.:
				return Vector2(go,0.)
			if it.get_meta("of",-1) != int(left > .5) or go == 0.:
				pass
			if left > .62:
				# Which way there is more room.
				go = 1. if at.x < 0. else -1.
				it.set_meta("go",go)
				return Vector2.ZERO if SIDE-at.x*go < WALK*(left+.34) else Vector2(go,0.)
			return Vector2(go,0.) if SIDE-at.x*go > .02 else Vector2.ZERO
		"owl": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			if it.act != Guest.Act.STRIKE or it.looking:
				if it.looking and it.clock-it.begun-it.waits[it.round_] < .18:
					return way
				return Vector2.ZERO
			if it.clock-it.begun < .2:
				return Vector2.ZERO
			return Vector2(away(at.x,it.spot.x,it.REACH+.10),0.) if Vector2(at.x-it.spot.x,at.z-it.spot.z).length() < it.REACH+.08 else Vector2.ZERO
		"hedgehog": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			if it.act != Guest.Act.STRIKE:
				return Vector2.ZERO
			var goal: float = it.home.x+(it.middle+it.swing(it.clock-.12)-it.home.x)*(at.z-it.home.z)/(it.deep-it.home.z)
			return Vector2(to(at.x,goal),0.)
		"martenitsa": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			if not it.busy() or it.clock < .2:
				return Vector2.ZERO
			var line: Dictionary = it.coming()
			var side: float = line.side if not line.is_empty() else it.up
			return Vector2(side,0.) if at.x*side < .75 else Vector2.ZERO
		"smok": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			var wave: Dictionary = it.coming()
			if wave.is_empty() or wave.z < it.OUT+it.PACE*.2:
				return Vector2.ZERO if wave.is_empty() else way
			if it.off(at.x,wave.foot) < it.CLEAR-.14:
				return Vector2.ZERO
			var best := 9.
			for n in range(-3,4):
				var middle: float = wave.foot+it.WIDE*(n+.5)
				if absf(middle) <= SIDE and absf(middle-at.x) < absf(best-at.x):
					best = middle
			return Vector2(to(at.x,best),0.)
		"geode": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			if it.act == Guest.Act.WARN and it.clock > it.CRACK+.2 or it.act == Guest.Act.STRIKE and it.clock < it.FLASH:
				return Vector2(to(at.x,it.fall(it.left,at.z)),0.) if absf(at.x-it.fall(it.left,at.z)) > .15 else Vector2.ZERO
			return Vector2.ZERO
	return stand
