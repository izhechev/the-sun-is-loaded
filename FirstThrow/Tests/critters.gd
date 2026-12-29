# The snail, the hare, the kettle and the anglerfish. Somebody who only walks from wall to wall gets hit by all of them,
# and somebody who reads the attack never does.
extends SceneTree

const DT := 1./60.
const WALK := 2.
const SIDE := 1.55
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Snail := preload("res://shell_snail.gd")
const Hare := preload("res://moon_hare.gd")
const Kettle := preload("res://kettle.gd")
const Angler := preload("res://angler.gd")
const HOMES := [[1,43,Health.SNAIL],[2,44,Health.HARE],[5,45,Health.KETTLE],[7,46,Health.ANGLER]]
const RUNS := 60
var failed := 0
var passed := 0
var hits: Array = []
var game
var h

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func beast(script: Script, single := true) -> Node3D:
	var it: Node3D = script.new()
	root.add_child(it)
	it.resolved.connect(func(hit: bool) -> void: hits.append(hit))
	it.enter(Vector3(0.,1.94,.89),true,single)
	return it

# One attack against somebody who starts at x and goes where `wish(beast, x, way)` says: -1, 0 or 1. How often were they hit?
func duel(it: Node3D, x: float, way: float, wish: Callable, jump := Callable()) -> int:
	var viewer := Vector3(x,2.,5.75)
	var height := 0.
	var air := -1.
	it.enter(Vector3(0.,1.94,.89),true,true)
	it.age = 3.
	it.delay = 0.
	hits.clear()
	var before := false
	for i in 720:
		way = wish.call(it,viewer.x,way)
		viewer.x = clampf(viewer.x+way*WALK*DT,-SIDE,SIDE)
		if jump.is_valid() and air < 0. and jump.call(it):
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

# From wall to wall, whatever happens.
func pace(_it: Node3D, x: float, way: float) -> float:
	return -way if absf(x) >= SIDE-.001 and signf(x) == way else (way if way != 0. else 1.)

func stand(_it: Node3D, _x: float, _way: float) -> float:
	return 0.

func share(script: Script, wish: Callable, jump := Callable()) -> float:
	var it := beast(script)
	var struck := 0
	for i in RUNS:
		var way := 1. if i%2 else -1.
		var times := duel(it,lerpf(-SIDE,SIDE,(i*.618)-floorf(i*.618)),way,wish,jump)
		check(times < 2,"One attack costs two hearts") if times > 1 else null
		check(hits.size() == 1,"An attack ends %d times" % hits.size()) if hits.size() != 1 else null
		struck += int(times > 0)
	it.free()
	return struck/float(RUNS)

# Away from a place, to the side with more room.
func away(x: float, spot: float, far: float) -> float:
	if absf(x-spot) > far:
		return 0.
	if x >= spot:
		return 1. if spot+far < SIDE else -1.
	return -1. if spot-far > -SIDE else 1.

