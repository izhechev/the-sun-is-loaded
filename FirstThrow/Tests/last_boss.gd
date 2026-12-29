# The Black Sun, the last one of all.
extends "shared/bossduel.gd"

const Sun_ := preload("res://sky/black_sun.gd")

func label() -> String:
	return "Last boss"

func expected() -> int:
	return 81

func kinds() -> Dictionary:
	return {Health.BLACK_SUN:{"title":"The Black Sun","place":"The Edge of Night","number":88,"day":8,"world":3,"sound":"bsun_breath","pieces":["PieceA","PieceB"]}}

func all_duels() -> void:
	duels(Sun_,"rays",Sun_.RAYS,false,false,.40)
	duels(Sun_,"pulse",Sun_.PULSE,true)
	duels(Sun_,"noon",Sun_.NOON)
	duels(Sun_,"shadow",Sun_.SHADOW)
	duels(Sun_,"draw",Sun_.DRAW)

func clever(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
	var here := Vector2(at.x,at.z)
	match it.act:
		Sun_.RAYS:
			if it.clock < .55:
				return Vector2.ZERO
			var off := Vector2(it.haven.x,it.haven.z)-here
			return off.limit_length(1.) if off.length() > .06 else Vector2.ZERO
		Sun_.NOON:
			if it.clock < .2:
				return Vector2.ZERO
			return Vector2(to(at.x,clampf(it.shade_x(at.z),-1.5,1.5)),0.)
		Sun_.SHADOW:
			# Around in a circle.
			var c := Vector2(0.,6.9)
			var off := here-c
			var r := maxf(.05,off.length())
			var out := off/r
			return (Vector2(-out.y,out.x)+out*clampf((1.15-r)*2.,-1.,1.)).normalized()
		Sun_.DRAW:
			return Vector2(0.,.3)
		Sun_.SPOTS:
			if it.clock < .2:
				return Vector2.ZERO
			var goal := Vector2.ZERO
			var n := 0
			for one in it.circles:
				if it.clock < one.off+.2 or one.left > 0.:
					goal += Vector2(one.at.x,one.at.z)
					n += 1
			goal /= maxi(1,n)
			return (goal-here).limit_length(1.) if goal.distance_to(here) > .06 else Vector2.ZERO
	return Vector2.ZERO

func special() -> void:
	# It has its hands up: whatever you throw comes back.
	bottom(Health.BLACK_SUN)
	attack(Sun_.PULSE)
	game.advance(.45)
	var before: int = h.jelly
	shoot(l.center())
	check(until(func() -> bool: return l.caught_.size() == 1,1.2) and h.jelly == before and game.feedback == "Caught!","It catches a sun and does not feel it")
	var spot: Vector3 = l.caught_[0].at
	check(spot.distance_to(Vector3(game.camera.position.x,0.,game.camera.position.z)) < .1,"And throws it back to where you are")
	game.camera.position.x = spot.x+1.2 if spot.x < 0. else spot.x-1.2
	var hearts: int = h.player
	until(func() -> bool: return l.caught_.is_empty(),1.5)
	check(h.player == hearts,"Step aside and it burns the floor")
	attack(Sun_.NOON)
	game.advance(.5)
	until(func() -> bool: return game.sun.ready_())
	before = h.jelly
	shoot(l.center())
	game.advance(.8)
	check(h.jelly == before-1,"With its hands down it feels everything again")
	# Popcorn is not something you can catch.
	bottom(Health.BLACK_SUN)
	attack(Sun_.PULSE)
	game.advance(.45)
	before = h.jelly
	h.wound(3,0)
	check(h.jelly == before-3,"A blast it can't catch")
	# The arrows.
	bottom(Health.BLACK_SUN)
	attack(Sun_.RAYS)
	game.advance(.6)
	check(game.sight.arrows.size() == 1 and game.sight.arrows[0][2] and l.help.visible,"A golden arrow points to the golden light")
	attack(Sun_.SHADOW)
	game.advance(1.)
	check(game.sight.arrows.size() == 1 and not game.sight.arrows[0][2] and l.twin.visible,"And a red one to your own shadow")
	l.cancel()
	game.advance(.1)
	check(game.sight.arrows.is_empty() and not l.twin.visible and not l.help.visible,"No attack, no arrow")
	# Night falls when it breathes in, and the light comes back when it chokes.
	bottom(Health.BLACK_SUN)
	attack(Sun_.DRAW)
	game.advance(1.9)
	check(l.night > .5 and game.lair(Health.BLACK_SUN).night == l.night,"It breathes in all the light: %.2f" % l.night)
	shoot(l.mouth())
	game.advance(.9)
	check(l.act == l.CHOKE and l.night < .2,"And has to give it back: %.2f" % l.night)
	# With every part of the shell that is gone the light that helps you gets brighter.
	bottom(Health.BLACK_SUN)
	attack(Sun_.RAYS)
	game.advance(.8)
	var weak: float = l.help_.get_shader_parameter("shown")
	bottom(Health.BLACK_SUN,.2)
	attack(Sun_.RAYS)
	game.advance(.8)
	check(l.help_.get_shader_parameter("shown") > weak*1.4,"Whoever is in there helps you more and more")
