extends "res://den.gd"
# Lucky Seven: one machine, and it has teeth. Three pulls are on the house, every other one costs a coin, and after ten it is worn out.
# What it gives comes from the seed, so leaving and coming back doesn't change your luck.
const FREE := 3
const PULLS := 10
const FACES := ["sun","coin","heart","pill","corn","shield","star","skull"]   # around each reel, in another order on each (Sculpt/dens.py)
const STEP := [1,3,5]
const STOPS := [1.05,1.55,2.10]   # when each reel stands still
const DONE := 2.35
# What comes up, and how often out of a hundred.
const LUCK := [["miss",23],["pair",19],["coin",7],["heart",12],["pill",14],["corn",9],["shield",7],["star",4],["skull",5]]
const TRAY := Vector3(.50,.42,1.25)
var machine: Node3D
var lever: Node3D
var reels: Array[Node3D] = []
var from := [0.,0.,0.]
var to := [0.,0.,0.]
var show_ := []            # what the three reels will show
var result := ""
var clock := 9.
var paid := true

func build() -> void:
	bring("dens/slots",{"Glow":{"power":1.3,"flicker":.05},"Shade":{"glow":.5},"Cloth":{"velvet":.6}})
	machine = set_piece.find_child("Machine",true,false)
	lever = set_piece.find_child("Lever",true,false)
	for i in 3:
		reels.append(set_piece.find_child("Reel%d" % i,true,false))
	things["Floor"] = Decor.plane(self,Vector2(16.,28.),Vector3(0,.004,3.6),preload("res://den_floor.gdshader"),{"pattern":1})
	glows([[Vector3(.62,2.6,2.2),"ffe0b0",2.8,4.2],[Vector3(0,4.2,-3.6),"ffb03a",3.2,6.],[Vector3(-4.4,2.2,-1.),"ff9a4a",2.2,4.6],[Vector3(4.4,2.2,-1.),"ff9a4a",2.2,4.6],
		[Vector3(-4.2,2.2,6.2),"ff9a4a",2.,5.],[Vector3(4.2,2.2,6.8),"ff9a4a",2.,5.],[Vector3(0,3.4,4.4),"ffc8a8",1.6,6.]])
	ceiling(Vector3(1.6,.80,.40),Vector3(.10,.03,.05))

func enter() -> void:
	super.enter()
	if not paid:
		pay()
	clock = 9.
	for i in 3:
		to[i] = angle(i,FACES.find("sun" if h().pulls < PULLS else "skull"))
		from[i] = to[i]

# How far a reel has to turn until this face looks at you.
func angle(reel: int, face: int) -> float:
	for k in 8:
		if (k*STEP[reel]+reel)%8 == face:
			return TAU*k/8.
	return 0.

func near(x: float) -> float:
	return 2.15 if x > -.92 else SHUT

# Your arm is not that long.
func close() -> bool:
	return game.camera.position.z < 5.1 and game.camera.position.x > -1.1

func cost() -> int:
	return 0 if h().pulls < FREE else 1

func words() -> String:
	if clock < DONE:
		return ""
	if h().pulls >= PULLS:
		return "Worn out"
	if not close():
		return "Walk to the machine"
	var free: int = FREE-h().pulls
	return "%s   Pull   ·   %s" % [game.button(KEY_E),("%d free" % free if free > 1 else "The last free one") if free > 0 else "One coin"]

func use() -> bool:
	if clock < DONE or h().pulls >= PULLS or h().coins < cost() or not close():
		return false
	h().coins -= cost()
	h().tale.spent += cost()
	var luck := dice(1+h().pulls)
	h().pulls += 1
	game.uncover()
	draw(luck)
	for i in 3:
		from[i] = fposmod(reels[i].rotation.x,TAU)
		to[i] = angle(i,FACES.find(show_[i]))+TAU*(3+2*i)
	clock = 0.
	paid = false
	made.emit("slot_pull")
	return true

func draw(luck: RandomNumberGenerator) -> void:
	var at := luck.randi_range(0,99)
	for entry in LUCK:
		at -= entry[1]
		if at < 0:
			result = entry[0]
			break
	match result:
		"miss":
			show_ = Seed.shuffle(luck,FACES).slice(0,3)
		"pair":
			show_ = Seed.shuffle(luck,["coin","coin",Seed.pick(luck,["skull","corn","heart","sun"])])
		_:
			show_ = [result,result,result]

func animate(dt: float) -> void:
	super.animate(dt)
	var before := clock
	clock += dt
	lever.rotation.x = 1.75*smoothstep(0.,.16,clock)*smoothstep(.80,.34,clock)
	for i in 3:
		var t := clampf(clock/STOPS[i],0.,1.)
		# It runs, brakes late, and clicks a little too far before it settles.
		var way := 1.-pow(1.-t,2.2)
		reels[i].rotation.x = lerpf(from[i],to[i],way)+.10*sin(minf(1.,maxf(0.,clock-STOPS[i])*7.)*PI)*float(clock >= STOPS[i])
		if before < STOPS[i] and clock >= STOPS[i]:
			made.emit("slot_stop")
	if clock < STOPS[2] and floorf(before*14.) != floorf(clock*14.):
		made.emit("slot_tick")
	if not paid and clock >= DONE:
		pay()
	# It hums, and it laughs when it wins.
	var glad := exp(-maxf(0.,clock-DONE)*2.6)*float(clock >= DONE and clock < DONE+2.)
	machine.scale = Vector3(1.+.03*glad*sin(clock*17.),1.+.004*sin(age*2.1)-.03*glad*sin(clock*17.),1.)
	things["Glow"].set_shader_parameter("power",1.3+1.2*glad*absf(sin(clock*13.)))

func pay() -> void:
	paid = true
	match result:
		"miss":
			made.emit("slot_miss")
			say("Nothing")
		"pair":
			win(Items.COIN,2)
		"coin":
			win(Items.COIN,8)
		"heart":
			win(Items.HEART,1)
		"pill":
			win(Items.PILL,1)
		"corn":
			win(Items.KERNEL,1)
		"shield":
			win(Items.SHIELD,1)
		"star":
			win(h().gifts[5],1)
		"skull":
			# It bites, but it never takes your last heart.
			made.emit("slot_bite")
			game.hurt_by("It bites!")
	if h().pulls >= PULLS:
		made.emit("slot_broke")
	game.update_tally()

func say(words: String) -> void:
	game.feedback = words
	game.feedback_left = 1.3

func win(kind: int, many: int) -> void:
	made.emit("slot_win")
	say("%d coins!" % many if kind == Items.COIN else "It pays!")
	for i in many:
		var a := i*2.4
		var at := Vector3(-.15+(.62*sin(a) if many > 1 else 0.),0.,3.55+(.30+.34*cos(a) if many > 1 else .15))
		toss(kind,TRAY,at,dice(60+h().pulls).randi_range(0,game.Pills.ALL.size()-1))
