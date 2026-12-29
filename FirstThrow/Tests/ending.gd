# The end of the game: behind the last boss everybody stands in the first morning, you see what you have done, and choose whether the run goes on.
extends SceneTree

const Health := preload("res://health.gd")
const Trim := preload("res://trim.gd")
const Items := preload("res://items.gd")
const EXPECTED := 33
var passed := 0
var failed := 0
var game
var h

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func _initialize() -> void:
	Health.small = true
	await process_frame
	words()
	shadows()
	await through()
	await onward()
	await again()
	game.free()
	Health.rigged = {}
	await create_timer(.48).timeout
	print("Ending — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == EXPECTED else 1)

func start(day: int, look: int) -> void:
	if is_instance_valid(game):
		current_scene = null
		game.free()
	paused = false
	Health.rigged = Health.CLASSIC.duplicate(true)
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.title.opening = false
	h = game.health
	h.day = day
	h.world = Health.world_of(day)
	h.looks[8] = look
	for i in 7:
		h._rooms[i].fill(0)
	h.fill()
	h.traps = []
	h._arrive(Health.ECLIPSE,false)
	game.chief().pause = 99.
	game.advance(3.8)

func words() -> void:
	check(Trim.commas(7) == "7" and Trim.commas(999) == "999" and Trim.commas(1000) == "1,000" and Trim.commas(1234567) == "1,234,567","Big numbers have commas")

# On day 7 somebody comes back, and on day 8 there is only one it can be.
func shadows() -> void:
	var seen := {}
	var fine := true
	for i in 400:
		var text: String = preload("res://seed.gd").fresh()
		var one := Health.boss_of(text,7)
		seen[one] = true
		fine = fine and Health.boss_of(text,8) == Health.BOSSES.find(Health.BLACK_SUN) and one != Health.boss_of(text,6) and one == Health.boss_of(text,7)
	check(fine and seen.size() == 8,"Any of the eight may come back on day 7, but never the one from the day before: %d" % seen.size())
	start(7,2)
	check(h.haunted() and game.called() == "Shadow of Babuger" and game.bar.title == "Shadow of Babuger","It is a shadow, and it says so")
	var paint: ShaderMaterial = game.chief().find_children("*","MeshInstance3D",true,false).filter(func(part): return part.material_override is ShaderMaterial and part.material_override.shader.resource_path.ends_with("bubble.gdshader"))[0].material_override
	check(paint.get_shader_parameter("burnt") == 1.,"Its skin is burnt")
	var dull: float = game.camera.environment.adjustment_saturation
	var clock: float = game.chief().age
	game.advance(1.)
	var fast: float = game.chief().age-clock
	check(is_equal_approx(dull,game.camera.environment.adjustment_saturation) and dull < .95,"There is little colour left, but it doesn't get less and less: %.2f" % dull)
	start(3,2)
	check(not h.haunted() and game.called() == "Babuger" and paint != null,"On any other day it is itself")
	clock = game.chief().age
	game.advance(1.)
	check(fast > (game.chief().age-clock)*1.1,"A shadow is faster: %.2f" % fast)
	check(game.camera.environment.adjustment_saturation > dull+.2,"And its place has all its colours")
	start(7,4)
	check(game.called() == "Shadow of the Big Top","No capital in the middle: "+game.called())
	Health.small = false
	check(Health.full(Health.UMBRA,1,7) > Health.full(Health.UMBRA,1,6)*1.4 and Health.full(Health.BLACK_SUN,1,8) > Health.full(Health.UMBRA,1,8),"They have more health, and the last one has the most")
	Health.small = true

# The Black Sun falls. The way on leads to the ending, not to the next day.
func through() -> void:
	start(8,8)
	check(not h.haunted() and game.called() == "The Black Sun" and h.cast_in(8) == [Health.BLACK_SUN],"It is nobody's shadow")
	h.tale.beaten = 1234
	h.tale.seconds = 3725
	h.foes[0] = 1
	h.hit_foe()
	game.advance(5.4)
	check(h.portal_open and game.portal.visible,"It is gone, and there is a way on")
	current_scene = game
	Input.action_press("walk_forward")
	game.advance(3.)
	Input.action_release("walk_forward")
	var e = game.ending
	check(e.visible and paused and root.disable_3d and h.day == 8,"The way on is the end")
	check(e.toys.size() == 6 and e.beams.size() == 11 and is_instance_valid(e.core),"All six have come, and the sun: %d, %d" % [e.toys.size(),e.beams.size()])
	check(e.place.dawn == 1. and e.place.fires.all(func(fire): return fire.visible),"It is morning, and all eight fires burn")
	var list: Array = e.numbers()
	check(list[0][0] == "1,235" and list[1][0] == "1" and list[2][0] == "1:02 h" and list.size() == 6,"What you have done: %s" % [list])
	check(not e.ready_() and not e.on.visible,"You can't choose yet")
	key(KEY_SPACE)
	check(e.age < 1. and e.visible,"And nobody skips it by accident")
	run(1.7)
	key(KEY_SPACE)
	check(e.ready_() and e.leaving < 0.,"Then a key brings you to the choice")
	run(.1)
	check(e.on.visible and e.anew.visible and e.on.get_rect().end.y < e.anew.position.y+1.,"Two buttons, one below the other")
	var frame := root.get_visible_rect()
	check(frame.encloses(e.card()) and e.card().encloses(e.on.get_rect()) and e.card().encloses(e.anew.get_rect()),"All of it on the screen")

func onward() -> void:
	var e = game.ending
	h.bag[Items.TRIPLE] = 2
	h.coins = 17
	var xp: int = h.xp
	key(KEY_SPACE)
	check(e.leaving >= 0.,"Go on")
	run(.7)
	check(not e.visible and not paused and not root.disable_3d and e.stage == null and e.toys.is_empty(),"The curtain falls, and nothing is left of it")
	check(h.day == 9 and h.world == 0 and h.level == h.order[0] and h.player > 0,"Day 9 begins at the lake")
	check(h.bag[Items.TRIPLE] == 2 and h.coins >= 17 and h.xp >= xp and h.tale.beaten == 1235,"With everything you had")
	Health.small = false
	check(Health.full(Health.UMBRA,1,9) > Health.full(Health.UMBRA,1,8),"And it only gets harder from here")
	Health.small = true
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("ending-%d.json" % OS.get_process_id())
	check(slot.save(game) and slot.read_slot(slot.path).day == 9,"A run that goes on can be saved")
	DirAccess.remove_absolute(slot.path)
	await process_frame

# The other button.
func again() -> void:
	start(8,8)
	h.foes[0] = 1
	h.hit_foe()
	game.advance(5.4)
	current_scene = game
	h.coins = 60
	game.finish()
	var e = game.ending
	check(e.visible and e.stage != null and e.age == 0.,"It works a second time")
	run(1.7)
	key(KEY_N)
	run(.1)
	e.anew.pressed.emit()
	run(.7)
	check(not e.visible and h.day == 1 and h.coins == 0 and h.tale.beaten == 0,"A new run from nothing")
	check(game.lineup.visible and paused and game.lineup.tale.day == 8,"First you choose who you are")
	game.lineup.close()
	# A mouse or a finger can skip it, too.
	game.finish()
	run(1.7)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	e.on_mouse(click)
	check(e.ready_(),"A click does the same")
	e.on.pressed.emit()
	check(e.leaving >= 0. and e.next,"And the first button goes on")
	run(.7)
	check(not e.visible and not paused,"Done")
	await process_frame

func run(seconds: float) -> void:
	for i in int(seconds*60.):
		if game.ending.visible:
			game.ending._process(1./60.)

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	game.ending._input(event)
