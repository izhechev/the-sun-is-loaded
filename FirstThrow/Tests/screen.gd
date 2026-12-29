extends SceneTree
# What is on the screen when a run gets long and rich, and what the keys do on other keyboards.
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Keys := preload("res://keys.gd")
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

# A key by its letter and by its place.
func press(label: int, place: int) -> void:
	var event := InputEventKey.new()
	event.keycode = label
	event.physical_keycode = place
	event.pressed = true
	root.push_input(event)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event)

# `room` with this fight and this luggage. What comes before it is won.
func start(room: int, fight := 0, day := 1, bag := {}) -> void:
	Health.rigged = Health.CLASSIC.duplicate(true)
	Health.rigged.fights = [0,4,14,5]
	if room in Health.ARENAS:
		Health.rigged.fights[Health.ARENAS.find(room)] = fight
	h.day = day
	h.settle(Health.lay_out("",day))
	h.claimed = 12
	for other in h.order:
		if other != room:
			h._rooms[other-1].fill(0)
	h.bag = bag.duplicate()
	h.used = {}
	h.pocket = []
	h.active_effect = -1
	h.trip_seconds = 0.
	h.coins = 0
	h.player = h.most()
	h._arrive(room,false)
	game.advance(.6)

func settle() -> void:
	await process_frame
	await process_frame

# The window opens as big as it was meant to be, on a sharp screen as well.
func windows() -> void:
	var Clarity := preload("res://clarity.gd")
	var plain := Vector2i(1080,675)
	var retina: Rect2i = Clarity.roomy(plain,2.,Rect2i(0,66,2880,1700))
	check(retina.size == Vector2i(2160,1350) and retina.get_center().x == 1440,"Twice as many pixels on a sharp screen, in the middle of it: %s" % retina)
	var small: Rect2i = Clarity.roomy(plain,2.,Rect2i(0,50,2560,1450))
	check(small.size.y <= 1450*.88+1 and small.position.y >= 50 and absf(small.size.x/float(small.size.y)-1.6) < .01,"Never bigger than the screen: %s" % small)
	var tiny: Rect2i = Clarity.roomy(plain,1.5,Rect2i(0,0,1280,700))
	check(tiny.size == plain,"And never smaller than before: %s" % tiny)

func keyboards() -> void:
	# What is printed on the keys at W A S D, and at E R Q F.
	var boards := {
		"German":[KEY_W,KEY_A,KEY_S,KEY_D,KEY_E,KEY_R,KEY_Q,KEY_F],
		"French":[KEY_Z,KEY_Q,KEY_S,KEY_D,KEY_E,KEY_R,KEY_A,KEY_F],
		"Colemak":[KEY_W,KEY_A,KEY_R,KEY_S,KEY_F,KEY_P,KEY_Q,KEY_T],
		"Dvorak":[KEY_COMMA,KEY_A,KEY_O,KEY_E,KEY_PERIOD,KEY_P,KEY_APOSTROPHE,KEY_U],
		"Bulgarian":[0x423,0x42C,0x42F,0x410,0x415,0x418,0x2C,0x41E]}
	for board in boards:
		Keys.printed.clear()
		var k: Array = boards[board]
		start(1,11,1,{Items.FREEZE:1,Items.NOVA:1})
		h.pocket = [0]
		for i in 4:
			press(k[i],[KEY_W,KEY_A,KEY_S,KEY_D][i])
		check(h.pocket == [0] and h.used.is_empty(),"%s: walking uses nothing up" % board)
		press(k[5],KEY_R)
		check(h.freeze > 0.,"%s: the first power" % board)
		h.freeze = 0.
		press(k[7],KEY_F)
		check(h.used.get(Items.NOVA) == 1,"%s: the second power" % board)
		press(k[6],KEY_Q)
		check(h.pocket.is_empty() and h.active_effect == 0,"%s: the pill" % board)
		start(Health.SHOP)
		h.coins = 20
		for i in 4:
			press(k[i],[KEY_W,KEY_A,KEY_S,KEY_D][i])
		press(KEY_DOWN,KEY_DOWN)
		check(h.coins == 20,"%s: walking buys nothing" % board)
		press(k[4],KEY_E)
		check(h.count(Items.SHIELD) == 1,"%s: but the key next to W does" % board)
	Keys.printed.clear()
	check([KEY_W,KEY_A,KEY_S,KEY_D,KEY_Q].map(Keys.cap) == ["W","A","S","D","Q"],"The usual letters")
	press(KEY_Q,KEY_A)
	press(KEY_Z,KEY_W)
	check([KEY_W,KEY_A,KEY_S,KEY_D,KEY_Q].map(Keys.cap) == ["Z","Q","S","D","A"],"On a French keyboard the pictures of the keys change with the first steps")
	press(0x44F,KEY_Q)
	check(Keys.cap(KEY_Q) == "A","A Cyrillic letter changes nothing")
	Keys.printed.clear()
	# A letter without a place, and one on a key that has no job.
	start(1,11,1,{Items.FREEZE:1})
	press(KEY_R,0)
	check(h.freeze > 0.,"A key that doesn't say where it sits")
	start(1,11,1,{Items.FREEZE:1})
	press(KEY_R,KEY_O)
	check(h.freeze > 0.,"R somewhere else")

