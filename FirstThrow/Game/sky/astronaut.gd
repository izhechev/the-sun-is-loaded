extends "res://guest.gd"
# An astronaut. He weighs next to nothing, so he comes in three long moon jumps, and the last one lands on you. Get out from under him,
# and hop over the ring of dust that runs away from wherever he lands.
const Zone := preload("res://drop_zone.gd")
const HOPS := 3
const HANG := .94            # how long he is in the air
const SIT := .48             # and how long on the ground in between
const PACE := 4.6            # how fast the dust is
const REACH := .68
const LOW := .40
const OPEN := .34            # how wide the ring is where it begins
const LOCK := .62            # so long before he comes down on you the curtain stands still
var zone := Zone.new(REACH)
var rings: Array[MeshInstance3D] = []
var spent: Array[bool] = [true,true,true]
var spots: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
var landed := 0
var jumped_ := 0
var squash := 0.

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(122+copy*20)
	cues = ["astro_crouch","astro_hop"]
	bulk = .94
	seat = 1.06
	girth = Vector3(.56,1.06,.50)
	rise = .16
	tall = 1.62
	wind = .95
	cooling = 1.65

func _ready() -> void:
	build("sky/astronaut","astronaut",["Body","Head","ArmL","ArmR","LegL","LegR","Key"],[["EyeL",.118,"6af0ff","2a1a6a","0c0630"],["EyeR",.118,"6af0ff","2a1a6a","0c0630"]],{"rim_tone":Vector3(1.,.92,.80)})
	add_child(zone)
	for i in HOPS:
		var ring := MeshInstance3D.new()
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://scream.gdshader")
		paint.set_shader_parameter("inside",Color("5a4ad8"))
		paint.set_shader_parameter("outside",Color("e8e4ff"))
		paint.set_shader_parameter("high",.40)
		ring.mesh = Face.ribbon(180,10)
		ring.material_override = paint
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.custom_aabb = AABB(Vector3(-14,-1,-14),Vector3(28,3,28))
		add_child(ring)
		ring.hide()
		rings.append(ring)

func title() -> String:
	return "Astronaut"

func runner() -> String:
	return "Dust"

func clear() -> void:
	zone.hide()
	for ring in rings:
		ring.hide()
	spent = [true,true,true]

func begin(_viewer: Vector3) -> void:
	made.emit("astro_crouch")

func strike_at(_viewer: Vector3) -> void:
	landed = 0
	jumped_ = 0
	spent = [false,false,false]

# When hop number i begins and when it is over.
func off(i: int) -> float:
	return i*(HANG+SIT)

func down(i: int) -> float:
	return i*(HANG+SIT)+HANG

# The first two take him closer, and the third one takes him to you.
func attack(_dt: float, viewer: Vector3, height: float) -> void:
	if jumped_ < HOPS and clock >= off(jumped_):
		var i := jumped_
		jumped_ += 1
		var share: float = [.48,.76,1.][i]
		spots[i] = Vector3(lerpf(home.x,viewer.x,share),0.,lerpf(home.z,viewer.z,share))
		zone.show()
		made.emit("astro_hop")
	var now := jumped_-1
	if now == HOPS-1 and clock < down(now)-LOCK:
		spots[now] = Vector3(ahead(viewer,(down(now)-clock)*.55),0.,viewer.z)
	if landed < jumped_:
		zone.position = spots[now]
		zone.timing(clampf((clock-off(now))/HANG,0.,1.),now < HOPS-1 or clock >= down(now)-LOCK)
		if clock >= down(now):
			landed += 1
			zone.hide()
			made.emit("astro_land")
			if Vector2(viewer.x-spots[now].x,viewer.z-spots[now].z).length() < REACH and height < 1.30 and not hit(true):
				return
	for i in landed:
		if not spent[i] and OPEN+PACE*(clock-down(i)) >= far(viewer,i):
			spent[i] = true
			if height < LOW and not hit():
				return
	if landed == HOPS and spent[HOPS-1] or clock > down(HOPS-1)+2.:
		finish()

func far(viewer: Vector3, i: int) -> float:
	return Vector2(viewer.x-spots[i].x,viewer.z-spots[i].z).length()

