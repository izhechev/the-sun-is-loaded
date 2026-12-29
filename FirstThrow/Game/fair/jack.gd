extends "res://guest.gd"
# Jack-in-the-box. He goes into his box, the music plays and the crank turns. Nobody knows for how long. When it stops, his fist comes:
# keep out of the lane, and be quick when it is suddenly quiet.
const HUSH := .50        # so long it is quiet before the box opens
const PUNCH := .11
const HALF := .50
const LINKS := 9
var lane := Lane.new()
var coil: MultiMesh
var glove: Node3D
var spot := 0.
var deep := 5.75
var turned := 0.
var still := false
var inside := 0.
var lid := 0.

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(84+copy*20)
	cues = ["jack_tune"]
	bulk = 1.0
	seat = .55
	girth = Vector3(.54,.86,.50)
	rise = .42
	tall = 2.0
	cooling = 1.7
	pause = 1.0

func _ready() -> void:
	build("fair/jack","jack",["Box","Lid","Crank","Head","Jaw"],[["EyeL",.110,"ffd23a","c8a0ff","4a1a7a"],["EyeR",.110,"ffd23a","c8a0ff","4a1a7a"]],{"rim_tone":Vector3(.80,.90,1.)})
	coil = string("Coil",LINKS*2)
	glove = model.find_child("Glove",true,false)
	glove.reparent(self,false)
	glove.hide()
	add_child(lane)

func title() -> String:
	return "Jack-in-the-box"

func clear() -> void:
	lane.hide()
	still = false

func settle() -> void:
	inside = 0.
	lid = 1.
	glove.hide()

func leave() -> void:
	super()
	glove.hide()
	for i in coil.instance_count:
		coil.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))

func begin(_viewer: Vector3) -> void:
	# The tune is sometimes long and sometimes short.
	wind = nerves.rng.randf_range(1.7,3.1)
	still = false
	made.emit("jack_tune")

# Nobody can see how long it will take.
func warning() -> float:
	return (1. if still else .35) if act == Act.WARN else -1.

func warn(dt: float, viewer: Vector3, _height: float) -> void:
	if clock < wind-HUSH:
		spot = lerpf(spot,ahead(viewer,HUSH+PUNCH-.08),1.-exp(-dt*9.))
	elif not still:
		still = true
		hushed.emit()
		made.emit("jack_stop")
	deep = viewer.z
	lane.aim_at(Vector3(home.x,0.,home.z+.6),Vector3(spot,0.,deep),HALF-.02)
	lane.timing(clampf((clock-wind+HUSH)/HUSH,0.,1.)*.75+(.25 if still else .12))

func strike_at(_viewer: Vector3) -> void:
	made.emit("jack_pop")
	still = false

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	if clock >= PUNCH and lane.visible:
		lane.hide()
		if absf(viewer.x-across(viewer.z)) < HALF and height < 1.25 and not hit(true):
			return
	if clock >= .42:
		finish()

func reach_z() -> float:
	return prey.z+.35

# Where the lane is at this depth. From a seat at the side it runs across the room.
func across(z: float) -> float:
	return home.x+(spot-home.x)*(z-home.z-.6)/(deep-home.z-.6)

func advice(_viewer: Vector3) -> String:
	if act == Act.WARN:
		return "!Now! Out of the lane!" if still else "Listen   ·   When the music stops, step aside"
	return ""

func bite() -> float:
	return .8 if act == Act.COOL and clock < 1.1 else 0.

func gesture(dt: float, hot: float) -> void:
	inside = nerves.ease_to("inside",1. if act == Act.WARN or act == Act.STRIKE and clock < .25 else 0.,.16 if act == Act.WARN else .10,dt)
	lid = nerves.ease_to("lid",0. if act == Act.WARN and clock > .22 else 1.,.07,dt)
	var playing := act == Act.WARN and not still
	if playing:
		turned += dt*6.5
	var shiver := .012*sin(age*9.)*hot if playing else 0.
	var jump := 0.
	if act == Act.STRIKE:
		jump = .16*sin(PI*clampf(clock/.30,0.,1.))
	body.position = Vector3(home.x,(seat*bulk+jump)*size,home.z)
	body.scale = Vector3(1.+shiver,1.-shiver*2.,1.+shiver)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(-.12*flinch-.6*jump,heading*.8,.02*sin(age*1.3)+.05*flinch)
	parts.Lid.rotation.x = -1.75*lid-.10*sin(age*1.5)*lid
	parts.Crank.rotation.x = turned
	# His head bobs on its spring.
	var up := 1.-inside
	var bob := sin(age*2.1+number)*.06+(.16*sin(clock*13.)*exp(-clock*2.2) if act == Act.COOL else 0.)
	var tip := Vector3(.10*sin(age*1.05+number)*up,lerpf(.05,1.0+bob,up),.02-.10*flinch)
	parts.Head.position = tip
	parts.Head.rotation = Vector3(.05+.10*sin(age*1.3)-.25*flinch,(heading*.3+.2*sin(age*.7))*up,nerves.cock*1.4+.12*sin(age*1.05+number))
	parts.Head.visible = up > .12
	parts.Head.scale = Vector3.ONE*lerpf(.55,1.12,up)
	parts.Jaw.rotation.x = .05+.55*nerves.jaw+.04*sin(age*1.7)
	var turn := Basis(Vector3.UP,body.rotation.y)
	var hole := body.position+turn*Vector3(0,.30,0)*size*bulk
	stretch(0,hole+Vector3(0,-.25*size,0),body.to_global(tip+Vector3(0,-.30,0)),up > .12)
	# And his fist flies on another one.
	var out := 0.
	if act == Act.STRIKE:
		out = smoothstep(0.,PUNCH,clock)
	elif act == Act.COOL:
		out = 1.-smoothstep(0.,.55,clock)
	glove.visible = out > .02 and alive
	if glove.visible:
		var goal := Vector3(across(reach_z()),1.12,reach_z())
		var at := hole.lerp(goal,out)+Vector3(0,.30*sin(PI*out)+(.10*sin(clock*22.)*out if act == Act.COOL else 0.),0)
		glove.position = at
		glove.basis = Basis.looking_at(-(goal-hole).normalized(),Vector3.UP).scaled(Vector3.ONE*size*1.05)
		stretch(LINKS,hole,at-(goal-hole).normalized()*.34*size,true)
	else:
		stretch(LINKS,hole,hole,false)

# Rings on a line make a spring.
func stretch(first: int, from: Vector3, to: Vector3, shown: bool) -> void:
	var way := to-from
	var far := way.length()
	for k in LINKS:
		if not shown or far < .05 or not visible:
			coil.set_instance_transform(first+k,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))
			continue
		var z := way/far
		var x := z.cross(Vector3.UP if absf(z.y) < .9 else Vector3.RIGHT).normalized()
		var wide := size*.92
		coil.set_instance_transform(first+k,Transform3D(Basis(x,z.cross(x),z).rotated(x,.24).scaled(Vector3.ONE*wide),from+way*((k+.3)/LINKS)))

func fade(_t: float) -> void:
	glove.hide()
	for i in coil.instance_count:
		coil.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))