func hearts() -> void:
	for big in [3,4,9,15,16,40]:
		start(Health.ECLIPSE,0,1,{Items.CORE:big})
		await settle()
		var mine: Rect2 = game.player_hearts.get_global_rect()
		check(not mine.intersects(game.bar.get_global_rect()),"%d hearts and the boss's bar" % (3+big))
		check(game.player_hearts.count.visible == (big > 15) and game.player_hearts.hearts.size() == (1 if big > 15 else 3+big),"%d hearts, or one with a number" % (3+big))
		check(not mine.intersects(game.tally.get_global_rect()) and game.tally.position.y+game.tally.size.y < game.bonus_label.position.y,"Your coins stay below %d hearts" % (3+big))
	h.player = 7
	game.display_health()
	check(game.player_hearts.count.text == "7 / 43","So many are left")
	for day in [1,6,7,12,14,15,30]:
		start(7,19,day)
		await settle()
		var one: Rect2 = game.first_health.get_global_rect()
		var two: Rect2 = game.second_health.get_global_rect()
		check(one.size.y > 0. and not one.intersects(two) and two.position.y > one.position.y,"Two monsters on day %d" % day)
		check(one.end.x < 1200. and two.end.x < 1200. and one.position.x > 640.,"Both stay on their side on day %d" % day)
	h.wound(99,0)
	h.wound(99,1)
	game.advance(2.)
	check(game.portal.visible and not game.first_health.visible and not game.second_health.visible,"The hearts of the dead make room for the signs over the doors")
	start(1,0)
	check(game.first_health.visible,"And in the next fight they are back")

func luggage() -> void:
	# Whatever a pill says in the corner is short enough for two columns.
	const Pills := preload("res://pills.gd")
	const Trim := preload("res://trim.gd")
	var long := []
	for pill in Pills.ALL:
		if Trim.wide(Trim.TEXT,pill.feel,15) > 162.:
			long.append(pill.feel)
		for state in [pill.good,pill.get("bad",{})]+Pills.MIX+[Pills.COMEDOWN]:
			if Trim.wide(Trim.TEXT,state.get("brief",state.get("line","")),15) > 186.:
				long.append(state.line)
	check(long.is_empty(),"What pills say fits into the corner: %s" % [long])
	var all := {}
	for item in Items.ALL:
		all[item] = 2
	for big in [2,9,15,30]:
		all[Items.CORE] = big
		start(2,23,3,all)
		h.pocket = [0,1,2,3,4,5]
		h.use_pill()
		game.update_tally()
		await settle()
		var bag: Rect2 = game.bonus_label.get_global_rect()
		check(game.bonus_label.rows.size() == 5 and bag.end.y < game.chart.position.y,"Everything there is and %d hearts: the bag ends above the map" % (3+big))
		check(bag.end.x < 560.,"And leaves room for the fight")
	start(1,0,1,{Items.MAGNET:1})
	check(game.bonus_label.across == game.bonus_label.ACROSS,"A small bag is as narrow as ever")

