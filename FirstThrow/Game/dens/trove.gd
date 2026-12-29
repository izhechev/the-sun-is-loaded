extends "res://den.gd"
# The Hoard: a cave full of coins, and a dragon sleeps on them. Take what you want, but when it opens an eye, stand still.
const COINS := 16
const WAKES := .75         # so long the lid needs, and that is your warning
const STARES := 1.5
const FIRE := .42
enum { SLEEP, WAKE, STARE, BLAZE }
var dragon: Node3D
var tail: Node3D
var lids: Array[Node3D] = []
var eyes: Array[Node3D] = []
var flames: Array[MeshInstance3D] = []
var phase := SLEEP
var clock := 0.
var nap := 3.
var moved := 0.
var last := Vector3.ZERO

func build() -> void:
	bring("dens/trove",{"Glow":{"power":1.35,"flicker":.08},"Gilt":{"glow":.10},"Crystal":{"glow":.5}})
	dragon = set_piece.find_child("Dragon",true,false)
	tail = set_piece.find_child("Tail",true,false)
	for side in ["L","R"]:
		eyes.append(set_piece.find_child("Eye"+side,true,false))
		lids.append(set_piece.find_child("Eye%sLid" % side,true,false))
	things["Floor"] = Decor.plane(self,Vector2(16.,28.),Vector3(0,.004,3.6),preload("res://den_floor.gdshader"),{"pattern":3})
	glows([[Vector3(-3.3,1.2,2.3),"ffb04a",2.6,4.6],[Vector3(3.5,1.2,3.9),"ffb04a",2.6,4.6],[Vector3(-3.5,1.2,6.7),"ffb04a",2.4,4.6],[Vector3(.6,3.0,.8),"ffe0a0",2.8,5.4],
		[Vector3(-4.2,1.6,-1.),"c04aff",2.4,4.6],[Vector3(4.4,1.6,1.0),"c04aff",2.,4.2],[Vector3(0,3.,5.4),"ffc890",1.5,6.]])
	flakes(50,.040,{"wind":Vector3(.03,.05,.02),"stray":Vector3(.4,.25,.4),"power":2.0,"tint":Vector3(1.3,.95,.40),"least":.4,"facing":true},Vector3(-5,.1,-4),Vector3(10,4.4,13))
	ceiling(Vector3(1.7,1.0,.45),Vector3(.09,.05,.10))
	for i in 14:
		var fire := Decor.flame(self,Vector3.ZERO,Vector2(.8,1.1))
		fire.hide()
		flames.append(fire)

# Where the coins lie: loosely all over the floor, and more of them close to the dragon.
static func spots() -> Array:
	var all := []
	for i in COINS:
		var a := i*2.399963
		var z := 2.45+5.6*pow((i+.5)/COINS,1.25)
		all.append(Vector3(clampf(1.35*sin(a*1.7+.6),-1.42,1.42),0.,z))
	return all

func enter() -> void:
	super.enter()
	go(SLEEP)
	nap = 3.2
	for fire in flames:
		fire.hide()
	if game.uncover():
		for at: Vector3 in spots():
			toss(Items.COIN,at+Vector3(0,.4,0),at)

func go(to: int) -> void:
	phase = to
	clock = 0.
	moved = 0.

func left() -> int:
	return game.loot.filter(func(pick: Node3D) -> bool: return pick.trip == Health.SECRET and pick.kind == Items.COIN).size()

func animate(dt: float) -> void:
	super.animate(dt)
	clock += dt
	var here: Vector3 = game.camera.position
	var step := Vector2(here.x-last.x,here.z-last.z).length()
	last = here
	var open := 0.
	match phase:
		SLEEP:
			# Each coin you take makes its sleep lighter.
			if clock >= nap and h().player > 0 and left() > 0:
				go(WAKE)
				made.emit("dragon_wake")
		WAKE:
			open = smoothstep(0.,WAKES,clock)
			if clock >= WAKES:
				go(STARE)
		STARE:
			open = 1.
			moved += step
			if moved > .10:
				go(BLAZE)
				made.emit("dragon_fire")
			elif clock >= STARES:
				made.emit("dragon_snore")
				go(SLEEP)
				nap = lerpf(1.7,3.1,left()/float(COINS))+dice(int(age*10.)%30).randf_range(-.4,.6)
		BLAZE:
			open = 1.
			if clock >= FIRE and moved < 90.:
				moved = 99.
				game.hurt_by("That was hot")
			if clock >= 1.5:
				made.emit("dragon_snore")
				go(SLEEP)
				nap = 3.4
	for lid in lids:
		lid.rotation.x = -1.75*open
		lid.scale = Vector3.ONE*lerpf(1.,.97,open)
	for eye in eyes:
		# It looks at you.
		var to := eye.get_parent().to_local(here)-eye.position as Vector3
		eye.rotation = Vector3(clampf(-atan2(to.y,Vector2(to.x,to.z).length()),-.4,.3),clampf(atan2(to.x,to.z),-.5,.5),0.)*open
	var breath := sin(age*1.15)
	dragon.scale = Vector3(1.+.010*breath,1.+.018*breath,1.+.006*breath)
	dragon.position.y = .10+.02*breath+.10*open
	dragon.rotation.x = -.10*open+.012*breath
	tail.rotation.y = .10*sin(age*.6)
	things["Glow"].set_shader_parameter("power",1.35+.5*open)
	for i in flames.size():
		var t := (clock-.028*i)/FIRE
		flames[i].visible = phase == BLAZE and t > 0. and t < 1.35
		if flames[i].visible:
			var mouth := dragon.to_global(Vector3(0,.45,1.7))
			flames[i].global_position = mouth.lerp(here-Vector3(0,.75,1.25),minf(1.,t))+Vector3(.42*sin(i*2.4),.26*cos(i*3.3),0.)*t
			flames[i].scale = Vector3(.8,1.05,1.)*lerpf(.30,.78,minf(1.,t))*smoothstep(1.35,1.,t)

func words() -> String:
	if phase in [WAKE,STARE]:
		return "!Stand still"
	if phase == BLAZE:
		return ""
	return "Take what you want, and stand still when it looks" if left() > 0 else ""
