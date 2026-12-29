extends "res://guest.gd"
# A gummy worm. It bites down a lane and holds on for a moment, stretched across the whole room. Then it snaps back sideways, low over the floor:
# step aside first, and then jump.
const STILL := .44
const BITE := .20        # until its teeth are where you stood
const HOLD := .85        # so long it stays stretched
const WHIP := .62        # and so long it takes to sweep from one wall to the other
const HOME_ := .45
const HALF := .50
const LOW := .55
const REACH := 3.7
const LINKS := 12
var lane := Lane.new()
var rows: Array[MultiMesh] = []
var spot := 0.
var side := 1.
var deep := 6.6          # how far it bites, and where its teeth end up
var end_x := 0.
var crossed := false
var before := 0.
var start := Vector3.ZERO

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(81+copy*20)
	cues = ["gummy_coil"]
	bulk = 1.0
	seat = 1.22
	girth = Vector3(.50,.47,.50)
	tall = .98
	wind = 1.15
	cooling = .7

func _ready() -> void:
	build("fair/gummy","gummy",["Head","Jaw"],[["EyeL",.128,"c8ff3a","e0244a","7a0a3a"],["EyeR",.128,"c8ff3a","e0244a","7a0a3a"]],{"rim_tone":Vector3(1.,.75,.45),"inner":.24})
	for i in 3:
		rows.append(string("Bead%d" % i,LINKS/3))
	add_child(lane)

func title() -> String:
	return "Worm"

func runner() -> String:
	return "Worm"

func clear() -> void:
	lane.hide()

func settle() -> void:
	crossed = false
	lay(0.)

func begin(_viewer: Vector3) -> void:
	made.emit("gummy_coil")
	crossed = false

func warn(dt: float, viewer: Vector3, _height: float) -> void:
	if clock < wind-STILL:
		spot = lerpf(spot,ahead(viewer,wind-clock+BITE),1.-exp(-dt*11.))
	lane.aim_at(Vector3(home.x,0.,home.z+.5),Vector3(spot,0.,viewer.z),HALF-.02)
	lane.timing(clock/wind)

func strike_at(viewer: Vector3) -> void:
	start = body.position
	deep = viewer.z+1.0
	end_x = home.x+(spot-home.x)*(deep-home.z)/(viewer.z-home.z)
	made.emit("gummy_bite")

func attack(_dt: float, viewer: Vector3, height: float) -> void:
	if clock < BITE:
		return
	if lane.visible:
		lane.hide()
		side = 1. if viewer.x >= spot else -1.
		if absf(viewer.x-across(viewer.z)) < HALF and height < 1.2 and not hit(true):
			return
		before = across(viewer.z)
		return
	var t := clock-BITE-HOLD
	if t >= 0. and t < WHIP:
		if before == across(viewer.z) and t < .05:
			made.emit("gummy_whip")
		var now := across(viewer.z)
		if not crossed and (before-viewer.x)*(now-viewer.x) <= 0. and clock > BITE+HOLD:
			crossed = true
			if height < LOW and not hit(true):
				return
		before = now
	if t >= WHIP+HOME_:
		finish()

# How far it has swung to the side, and where its body crosses the line you stand on.
func swing() -> float:
	return side*REACH*clampf((clock-BITE-HOLD)/WHIP,0.,1.) if act == Act.STRIKE else 0.

func across(z: float) -> float:
	return home.x+(end_x+swing()-home.x)*clampf((z-home.z)/(deep-home.z),0.,1.)

func wave_eta(viewer: Vector3) -> float:
	if act != Act.STRIKE or crossed or clock < BITE:
		return -1.
	var far := (home.x+(viewer.x-home.x)*(deep-home.z)/maxf(.5,viewer.z-home.z)-end_x)*side
	return maxf(0.,BITE+HOLD-clock+WHIP*clampf(far/REACH,0.,1.))

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "!Out of the lane!"
	var eta := wave_eta(viewer)
	if eta < 0.:
		return ""
	return "!Jump now!" if eta < .46 else "It snaps back   ·   Get ready to jump"