func words() -> void:
	for call in ["Hit!","Dodged!","Bumped!","Blocked!","Swallowed!","Hit back!","Burst!"]:
		game.hint.present(call,"Click")
		check(game.hint.at_top and game.hint.message == call,"%s is a word in the air" % call)
	game.hint.present("Aim for the moth","Click")
	check(not game.hint.at_top,"Advice stays at the bottom")
	game.last_message = ""
	# Hearts over the heads, but only of those you can see.
	start(2,26)
	game.advance(.2)
	check(game.pips.tags.size() == 3,"Three bats, three times hearts")
	game.yaw = PI*.5
	game.update_view()
	game.count_heads(-1)
	check(game.pips.tags.is_empty(),"Look away, and none stays at the edge")
	check(game.pips.get_index() < game.player_hearts.get_index(),"And they never cover your own")
	# A name behind the card that says what you just found.
	start(4)
	game.make_pickup(Items.SHIELD,Vector3(0,1,3),Vector3(.4,0,3.2))
	for i in 90:
		game.advance(1./60.)
	var name: Label3D = game.loot[-1].label
	var clear := name.modulate.a
	game.trophy.present(Items.NOVA,1)
	for i in 40:
		game.advance(1./60.)
	check(clear > .9 and name.modulate.a < .1,"The card covers the name of what lies behind it")
	for i in 180:
		game.advance(1./60.)
	check(name.modulate.a > .9,"And then it is back")

func away() -> void:
	start(1,1)
	var menu = game.get_node("PauseMenu")
	menu.here = func() -> bool: return true
	root.focus_exited.emit()
	root.focus_entered.emit()
	await create_timer(.3,true,false,true).timeout
	check(not paused and not menu.visible,"Gone and back in the same moment is not leaving")
	menu.here = func() -> bool: return false
	root.focus_exited.emit()
	await create_timer(.3,true,false,true).timeout
	check(paused and menu.visible,"Another window in front: the monsters wait")
	root.focus_exited.emit()
	await create_timer(.3,true,false,true).timeout
	check(paused,"However often")
	root.focus_entered.emit()
	check(paused and menu.visible,"You decide when it goes on")
	menu.set_paused(false)
	check(not paused and not menu.visible,"And it goes on")

func riches() -> void:
	start(2,26,33,{Items.CLOVER:70,Items.TRIPLE:12,Items.CORE:25})
	h.coins = 48211
	h.xp = 250310
	for i in 3:
		h.wound(999,i)
	for i in 700:
		game.make_pickup(Items.COIN,Vector3.ZERO,Vector3(sin(i)*2.,0.,3.+cos(i)))
	var lying: int = game.loot.size()
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("screen-%d.json" % OS.get_process_id())
	check(lying > 900 and slot.save(game),"A long and rich run can be saved")
	start(1)
	for pick in game.loot:
		pick.queue_free()
	game.loot.clear()
	# What a hundred coins sound like when a magnet takes them all at once.
	game.foley.advance(9.)
	for i in 100:
		game.foley.coin()
	check(game.foley.next_coin < 1.9 and game.foley.waiting.size() < 24,"A heap of coins doesn't ring forever")
	check(slot.resume(game) and h.coins == 48211 and h.xp == 250340 and h.day == 33 and game.loot.size() == lying,"And comes back whole")

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	Health.rigged = Health.CLASSIC.duplicate(true)
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	windows()
	keyboards()
	await hearts()
	await luggage()
	words()
	await away()
	riches()
	print("Screen tests: %d passed, %d failed" % [passed,failed])
	paused = false
	game.queue_free()
	await create_timer(.3).timeout
	quit(mini(failed,1))
