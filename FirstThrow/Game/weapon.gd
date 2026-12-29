extends Node3D
# What you throw. Everybody you can play has a weapon of their own (heroes.gd), and this is what they all have in common:
# something flies, remembers whom it has touched and says so. What a touch costs is decided in health.gd.
signal booped(returning: bool, seat: int)
signal caught
signal made(cue: String)

const Shapes = preload("res://shapes.gd")
const Decor := preload("res://decor.gd")

# One thing in the air. Everybody can be touched once on each way.
class Flier:
	var out := {}
	var back := {}
	var inside := {}     # who it is in right now
	func forget() -> void:
		out.clear()
		back.clear()
		inside.clear()

var active := false        # something of it is in the air
var share := Vector2(1.,0.) # what a touch does: so much of your damage on the way out, and so much of your damage on the way back
var share_back := Vector2(0.,1.)   # and what it does on its way back
var once := []             # it hits only one of these seats on each way: the boss's head, his open mouth, and his other heads
var girth := 1.            # how big it is
var pace := 1.             # how fast time runs for it
var elapsed := 0.
var out_hit := false       # it has hit somebody on its way out
var back_hit := false      # and on its way back
var at := Vector3.ZERO     # where it was when it touched somebody
var trail := ImmediateMesh.new()
var ribbon := MeshInstance3D.new()

func ready_() -> bool:
	return not active

func launch(_hand: Vector3, _aim: Vector3, _yaw := 0.) -> void:
	pass

# Where everybody was, where they are now, and how big they are, by seat. A size of zero can't be hit.
func advance(_dt: float, _hand: Vector3, _from: Array, _to: Array, _sizes: Array) -> void:
	pass

# How long until it is back in your hand.
func left() -> float:
	return 0.

func draw_tail() -> void:
	pass

func set_powered(_powered: bool) -> void:
	pass

# Where you look while it is out there, and the moment you let go of the button. Only some of them care.
func steer(_aim: Vector3) -> void:
	pass

func let_go() -> void:
	pass

# Whatever goes on all the time, like the beat.
func idle(_dt: float, _fighting: bool) -> void:
	pass

# A second one of its kind does what the first does.
func follow(_first: Node3D) -> void:
	pass

# Back in your hand at once.
func stop() -> void:
	active = false
	hide()
	trail.clear_surfaces()

func set_trail(shader := preload("res://contrail.gdshader")) -> void:
	var paint := ShaderMaterial.new()
	paint.shader = shader
	ribbon.top_level = true
	ribbon.mesh = trail
	ribbon.material_override = paint
	ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ribbon.custom_aabb = AABB(Vector3(-9,-2,-9),Vector3(18,10,22))
	add_child(ribbon)

# One model out of the box with all the weapons, ready to fly.
static func thing(name: String, extra := {}) -> Node3D:
	var box: Node3D = preload("res://art/heroes/weapons.glb").instantiate()
	var part: Node3D = box.find_child(name,true,false)
	part.get_parent().remove_child(part)
	part.owner = null
	box.free()
	Decor.furnish(part,{},{"Glow":{"power":1.1},"Gilt":{"glow":.34},"Gloss":{"velvet":.35,"glow":.22},"Snow":{"glow":.20}}.merged(extra,true))
	for mesh: MeshInstance3D in part.find_children("*","MeshInstance3D",true,false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return part

# Has it touched somebody on its way from one place to the next? Swept in the space of a moving body with three radii.
func graze(one: Flier, start: Vector3, finish: Vector3, body_start: Vector3, body_end: Vector3, radii: Vector3, returning: bool, seat := 0) -> bool:
	var hits := one.back if returning else one.out
	if hits.has(seat) or seat in once and once.any(func(other: int) -> bool: return hits.has(other)):
		return false
	var a := (start-body_start)/radii
	var b := (finish-body_end)/radii
	var nearest := b
	if a.distance_squared_to(b) > .000000001:
		nearest = Geometry3D.get_closest_point_to_segment(Vector3.ZERO,a,b)
	var already: bool = one.inside.get(seat,false)
	one.inside[seat] = b.length_squared() <= 1.
	if nearest.length_squared() > 1. or already:
		return false
	hits[seat] = true
	at = start.lerp(finish,clampf((nearest-a).length()/maxf(.0001,(b-a).length()),0.,1.))
	touch(returning,seat)
	return true

func touch(returning: bool, seat: int) -> void:
	if returning:
		back_hit = true
	else:
		out_hit = true
	booped.emit(returning,seat)

# A fat line through some places that gets thinner toward its end.
func stripe(places: PackedVector3Array, wide: float, tip: Color, base: Color, fade := 1.) -> void:
	var camera := get_viewport().get_camera_3d()
	if places.size() < 2 or not camera:
		return
	trail.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in places.size():
		var u := i/float(places.size()-1)
		var slope := places[mini(i+1,places.size()-1)]-places[maxi(i-1,0)]
		var across := (camera.global_position-places[i]).cross(slope).normalized()
		var tone := tip.lerp(base,u).srgb_to_linear()
		tone.a = (1.-u*u)*fade
		for side in [-1,1]:
			trail.surface_set_color(tone)
			trail.surface_set_uv(Vector2(.5*side+.5,u))
			trail.surface_add_vertex(places[i]+across*side*wide*pow(1.-u,.55))
	trail.surface_end()