func bite() -> float:
	return 1. if act == Act.STRIKE and clock < BITE+HOLD else 0.

func gesture(dt: float, hot: float) -> void:
	var sway := Vector3(.20*sin(age*.75+number),.07*sin(age*1.5),.10*sin(age*.62+1.))*(1. if alone else .6)
	var goal := Vector3(home.x,seat*size,home.z+.25)+sway*size
	var look := heading
	var nod := .10-.20*flinch+.05*sin(age*1.1)
	if act == Act.WARN:
		# It coils up and draws back, and only its eyes stay on you.
		var u := smoothstep(0.,.8,hot)
		goal = Vector3(lerpf(home.x,home.x-spot*.25,u),(seat+.22*u)*size,home.z-.55*u)
		look = atan2(spot-goal.x,4.8)
		nod = -.12*u
	if act == Act.STRIKE and clock < BITE+HOLD+WHIP+HOME_:
		var out := smoothstep(0.,BITE,clock)
		var t := clock-BITE-HOLD
		var home_ := smoothstep(WHIP*.7,WHIP+HOME_,t)
		var end := Vector3(end_x+swing(),.52,deep)
		body.position = start.lerp(end,out).lerp(goal,home_)
		body.position.y += .55*sin(PI*home_)
		look = atan2(end.x-home.x,deep-home.z)*(1.-home_)
		nod = .35*(1.-home_)
		for name in ["px","py","pz"]:
			nerves.tracks.erase(name)
	else:
		body.position = Vector3(nerves.ease_to("px",goal.x,.22,dt),nerves.ease_to("py",goal.y,.22,dt),nerves.ease_to("pz",goal.z,.22,dt)-.12*flinch)
	body.rotation = Vector3(nod,look,nerves.cock*.8)
	body.scale = Vector3.ONE*maxf(.001,born)*size*bulk*(1.+.06*hot*float(act == Act.WARN))
	parts.Jaw.rotation.x = .06+.62*nerves.jaw+.03*sin(age*1.4)
	lay(dt)

# Its beads hang on a line from the floor to the back of its head. The longer the line, the thinner they get.
func lay(_dt: float) -> void:
	var tip := body.position+body.basis.orthonormalized()*Vector3(0.,-.04,-.34)*size*bulk
	var foot := Vector3(home.x,.24*size,home.z-.12)
	var far := foot.distance_to(tip)
	var tight := smoothstep(1.8,3.6,far)
	var a := foot+Vector3(.42*sin(age*.8+number),far*.40,.30).lerp(Vector3(0,.10,far*.3),tight)
	var b := tip-body.basis.orthonormalized()*Vector3(0.,.25,.62)*size*(1.-tight)+Vector3(0,-.10,-far*.3)*tight
	var last := foot
	var each := LINKS/3
	for k in LINKS:
		var t := (k+.5)/LINKS
		var u := 1.-t
		var at := foot*u*u*u+a*3.*u*u*t+b*3.*u*t*t+tip*t*t*t
		var way := (at-last).normalized() if k > 0 else (a-foot).normalized()
		var cross := way.cross(Vector3.RIGHT if absf(way.x) < .9 else Vector3.UP).normalized()
		var fat := lerpf(1.05,.92,t)*size*maxf(.001,born)*lerpf(1.,.46,tight)*(1.+.05*sin(age*2.4-k*.7))
		var long := maxf(1.,at.distance_to(last)/(.30*size))*size*maxf(.001,born) if k > 0 else size
		rows[k/each].set_instance_transform(k%each,Transform3D(Basis(cross*fat,way.cross(cross)*fat,way*long),at) if visible and fallen < .5 else Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))
		last = at

func leave() -> void:
	super()
	for row in rows:
		for i in row.instance_count:
			row.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))

func fade(t: float) -> void:
	born = maxf(.001,1.-smoothstep(.05,.45,t))
	lay(0.)
