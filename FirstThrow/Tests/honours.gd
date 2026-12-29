# Achievements: what counts and how much of it, who joins you, the note that comes down, the page, and the file they are written into.
extends SceneTree

const DT := 1./60.
const Health := preload("res://health.gd")
const Items := preload("res://items.gd")
const Heroes := preload("res://heroes.gd")
const Honours := preload("res://honours.gd")
var failed := 0
var passed := 0
var game
var h
var book
var file := OS.get_temp_dir().path_join("honours-%d.json" % OS.get_process_id())

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func start(fight := 0, room := 1) -> void:
	if is_instance_valid(game):
		game.free()
	Health.rigged = Health.CLASSIC.duplicate(true)
	var hand := [0,1,2,3]
	hand[Health.ARENAS.find(room)] = fight
	Health.rigged.fights = hand
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health
	book = game.honours
	book.path = file
	book.recall()
	book.asleep = false
	game.advance(1.2)
	game.calm = false
	game.breath = 99.

func _initialize() -> void:
	Health.small = true
	await process_frame
	list()
	counting()
	bosses()
	paper()
	playing()
	carrying()
	guests()
	notes()
	await for_fun()
	Health.rigged = {}
	game.free()
	DirAccess.remove_absolute(file)
	await create_timer(.4).timeout
	print("Honours — %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 and passed == EXPECTED else 1)

const EXPECTED := 67

func list() -> void:
	start()
	check(Honours.ALL.size() == 53,"There are 53 of them: %d" % Honours.ALL.size())
	var names := {}
	for id in Honours.ALL:
		var one: Dictionary = Honours.ALL[id]
		names[one.name] = true
		if one.has("of") != one.has("counts"):
			check(false,"%s counts nothing" % id)
	check(names.size() == 53,"All of them have their own name")
	for i in Health.BOSSES.size()-1:
		check(Honours.ALL.has(Honours.BOSSES[i]) and Honours.ALL[Honours.BOSSES[i]].of == 50,"Every boss has one: "+Honours.BOSSES[i])
	check(Honours.BOSSES[Health.BOSSES.find(Health.BLACK_SUN)] == "black_sun" and Honours.BOSSES[Health.CHIEFS.find(Health.PENKO)] == "penko" and Honours.ALL.suns.of == 25,"And so has the last one")
	var guests := range(1,6).map(func(who): return Honours.ALL[Honours.key_to(who)].of)
	check(guests == [25,50,30,50,25] and Honours.key_to(0) == "","What it takes until somebody comes: %s" % [guests])

func counting() -> void:
	start()
	book.asleep = true
	book.add("beaten",5000)
	book.earn("rich")
	book.collect("kinds",3)
	check(book.got.is_empty() and book.counts.is_empty() and book.seen.is_empty(),"In a run that doesn't count, nothing counts")
	book.asleep = false
	book.add("beaten",999)
	check(not book.has("arm") and book.so_far("arm") == 999,"999 monsters are not enough")
	book.add("beaten")
	check(book.has("arm") and not book.has("strong_arm"),"1,000 are")
	book.add("beaten",9000)
	check(book.has("strong_arm"),"And 10,000 are another one")
	for i in 31:
		book.collect("kinds",i%30)
	check(book.so_far("kinds") == 30 and not book.has("kinds"),"The same kind twice is one kind")
	book.add("dodged",-4)
	check(book.counts.get("dodged",0) == 0,"Nothing goes backward")

func bosses() -> void:
	start()
	for i in 49:
		book.fell(2,0)
	check(not book.has("babuger") and book.has("boss") and not book.open_to(Heroes.ZVANKO) and book.open_to(Heroes.LUNA),"Babuger 49 times: Luna is here, Zvanko isn't")
	book.fell(2,0)
	check(book.has("babuger") and book.open_to(Heroes.ZVANKO) and Heroes.ZVANKO in book.fresh,"The fiftieth time he comes")
	for i in 25:
		book.fell(4+i%2,0)
	check(book.has("fair") and book.open_to(Heroes.YANA) and book.counts.big_top == 13,"Both bosses of the Night Fair count for Yana")
	for i in 50:
		book.fell(6+i%2,i%6)
	check(book.has("lower") and book.open_to(Heroes.ECHO),"And those of the Lower World for MC Echo")
	check(book.so_far("cast") == 3,"Whoever beats Baba Marta is written down: %d" % book.so_far("cast"))
	check(not book.has("everybody"),"One is still missing")
	book.add("secrets",30)
	check(book.open_to(Heroes.POPPY) and book.has("everybody"),"Thirty secret rooms, and everybody is here")

func paper() -> void:
	start()
	check(book.has("everybody") and book.counts.babuger == 50 and book.seen.cast.size() == 3 and book.fresh.size() == 5,"It is all still there the next time")
	for junk in ["","{","[]","{\"got\":5}","{\"got\":[\"nope\",3,\"boss\",\"boss\"],\"counts\":{\"beaten\":-4,\"dodged\":1.5,\"fed\":7,\"x\":\"y\"},\"seen\":{\"kinds\":[1,1,2,-3,\"a\"],\"cast\":4},\"fresh\":[9,1,1]}"]:
		var out := FileAccess.open(file,FileAccess.WRITE)
		out.store_string(junk)
		out.close()
		book.recall()
	check(book.got == ["boss"] and book.counts == {"fed":7} and book.seen == {"kinds":[1,2]} and book.fresh == [1],"Whatever makes no sense is left out: %s %s %s %s" % [book.got,book.counts,book.seen,book.fresh])
	DirAccess.remove_absolute(file)

func playing() -> void:
	start(23)
	game.on_lunge(false,0)
	game.on_lunge(true,0)
	check(book.counts.dodged == 1 and game.duel.hurt == 1 and h.tale.today == 1,"One dodged, one that hit")
	for i in 3:
		h.wound(9,i)
	check(book.counts.beaten == 3 and book.seen.kinds == [Health.JELLY,Health.MOTH],"Three monsters of two kinds: %s" % [book.seen])
	start(35)
	game.struck.clear()
	for i in 4:
		game.on_boop(false,i)
	check(book.counts.lined == 1,"Four with one throw")
	game.struck.clear()
	for i in 3:
		game.on_boop(false,i)
	game.on_boop(true,0)
	check(book.counts.lined == 1,"Three are not four")
	h.foes = [9,9,9,9]
	h.bag[Items.BUTTER] = 9
	game.bang(Vector3(0,0,.3))
	check(book.counts.movies == 1,"Four with one popcorn")
	start()
	h.bag = {Items.EGG:1}
	h.player = 1
	h.hit_player()
	check(book.counts.born == 1 and h.player == 3,"Up again")
	h.pocket = [3]
	for i in 40:
		h.sober_up()
		h.pocket = [3]
		game.swallow()
	check(book.counts.pills == 40 and book.counts.bad > 5 and book.counts.bad < 35 and not book.has("stamps"),"Forty pills, and some of them were the wrong ones: %d" % book.counts.bad)
	for pill in range(6,12):
		h.sober_up()
		h.pocket = [pill]
		game.swallow()
	check(book.has("stamps") and h.tale.stamps == 63,"All six stamps in one run")
	h.sober_up()
	h._arrive(4,false)
	h.claimed = 0
	game.reward()
	check(book.counts.crystals == 1,"The crystal")
	h._arrive(9,false)
	game.reward()
	check(book.counts.secrets == 1,"The secret room")
	var hollow: bool = game.rock.hollow
	game.rock.hollow = false
	game.strike_thing(0)
	game.rock.hollow = true
	game.strike_thing(0)
	game.rock.hollow = hollow
	check(book.counts.knocked == 1,"Only the solid rock counts")

func carrying() -> void:
	start()
	h.coins = 199
	game.update_tally()
	check(not book.has("rich"),"199 coins")
	h.coins = 200
	game.update_tally()
	check(book.has("rich"),"200 coins")
	h.own(Items.LENS,10)
	game.update_tally()
	check(book.has("same") and not book.has("bag"),"Ten of the same")
	for item in Items.TREASURES.slice(0,25):
		h.own(item)
	game.update_tally()
	check(book.has("bag"),"Twenty-five different ones")
	h.own(Items.LENS,100)
	game.update_tally()
	check(book.has("strong") and h.damage(false) >= 100,"A hundred damage")
	h.foes = [900]
	h.wound(499)
	check(not book.has("huge"),"499 in one hit")
	h.wound(500)
	check(book.has("huge"),"500 in one hit")

# A whole day without a scratch, in a hurry, with nothing in the bag.
func duels(day: int, hurt: int, clock: float, player: int, bag := {}) -> void:
	start()
	book.got = []
	book.counts = {}
	h.day = day
	h.bag = bag
	h.looks[Health.ECLIPSE] = 0
	h._rooms[7] = [3]
	h._arrive(Health.ECLIPSE,false)
	game.advance(5.)
	h.tale.today = hurt
	game.duel = {"hurt":hurt,"clock":clock}
	h.player = player
	h.wound(9)

func guests() -> void:
	duels(1,0,25.,3)
	check(book.has("clean") and book.counts.danced == 1 and not book.has("quick") and not book.has("poor") and book.counts.umbra == 1 and book.counts.get("nerves",0) == 0,"A day without a scratch")
	duels(2,1,12.,1)
	check(not book.has("clean") and book.counts.get("danced",0) == 0 and book.has("quick") and book.has("poor") and book.counts.nerves == 1,"Quick, with empty hands and the last heart")
	duels(2,1,30.,2,{Items.LENS:1})
	check(not book.has("poor") and not book.has("quick"),"A magnifying glass is a treasure")
	start()
	var line = game.lineup
	line.who = 0
	line.open()
	check(line.here(0) and not line.here(1) and line.toys[1].find_children("*","MeshInstance3D",true,false)[0].material_override == line.shadow,"Only Sunny is here, and Luna is a dark shape")
	line.pick(1)
	line.decide()
	check(line.start.disabled and line.leaving < 0. and line.visible,"You can look at her, but not start")
	line.pick(0)
	line.close()
	book.got = ["boss"]
	book.fresh = [1]
	line.open()
	check(line.here(1) and line.toys[1].find_children("*","MeshInstance3D",true,false)[0].material_override != line.shadow,"When she is here, you see her")
	line.pick(1)
	check(not line.start.disabled and book.fresh.is_empty(),"And then she isn't new any more")
	line.close()
	book.asleep = true
	book.got = []
	check(range(6).all(line.here),"In a run that doesn't count everybody is here")

func notes() -> void:
	start()
	var page = game.laurels
	page.set_process(false)
	page.waiting.clear()
	book.got = []
	book.counts = {}
	book.fell(2,0)
	check(page.waiting == ["+babuger","+boss"],"After Babuger you see how far you are: %s" % [page.waiting])
	for i in 60*7:
		page._process(DT)
	check(page.waiting.is_empty(),"One after the other, and they go away again")
	book.earn("rich")
	page._process(DT)
	check(page.waiting == ["rich"] and page.clock < 1.,"And something you have earned comes down")
	page.open()
	check(page.page.visible,"The page opens")
	page.close()
	check(not page.page.visible,"And closes")

# A seed that you typed is just for fun, and so is a run that began on a later day, even if you save it and go on without the day.
func for_fun() -> void:
	start()
	Health.rigged = {}
	current_scene = game
	h.start_over()
	game.on_chosen(0)
	check(not h.for_fun and not book.asleep,"A run like any other counts")
	book.got = []
	game.restart("SUNFLAKE")
	check(h.for_fun and h.seed_text == "SUNFLAKE" and not game.lineup.here(1),"You typed a seed, and that brings nobody to the shelf")
	game.lineup.close()
	game.on_chosen(0)
	check(book.asleep,"Nobody keeps count of what you do there")
	var slot = game.checkpoint
	slot.path = OS.get_temp_dir().path_join("fun-%d.json" % OS.get_process_id())
	check(slot.save(game),"Save it")
	var data: Dictionary = slot.read_slot(slot.path)
	h.start_over()
	game.on_chosen(0)
	check(not book.asleep,"The next one counts again")
	check(slot.resume(game) and h.for_fun and data.for_fun,"And the saved one still knows what it is")
	game.honours.asleep = h.for_fun
	game.choose()
	check(not book.asleep and not game.lineup.here(1),"After it, the shelf is what it was before")
	game.lineup.close()
	h.start_over()
	h.skip_to(8)
	check(h.for_fun and h.day == 8,"Neither does a run that begins on day 8")
	h.start_over()
	check(not h.for_fun,"A new one does")
	DirAccess.remove_absolute(slot.path)
	current_scene = null
	await process_frame
