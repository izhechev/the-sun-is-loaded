# The two bosses of the Night Fair.
extends "shared/bossduel.gd"

const Top := preload("res://fair/big_top.gd")
const Pup := preload("res://fair/puppeteer.gd")
var thrown := 0.

func label() -> String:
	return "Fair bosses"

func expected() -> int:
	return 165

func kinds() -> Dictionary:
	return {Health.BIG_TOP:{"title":"The Big Top","place":"The Sawdust Ring","number":48,"day":3,"world":1,"sound":"top_open","pieces":["Flag1","Flag2"]},
		Health.PUPPETEER:{"title":"The Puppeteer","place":"The Grand Stage","number":58,"day":4,"world":1,"sound":"pup_laugh","pieces":["Shard0","Shard1"]}}

func all_duels() -> void:
	duels(Top,"lights",Top.LIGHTS)
	# The clubs come down everywhere but where you stand.
	duels(Top,"clubs",Top.CLUBS,false,true)
	duels(Top,"ball",Top.BALL,false,false,.3)
	duels(Top,"rope",Top.SKIP,true)
	duels(Top,"parade",Top.OPEN)
	duels(Pup,"clap",Pup.CLAP)
	duels(Pup,"threads",Pup.THREADS,true)
	duels(Pup,"pull",Pup.PULL)
	duels(Pup,"king",Pup.KING)
	duels(Pup,"house",Pup.LAUGH)

func clever(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
	if it is Top:
		match it.act:
			Top.LIGHTS:
				var t: float = it.clock-it.ROLL[it.stage]
				if t < .18:
					return Vector2.ZERO
				return flee(at,way,func(p: Vector2) -> float: return range(it.BEAMS[it.stage]).map(func(i: int) -> float: return p.distance_to(Vector2(it.lights[i].at.x,it.lights[i].at.z))-it.LIT).min(),maxf(.02,it.STOP-t))
			Top.BALL:
				var due: Array = it.balls.filter(func(ball: Dictionary) -> bool: return ball.state == 1 and ball.clock > .18)
				if due.is_empty():
					return Vector2.ZERO
				# First out from under the one that comes down next, and if possible away from the other one as well.
				due.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.clock > b.clock)
				return flee(at,way,func(p: Vector2) -> float:
					var room := 0.
					for k in due.size():
						room += [1.,.3,.1,.05][k]*minf(.21,p.distance_to(Vector2(due[k].to.x,due[k].to.z))-it.HEAVY)
					return room,maxf(.02,it.FLIGHT[it.stage]-due[0].clock))
			Top.PARADE:
				if it.clock < (it.round_-1)*it.ROW_GAP[it.stage]+.18:
					return way
				return Vector2(to(at.x,it.COLUMN[it.free]),0.)
	if it is Pup:
		match it.act:
			Pup.CLAP:
				if it.clock < it.AIM[it.stage]-it.STILL+.18:
					return Vector2.ZERO
				return flee(at,way,func(p: Vector2) -> float: return absf(p.x-it.spot)-it.HALF,maxf(.02,it.AIM[it.stage]-it.clock))
			Pup.PULL:
				if it.clock < .18:
					return Vector2.ZERO
				return Vector2(0.,1.) if it.forward else Vector2(-it.side,0.)
			Pup.KING:
				# One throw takes a while.
				thrown += DT
				if thrown > .85 and it.clock > .5 and it.king_dizzy <= 0. and it.king_left > 0:
					thrown = 0.
					it.knock(1)
			Pup.FACADE:
				if it.clock < .20:
					return Vector2.ZERO
				return Vector2(to(at.x,it.window_at),0.)
	return Vector2.ZERO

func special() -> void:
	losing()
	# The heavy ball goes back where it came from.
	var sent := 0
	for wait in [.25,.55,.85,1.15]:
		bottom(Health.BIG_TOP)
		attack(Top.BALL)
		until(func() -> bool: return l.balls[0].state == 1 and l.balls[0].clock > wait)
		var seen: Vector2 = game.camera.unproject_position(l.balls[0].at)
		check(game.girth_of(2) != Vector3.ZERO and Rect2(Vector2.ZERO,game.get_viewport().get_visible_rect().size).grow(-30).has_point(seen),"A ball is in the air, you can see it all the way, and it can be hit: %s" % seen)
		shoot(l.balls[0].at)
		until(func() -> bool: return l.balls[0].state != 1,1.)
		if l.balls[0].state != 2:
			continue
		sent += 1
		check(game.feedback == l.parry(),"The sun sends it back: %s" % game.feedback)
		var left: int = h.jelly
		until(func() -> bool: return l.balls[0].state == 0,1.)
		game.advance(DT)
		check(h.jelly <= left-2,"And it hurts")
	print("The ball came back %d times out of 4" % sent)
	check(sent == 4,"Aim at it and throw: %d of 4" % sent)
	var before := 0
	# The cross.
	bottom(Health.PUPPETEER)
	attack(Pup.PULL)
	l.forward = false
	l.side = 1.
	var x: float = game.camera.position.x
	game.advance(1.)
	check(game.camera.position.x > x+.4 and l.tug().x > 1.,"He pulls: %.2f" % (game.camera.position.x-x))
	check(game.hint.message.contains("Walk to the left"),"And you are told what to do: %s" % game.hint.message)
	before = h.jelly
	shoot(l.cross.position)
	check(until(func() -> bool: return l.act == l.REST,1.) and game.feedback == "Cut loose!" and l.tug() == Vector2.ZERO,"A hit on the cross, and you are free: %s" % game.feedback)
	game.advance(DT)
	check(h.jelly <= before-2 and not game.foley.playing("pup_pull") and h.player == 3,"That hurts him, and not you")
	bottom(Health.PUPPETEER)
	attack(Pup.PULL)
	l.front_first = true
	l.hook(game.camera.position)
	check(l.forward,"He can pull you toward himself as well")
	Input.action_press("walk_back")
	game.advance(l.LONG[0]+.1)
	Input.action_release("walk_back")
	check(h.player == 3 and game.camera.position.z > Pup.FRONT and not l.forward,"Whoever walks back stays out of the hole")
	# The king.
	bottom(Health.PUPPETEER)
	attack(Pup.KING)
	game.advance(.6)
	check(l.king.visible and game.girth_of(3) != Vector3.ZERO,"The king is on his way")
	before = h.jelly
	var z: float = l.king_at.z
	for i in l.BLOWS[0]:
		until(func() -> bool: return l.loose_size(1) != Vector3.ZERO)
		shoot(l.loose_at(1))
		until(func() -> bool: return l.king_dizzy > .3,1.)
		if l.king_left > 0:
			game.advance(.5)
	check(l.king_left == 0 and game.feedback == "He falls apart!" and l.king_at.z < z+.6,"Two suns, and he is a heap of wood")
	check(h.jelly <= before-2,"His master feels it")
	check(until(func() -> bool: return l.act == l.REST) and h.player == 3 and not game.foley.playing("pup_march"),"And it is quiet on the stage")

func losing() -> void:
	bottom(Health.PUPPETEER,.4)
	h.player = 1
	attack(Pup.THREADS)
	game.advance(2.6)
	check(h.player == 0,"A string can be your last")
	game.advance(3.)
	check(h.day == 1 and h.world == 0 and h.level == h.order[0] and h.player == 3 and not game.lair(Health.PUPPETEER).visible,"A new run begins at the lake")