func wave_eta(viewer: Vector3) -> float:
	if act != Act.STRIKE:
		return -1.
	for i in jumped_:
		if not spent[i]:
			return maxf(0.,down(i)-clock+maxf(0.,far(viewer,i)-OPEN)/PACE)
	return -1.

func advice(viewer: Vector3) -> String:
	if act == Act.WARN:
		return "Three jumps   ·   Each one leaves a ring"
	if landed == HOPS-1 and jumped_ == HOPS and far(viewer,HOPS-1) < REACH+.05:
		return "!Out from under him!"
	var eta := wave_eta(viewer)
	return "" if eta < 0. else ("!Jump now!" if eta < .44 else "Get ready to jump")

func bite() -> float:
	return .8 if act == Act.STRIKE else 0.

func gesture(dt: float, hot: float) -> void:
	var sway := sin(age*1.1+number)
	var rest := Vector3(home.x,seat*bulk*size,home.z)
	var air := 0.       # 1 at the top of a jump
	var press := 0.
	var at := rest
	if act == Act.WARN:
		press = smoothstep(0.,.75,hot)
	elif act == Act.STRIKE:
		var i := maxi(0,jumped_-1)
		var u := clampf((clock-off(i))/HANG,0.,1.)
		var before := home if i == 0 else spots[i-1]
		at = Vector3(before.x,0.,before.z).lerp(Vector3(spots[i].x,0.,spots[i].z),u)+Vector3.UP*(seat*bulk*size+2.0*4.*u*(1.-u))
		air = 4.*u*(1.-u)
		press = 1.-smoothstep(0.,SIT*.9,clock-down(i)) if clock >= down(i) else 0.
	elif act == Act.COOL:
		# He stands there for a moment, right in front of you, and then goes home the same way.
		var u := clampf((clock-.62)/.95,0.,1.)
		var last := Vector3(spots[HOPS-1].x,0.,spots[HOPS-1].z)
		if Vector2(last.x-prey.x,last.z-prey.z).length() < 1.3:
			# Not where you are, but right in front of you.
			last = last.lerp(Vector3(prey.x,0.,prey.z-1.35),smoothstep(0.,.25,clock))
		at = last.lerp(Vector3(home.x,0.,home.z),u)+Vector3.UP*(seat*bulk*size+1.6*4.*u*(1.-u))
		air = 4.*u*(1.-u)
		press = 1.-smoothstep(0.,.4,clock)
	squash = nerves.ease_to("squash",press,.06,dt)
	body.position = at+Vector3.UP*(.03*sin(age*1.6+number)*(1.-air)-.20*squash*size)
	body.scale = Vector3(1.+.08*squash,1.-.12*squash,1.+.08*squash)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(.10*squash-.22*air-.16*flinch,heading*.7,.05*sway+nerves.cock*.3)
	# In the air he rows with his arms.
	var row := sin(age*3.4)*air
	parts.Head.rotation = Vector3(.06*sin(age*.9)+.10*squash-.12*air,0.,.06*sway+nerves.cock)
	for i in 2:
		var s := -1. if i == 0 else 1.
		(parts.ArmL if i == 0 else parts.ArmR).rotation = Vector3(.10*sin(age*1.3+i*2.)-.9*air+.35*squash+.5*row*s,0.,s*(.10+.95*air+.05*sway))
		(parts.LegL if i == 0 else parts.LegR).rotation = Vector3(s*(.30*air+.22*row)-.45*squash*float(i == 0),0.,s*.05)
	parts.Key.rotation.z += dt*(.8+5.*maxf(hot,air))
	for i in HOPS:
		var r := OPEN+PACE*(clock-down(i))
		var ring := rings[i]
		ring.visible = visible and act == Act.STRIKE and i < landed and r < 12. and fallen == 0.
		if ring.visible:
			ring.position = Vector3(spots[i].x,0.,spots[i].z)
			ring.material_override.set_shader_parameter("radius",r)
			ring.material_override.set_shader_parameter("life",smoothstep(.2,.7,r)*(1.-smoothstep(8.,11.,r)))
