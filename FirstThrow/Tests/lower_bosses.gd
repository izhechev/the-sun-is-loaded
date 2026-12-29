# The two bosses of the Lower World.
extends "shared/bossduel.gd"

const Sack := preload("res://lower/torbalan.gd")
const Marta := preload("res://lower/baba_marta.gd")

func label() -> String:
	return "Lower bosses"

func expected() -> int:
	return 154

func kinds() -> Dictionary:
	return {Health.TORBALAN:{"title":"Torbalan","place":"Under the Bed","number":68,"day":5,"world":2,"sound":"torb_suck","pieces":["Hat","Patch"]},
		Health.BABA_MARTA:{"title":"Baba Marta","place":"Baba Marta's Yard","number":78,"day":6,"world":2,"sound":"marta_breath","pieces":["Tassel0","Tassel1"]}}

func all_duels() -> void:
	duels(Sack,"slam",Sack.SLAM,true)
	duels(Sack,"marbles",Sack.MARBLES)
	duels(Sack,"bed",Sack.BED)
	duels(Sack,"dark",Sack.DARK)
	duels(Sack,"sack",Sack.SACK)
	duels(Marta,"broom",Marta.BROOM,true)
	duels(Marta,"noose",Marta.NOOSE,true)
	duels(Marta,"seasons",Marta.SEASONS)
	duels(Marta,"spindles",Marta.SPINDLES)
	duels(Marta,"blizzard",Marta.SNEEZE)

func special() -> void:
	# In the dark there are more eyes than his.
	bottom(Health.TORBALAN)
	attack(Sack.DARK)
	check(until(func() -> bool: return l.dark > .75),"He puts out the light")
	check(game.girth_of(2) != Vector3.ZERO and game.hint.message != "","There are eyes that are not his: %s" % game.hint.message)
	var before: int = h.jelly
	shoot(l.loose_at(0))
	game.advance(.55)
	check(h.jelly == before and game.feedback == "Not these!" and game.girth_of(2) == Vector3.ZERO and l.act == Sack.DARK,"A hit on those only puts them out: %s" % game.feedback)
	bottom(Health.TORBALAN)
	attack(Sack.DARK)
	until(func() -> bool: return l.dark > .75)
	before = h.jelly
	shoot(l.center())
	check(until(func() -> bool: return l.found,1.) and l.act == l.REST,"A hit on his own, and it is over")
	game.advance(1.)
	check(h.jelly <= before-2 and h.player == 3 and l.dark < .1 and not game.foley.playing("torb_dark"),"That hurts him, and it gets light again: %d" % (before-h.jelly))
	# The sack.
	bottom(Health.TORBALAN)
	attack(Sack.SACK)
	var z: float = game.camera.position.z
	game.advance(1.2)
	check(game.camera.position.z < z-.3 and l.tug().y < 0.,"The sack pulls you in: %.2f" % (game.camera.position.z-z))
	check(until(func() -> bool: return h.player == 2,3.) and l.act == l.REST,"Whoever lets it does not come out in one piece")
	bottom(Health.TORBALAN,.4)
	h.player = 1
	attack(Sack.MARBLES)
	until(func() -> bool: return h.player == 0,4.)
	check(h.player == 0,"A marble can be your last")
	game.advance(3.)
	check(h.day == 1 and h.world == 0 and h.level == h.order[0] and h.player == 3 and not game.lair(Health.TORBALAN).visible,"A new run begins at the lake")
	# Two faces, and what the countdown says.
	bottom(Health.BABA_MARTA)
	attack(Marta.NOOSE)
	game.advance(.7)
	check(absf(l.turn_) < .1 and game.sight.wave_name == "Noose","She smiles when she ties you up: %s" % game.sight.wave_name)
	attack(Marta.BROOM)
	game.advance(.8)
	check(absf(l.turn_-PI) < .1 and game.sight.wave_name == "Snow","And when it snows she does not: %s" % game.sight.wave_name)
	# The less of her is left, the less snow lies in her yard.
	bottom(Health.BABA_MARTA)
	game.advance(2.)
	var much: float = l.snow_edge
	bottom(Health.BABA_MARTA,.2)
	game.advance(2.)
	check(l.snow_edge < much-1.,"It thaws: %.2f, %.2f" % [much,l.snow_edge])
	# In her blizzard there is one ray of sun.
	bottom(Health.BABA_MARTA)
	attack(Marta.SNEEZE)
	check(until(func() -> bool: return l.act == Marta.BLIZZARD,3.),"She sneezes")
	game.advance(.6)
	check(l.zone.visible and l.storm > .9 and game.hint.message.to_lower().contains("sun"),"And a ray of sun comes through: %s" % game.hint.message)

func clever(it: Node3D, at: Vector3, way: Vector2) -> Vector2:
	if it is Sack:
		match it.act:
			Sack.SLAM:
				if it.clock < it.AIM[it.stage]-it.STILL+.18 or it.clock > it.AIM[it.stage]:
					return Vector2.ZERO
				return flee(at,way,func(p: Vector2) -> float: return absf(p.x-it.spot)-it.HALF,maxf(.02,it.AIM[it.stage]-it.clock))
			Sack.MARBLES:
				var row: Dictionary = it.next_row()
				return Vector2.ZERO if row.is_empty() or row.z < it.START+it.ROLL*.18 else Vector2(to(at.x,clampf(it.COLUMNS[row.gap],-1.45,1.45)),0.)
			Sack.BED:
				if it.clock < it.CLIMB+.18 or it.done >= it.JUMPS[it.stage]:
					return way if it.clock > it.CLIMB and it.done > 0 else Vector2.ZERO
				return flee(at,way,func(p: Vector2) -> float: return p.distance_to(Vector2(it.mark.x,it.mark.z))-it.SPOT,maxf(.02,it.BEAT[it.stage]-(it.clock-it.CLIMB)))
			Sack.DARK:
				if it.clock < it.LOOK[it.stage]-it.GRASP+.18:
					return Vector2.ZERO
				return flee(at,way,func(p: Vector2) -> float: return p.distance_to(Vector2(it.mark.x,it.mark.z))-it.SPOT,maxf(.02,it.LOOK[it.stage]-it.clock))
			Sack.SACK:
				return Vector2(0.,1.) if it.clock > .3 else Vector2.ZERO
			Sack.SPIT:
				if it.clock < it.TAKE-it.HOLD+.16 or it.spat >= it.TOYS[it.stage]:
					return Vector2.ZERO
				return flee(at,way,func(p: Vector2) -> float: return absf(p.x-it.spot)-it.WIDE,maxf(.02,it.TAKE+it.FLY-it.clock))
	if it is Marta:
		match it.act:
			Marta.SEASONS:
				if it.clock < .2 or it.iced < 5.:
					return Vector2.ZERO
				return Vector2(it.snow_from,0.) if it.snow_from*at.x < it.edge_to+.12 else Vector2.ZERO
			Marta.SPINDLES:
				if it.done < it.THROWS[it.stage] or it.clock < it.pull_at()-it.HOLD[it.stage]+.18:
					return Vector2.ZERO
				return flee(at,way,func(p: Vector2) -> float: return it.near_thread(Vector3(p.x,2.,p.y))-it.THREAD,maxf(.02,it.pull_at()-it.clock))
			Marta.BLIZZARD:
				if it.clock < .3:
					return Vector2.ZERO
				var to_ := Vector2(it.spot.x-at.x,it.spot.z-at.z)
				return to_.normalized() if to_.length() > .12 else Vector2.ZERO
	return Vector2.ZERO
