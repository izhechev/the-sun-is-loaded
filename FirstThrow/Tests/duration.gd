# Exercise actual walking, portal thresholds, per-trip drops and run resets.
extends SceneTree

var game
var failed := 0
var passed := 0

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func walk(keys: Array, seconds: float) -> void:
	for key in keys:
		Input.action_press(key)
	game.advance(seconds)
	for key in keys:
		Input.action_release(key)
	game.advance(.033)

# What the satchel says.
func told() -> String:
	game.update_tally()
	return game.bonus_label.accessibility_name

func _initialize():
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var h = game.health
	h.pocket = [2]
	h.use_pill()
	check(h.trip_seconds == 120. and "2:00" in told(),"Two minutes")
	game.advance(.5)
	check(h.combat_time == 0. and game.lens.visible,"Idle enemies give no credit")
	h.tick_bonus(4.99,true)
	for i in 5:
		h.hit_foe()
	check(not h.clear_met,"Quick first room does not qualify")
	game.advance(2.)
	h.enter_portal(3)
	game.advance(.1)
	h.tick_bonus(130.)
	game.advance(.1)
	check(h.combat_time == 0. and h.speed()!=1. and game.lens.visible and "Overtime" in told(),"Vault and waiting do not clear effect")
	h.pocket = [1]
	h.use_pill()
	check(h.pocket == [1] and h.active_effect == 2,"No second dose in overtime")
	h.enter_portal()
	h.enter_portal(2)
	h.tick_bonus(4.,true)
	h.enter_portal(1)
	h.enter_portal(2)
	check(h.combat_time == 0.,"Cannot combine short visits")
	game.motion.begin(game.jelly.position)
	game.advance(.5)
	check(h.combat_time > .49,"Real fight started")
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("timer-%d.json"%OS.get_process_id())
	check(slot.save(game),"Save overtime")
	game.free()
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	check(slot.resume(game) and h.active_effect == 2 and h.combat_time > .49 and h.trip_seconds == 0.,"Restore overtime")
	h.tick_bonus(4.5,true)
	for i in 5:
		h.hit_foe()
	check(h.active_effect == 2,"One of two enemies does not count")
	for i in 5:
		h.hit_foe(1)
	game.advance(2.)
	check(h.clear_met and h.active_effect == -1 and h.speed()==1. and not game.lens.visible,"Overtime ends on win")
	h.enter_portal(6)
	h.use_pill()
	h.tick_bonus(12.)
	check(h.combat_time == 0. and not h.clear_met,"Shop time does not count as a fight")
	h.enter_portal()
	h.enter_portal(5)
	for i in 5:
		h.hit_foe()
	h.advance(2.,false)
	h.enter_portal(7)
	for i in 5:
		h.hit_foe(1)
	h.tick_bonus(1.,true)
	h.tick_bonus(3.99,true)
	check(not h.clear_met and not h.depleted(),"Still in combat before five seconds")
	h.tick_bonus(.01,true)
	for i in 5:
		h.hit_foe()
	check(h.depleted() and h.clear_met and h.active_effect == 1,"Winning after five seconds keeps the timer")
	h.tick_bonus(102.9)
	check(h.speed()!=1.,"Still active at 119.9s")
	h.tick_bonus(.1)
	check(h.speed()==1. and h.active_effect == -1,"Normal expiry at 120s")
	game.queue_free()
	await create_timer(.48).timeout
	print("Duration — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 16 else 1)
