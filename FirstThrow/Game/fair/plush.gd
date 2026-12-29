extends "res://guest.gd"
# The first prize. It wants a hug: its arms reach along both walls and close in front of you, so walk back.
# If you already stand at the far end, they close behind you, and then you have to come closer.
const CLAP := .20
const AWAY := 1.05       # so far you have to go
const END := 7.9         # from here on it reaches around you
const LINKS := 11
var zone := Lane.new()
var links: MultiMesh
var paws: Array[Node3D] = []
var edge := 7.
var behind := false
var reach := 0.

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(87+copy*20)
	cues = ["plush_growl"]
	bulk = 1.02
	seat = .66
	girth = Vector3(.56,.72,.46)
	rise = .28
	tall = 1.45
	wind = 1.35
	cooling = 1.1

func _ready() -> void:
	build("fair/plush","plush",["Body","Head","Jaw","LegL","LegR"],[["EyeR",.118,"ff5a4a","4a6ae0","1a2a7a"]],{"rim_tone":Vector3(.70,.85,1.),"rough":.62,"puff":.45})
	links = string("Link",LINKS*2)
	for name in ["PawL","PawR"]:
		var paw: Node3D = model.find_child(name,true,false)
		paw.reparent(self,false)
		paws.append(paw)
	add_child(zone)

func title() -> String:
	return "Bear"

func clear() -> void:
	zone.hide()

func settle() -> void:
	reach = 0.

func leave() -> void:
	super()
	put_away()

func put_away() -> void:
	for paw in paws:
		paw.hide()
	for i in links.instance_count:
		links.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))

func begin(viewer: Vector3) -> void:
	made.emit("plush_growl")
	behind = viewer.z > END
	edge = viewer.z+AWAY*(-1. if behind else 1.)

func warn(_dt: float, _viewer: Vector3, _height: float) -> void:
	# The floor in front of it is not safe, or the floor behind you.
	if behind:
		zone.aim_at(Vector3(0,0,edge),Vector3(0,0,maxf(edge+.2,10.9-2.1)),1.85)
	else:
		zone.aim_at(Vector3(0,0,home.z+.9),Vector3(0,0,edge-2.1),1.85)
	zone.timing(clock/wind)

func inside(viewer: Vector3) -> bool:
	return viewer.z > edge+.04 if behind else viewer.z < edge-.04

func strike_at(_viewer: Vector3) -> void:
	pass

func attack(_dt: float, viewer: Vector3, _height: float) -> void:
	if clock >= CLAP and zone.visible:
		zone.hide()
		made.emit("plush_hug")
		if inside(viewer) and not hit(true):
			return
	if clock >= CLAP+.30:
		finish()

func advice(viewer: Vector3) -> String:
	if not inside(viewer):
		return "Out of its reach"
	return "!Come closer!" if behind else "!Walk back!"

func bite() -> float:
	return .9 if act == Act.STRIKE else 0.

func gesture(dt: float, hot: float) -> void:
	var rock := sin(age*1.15+number)
	var squat := nerves.ease_to("squat",hot*float(act == Act.WARN),.2,dt)
	body.position = Vector3(home.x,(seat*bulk+.02*rock)*size,home.z)
	body.scale = Vector3(1.+.05*squat,1.-.06*squat,1.+.05*squat)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(-.12*flinch+.10*squat,heading*.7,.045*rock*(1.-hot))
	parts.Head.rotation = Vector3(.04-.18*flinch+.06*sin(age*.9),heading*.3,nerves.cock*1.5+.06*rock)
	parts.Jaw.rotation.x = .04+.62*nerves.jaw+.03*sin(age*1.4)
	parts.LegL.rotation = Vector3(-.10+.10*rock,-.25,0.)
	parts.LegR.rotation = Vector3(-.10-.10*rock,.25,0.)
	# The arms: at rest they hang, then they grow along the walls, and then they clap.
	reach = nerves.ease_to("reach",smoothstep(.15,.95,hot) if act == Act.WARN else (1. if act == Act.STRIKE else 0.),.10 if act == Act.WARN else .22,dt)
	var shut := smoothstep(0.,CLAP,clock) if act == Act.STRIKE else (1.-smoothstep(0.,.5,clock) if act == Act.COOL else 0.)
	var turn := Basis(Vector3.UP,body.rotation.y)
	for i in 2:
		var s := -1. if i == 0 else 1.
		var shoulder := body.position+turn*Vector3(s*.40,.10,.08)*size*bulk
		var rest := body.position+turn*Vector3(s*(.72+.03*rock),-.12+.05*sin(age*1.6+i),.42)*size*bulk
		var wide := Vector3(s*2.35,1.05,minf(edge-.25,8.8) if not behind else edge+.7)
		var closed := Vector3(s*.22,1.05,wide.z)
		var goal := rest.lerp(wide,reach).lerp(closed,shut*reach)
		var paw := paws[i]
		paw.visible = visible and born > .1 and fallen < .3
		paw.position = goal
		var elbow := shoulder.lerp(goal,.5)+Vector3(s*(.25+1.5*reach*(1.-shut*.4)),.12-.05*reach,0.)
		var way := (goal-elbow).normalized()
		paw.basis = (Basis.looking_at(-way,Vector3.UP)*Basis(Vector3.BACK,s*(-.3-1.2*reach))).scaled(Vector3.ONE*size*bulk*maxf(.001,born))
		for k in LINKS:
			var t := (k+.4)/LINKS
			var at := shoulder*(1.-t)*(1.-t)+elbow*2.*t*(1.-t)+goal*t*t
			var next := (elbow-shoulder)*2.*(1.-t)+(goal-elbow)*2.*t
			var long := maxf(1.,next.length()/LINKS/(.17*size))
			links.set_instance_transform(i*LINKS+k,Transform3D(Basis.looking_at(-next.normalized(),Vector3.UP).scaled_local(Vector3(1.,1.,long)*size*bulk*lerpf(1.,.82,reach)*maxf(.001,born)),at) if paw.visible else Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))

func fade(_t: float) -> void:
	put_away()
