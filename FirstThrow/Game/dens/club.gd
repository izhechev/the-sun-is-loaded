extends "res://den.gd"
# After Hours: a club in a cellar, and the party never ended. Somebody has left a tray with pills on the dance floor.
const Pills := preload("res://pills.gd")
const BEAT := 60./128.
const BARS := 3.75         # how long the music is until it starts again
const LANDS := [Vector3(-1.36,0.,2.55),Vector3(1.32,0.,2.55),Vector3(-.86,0.,3.30),Vector3(.90,0.,3.30),Vector3(.02,0.,3.62),Vector3(-1.52,0.,3.42),Vector3(1.55,0.,3.42)]
var ball: Node3D
var tray: Node3D
var beams: Array[MeshInstance3D] = []
var beat := 0.
var bars := 0.

func build() -> void:
	bring("dens/club",{"Glow":{"power":1.25},"Gloss":{"gleam":.6},"Stone":{"velvet":.6}})
	ball = set_piece.find_child("Ball",true,false)
	tray = set_piece.find_child("Tray",true,false)
	things["Floor"] = Decor.plane(self,Vector2(11.,16.),Vector3(0,.004,2.7),preload("res://den_floor.gdshader"),{"pattern":0})
	glows([[Vector3(-3.6,3.6,-2.2),"ff3aa8",3.,6.],[Vector3(3.6,3.6,-2.2),"3ab8ff",3.,6.],[Vector3(0,3.7,-3.2),"ffa04a",2.2,5.],
		[Vector3(-4.2,3.0,4.0),"8a4aff",2.4,6.],[Vector3(3.6,2.2,4.4),"ffb45a",1.8,4.5],[Vector3(0,3.2,7.6),"ff5ab0",1.8,6.],[Vector3(0,3.0,2.6),"fff0ff",1.7,4.6]])
	for i in 4:
		var tint: Color = [Color("ff4ab0"),Color("4ac8ff"),Color("ffd04a"),Color("9a5aff")][i]
		beams.append(Decor.beam(self,Vector3(0,4.3,1.9),Vector3(-3.+2.*i,0.,1.+1.4*(i%2)),.05,.62,Vector3(tint.r,tint.g,tint.b),.10))
	ceiling(Vector3(1.1,.40,1.2),Vector3(.05,.03,.14))

func enter() -> void:
	super.enter()
	bars = 0.

func leave() -> void:
	if visible:
		game.foley.hush(["rave"])
	hide()

func animate(dt: float) -> void:
	super.animate(dt)
	beat += dt/BEAT
	bars -= dt
	if bars <= 0.:
		bars += BARS
		beat = roundf(beat)
		made.emit("rave")
	var hit := pow(1.-fposmod(beat,1.),2.2)
	things["Floor"].set_shader_parameter("beat",beat)
	things["Floor"].set_shader_parameter("flash",hit)
	lamps.power = .72+.55*hit
	ball.rotation.y += dt*.55
	tray.scale = Vector3(1.+.012*hit,1.-.020*hit,1.+.012*hit)
	for i in beams.size():
		var a := beat*.26+i*1.7
		var foot := Vector3(sin(a)*3.2,0.,2.2+cos(a*.83)*2.6)
		var axis := (Vector3(0,4.3,1.9)-foot).normalized()
		beams[i].transform = Transform3D(Basis(Quaternion(Vector3.UP,axis)),(Vector3(0,4.3,1.9)+foot)*.5)

func near(x: float) -> float:
	return 2.45 if x > -.92 else SHUT

# Three of them are MDMA. It is that kind of a club.
func reach() -> void:
	if not game.uncover():
		return
	made.emit("popcorn")
	var luck := dice()
	var pills: Array = Seed.shuffle(luck,range(Pills.MDMA,Pills.ALL.size())).slice(0,3)+Seed.shuffle(luck,range(Pills.MDMA)).slice(0,2)
	for i in pills.size():
		toss(Items.PILL,Vector3(0,1.1,2.3),LANDS[i],pills[i])
	for i in 2:
		toss(Items.COIN,Vector3(0,1.1,2.3),LANDS[5+i])

func words() -> String:
	return "" if h().rewarded() else "Somebody forgot a tray"
