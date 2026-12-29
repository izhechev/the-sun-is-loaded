extends "res://weapon.gd"
# Luna's moon. It flies one wide round: out on the right, across everybody who stands in front of you, and home on the left.
const ROUND := 1.60
const FIRST := Vector2(.85,.85)     # whoever it meets first gets the most of it
const OTHERS := Vector2(.46,.46)
const WIDE := 2.45
const THICK := .40
const DRAWN := 1.6     # an open mouth this close to where you aimed draws it in
var flier := Flier.new()
var moon: Node3D
var glow := MeshInstance3D.new()
var light := OmniLight3D.new()
var grip := Vector3.ZERO
var release := Vector3.ZERO
var center := Vector3.ZERO
var side := Vector3.RIGHT

func _ready() -> void:
	moon = thing("Crescent",{"Glow":{"power":1.25}})
	add_child(moon)
	var card := QuadMesh.new()
	card.size = Vector2.ONE*1.5
	glow.mesh = card
	var haze := ShaderMaterial.new()
	haze.shader = preload("res://corona.gdshader")
	haze.set_shader_parameter("homebound",1.)
	glow.material_override = haze
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glow)
	light.light_color = Color("a8c8ff")
	light.light_energy = 2.
	light.omni_range = 2.2
	add_child(light)
	set_trail()
	hide()

func launch(hand: Vector3, aim: Vector3, yaw := 0.) -> void:
	if active:
		return
	grip = hand
	release = hand
	center = aim
	side = Vector3.RIGHT.rotated(Vector3.UP,yaw)
	elapsed = 0.
	active = true
	out_hit = false
	back_hit = false
	flier.forget()
	share = FIRST
	share_back = FIRST
	position = hand
	scale = Vector3.ONE*.28
	show()

func path_at(t: float) -> Vector3:
	var u := clampf(t/ROUND,0.,1.)
	var far := pow(sin(PI*u),.60)
	var from := release.lerp(grip,smoothstep(.5,1.,u))
	var p := from.lerp(center,far)+side*WIDE*sin(TAU*u)*smoothstep(0.,.14,u)*smoothstep(1.,.86,u)
	p.y = maxf(.26,p.y+.10*sin(TAU*u))
	return p

func left() -> float:
	return (ROUND-elapsed)/pace if active else 0.

func advance(dt: float, hand: Vector3, from: Array, to: Array, sizes: Array) -> void:
	if not active:
		return
	grip = hand
	var start := position
	elapsed = minf(elapsed+dt*pace,ROUND)
	position = path_at(elapsed)
	moon.rotation = Vector3(1.15+.12*sin(elapsed*6.),0.,-elapsed*15.)
	scale = Vector3.ONE*lerpf(.28,1.25*girth,smoothstep(.0,.16,minf(elapsed,ROUND-elapsed)))
	# It comes from the side. When a boss opens his mouth, it doesn't stop at his ear, and it follows the mouth when he moves his head.
	var gaping: bool = 1 in once and sizes[1] != Vector3.ZERO and elapsed < ROUND*.55
	if gaping and center.distance_to(to[1]) < DRAWN:
		center = center.lerp(to[1],1.-exp(-8.*dt))
	for seat in sizes.size():
		if sizes[seat] != Vector3.ZERO and not (gaping and seat != 1 and seat in once):
			if graze(flier,start,position,from[seat],to[seat],sizes[seat]+Vector3.ONE*THICK*girth,elapsed >= ROUND*.5,seat):
				share = OTHERS
				share_back = OTHERS
	if elapsed >= ROUND:
		active = false
		hide()
		caught.emit()

func draw_tail() -> void:
	trail.clear_surfaces()
	for line in [0,1,-1]:
		var places := PackedVector3Array()
		for i in 27:
			var t := elapsed-minf(elapsed,.42)*i/26.
			places.append(path_at(t)+Vector3.UP*line*.10*sin(9.*t+line)*(1.-i/26.))
		stripe(places,(.13 if line == 0 else .03)*girth,Color("f4f8ff"),Color("6f8cff") if line == 0 else Color("ffe9a0"),smoothstep(0.,.1,ROUND-elapsed)*(.9 if line == 0 else .7))