func to(x: float, goal: float) -> float:
	return 0. if absf(goal-x) < .05 else signf(goal-x)

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	snail()
	hare()
	kettle()
	angler()
	together()
	await create_timer(.4).timeout
	print("Critters — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == 49 else 1)

func snail() -> void:
	var idle := share(Snail,stand)
	var lazy := share(Snail,pace)
	# It takes a fifth of a second to notice that the lane has stopped.
	var clever := share(Snail,func(it: Node3D, x: float, way: float) -> float:
		if it.act == Snail.Act.WIND and it.clock < Snail.WIND-Snail.STILL+.18 or it.act == Snail.Act.AGAIN and it.clock < Snail.AGAIN-Snail.STILL+.18:
			return pace(it,x,way)
		return away(x,it.locked.x,.62) if it.busy() else pace(it,x,way))
	print("snail: standing %.2f, pacing %.2f, clever %.2f" % [idle,lazy,clever])
	check(idle == 1.,"The snail misses somebody who stands still")
	check(lazy > .5,"Walking up and down beats the snail: %.2f" % lazy)
	check(clever == 0.,"There is no way out of the snail's lane: %.2f" % clever)

func hare() -> void:
	var idle := share(Hare,stand)
	var lazy := share(Hare,pace)
	var clever := share(Hare,func(it: Node3D, x: float, way: float) -> float:
		if not it.busy() or it.act == Hare.Act.WIND and it.clock < Hare.WIND-Hare.STILL+.18:
			return pace(it,x,way)
		return to(x,it.there-it.side*.66))
	# The wrong side costs a heart: the hammer comes back there.
	var fooled := share(Hare,func(it: Node3D, x: float, way: float) -> float:
		if not it.busy() or it.act == Hare.Act.WIND and it.clock < Hare.WIND-Hare.STILL+.18:
			return pace(it,x,way)
		return to(x,clampf(it.home_lane,-SIDE,SIDE)))
	print("hare: standing %.2f, pacing %.2f, clever %.2f, the wrong side %.2f" % [idle,lazy,clever,fooled])
	check(idle == 1.,"The hammer misses somebody who stands still")
	check(lazy > .3,"Walking up and down beats the hammer: %.2f" % lazy)
	check(clever == 0.,"There is no side without a hammer: %.2f" % clever)
	check(fooled > .8,"It does not matter where you step: %.2f" % fooled)

func kettle() -> void:
	var idle := share(Kettle,stand)
	var lazy := share(Kettle,pace)
	var clever := share(Kettle,func(it: Node3D, x: float, way: float) -> float:
		return -it.side if it.act == Kettle.Act.BOIL and it.clock > .45 or it.act == Kettle.Act.SPRAY else pace(it,x,way) if not it.busy() else 0.)
	var late := share(Kettle,func(it: Node3D, x: float, way: float) -> float:
		# Only when the steam is already there.
		return -it.side if it.act == Kettle.Act.SPRAY else pace(it,x,way) if not it.busy() else 0.)
	print("kettle: standing %.2f, pacing %.2f, clever %.2f, late %.2f" % [idle,lazy,clever,late])
	check(idle == 1.,"The steam misses somebody who stands still")
	check(lazy > .35,"Walking up and down beats the steam: %.2f" % lazy)
	check(clever == 0.,"You can't walk away from the steam: %.2f" % clever)
	check(late < .35,"Who starts to walk with the steam gets burnt: %.2f" % late)

func angler() -> void:
	var idle := share(Angler,stand)
	var lazy := share(Angler,pace)
	var clever := share(Angler,func(it: Node3D, x: float, way: float) -> float:
		var blinked: bool = it.act == Angler.Act.LUNGE or it.act == Angler.Act.LURK and it.clock > Angler.LURK-Angler.STILL+.20
		return away(x,it.target.x,.72) if blinked else pace(it,x,way))
	print("anglerfish: standing %.2f, pacing %.2f, clever %.2f" % [idle,lazy,clever])
	check(idle == 1.,"The anglerfish misses somebody who stands still")
	check(lazy > .4,"Walking up and down beats the anglerfish: %.2f" % lazy)
	check(clever == 0.,"There is no way around the anglerfish: %.2f" % clever)

# In a room of the real game.
func start(room: int, fight: int) -> void:
	if is_instance_valid(game):
		game.free()
	Health.rigged = Health.CLASSIC.duplicate(true)
	var hand := [1,2,3,4]
	hand[Health.ARENAS.find(room)] = fight
	Health.rigged.fights = hand
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	if room != 1:
		h._rooms[0].fill(0)
	h._arrive(room,false)
	h.player = h.most()
	game.calm = false
	game.display_health()
	game.advance(1.2)

func until(done: Callable, limit := 1200) -> bool:
	for i in limit:
		if done.call():
			return true
		h.player = h.most()
		game.advance(DT)
	return false

func click(at: Vector3) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.camera.unproject_position(at)
	game._unhandled_input(event)

func together() -> void:
	for entry in HOMES:
		start(entry[0],entry[1])
		var it = game.foes[0]
		var called: String = game.NAMES[entry[2]]
		check(it == game.member(entry[2]) and it.visible and h.foes == [5],"The %s is not at home" % called)
		var struck := false
		var marked := false
		for i in 900:
			game.advance(DT)
			marked = marked or it.warning() > 0. or it.instruction(game.camera.position).begins_with("!")
			struck = struck or h.player < h.most()
			if struck and not it.busy():
				break
		check(marked and struck,"The %s never comes for you" % called)
		# It falls in the middle of its attack, and takes its things with it.
		until(func() -> bool: return it.busy() and it.clock > .3)
		h.wound(5,0)
		for i in 110:
			game.advance(DT)
		check(not it.alive and not it.visible and not it.busy() and h.empty(h.foes) and game.darkness < .001,"The %s does not fall" % called)
		# Ice holds it wherever it is.
		start(entry[0],entry[1])
		it = game.foes[0]
		h.bag = {Items.ICE:1}
		until(func() -> bool: return it.busy() and it.clock > .2)
		game.on_boop(false,0)
		var clock: float = it.clock
		for i in 60:
			game.advance(DT)
		check(it.clock == clock and game.spark.blocks[0].visible,"Ice does not stop the %s" % called)
	# The hammer flies back into its owner's face. That costs him two hearts.
	start(2,44)
	var hare = game.member(Health.HARE)
	check(game.seats() == 4 and game.girth_of(1) == Vector3.ZERO,"You can hit a hammer that he still holds")
	check(until(func() -> bool: return hare.act == Hare.Act.FLY and hare.clock > .16),"He never throws")
	check(game.girth_of(1) != Vector3.ZERO and game.girth_of(2) == Vector3.ZERO and game.center_of(1) == hare.hammer.position,"The hammer is no target")
	game.on_boop(false,1)
	check(hare.parried and h.foes == [5] and game.feedback == "Hit back!","The hammer does not turn around")
	for i in 40:
		game.advance(DT)
	check(h.foes == [3] and not hare.busy(),"His own hammer costs him two hearts: %s" % [h.foes])
	# The same with a real throw.
	until(func() -> bool: return hare.act == Hare.Act.FLY and hare.clock > .14)
	click(hare.path(hare.clock+.10))
	for i in 60:
		game.advance(DT)
	check(h.foes[0] < 3,"A throw goes through the hammer: %s" % [h.foes])
	# Without its lantern the anglerfish gives up, and it is light again.
	start(7,46)
	var fish = game.member(Health.ANGLER)
	var bright: float = game.camera.environment.fog_density
	check(until(func() -> bool: return fish.act == Angler.Act.LURK and fish.clock > .6) and game.darkness > .9 and game.camera.environment.fog_density > .4,"It stays light: %.2f" % game.darkness)
	check(game.girth_of(1) != Vector3.ZERO and game.center_of(1).distance_to(fish.hang) < .3,"The lantern is no target")
	h.player = h.most()
	click(game.center_of(1))
	for i in 90:
		game.advance(DT)
	check(fish.act == Angler.Act.STUN and h.player == h.most() and h.foes == [5],"The lantern does not help: %d, %s" % [fish.act,h.foes])
	for i in 60:
		game.advance(DT)
	check(game.darkness < .02 and absf(game.camera.environment.fog_density-bright) < .01,"It stays dark")
	# In the dark you leave through the portal: the next room is light.
	until(func() -> bool: return fish.act == Angler.Act.LURK and fish.clock > .6)
	check(game.darkness > .9,"It never gets dark again")
	h._arrive(1,false)
	game.display_health()
	game.advance(DT)
	check(game.darkness == 0. and game.camera.environment.fog_density < .1,"The dark comes along")
	# The wheel falls over when you hit it while it rolls.
	start(1,43)
	var wheel = game.member(Health.SNAIL)
	check(until(func() -> bool: return wheel.act == Snail.Act.ROLL and wheel.clock > .1),"It never rolls")
	game.on_boop(false,0)
	check(wheel.act == Snail.Act.FLIP and h.foes == [4] and not wheel.busy(),"The wheel does not fall over")
	h.player = h.most()
	until(func() -> bool: return wheel.act == Snail.Act.CREEP)
	check(is_equal_approx(wheel.body.position.z,wheel.home.z),"It does not find its way home")
	# Eight of them in one house, and nobody attacks while somebody else does.
	for fight in [63,64,65,66]:
		start({63:1,64:2,65:5,66:7}[fight],fight)
		var most := 0
		var attacks := 0
		var last := 0
		for i in 1500:
			h.player = h.most()
			game.advance(DT)
			var now: int = range(4).filter(func(k: int) -> bool: return game.striking(k)).size()
			most = maxi(most,now)
			attacks += int(now > last)
			last = now
		check(most == 1 and attacks >= 4,"Fight %d: %d at once, %d attacks" % [fight,most,attacks])
	game.free()
