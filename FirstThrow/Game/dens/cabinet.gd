extends "res://dens/stars.gd"
# The Mirror Cabinet: three things you already have stand behind the glass once more, and one of them you can take out.

func build() -> void:
	bring("dens/cabinet",{"Glow":{"power":1.1,"flicker":.06},"Crystal":{"glow":.16,"velvet":.5,"gleam":1.}})
	things["Floor"] = Decor.plane(self,Vector2(16.,28.),Vector3(0,.004,3.6),preload("res://den_floor.gdshader"),{"pattern":5})
	glows([[Vector3(0,3.6,-2.6),"d8c8ff",3.,6.5],[Vector3(-3.8,2.8,1.4),"ffb0d8",2.2,6.],[Vector3(3.8,2.8,1.8),"a0d8ff",2.2,6.],[Vector3(.56,2.5,3.1),"fff4e0",2.3,4.2],
		[Vector3(-2.4,3.0,6.4),"c8a0ff",1.9,6.],[Vector3(2.4,3.0,6.8),"ffd8a0",1.9,6.]])
	ceiling(Vector3(1.0,.8,1.5),Vector3(.06,.05,.16))

func animate(dt: float) -> void:
	age += dt

# What you carry, and if that is less than three things, something you could carry.
func pick_three() -> Array:
	var luck := dice()
	var own: Array = Seed.shuffle(luck,Items.TREASURES.filter(func(item: int) -> bool: return h().count(item) > 0))
	return (own+Seed.shuffle(luck,Items.TREASURES.filter(func(item: int) -> bool: return h().count(item) == 0))).slice(0,3)

func taken(_kind: int) -> void:
	game.uncover()
	made.emit("mirror_take")
	clear_stands()

func words() -> String:
	return "" if h().rewarded() else "The mirrors know what you carry. Take one more"
