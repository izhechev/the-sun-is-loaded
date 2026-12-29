extends "res://den.gd"
# The Spring: warm water in a grotto. It heals you, washes the pills out of you, and leaves you with a bigger heart.
var bowl: Node3D
var water: ShaderMaterial

func build() -> void:
	bring("dens/spring",{"Glow":{"power":1.15},"Stone":{"velvet":.5}})
	bowl = set_piece.find_child("Bowl",true,false)
	things["Floor"] = Decor.plane(self,Vector2(16.,28.),Vector3(0,.004,3.6),preload("res://den_floor.gdshader"),{"pattern":4})
	glows([[Vector3(0,2.2,-2.8),"7af4ff",3.4,7.],[Vector3(-3.4,2.4,1.2),"6affc0",2.2,6.],[Vector3(3.4,2.4,1.2),"8ad8ff",2.2,6.],[Vector3(0,1.7,2.6),"ffb0d8",2.3,3.6],
		[Vector3(-2.8,2.6,6.4),"5ad8ff",2.,6.],[Vector3(2.8,2.6,6.4),"a0ffb0",2.,6.]])
	flakes(70,.075,{"power":1.6,"tint":Vector3(.5,1.25,1.1),"wind":Vector3(.03,.10,.02),"stray":Vector3(.3,.1,.3),"facing":true,"bubble":true},Vector3(-4,.1,-4),Vector3(8,4.2,12))
	ceiling(Vector3(.5,1.1,1.0),Vector3(.03,.10,.12))

func near(x: float) -> float:
	return 2.05 if x > -.92 else SHUT

func enter() -> void:
	super.enter()
	if not h().rewarded() and game.treasure() == null:
		game.make_pickup(Items.CORE,Vector3(0,.9,1.95),Vector3(0,0,1.95),true)
	settle()

func taken(_kind: int) -> void:
	game.uncover()
	h().player = h().most()
	h().sober_up()
	made.emit("spring_drink")
	game.display_health()
	game.update_tally()

func words() -> String:
	return "" if h().rewarded() else "It smells of roses. Drink"
