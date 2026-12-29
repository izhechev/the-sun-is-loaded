# The ten monsters of the Last Sky.
extends "shared/duel.gd"

func folder() -> String:
	return "sky"

func names() -> Array:
	return ["saucer","astronaut","rocket","comet","ringo","glorp","star","nothing","robot","sputnik"]

func hop(name: String) -> Callable:
	if name not in ["astronaut","ringo","star"]:
		return Callable()
	return func(it: Node3D, at: Vector3) -> bool:
		var eta: float = it.wave_eta(at)
		return eta >= 0. and eta < (.34 if name == "astronaut" else .40)

# Away from there, in the direction in which you get furthest.
func escape(at: Vector3, way: Vector2, spot: Vector3, left: float) -> Vector2:
	var best := Vector2.ZERO
	var most := -9.
	for k in 8:
		var go := Vector2.from_angle(k*PI/4.)
		var p := (Vector2(at.x,at.z)+go*WALK*.7*left).clamp(Vector2(-SIDE,4.55),Vector2(SIDE,9.4))
		var far := minf(p.distance_to(Vector2(spot.x,spot.z)),1.3)+(.25 if go.dot(way) > .9 else 0.)
		if far > most:
			most = far
			best = go
	return best

func clever(name: String) -> Callable:
	match name:
		"saucer": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			# Around in a circle, away from the light.
			if not it.busy():
				return Vector2.ZERO
			var middle := Vector2(0.,clampf(it.get_meta("deep",at.z),6.2,7.9))
			if it.act == Guest.Act.WARN and it.clock < .1:
				it.set_meta("deep",at.z)
				it.set_meta("turn",1. if at.x >= 0. else -1.)
			var arm := Vector2(at.x,at.z)-middle
			var round_: Vector2 = arm.normalized().orthogonal()*float(it.get_meta("turn",1.)) if arm.length() > .05 else Vector2.RIGHT
			var spot := Vector2(it.spot.x,it.spot.z) if it.act == Guest.Act.STRIKE else Vector2(at.x,at.z-3.)
			var off := Vector2(at.x,at.z)-spot
			if it.act == Guest.Act.WARN:
				return Vector2(0.,1.) if at.z < 6.4 else Vector2.ZERO
			if off.length() > 1.9:
				return Vector2.ZERO
			if round_.dot(off) < -.25*off.length():
				it.set_meta("turn",-float(it.get_meta("turn",1.)))
				round_ = -round_
			return (round_+(arm.normalized()*(1.32-arm.length())*1.6)+off.normalized()*.35).normalized()
		"astronaut": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			if it.act != Guest.Act.STRIKE or it.jumped_ < it.HOPS or it.landed == it.HOPS or it.clock < it.down(2)-it.LOCK+.17:
				return Vector2.ZERO
			var spot: Vector3 = it.spots[2]
			return escape(at,way,spot,.5) if Vector2(at.x-spot.x,at.z-spot.z).length() < it.REACH+.08 else Vector2.ZERO
		"rocket": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			var stands: bool = it.act == Guest.Act.WARN and it.wind-it.clock+it.FLY*.4 < it.LOCK-.17
			if it.act == Guest.Act.STRIKE:
				var due: float = it.FLY+it.AWAY+it.FLY*.58
				stands = it.passed_ == 0 or it.passed_ == 1 and it.clock > due-it.LOCK+.17
			return Vector2(away(at.x,it.across(at.z),it.HALF+.10),0.) if stands else Vector2.ZERO
		"comet": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			if it.act != Guest.Act.STRIKE or it.passed_ >= it.PASSES or it.due(it.passed_)-it.clock > it.LOCK-.17 or absf(at.z-it.deep) > it.HALF+.10:
				return Vector2.ZERO
			var go: float = way.y if way.y != 0. else (1. if at.z >= it.deep else -1.)
			if go > 0. and it.deep+it.HALF+.12 > 9.4:
				go = -1.
			if go < 0. and it.deep-it.HALF-.12 < 4.55:
				go = 1.
			return Vector2(0.,go)
		"glorp": return func(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
			if not it.bubbling or it.clock-it.begun < .18:
				return Vector2.ZERO
			var spot: Vector3 = it.spots[it.pool]
			return escape(at,way,spot,.8) if Vector2(at.x-spot.x,at.z-spot.z).length() < it.REACH+.06 else Vector2.ZERO
		"nothing": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			if not it.busy() or it.clock < .2 and it.act == Guest.Act.WARN:
				return Vector2.ZERO
			var go := Vector2(0.,1.) if at.z < 8.2 else Vector2.ZERO
			if it.act == Guest.Act.STRIKE and it.gone < 3 and it.WHEN[it.gone]-it.clock < it.LOCK-.17:
				var dodge := away(at.x,it.across(it.gone,at.z),it.HALF+.10)
				if dodge != 0.:
					go = Vector2(dodge,.75 if at.z < 6. else .2)
			return go
		"robot": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			if it.act != Guest.Act.STRIKE or it.shots >= it.plan.size():
				return Vector2.ZERO
			# After every shot it is time for the next row.
			if it.shots > 0 and it.clock-it.due(it.shots-1) < .10:
				return Vector2.ZERO
			return Vector2(away(at.x,it.ROWS[it.plan[it.shots]],it.HALF+.09),0.)
		"sputnik": return func(it: Node3D, at: Vector3, _way: Vector2) -> Vector2:
			if it.act != Guest.Act.STRIKE or it.blown or it.clock < .25 or it.safe(at):
				return Vector2.ZERO
			return Vector2(sin(it.gap),cos(it.gap))
	return stand
