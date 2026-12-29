# Popcorn, the rock behind you and the room behind the rock.
extends SceneTree

const DT := 1./60.
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Seed := preload("res://seed.gd")
const Kernel := preload("res://kernel.gd")
var failed := 0
var passed := 0
var game
var h

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func start(room: int, hidden: int, fights := [0,1,2,3]) -> void:
	if is_instance_valid(game):
		game.free()
	Health.rigged = Health.CLASSIC.duplicate(true)
	Health.rigged.fights = fights
	Health.rigged.hidden = hidden
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	for other in Health.ARENAS:
		if h.order.find(other) < h.order.find(room):
			h._rooms[other-1] = h._rooms[other-1].map(func(_left): return 0)
	h._arrive(room,false)
	game.advance(1.)

func clear() -> void:
	for i in 4:
		h.wound(99,i)
	game.advance(2.6)

func look(turn: float, tilt := -6.) -> void:
	game.yaw = deg_to_rad(turn)
	game.pitch = deg_to_rad(tilt)
	game.update_view()

func press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func click(at: Vector3) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.camera.unproject_position(at)
	game._unhandled_input(event)

func walk(key: String, seconds: float) -> void:
	Input.action_press(key)
	game.advance(seconds)
	Input.action_release(key)
	game.advance(DT)

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	floors()
	corn()
	rocks()
	palace()
	saved()
	Health.rigged = {}
	await create_timer(.4).timeout
	print("Secret — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == 62 else 1)

# Where the seed hides it.
func floors() -> void:
	var where := {}
	var fine := true
	var corn_fine := true
	for i in 1500:
		var plan: Dictionary = Health.lay_out(Seed.fresh(),1+i%3)
		where[plan.hidden] = where.get(plan.hidden,0)+1
		fine = fine and plan.hidden in Health.ARENAS and plan.doors.values().count(plan.hidden) < 2
		corn_fine = corn_fine and plan.corn.size() == Health.CORN and plan.corn.all(func(room: int) -> bool: return room in Health.ARENAS)
	check(fine and where.size() == 4 and where.values().min() > 250,"One of the four rooms, each of them often, and there is a place for it on the map: %s" % where)
	check(corn_fine,"One room with corn")
	var twice: Dictionary = Health.lay_out("ABCD EFGH",1)
	check(twice.hidden == Health.lay_out("ABCD EFGH",1).hidden and twice.corn == Health.lay_out("ABCD EFGH",1).corn,"The same seed hides it in the same place")

# Throw it, hit it, bang.
func corn() -> void:
	start(1,2,[24,1,2,3])
	check(h.count(Items.KERNEL) == 1 and "Corn Kernel" in game.bonus_label.accessibility_name,"You start with one kernel")
	h.bag[Items.KERNEL] = 3
	look(0.,-13.)
	press(KEY_E)
	check(game.grains.size() == 1 and h.count(Items.KERNEL) == 2,"E throws one")
	game.advance(.9)
	var grain = game.grains[0]
	check(grain.state == Kernel.State.LIE and absf(grain.landing.z-game.where_it_lands().z) < .01 and grain.landing.z > -.4 and grain.landing.z < 1.4,"It lands where you look, among them: %s" % grain.landing)
	var seat: int = game.seats()+1
	check(game.girth_of(seat) != Vector3.ZERO and game.center_of(seat) == grain.position,"And it is something to aim at")
	check(h.foes == [3,3,3],"It does nothing on its own")
	game.calm = false
	game.breath = 99.
	click(grain.position)
	for i in 60:
		game.advance(DT)
		if grain.state == Kernel.State.HOT:
			break
	check(grain.state == Kernel.State.HOT and h.foes.max() == 3 and game.girth_of(seat) == Vector3.ZERO,"The sun heats it up")
	game.advance(Kernel.HEAT+.05)
	check(h.empty(h.foes) and h.player == 3,"It hits everybody around it for three, but not you: %s" % [h.foes])
	game.advance(4.2)
	check(game.grains.is_empty(),"Nothing of it is left")
	# Far away from it nobody feels a thing.
	start(1,2,[23,1,2,3])
	game.breath = 99.
	h.own(Items.KERNEL,3)
	look(0.,-46.)
	press(KEY_E)
	game.advance(.8)
	check(game.grains[0].landing.z > 3.4,"You can drop it at your feet")
	game.grains[0].heat()
	game.advance(.7)
	check(h.foes == [3,3,3] and h.player == 3,"Somebody three steps away feels nothing")
	# Two of them, one after the other. And what you leave behind you take with you.
	look(-14.,-13.)
	press(KEY_E)
	look(14.,-13.)
	press(KEY_E)
	game.advance(.8)
	var waiting: int = h.count(Items.KERNEL)
	check(game.grains.filter(func(one): return one.waiting()).size() == 2,"Two can lie there")
	h.foes = [0,0,0]
	h._after_hit()
	game.advance(3.)
	h.enter_portal(2)
	check(game.grains.is_empty() and h.count(Items.KERNEL) == waiting+2,"Unpopped corn goes back into your pocket")
	# None left, or no place for it.
	h.bag = {}
	press(KEY_E)
	check(game.grains.is_empty() and game.foley.playing("deny"),"Without corn nothing happens")
	h.bag = {Items.KERNEL:1}
	h._arrive(3,false)
	press(KEY_E)
	check(game.grains.is_empty() and h.count(Items.KERNEL) == 1,"Not in the vault")
	# On a boss.
	start(1,2)
	for i in 7:
		h._rooms[i].fill(0)
	h._arrive(8,false)
	game.advance(4.)
	game.chief().cancel()
	game.chief().pause = 99.
	h.own(Items.KERNEL)
	look(0.,-7.)
	press(KEY_E)
	game.advance(.8)
	game.grains[0].heat()
	game.advance(.7)
	check(h.jelly == 27,"A boss feels it too: %d" % h.jelly)
	# The last one in a room with corn drops a kernel.
	start(1,2,[4,1,2,3])
	h.corn = [1]
	h.wound(9,0)
	check(not game.loot.any(func(pick): return pick.kind == Items.KERNEL),"Not the first of two")
	h.wound(9,1)
	check(game.loot.filter(func(pick): return pick.kind == Items.KERNEL).size() == 1,"The last one leaves a kernel")

func rocks() -> void:
	# This one is not hollow.
	start(1,2)
	check(game.rock.visible and not game.rock.hollow and game.rock.parts["Whole"].visible,"There is a rock behind you")
	clear()
	check(game.sight.visible,"In a cleared room you can still aim")
	look(180.)
	click(game.rock.center())
	game.advance(1.2)
	check(game.feedback == "Solid rock" and game.rock.knocked < 1.2,"It sounds solid: %s" % game.feedback)
	game.advance(1.6)
	check(not game.sun.active,"The sun comes back")
	game.camera.position.z = 8.6
	press(KEY_E)
	game.advance(.8)
	check(game.grains[0].landing.z < game.rock.HOME.z-1.,"The corn lies in front of it")
	look(180.,-38.)
	click(game.grains[0].position)
	var lying: int = game.loot.size()
	game.advance(1.8)
	check(game.rock.broken and h.broken == [1] and game.loot.size() == lying+1 and not game.hole.visible,"It breaks, and there is a coin in it")
	check(not h.found() and h.ways() == [2,4,3] or h.ways() == [2,3,4],"But no door: %s" % [h.ways()])
	check(game.girth_of(game.seats()) == Vector3.ZERO and not h.blow_rock(),"A broken rock is gone")
	# And this one is.
	start(2,2)
	check(game.rock.hollow and game.rock.parts["Hollow"].visible and game.rock.parts["Light"].visible and game.rock.lamp.visible,"Light comes out of the hollow one")
	# You can find it in the middle of the fight, but you can't leave.
	game.breath = 99.
	look(180.)
	click(game.rock.center())
	game.advance(1.2)
	check(game.feedback == "It sounds hollow","It sounds hollow: %s" % game.feedback)
	game.split_rock()
	game.advance(.1)
	check(game.feedback == "A secret room!" and h.found() and game.hole.visible and game.hole.behind and Health.SECRET in h.ways(),"The way in is open")
	check(9 not in [h.back(),h.onward()] and h.back(9) == 2,"And it leads back here")
	game.advance(1.)
	game.camera.position = Vector3(0,2.,9.3)
	look(180.)
	walk("walk_forward",1.4)
	check(h.level == 2 and game.camera.position.z < 9.5,"But not before the fight is over")
	clear()
	check(game.hole.visible and h.portal_open,"It stays open")
	look(180.)
	check(game.way_out() == "Secret room","The hint names it")
	game.camera.position = Vector3(1.4,2.,9.3)
	walk("walk_forward",1.)
	check(h.level == 2 and game.camera.position.z < 9.6,"You don't walk through the stones beside it")
	game.camera.position = Vector3(0,2.,9.3)
	walk("walk_forward",1.4)
	check(h.level == Health.SECRET,"You walk through it")

func palace() -> void:
	check(game.cinema.visible and not game.rock.visible and h.portal_open and game.title.name_.text if "name_" in game.title else game.cinema.visible,"A room of its own")
	check(game.chart.met(Health.SECRET) and not game.chart.done(Health.SECRET),"It is on the map now")
	game.advance(1.)
	check(game.portal.visible and game.portal.destination == 2,"And a way back")
	check(game.way_out() == "Walk to the popcorn","What to do here")
	h.gifts[5] = Items.FAT
	h.bag = {}
	walk("walk_forward",1.1)
	check(h.rewarded() and game.treasure() != null and game.treasure().kind == Items.FAT,"A treasure comes out of the bag")
	check(game.loot.filter(func(pick): return pick.trip == 9 and pick.kind == Items.KERNEL).size() == 3,"And three kernels")
	game.advance(2.)
	walk("walk_forward",.9)
	check(h.count(Items.FAT) == 1 and game.treasure() == null,"It is yours")
	check(game.camera.position.z > 3.2,"The bag stays in your way")
	game.reward()
	check(game.treasure() == null and h.claimed & 256 == 256 and game.chart.done(9),"Only once")
	game.camera.position = Vector3(-1.5,2.,4.4)
	walk("walk_forward",1.6)
	check(h.level == 2 and game.hole.visible and game.rock.broken,"Back through the left portal, and the hole is still there")
	h.enter_portal(9)
	check(h.level == 9 and game.cinema.heap.visible == false,"The bag stays empty")
	# A new morning hides it somewhere else.
	h.sunrise()
	check(h.broken.is_empty() and h.claimed == 0 and not h.found(),"Tomorrow there are new rocks")

# In the middle of everything, saved and loaded.
func saved() -> void:
	start(5,5)
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("secret-%d.json" % OS.get_process_id())
	clear()
	game.split_rock()
	h.enter_portal(9)
	game.advance(1.)
	game.reward()
	h.corn = [1,7]
	h.bag = {Items.KERNEL:4}
	check(slot.save(game),"Save in the secret room")
	var before: Dictionary = slot.snapshot(game)
	start(1,2)
	check(slot.resume(game) and h.level == 9 and h.hidden == 5 and h.broken == [5] and h.corn == [1,7] and h.count(Items.KERNEL) == 4,"Load it again")
	check(game.treasure() != null and game.cinema.visible and not game.cinema.heap.visible,"With the treasure over the bag")
	check(slot.snapshot(game) == before,"Nothing has changed")
	h.enter_portal(5)
	check(game.hole.visible and game.rock.broken,"And the hole is where it was")
	look(180.)
	press(KEY_E)
	game.advance(.8)
	check(slot.snapshot(game).bag == [[Items.KERNEL,4]],"Corn on the floor is saved in your pocket")
	# Nonsense is not loaded.
	for entry in [["hidden",3],["hidden",0],["broken",[5,5]],["broken",[4]],["corn",[1,1]],["level",10]]:
		var bad: Dictionary = before.duplicate(true)
		bad[entry[0]] = entry[1]
		check(not slot.valid(bad),"A run with %s loads" % [entry])
	# A run from before there was any of this.
	var old: Dictionary = before.duplicate(true)
	old.version = 8
	for key in ["hidden","broken","corn"]:
		old.erase(key)
	old.level = 5
	old.claimed = 0
	old.rooms.resize(8)
	old.gifts.resize(5)
	old.sold = [0,1,2,5]
	old.bag = [[Items.FAT,2]]
	old.loot = []
	var fresh: Dictionary = slot.renew(old)
	check(slot.valid(fresh) and fresh.hidden in Health.ARENAS and fresh.gifts.size() == 6 and fresh.gifts.slice(0,5) == old.gifts and fresh.sold == [0,1,3,6] and fresh.bag == [[Items.FAT,2],[Items.KERNEL,1]],"A run from version 8 no longer loads")
	game.free()
