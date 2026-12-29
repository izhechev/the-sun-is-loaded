extends "res://stage.gd"
# The stage of a puppet theatre: scenery cut out of boards, curtains, boxes and an audience with buttons for eyes.
# Its other side is a shadow play: a sheet of paper with a light behind it.
var moving := {}
var age := 0.

func looks() -> Array:
	var brown := cast(Vector3(1.05,.50,.20),.72)
	return [{},{
		"Sky": {"warm":Vector3(1.6,.70,.20),"cool":Vector3(.08,.04,.03)},
		"Floor": {"one":Vector3(.42,.10,.04),"two":Vector3(1.,.68,.32),"three":Vector3(.42,.17,.07),"four":Vector3(1.,.50,.10),"five":Vector3(.13,.035,.03),"groove":Vector3(.05,.012,.012)},
		"Gloss": {"dye":brown},"Cloth": {"dye":brown},"Wood": {"dye":cast(Vector3(.85,.38,.15),.8)},"Gilt": {"dye":cast(Vector3(1.15,.62,.22),.4)},
		"Glow": {"tint":Vector3(1.05,.80,.50),"power":1.15},
		"Key": {"light_color":Color("ffb060"),"light_energy":1.0},
		"Fill": {"light_color":Color("a86a4a"),"light_energy":.55},
		"Lamps": {"turn":cast(Vector3(1.2,.62,.22),.8),"power":.85},
	}]

func build() -> void:
	ceiling(Vector3(1.6,.86,.32),Vector3(.09,.03,.07))
	bring("fair/theatre",{"Glow":{"power":1.45,"flicker":.04},"Cloth":{"velvet":.7,"through":.1}})
	ground(2,{"one":Vector3(.80,.05,.14),"two":Vector3(1.,.80,.58),"three":Vector3(.70,.27,.13),"four":Vector3(1.,.52,.05),"five":Vector3(.24,.03,.20),"groove":Vector3(.10,.02,.06)},Vector2(13.4,16.6),Vector3(0,0,4.9))
	light("ffe8d0",1.30,Vector3(2.6,8.,9.),"ff9ac8",.60,Vector3(-3.,6.,-6.))
	glows([[Vector3(0,3.4,-4.4),"ffd8a0",2.6,6.5],[Vector3(-4.8,2.6,.8),"ffb070",2.,4.6],[Vector3(4.8,2.6,.8),"ffb070",2.,4.6],[Vector3(-4.8,2.6,6.8),"ffb070",2.,4.6],[Vector3(4.8,2.6,6.8),"ffb070",2.,4.6],[Vector3(0,4.4,6.5),"ffd8a0",2.4,6.5],[Vector3(0,1.6,13.8),"ff9a6a",1.8,5.]])
	for name in ["Sun","Moon","SeaA","SeaB","Clouds"]:
		moving[name] = set_piece.find_child(name,true,false)
		moving[name].set_meta("home",moving[name].position)

func at_home(name: String) -> Vector3:
	return moving[name].get_meta("home")

# Somebody behind the stage pulls the strings.
func _process(dt: float) -> void:
	if not visible or worn != 0:
		return
	age += dt
	moving.Sun.position = at_home("Sun")+Vector3(0,.10*sin(age*.8),0)
	moving.Sun.rotation.z = .10*sin(age*.5)
	moving.Moon.position = at_home("Moon")+Vector3(0,.09*sin(age*.7+2.),0)
	moving.Moon.rotation.z = .12*sin(age*.6+1.)
	moving.SeaA.position.x = .22*sin(age*.7)
	moving.SeaB.position = Vector3(-.26*sin(age*.6+.7),.05*sin(age*1.3),0)
	moving.Clouds.position.x = .30*sin(age*.17)
