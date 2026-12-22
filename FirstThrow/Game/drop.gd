extends Node3D
const Shapes = preload("res://shapes.gd")
const HEART := preload("res://art/heart.svg")
var trip := 1
var kind := 0
var origin: Vector3
var landing: Vector3
var age := 0.
var item := Node3D.new()

func setup(level: int, type: int, at: Vector3, to: Vector3, pill_name: String) -> void:
	trip = level
	kind = type
	origin = at
	landing = to
	position = at
	add_child(item)
	if kind >= 2:
		var tint: String = ["ff921f","36deef","fb4b9e"][kind-2]
		if kind == 4:
			item.rotation.z = .66
			for i in [-1,1]:
				var cap := CapsuleMesh.new()
				cap.radius = .112
				cap.height = .34
				var half := Shapes.model(item,cap,Vector3(0,i*.083,0),tint if i==1 else "fff4c2")
				half.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		else:
			var core := Shapes.ball(item,Vector3.ZERO,.245,tint)
			core.scale.z = .46
			core.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			var star := Shapes.make_glints(item,1)[0]
			star.position.z = .129
			star.scale = Vector3.ONE*.2
		var text := Label3D.new()
		text.text = ["Twinflare","Shield",pill_name][kind-2]
		text.font_size = 48
		text.pixel_size = .0028
		text.outline_size = 14
		text.position.y = .43
		text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		item.add_child(text)
	elif kind == 1:
		var heart := Sprite3D.new()
		heart.texture = HEART
		heart.pixel_size = .0056
		heart.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		item.add_child(heart)
	else:
		for i in 3:
			var disc := CylinderMesh.new()
			disc.radial_segments = 32
			disc.bottom_radius = [.183,.156,.129][i]
			disc.top_radius = disc.bottom_radius
			disc.height = .055+i*.009
			var part := Shapes.model(item,disc,Vector3.ZERO,["ffdf70","bc580e","ffad17"][i])
			part.rotation.x = PI*.5
			part.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var mark := Shapes.make_glints(item,1)[0]
		mark.position.z = .041
		mark.scale = Vector3.ONE*.111
	var ring := TorusMesh.new()
	ring.inner_radius = .188
	ring.outer_radius = .212
	var glow := Shapes.model(self,ring,Vector3(0,.035,0),"ff7d69" if kind == 1 else "ffda63")
	glow.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func advance(dt: float, viewer: Vector3, walked: bool) -> bool:
	age += dt
	var t := smoothstep(.47,1.04,age)
	position = origin.lerp(landing,t)
	item.position.y = sin(t*PI)*.74 + t*(1.17+.055*sin(4.*age))
	item.rotation.y = .77*sin(age*4.)
	var delta := Vector2(viewer.x-landing.x,viewer.z-landing.z)
	var near := delta.length()
	var size := .85*smoothstep(.43,.64,age)*clampf(near*.64,.22,1.)
	scale = Vector3.ONE*maxf(.001,size)
	return walked and t >= 1. and near < (1.18 if trip >= 3 else 1.02)
