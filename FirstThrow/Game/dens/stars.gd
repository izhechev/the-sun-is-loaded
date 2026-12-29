extends "res://den.gd"
# The Observatory: three things from the sky, and you may keep one.
var orrery: Node3D
var planets: Array[Node3D] = []
var scope: Node3D
var stands: Array[Node3D] = []

func build() -> void:
	bring("dens/stars",{"Glow":{"power":1.2,"flicker":.10},"Stone":{"velvet":.6}})
	orrery = set_piece.find_child("Orrery",true,false)
	scope = set_piece.find_child("Scope",true,false)
	for i in 4:
		planets.append(set_piece.find_child("Planet%d" % i,true,false))
	for i in 3:
		stands.append(set_piece.find_child("Stand%d" % i,true,false))
	things["Floor"] = Decor.plane(self,Vector2(16.,28.),Vector3(0,.004,3.6),preload("res://den_floor.gdshader"),{"pattern":2})
	glows([[Vector3(-.4,4.0,-1.0),"ffd27a",3.6,7.],[Vector3(-3.6,2.6,1.6),"7a8aff",2.4,6.5],[Vector3(3.6,2.6,2.6),"b07aff",2.4,6.5],[Vector3(.56,2.5,3.0),"fff0d0",2.2,4.2],
		[Vector3(0,3.0,7.4),"8ab8ff",2.,6.5]])
	flakes(60,.034,{"power":2.1,"tint":Vector3(1.2,.95,.5),"least":.4,"wind":Vector3(.03,-.06,.02),"stray":Vector3(.3,.1,.3),"facing":true},Vector3(-4,.1,-4),Vector3(8,5.,12))
	ceiling(Vector3(.8,.8,1.6),Vector3(.03,.04,.14))

func animate(dt: float) -> void:
	super.animate(dt)
	orrery.position.y = 4.25+.05*sin(age*.8)
	for i in planets.size():
		planets[i].rotation = Vector3([.3,-.2,.15,-.1][i],age*[.52,.36,.24,.17][i]+i*1.9,.12*sin(i*2.))
	scope.rotation.y = .06*sin(age*.21)

func near(x: float) -> float:
	return 1.72 if x > -.92 else SHUT

func pick_three() -> Array:
	return Seed.shuffle(dice(),Items.TREASURES.filter(func(item: int) -> bool: return item not in h().gifts)).slice(0,3)

func enter() -> void:
	super.enter()
	if not h().rewarded() and game.treasure() == null:
		offer(pick_three())
	settle()

func taken(_kind: int) -> void:
	game.uncover()
	made.emit("stars_go")
	clear_stands()

func words() -> String:
	return "" if h().rewarded() else "Take one of the three"
