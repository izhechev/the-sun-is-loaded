extends "res://weapon.gd"
# Poppy's box of popcorn. One shot is a handful, and it spreads: from close up all of it hits, from far away only some.
# What hits nobody bounces off the floor once.
const CORNS := 8
const SPEED := 11.5
const LIFE := .92
const COOL := .92
const THICK := .11
const FALL := 2.6
class Corn extends Flier:
	var at := Vector3.ZERO
	var way := Vector3.ZERO
	var age := 0.
	var flying := false
	var bounced := false
	var lost := 0.          # seconds since it burst on somebody
	var spin := Vector3.ZERO
var corns: Array[Corn] = []
var cool := 0.
var crowd := MultiMeshInstance3D.new()
var flash := OmniLight3D.new()

func _ready() -> void:
	share = Vector2(.10,.10)
	share_back = share
	var one := thing("Popcorn")
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	var part: MeshInstance3D = one.find_children("*","MeshInstance3D",true,false)[0]
	many.mesh = part.mesh
	many.instance_count = CORNS
	crowd.multimesh = many
	crowd.material_override = part.material_override
	crowd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crowd.custom_aabb = AABB(Vector3(-9,-2,-9),Vector3(18,10,22))
	crowd.top_level = true
	one.free()
	add_child(crowd)
	flash.light_color = Color("ffd890")
	flash.omni_range = 2.6
	flash.light_energy = 0.
	add_child(flash)
	set_trail()
	for i in CORNS:
		corns.append(Corn.new())
	hide()

func ready_() -> bool:
	return cool <= 0.

func launch(hand: Vector3, aim: Vector3, yaw := 0.) -> void:
	if cool > 0.:
		return
	cool = COOL
	elapsed = 0.
	active = true
	out_hit = false
	back_hit = false
	position = hand
	show()
	var way := (aim-hand).normalized()
	var side := way.cross(Vector3.UP).normalized()
	var up := side.cross(way)
	for i in CORNS:
		var corn := corns[i]
		var a := i*2.39996+randf()*.5
		var wide := .015+.150*sqrt(i/float(CORNS-1))
		corn.forget()
		corn.at = hand
		corn.way = (way+side*cos(a)*wide+up*sin(a)*wide).normalized()*SPEED*randf_range(.93,1.07)
		corn.age = 0.
		corn.lost = 0.
		corn.flying = true
		corn.bounced = false
		corn.spin = Vector3(randf()*6.,randf()*6.,randf()*6.)

func idle(dt: float, _fighting: bool) -> void:
	cool = maxf(0.,cool-dt*pace)

func left() -> float:
	return maxf(0.,(LIFE-elapsed)/pace) if active else 0.

func advance(dt: float, _hand: Vector3, from: Array, to: Array, sizes: Array) -> void:
	if not active:
		return
	elapsed += dt*pace
	flash.light_energy = 5.*maxf(0.,1.-elapsed/.12)
	var airborne := false
	for i in CORNS:
		var corn := corns[i]
		var size := 0.
		if corn.flying:
			var start := corn.at
			corn.age += dt*pace
			corn.way.y -= FALL*dt*pace*(1. if not corn.bounced else 3.)
			corn.at += corn.way*dt*pace
			if corn.at.y < .10:
				corn.at.y = .10
				if not corn.bounced:
					corn.bounced = true
					corn.inside.clear()
					corn.way = Vector3(corn.way.x*.55,absf(corn.way.y)*.5+1.6,corn.way.z*.55)
				else:
					corn.way *= Vector3(.6,-.35,.6)
			for seat in sizes.size():
				if sizes[seat] != Vector3.ZERO and graze(corn,start,corn.at,from[seat],to[seat],sizes[seat]+Vector3.ONE*THICK*girth,corn.bounced,seat):
					corn.flying = false
					corn.lost = .001
					break
			if corn.age >= LIFE:
				corn.flying = false
			airborne = airborne or corn.flying
			size = (1.+.4*smoothstep(0.,.1,corn.age))*smoothstep(LIFE,LIFE-.14,corn.age)
		elif corn.lost > 0.:
			# It bursts into a bigger one and is gone.
			corn.lost += dt
			size = 1.4+7.*corn.lost if corn.lost < .10 else 0.
			airborne = airborne or corn.lost < .10
			if corn.lost >= .10:
				corn.lost = 0.
		corn.spin += Vector3(9.,7.,5.)*dt
		crowd.multimesh.set_instance_transform(i,Transform3D(Basis.from_euler(corn.spin).scaled(Vector3.ONE*maxf(.0001,size*.95*girth)),corn.at))
	if not airborne:
		active = false
		hide()

func stop() -> void:
	super()
	cool = 0.
	for corn in corns:
		corn.flying = false
		corn.lost = 0.

func draw_tail() -> void:
	trail.clear_surfaces()
	for corn in corns:
		if corn.flying and not corn.bounced:
			stripe(PackedVector3Array([corn.at,corn.at-corn.way*.02,corn.at-corn.way*minf(.05,corn.age)]),.045*girth,Color("fff6d8"),Color("ffc23c"),.75)
