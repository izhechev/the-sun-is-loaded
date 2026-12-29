extends "res://chief.gd"
# The Black Sun, the last boss of all. Somebody put the sun out and locked it up in a shell of cold night, and the shell has learned to hate.
#   rays     the flames of its crown come down and stick in the floor, and then all of them burst at once. Go where the golden light falls:
#            somebody in there wants to help you, and the more of the shell is gone, the brighter it gets.
#   pulse    rings run over the table in a rhythm of their own: jump. Its hands are in front of its face, and what you throw now comes back.
#   noon     it burns so hot that only a small moon helps. Always keep it between you and the sun.
#   shadow   your own shadow gets up and walks wherever you have walked. Keep moving, and never cross your own way too soon.
#   draw     it breathes in all the light there is, with its mouth wide open: throw the sun in. If you don't, three spots of light are left,
#            and they go out one after another. Stand in the last one when everything burns.
# At two thirds and at one third of its health a part of the shell breaks off, and you see who has been in there the whole time.
const TITLE := "The Black Sun"
const CRY := "Sunrise!"
const GULLET := Vector3(.60,.52,.46)
const HOME := Vector3(0.,2.30,-2.70)
enum { RAYS = 3, PULSE, NOON, SHADOW, DRAW, SPOTS }

const VOLLEYS := [3,4,5]
const EACH := [2,3,3]
const GAP := [.66,.58,.50]           # from one volley to the next
const FALL := [1.10,1.0,.92]         # from the ring on the floor to the flame in it
const FUSE := [.95,.86,.78]          # and from the last flame to the big bang
const STAB := .46
const BURST := .82
const ROOM := 1.12                   # so much space there is around the one good spot

const SPEED := 5.4                   # the rings
const OVER := .40
const LEAD := .55
const BEATS := [[0.,1.25,2.35,3.60],[0.,1.10,2.45,3.50,4.55],[0.,.19,1.28,2.32,2.51,3.62,4.66]]
const BACK := .85                    # so long a throw it has caught takes to come back
const SCORCH := .55

const HEAT := [1.55,1.40,1.25]       # until it burns for the first time
const GLARE := .60                   # so long it burns
const BREAK := [.95,.82,.72]         # and so long it doesn't
const TIMES := [3,4,5]
const MOON := .36
const STAND := 1.30                  # how far in front of you the moon hangs
const SINGE := .16                   # so long you can stand in the light

const LAG := [1.40,1.25,1.10]        # so far your shadow is behind you
const RISE := 1.15
const CHASE := [5.5,6.5,7.5]
const TOUCH := .42

const OUT := [[.95,1.80],[.85,1.65],[.78,1.50]]   # when the first and the second spot go out
const FLASH := [2.95,2.65,2.42]                   # and when everything burns
const CIRCLE := .60

var WAVE := "Ring"
var seat := HOME
var hands: Array[Node3D] = []
var crown: MultiMesh
var spears: Array[Node3D] = []
var discs: Array[Dictionary] = []
var marks: Array[Dictionary] = []
var haven := Vector3.ZERO            # where nothing comes down
var over := Zone.new(.62)
var help := MeshInstance3D.new()      # the light that falls on it
var help_ := ShaderMaterial.new()
var boom := ShaderMaterial.new()
var flashes: Array[MeshInstance3D] = []
var blown := 9.
var rings: Array[Dictionary] = []
var caught_: Array[Dictionary] = []  # what it throws back at you
var cinders: Array[Node3D] = []
var done := 0
var glow := MeshInstance3D.new()
var noon := ShaderMaterial.new()
var moon: Node3D
var moon_x := 0.
var moon_from := 0.
var moon_to := 0.
var singed := 0.
var burned := false
var twin: Node3D
var steps: MultiMesh
var trail := PackedVector3Array()    # x, time, z of where you have been
var circles: Array[Dictionary] = []
var pillars: Array[MeshInstance3D] = []
var core: Node3D
var beams: Array[Node3D] = []
var husks: Array[Node3D] = []        # the parts of the shell on their way down
var shards: Array[Node3D] = []
var husk_age := [9.,9.]
var breath := MultiMeshInstance3D.new()
var wind_ := ShaderMaterial.new()
var halo := MeshInstance3D.new()
var halo_ := ShaderMaterial.new()
var night := 0.                      # its place reads these two
var blaze := 0.
var burst_open := false
var scorch := 0.                     # how much of it you feel yourself

func _init() -> void:
	super()
	nerves = Nerves.new(90)
	cues = ["bsun_breath","bsun_heat","bsun_twin","bsun_spots"]
	arrival = 3.6
	gulp = DRAW
	breaths = [2.35,2.10,1.90]
	stunned = 2.2
	gloaming = .60

func voice(what: String) -> String:
	return "bsun_"+what

func _ready() -> void:
	build("sky/blacksun","blacksun",["Body","Jaw","PieceA","PieceB","Core"],
		[["EyeL",.243,"ffb020","241060","070314"],["EyeR",.243,"ffb020","241060","070314"]],{"rim_tone":Vector3(1.,.62,.40),"rough":.20})
	core = parts.Core
	core.reparent(body,false)
	for name in ["L","R"]:
		hands.append(free_piece("Hand"+name))
	crown = string("Ray",14)
	spears = copies("Ray",15)
	beams = copies("Beam",11)
	for beam in beams:
		beam.reparent(core,false)
	shards = copies("Shard",14)
	cinders = copies("Cinder",3)
	moon = free_piece("Moon")
	twin = free_piece("Twin")
	for name in ["PieceA","PieceB"]:
		var husk: Node3D = parts[name].duplicate()
		add_child(husk)
		husk.hide()
		husks.append(husk)
	var disc := PlaneMesh.new()
	disc.size = Vector2.ONE*BURST*2.05
	for i in 15:
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://landing.gdshader")
		discs.append({"node":flat(disc,paint),"paint":paint})
	add_child(over)
	boom.shader = preload("res://rays.gdshader")
	boom.set_shader_parameter("hue",Vector3(1.,.46,.08))
	var card := QuadMesh.new()
	card.size = Vector2.ONE*2.
	for i in 15:
		flashes.append(flat(card,boom))
	for i in 8:
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://shockwave.gdshader")
		Decor.tune(paint,{"table":Vector3(0.,1.6,9.1),"ember":Vector3(.62,.10,.02),"flame":Vector3(1.9,.62,.06),"tip":Vector3(2.3,1.9,1.0)})
		var strip := flat(Face.ribbon(150,14),paint)
		strip.custom_aabb = AABB(Vector3(-14,-1,-14),Vector3(28,3,28))
		rings.append({"node":strip,"paint":paint,"at":0.,"r":-1.,"live":false,"spent":true,"life":0.})
	var table := PlaneMesh.new()
	table.size = Vector2(8.6,10.)
	noon.shader = preload("res://noon.gdshader")
	glow = flat(table,noon)
	glow.position = Vector3(0.,.03,6.1)
	var pipe := CylinderMesh.new()
	pipe.top_radius = CIRCLE*1.22
	pipe.bottom_radius = CIRCLE
	pipe.height = 5.2
	pipe.cap_top = false
	pipe.cap_bottom = false
	pipe.radial_segments = 40
	pipe.rings = 1
	help_.shader = preload("res://sunbeam.gdshader")
	help = flat(pipe,help_)
	for i in 3:
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://sunbeam.gdshader")
		pillars.append(flat(pipe,paint))
		circles.append({"at":Vector3.ZERO,"off":9.,"left":0.})
	# Where you have been, for as long as your shadow still has to get there.
	var dot := SphereMesh.new()
	dot.radius = .13
	dot.height = .06
	dot.radial_segments = 12
	dot.rings = 4
	steps = MultiMesh.new()
	steps.transform_format = MultiMesh.TRANSFORM_3D
	steps.mesh = dot
	steps.instance_count = 16
	var row := MultiMeshInstance3D.new()
	row.multimesh = steps
	row.material_override = Decor.finish("Glow",{"power":1.3,"tint":Vector3(1.0,.10,.60)})
	row.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	row.custom_aabb = AABB(Vector3(-4,-1,2),Vector3(8,3,10))
	add_child(row)
	# All the light there is, on its way into its mouth.
	var streak := QuadMesh.new()
	streak.size = Vector2(.034,.50)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = streak
	many.instance_count = 120
	for i in many.instance_count:
		many.set_instance_transform(i,Transform3D.IDENTITY)
	breath.multimesh = many
	wind_.shader = preload("res://inhale.gdshader")
	Decor.tune(wind_,{"spread":4.2,"thin":Vector3(1.4,.50,.06),"core":Vector3(2.4,1.8,.9)})
	breath.material_override = wind_
	breath.custom_aabb = AABB(Vector3(-5,-4,-1),Vector3(10,8,10))
	breath.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(breath)
	var wide := QuadMesh.new()
	wide.size = Vector2.ONE*7.4
	halo = flat(wide,halo_)
	halo_.shader = preload("res://totality.gdshader")
	Decor.tune(halo_,{"disc":1.34,"span":3.7,"gold":.75})
	clear()

func flat(shape: Mesh, paint: Material) -> MeshInstance3D:
	var it := MeshInstance3D.new()
	it.mesh = shape
	it.material_override = paint
	it.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(it)
	it.hide()
	return it

func settle() -> void:
	home = HOME
	seat = HOME
	night = 0.
	blaze = 0.
	burst_open = false
	husk_age = [9.,9.]
	body.scale = Vector3.ONE
	core.position = Vector3.ZERO
	core.rotation = Vector3(0.,PI,0.)
	core.scale = Vector3.ONE
	parts.Body.show()
	for thing in hands:
		thing.show()
		thing.scale = Vector3.ONE
	for thing in beams+shards+husks:
		thing.hide()

func leave() -> void:
	super()
	for thing in hands+husks+shards:
		thing.hide()
	halo.hide()
	for i in crown.instance_count:
		gone(crown,i)

func clear() -> void:
	marks.clear()
	trail.clear()
	caught_.clear()
	blown = 9.
	for ring in rings:
		ring.live = false
		ring.spent = true
		ring.node.hide()
	for one in discs:
		one.node.hide()
	for thing in spears+flashes+cinders+pillars:
		thing.hide()
	over.hide()
	help.hide()
	glow.hide()
	breath.hide()
	if moon:
		moon.hide()
		twin.hide()
		for i in steps.instance_count:
			gone(steps,i)
	for one in circles:
		one.left = 0.

func trim() -> void:
	if parts.has("PieceA"):
		parts.PieceA.visible = stage < 1
		parts.PieceB.visible = stage < 2

func loses(index: int) -> Vector3:
	husk_age[index] = 0.
	return body.to_global([Vector3(-.55,.95,.65),Vector3(1.0,.35,.55)][index])

# The first half of the fight is deep night.
func dawn_for(left: int) -> float:
	return gloaming*pow(1.-left/float(maxi(1,most)),1.7)

func center() -> Vector3:
	return body.position

func radii() -> Vector3:
	return Vector3(1.24,1.24,1.06) if age > arrival-1.2 else Vector3.ZERO

func crest() -> Vector3:
	return body.position+Vector3(-1.55,1.50,.4)

func mouth() -> Vector3:
	return body.to_global(Vector3(0.,-.46,1.16))

func deck() -> Array:
	return [RAYS,PULSE,NOON,SHADOW,DRAW]

func warning() -> float:
	match act:
		RAYS:
			return clampf((clock-bang_at()+FUSE[stage])/FUSE[stage],0.,1.) if done >= VOLLEYS[stage] and blown > 5. else -1.
		NOON:
			return clampf(clock/HEAT[stage],0.,1.) if done == 0 else -1.
		SHADOW:
			return clampf(clock/RISE,0.,1.) if clock < RISE else -1.
		DRAW:
			return breath_drawn()
		SPOTS:
			return clampf(clock/FLASH[stage],0.,1.) if blown > 5. else -1.
	return -1.

func begin(viewer: Vector3) -> void:
	done = 0
	blown = 9.
	match act:
		RAYS:
			made.emit("bsun_rays")
			look_for_haven(viewer)
		PULSE:
			made.emit("bsun_pulse")
		NOON:
			made.emit("bsun_heat")
			hang_moon(viewer)
		SHADOW:
			made.emit("bsun_twin")
			trail.clear()
		DRAW:
			made.emit("bsun_breath")

func perform(dt: float, viewer: Vector3, height: float) -> void:
	match act:
		RAYS:
			rain(viewer)
		PULSE:
			beat()
		NOON:
			burn(dt,viewer)
		SHADOW:
			chase(viewer)
		DRAW:
			if clock >= breaths[stage]:
				hushed.emit()
				go(SPOTS)
				fired.emit()
				light_spots(viewer)
				made.emit("bsun_spots")
		SPOTS:
			go_out(viewer)

static func gap_to(viewer: Vector3, at: Vector3) -> float:
	return Vector2(viewer.x-at.x,viewer.z-at.z).length()

func meanwhile(dt: float, viewer: Vector3, height: float) -> void:
	for ring in rings:
		if not ring.live:
			continue
		var before: float = ring.r
		ring.r += SPEED*dt
		if not ring.spent and ring.r >= gap_to(viewer,Vector3(0.,0.,HOME.z)) and before < 90.:
			ring.spent = true
			land(height < OVER)
			if not alive:
				return
		if ring.spent:
			ring.life -= dt*1.6
			ring.live = ring.life > 0.
	for shot in caught_.duplicate():
		shot.age += dt
		if shot.age >= BACK:
			caught_.erase(shot)
			made.emit("bsun_back")
			blown_at(shot.at)
			land(gap_to(viewer,shot.at) < SCORCH and height < .9)
			if not alive:
				return
	blown += dt
	for i in 2:
		husk_age[i] += dt

# --- Rays ---

# The one good spot is a few steps away from you.
func look_for_haven(viewer: Vector3) -> void:
	var best := -9.
	for i in 40:
		var spot := Vector3(rng.randf_range(-1.15,1.15),0.,rng.randf_range(5.0,8.7))
		var d := gap_to(viewer,spot)
		var fine := -absf(d-1.75) if d > 1.30 else -9.+d
		if fine > best:
			best = fine
			haven = spot
		if d > 1.35 and d < 2.2:
			return

func bang_at() -> float:
	return .35+(VOLLEYS[stage]-1)*GAP[stage]+FALL[stage]+FUSE[stage]

func call_down(viewer: Vector3) -> void:
	for k in EACH[stage]:
		var spot := ahead(viewer,FALL[stage]*.55) if k == 0 else Vector3.ZERO
		if k > 0:
			# The others fill whatever is still empty.
			var best := -9.
			for i in 16:
				var one := Vector3(rng.randf_range(-1.7,1.7),0.,rng.randf_range(4.5,9.4))
				var least := minf(gap_to(one,haven)-ROOM,1.2)*3. if gap_to(one,haven) < ROOM else 1.2
				for other in marks:
					least = minf(least,gap_to(one,other.at))
				if least > best:
					best = least
					spot = one
		var off := gap_to(spot,haven)
		if off < ROOM:
			var way := Vector2(spot.x-haven.x,spot.z-haven.z).normalized() if off > .01 else Vector2.RIGHT
			spot = haven+Vector3(way.x,0.,way.y)*ROOM
		marks.append({"at":spot,"born":clock,"state":0,"lean":Vector2(rng.randf_range(-.16,.16),rng.randf_range(-.16,.16))})
	made.emit("bsun_whistle")

func rain(viewer: Vector3) -> void:
	while done < VOLLEYS[stage] and clock >= .35+done*GAP[stage]:
		call_down(viewer)
		done += 1
	var stabbed := false
	var stuck := false
	for ray in marks:
		if ray.state == 0 and clock >= ray.born+FALL[stage]:
			ray.state = 1
			stuck = true
			stabbed = stabbed or gap_to(viewer,ray.at) < STAB
	if stuck:
		made.emit("bsun_stick")
		if stabbed:
			land(true)
			if act != RAYS or not alive:
				return
	if blown > 5. and done >= VOLLEYS[stage] and clock >= bang_at():
		blown = 0.
		made.emit("bsun_burst")
		land(marks.any(func(ray: Dictionary) -> bool: return gap_to(viewer,ray.at) < BURST))
		if act != RAYS or not alive:
			return
	if blown < 5. and blown > .50:
		rest()

# How far you are from the nearest flame that will burst.
func away(viewer: Vector3) -> float:
	var least := 9.
	for ray in marks:
		least = minf(least,gap_to(viewer,ray.at))
	return least-BURST

# --- Pulse ---

func beat() -> void:
	var score: Array = BEATS[stage]
	if done < score.size():
		if clock >= LEAD+score[done]:
			var ring := rings[done]
			ring.r = .6
			ring.live = true
			ring.spent = false
			ring.life = 1.
			done += 1
			made.emit("bsun_beat")
	elif not rings.any(func(ring: Dictionary) -> bool: return ring.live and not ring.spent):
		rest()

func wave_eta(viewer: Vector3) -> float:
	var soonest := 99.
	var far := gap_to(viewer,Vector3(0.,0.,HOME.z))
	for ring in rings:
		if ring.live and not ring.spent:
			soonest = minf(soonest,(far-ring.r)/SPEED)
	if act == PULSE and done < BEATS[stage].size():
		soonest = minf(soonest,LEAD+BEATS[stage][done]-clock+(far-.6)/SPEED)
	return maxf(0.,soonest) if soonest < 90. else -1.

# With its hands up it catches whatever you throw.
func catches() -> bool:
	return alive and act == PULSE and clock > .30

func keep() -> void:
	made.emit("bsun_catch")
	if caught_.size() < cinders.size():
		caught_.append({"at":Vector3(prey.x,0.,prey.z),"from":(hands[0].position+hands[1].position)*.5+Vector3(0.,0.,.5),"age":0.})

func blown_at(at: Vector3) -> void:
	blown = 0.
	if act != RAYS:
		marks.clear()
		marks.append({"at":at,"born":-9.,"state":2,"lean":Vector2.ZERO})

# --- Noon ---

# Where the middle of the shadow is, and how wide it is to each side.
func shade_x(z: float) -> float:
	return moon_x*(z-HOME.z)/(STAND-HOME.z)

func shade_wide(z: float) -> float:
	return MOON*(z-HOME.z)/(STAND-HOME.z)

func hang_moon(viewer: Vector3) -> void:
	var k := (viewer.z-HOME.z)/(STAND-HOME.z)
	# You have to go there. It never comes to you.
	var side := 1. if rng.randf() < .5 else -1.
	var off := rng.randf_range(1.0,1.35)
	if absf(viewer.x+side*off) > 1.20:
		side = -signf(viewer.x)
	moon_to = clampf(viewer.x+side*off,-1.25,1.25)/k
	moon_from = moon_to+side*1.6
	moon_x = moon_from
	singed = 0.
	burned = false

func next_moon(viewer: Vector3) -> void:
	var k := (viewer.z-HOME.z)/(STAND-HOME.z)
	var here := moon_x*k
	var most_ := minf(1.45,2.*BREAK[stage]*.98)
	var off := rng.randf_range(1.0,most_)
	var side := 1. if rng.randf() < .5 else -1.
	if absf(here+side*off) > 1.30:
		side = -side
	moon_from = moon_x
	moon_to = clampf(here+side*off,-1.35,1.35)/k

func flare_at(i: int) -> float:
	return HEAT[stage]+i*(GLARE+BREAK[stage])

func burning() -> bool:
	return act == NOON and done < TIMES[stage] and clock >= flare_at(done) and clock < flare_at(done)+GLARE

func burn(dt: float, viewer: Vector3) -> void:
	if done >= TIMES[stage]:
		if clock > flare_at(done-1)+GLARE+.35:
			rest()
		return
	var start_ := flare_at(done)
	var long: float = HEAT[stage] if done == 0 else BREAK[stage]
	moon_x = lerpf(moon_from,moon_to,smoothstep(0.,.72,(clock-start_+long)/long))
	if clock < start_:
		return
	if clock-dt < start_:
		made.emit("bsun_glare")
	var safe_ := absf(viewer.x-shade_x(viewer.z)) < shade_wide(viewer.z)
	singed = maxf(0.,singed-dt*2.) if safe_ else singed+dt
	if singed > SINGE and not burned:
		burned = true
		land(true)
		if act != NOON or not alive:
			return
	if clock >= start_+GLARE:
		if not burned:
			land(false)
		done += 1
		singed = 0.
		burned = false
		if done < TIMES[stage]:
			next_moon(viewer)
			made.emit("bsun_moon")

# --- Shadow ---

func chase(viewer: Vector3) -> void:
	trail.append(Vector3(viewer.x,clock,viewer.z))
	if clock >= RISE:
		if clock-1./50. < RISE and done == 0:
			done = 1
			made.emit("bsun_up")
		if mercy <= 0. and gap_to(viewer,twin_at()) < TOUCH:
			land(true)
			if act != SHADOW or not alive:
				return
	if clock >= CHASE[stage]:
		if taken == 0:
			land(false)
		rest()

# Where your shadow is now, and where it will be in a moment.
func twin_at(later := 0.) -> Vector3:
	return been(clock-LAG[stage]+later)

func been(when: float) -> Vector3:
	if trail.is_empty():
		return Vector3(prey.x,0.,prey.z)
	var i := trail.size()-1
	while i > 0 and trail[i].y > when:
		i -= 1
	return Vector3(trail[i].x,0.,trail[i].z)

# --- Spots ---

func light_spots(viewer: Vector3) -> void:
	var here := Vector3(viewer.x,0.,viewer.z)
	var spots: Array[Vector3] = []
	var least := 1.35
	for i in 600:
		if spots.size() == 3:
			break
		if i % 60 == 59:
			spots.clear()
			least -= .05
		var one := Vector3(rng.randf_range(-1.10,1.10),0.,rng.randf_range(5.0,8.9))
		var d := one.distance_to(here)
		if d < CIRCLE+.32 or d > 2.6:
			continue
		if spots.all(func(other: Vector3) -> bool: return other.distance_to(one) > least and other.distance_to(one) < 1.95):
			spots.append(one)
	while spots.size() < 3:
		spots.append(Vector3(-1.+spots.size(),0.,6.+spots.size()))
	var turn := [0,1,2]
	for i in range(2,0,-1):
		var j := rng.randi_range(0,i)
		var held: int = turn[i]
		turn[i] = turn[j]
		turn[j] = held
	for i in 3:
		circles[i].at = spots[i]
		circles[i].off = OUT[stage][turn[i]] if turn[i] < 2 else 99.
		circles[i].left = 1.

func go_out(viewer: Vector3) -> void:
	for one in circles:
		if one.left > 0. and clock >= one.off:
			one.left = 0.
			made.emit("bsun_out")
	if blown > 5. and clock >= FLASH[stage]:
		blown = 0.
		made.emit("bsun_nova")
		land(not in_light(viewer))
		if act != SPOTS or not alive:
			return
	if blown < 5. and blown > .60:
		rest()

func in_light(viewer: Vector3) -> bool:
	return circles.any(func(one: Dictionary) -> bool: return one.left > 0. and gap_to(viewer,one.at) < CIRCLE+.04)

# --- What it tells you ---

func tug() -> Vector2:
	return Vector2(clampf(-prey.x*.15,-.2,.2),-.60)*smoothstep(.2,.8,clock) if act == DRAW else Vector2.ZERO

func points(viewer: Vector3) -> Array:
	match act:
		RAYS:
			return [[haven,true]] if blown > 5. and clock > .35 else []
		NOON:
			return [[Vector3(shade_x(viewer.z),0.,viewer.z),true]] if done < TIMES[stage] and clock > .25 else []
		SHADOW:
			return [[twin_at(),false]] if clock > RISE*.6 else []
		SPOTS:
			return circles.filter(func(one: Dictionary) -> bool: return one.left > 0.).map(func(one: Dictionary) -> Array: return [one.at,true]) if blown > 5. else []
	return []

func instruction(viewer: Vector3) -> String:
	match act:
		CHOKE:
			return "It burns on the inside   ·   Keep throwing"
		RAYS:
			if blown < 5.:
				return ""
			return "Stay in the golden light" if gap_to(viewer,haven) < .28 else ("!Into the golden light!" if done >= VOLLEYS[stage] else "They will all burst   ·   Go to the golden light")
		PULSE:
			var eta := wave_eta(viewer)
			return "!Jump!" if eta >= 0. and eta < .46 else "It catches everything   ·   Don't throw, jump"
		NOON:
			return "Stay behind the moon" if absf(viewer.x-shade_x(viewer.z)) < shade_wide(viewer.z)-.05 else "!Get behind the moon!"
		SHADOW:
			return "Your shadow is getting up   ·   Start walking" if clock < RISE else "!Keep moving   ·   It walks where you walked!"
		DRAW:
			return "Throw the sun into its mouth!"
		SPOTS:
			if blown < 5.:
				return ""
			return "Two of them go out   ·   Watch them" if clock < OUT[stage][1] else ("Stay here" if in_light(viewer) else "!Into the last light!")
	return "Aim for the Black Sun" if age > arrival-.4 else ""

# --- What you see ---

func figure(dt: float) -> void:
	var angry := .15
	var bite := .16
	var at := HOME+Vector3(.16*sin(age*.55),.10*sin(age*.95),0.)
	var time := .34
	var nod := 0.
	var tilt := 0.
	var idle := 1. if act == REST else 0.
	var goal: Array[Vector3] = [at+Vector3(-2.05,-.35+.10*sin(age*1.05),.85),at+Vector3(2.05,-.30+.09*sin(age*1.2+1.),.85)]
	var twist_: Array[Vector3] = [Vector3(-.25,.35,.30+.10*sin(age*.9)),Vector3(-.25,-.35,-.30-.10*sin(age*.8))]
	var quick := .16
	var dark := 0.
	var bright := 0.
	var spin_ := .12
	var flame := 1.
	var arrived := smoothstep(.3,arrival-1.4,age)
	match act:
		RAYS:
			angry = .85
			var up := smoothstep(0.,.30,clock)
			bite = .25+.35*up*(1.-smoothstep(.0,.3,clock-bang_at()+FUSE[stage]))
			goal[0] = at+Vector3(-1.55,1.45*up+.06*sin(clock*9.),.60)
			goal[1] = at+Vector3(1.55,1.45*up+.06*sin(clock*9.+1.),.60)
			spin_ = 1.5
			if blown < 5.:
				goal[0] = at+Vector3(-1.75,-.75,1.05)
				goal[1] = at+Vector3(1.75,-.75,1.05)
				quick = .05
				bright = exp(-blown*5.)*.7
		PULSE:
			angry = .6
			bite = .10
			# Both palms are turned to you.
			goal[0] = at+Vector3(-.62,-.02+.03*sin(age*2.),1.62)
			goal[1] = at+Vector3(.62,.02+.03*sin(age*2.+1.),1.62)
			twist_[0] = Vector3(-.08,.10,-.12)
			twist_[1] = Vector3(-.08,-.10,.12)
			quick = .11
			var thump := 0.
			for t in BEATS[stage]:
				var since: float = clock-LEAD-t
				if since > 0.:
					thump = maxf(thump,exp(-since*6.))
			body.scale = Vector3.ONE*(1.+.075*thump)
			at.y -= .16*thump
			bright = .22*thump
			flame += .35*thump
		NOON:
			angry = .9
			var hot := smoothstep(0.,HEAT[stage],clock) if done < TIMES[stage] else 1.-smoothstep(0.,.35,clock-flare_at(done-1)-GLARE)
			bite = .35+.45*float(burning())
			goal[0] = at+Vector3(-1.95,.85*hot,.35)
			goal[1] = at+Vector3(1.95,.85*hot,.35)
			at.y += .25*hot
			bright = .30*hot+(.80 if burning() else 0.)
			spin_ = .4+1.6*hot
			flame += .45*hot+.35*float(burning())
		SHADOW:
			angry = .55
			bite = .45
			# It lifts something heavy with one finger.
			var lift := smoothstep(.1,RISE,clock)
			goal[0] = at+Vector3(-1.45,.55*lift,1.20)
			goal[1] = at+Vector3(1.45,.20+.75*lift,1.20)
			twist_[0] = Vector3(-.7,.2,.5)
			twist_[1] = Vector3(-.7,-.2,-.5)
			tilt = .14*sin(age*1.3)
			dark = .35*smoothstep(0.,.6,clock)
		DRAW:
			angry = .8
			bite = 1.
			nod = -.16
			var u := breath_drawn()
			dark = .90*smoothstep(.15,.95,u)
			goal[0] = at+Vector3(-1.75,.25,1.05)
			goal[1] = at+Vector3(1.75,.25,1.05)
			at += Vector3(.02*sin(clock*37.),.02*sin(clock*31.),-.10)*u
			spin_ = -2.4*u
			flame = 1.-.55*u
		SPOTS:
			angry = 1.
			bite = .30
			dark = .92
			if blown < 5.:
				dark = 0.
				bright = 1.25*exp(-blown*4.)
				bite = 1.
			goal[0] = at+Vector3(-.95,-.9,1.35)
			goal[1] = at+Vector3(.95,-.9,1.35)
			at.y += .55*smoothstep(0.,FLASH[stage],clock)
			flame = .5
		CHOKE:
			var shake := exp(-clock*.7)
			at += Vector3(.10*sin(clock*31.),.08*sin(clock*27.),0.)*shake
			bite = .55+.35*sin(clock*14.)*shake
			tilt = .22*sin(clock*9.)*shake
			goal[0] = at+Vector3(-.75,-1.15,1.35)
			goal[1] = at+Vector3(.75,-1.15,1.35)
			bright = .5*shake
			flame = 1.3
		ROAR:
			var lift := smoothstep(0.,.20,clock)*(1.-smoothstep(1.10,1.45,clock))
			at.y += .28*lift
			nod = -.30*lift
			bite = maxf(bite,lift)
			angry = 1.
			goal[0] = at+Vector3(-2.15,1.05*lift,.5)
			goal[1] = at+Vector3(2.15,1.05*lift,.5)
			bright = .55*lift
			spin_ = 2.2*lift
			flame += .5*lift
	if act != PULSE:
		body.scale = body.scale.lerp(Vector3.ONE,1.-exp(-dt*9.))
	# It rises from behind the edge of the table.
	at = Vector3(at.x,lerpf(-3.4,at.y,arrived),lerpf(-7.2,at.z,arrived))
	seat = follow("seat",at,time if arrived >= 1. else .01,dt)
	nerves.advance(dt,angry,bite)
	night = nerves.ease_to("night",dark,.18 if dark > night else .07,dt)
	blaze = nerves.ease_to("blaze",bright,.05 if bright > blaze else .16,dt)
	scorch = blaze*(.12 if act == NOON and absf(prey.x-shade_x(prey.z)) < shade_wide(prey.z) or act == SPOTS and in_light(prey) else 1.)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.12,hurt),.09 if hurt > 0. else .34,dt)
	var to := prey-seat
	var heading := nerves.ease_to("heading",clampf(atan2(to.x,maxf(.6,to.z)),-.6,.6),.30,dt)
	body.position = seat+Vector3(0.,0.,-.16*flinch)
	body.rotation = Vector3(nerves.ease_to("nod",nod,.12,dt)-.10*flinch+.03*sin(age*.8),heading*.55,nerves.ease_to("tilt",tilt,.09,dt)+.03*sin(age*.6)+nerves.cock*.4*idle)
	var gape := nerves.ease_to("gape",1. if act == DRAW else 0.,.16,dt)
	parts.Jaw.rotation.x = .10+.42*nerves.jaw+.16*gape+.02*sin(age*1.7)
	core.rotation = Vector3(.05*sin(age*1.3),PI+.10*sin(age*.7),.04*sin(age*.9))
	flicker(dt,spin_,flame,arrived)
	for i in 2:
		var hand := hands[i]
		var off := Vector3(0.,-3.*(1.-arrived),0.)
		hand.position = follow("hand%d" % i,goal[i]+off,quick,dt)
		hand.rotation = follow("turn%d" % i,twist_[i],.12,dt)
	show_rays(dt)
	show_rings()
	show_noon(dt)
	show_twin(dt)
	show_spots()
	breath.visible = act == DRAW and visible
	if breath.visible:
		breath.position = mouth()+Vector3(0.,0.,.1)
		wind_.set_shader_parameter("pull",smoothstep(0.,.35,clock)*1.5)
	lose_husks()

# The crown: fourteen flames around it that never stand still, and the light behind them.
func flicker(dt: float, spin_: float, flame: float, arrived: float) -> void:
	var speed := nerves.ease_to("spin",spin_,.3,dt)
	turning += speed*dt
	var size_ := nerves.ease_to("flame",flame,.10,dt)
	var away_: int = done*EACH[stage] if act == RAYS else 0
	for i in crown.instance_count:
		var a := TAU*i/crown.instance_count+turning
		# What it has thrown has to grow again.
		grown[i] = move_toward(grown[i],0. if i*5%crown.instance_count < away_ else 1.,dt*(5. if i*5%crown.instance_count < away_ else 1.1))
		var lick := 1.+.13*sin(age*3.1+i*2.1)+.07*sin(age*6.7+i*4.3)
		var long := size_*lick*(1.18 if i%2 else .86)*maxf(.001,grown[i])*arrived
		var out := Vector3(sin(a),cos(a),0.)
		var side_ := Vector3(cos(a),-sin(a),0.)
		var sway := .16*sin(age*2.3+i*1.7)
		var up := (out+side_*sway).normalized()
		var basis_ := Basis(up.cross(Vector3.BACK).normalized(),up,Vector3.BACK)
		crown.set_instance_transform(i,Transform3D(body.basis*basis_*Basis.from_scale(Vector3(1.10,1.05*long,1.10)*maxf(.001,minf(1.,grown[i]*2.)*arrived)),body.position+body.basis*(out*1.16+Vector3(0,0,-.30))))
	halo.visible = visible and arrived > .1
	halo_.set_shader_parameter("disc",1.34)
	halo.position = body.position+Vector3(0.,0.,-.75)
	halo.scale = Vector3.ONE*(1.+.05*sin(age*1.7)+.40*blaze)*lerpf(1.,.62,night)
	Decor.tune(halo_,{"power":(.80+1.2*blaze)*arrived*(1.-.72*night),"swell":.35+blaze,"gold":.60+.40*morning})

var turning := 0.
var grown := [1.,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.,1.]

func show_rays(_dt: float) -> void:
	var here := -1
	var near := .9
	for i in spears.size():
		var it := spears[i]
		var disc := discs[i]
		var boomed := flashes[i]
		var on := i < marks.size() and visible and act in [RAYS,PULSE,REST]
		boomed.visible = on and blown < .34 and (marks[i].state == 2 or act == RAYS)
		if boomed.visible:
			boomed.position = marks[i].at+Vector3(0.,.75,0.)
			boomed.scale = Vector3.ONE*lerpf(.4,1.25,1.-pow(1.-blown/.34,3.))
			boom.set_shader_parameter("power",1.25*(1.-smoothstep(.06,.34,blown)))
		it.visible = on and act == RAYS and blown > 5.
		disc.node.visible = it.visible
		if not it.visible:
			continue
		var ray := marks[i]
		var t := clampf((clock-ray.born)/FALL[stage],0.,1.)
		var fuse := clampf((clock-bang_at()+FUSE[stage])/FUSE[stage],0.,1.)
		disc.node.position = ray.at+Vector3(0.,.045+.001*i,0.)
		disc.paint.set_shader_parameter("progress",t if ray.state == 0 else fuse)
		disc.paint.set_shader_parameter("locked",1. if ray.state == 1 and fuse > 0. else 0.)
		disc.paint.set_shader_parameter("shown",smoothstep(0.,.12,clock-ray.born)*(.85 if ray.state == 0 else .55+.45*fuse))
		# It falls with its tip down, and trembles before it bursts.
		var drop := smoothstep(.62,1.,t)
		var shake := .05*sin(clock*51.+i)*fuse
		it.position = ray.at+Vector3(ray.lean.x*3.*(1.-drop),lerpf(9.,1.02,drop*drop),ray.lean.y*3.*(1.-drop))
		it.rotation = Vector3(PI+ray.lean.y*1.5+shake,i*1.3,ray.lean.x*1.5+shake)
		it.scale = Vector3(1.05,1.10,1.05)*(1.+.30*fuse*(.6+.4*sin(clock*24.+i)))
		it.visible = t > .45
		var d := gap_to(prey,ray.at)
		if ray.state == 0 and d < near:
			near = d
			here = i
	help.visible = act == RAYS and visible and blown > 5. and clock > .25
	if help.visible:
		help.position = haven+Vector3(0.,2.6,0.)
		help.scale = Vector3(.62,1.,.62)
		help_.set_shader_parameter("shown",[.75,1.10,1.50][stage]*smoothstep(.25,.55,clock)*(.90+.10*sin(age*5.)))
	over.visible = here >= 0
	if here >= 0:
		over.position = marks[here].at
		over.timing(clampf((clock-marks[here].born)/FALL[stage],0.,1.),true,smoothstep(0.,.15,clock-marks[here].born))
	# What it has caught, on its way back.
	for i in cinders.size():
		var it := cinders[i]
		it.visible = i < caught_.size() and visible
		if it.visible:
			var shot := caught_[i]
			var t: float = shot.age/BACK
			it.position = (shot.from as Vector3).lerp(shot.at+Vector3(0.,.25,0.),t)+Vector3(0.,1.35*sin(PI*t),0.)
			it.rotation = Vector3(age*9.,age*7.+i,0.)
			it.scale = Vector3.ONE*(.9+.5*t)
			var disc := discs[14-i]
			disc.node.visible = true
			disc.node.position = shot.at+Vector3(0.,.05,0.)
			disc.paint.set_shader_parameter("progress",t)
			disc.paint.set_shader_parameter("locked",1.)
			disc.paint.set_shader_parameter("shown",.95)

func show_rings() -> void:
	for ring in rings:
		ring.node.visible = ring.live and visible
		if ring.live:
			ring.node.position = Vector3(0.,.02,HOME.z)
			ring.paint.set_shader_parameter("radius",ring.r)
			ring.paint.set_shader_parameter("life",minf(ring.life,smoothstep(.6,1.6,ring.r)))

func show_noon(_dt: float) -> void:
	var on := act == NOON and visible
	var spots_ := act == SPOTS and visible
	glow.visible = on or spots_
	moon.visible = on
	if on:
		var ended := smoothstep(0.,.35,clock-flare_at(TIMES[stage]-1)-GLARE)
		var come := smoothstep(0.,.55,clock)*(1.-ended)
		var hot := smoothstep(0.,HEAT[stage],clock) if done == 0 else .55+.45*smoothstep(-BREAK[stage],0.,clock-flare_at(mini(done,TIMES[stage]-1)))
		var since := clock-flare_at(mini(done,TIMES[stage]-1))
		var lit := smoothstep(0.,.05,since)*(1.-smoothstep(GLARE-.10,GLARE,since)) if done < TIMES[stage] else 0.
		Decor.tune(noon,{"heat":hot,"burn":lit,"shown":come,"moon":Vector3(moon_x,STAND,MOON),"spotted":0.})
		moon.position = Vector3(moon_x,lerpf(seat.y,prey.y,(STAND-HOME.z)/maxf(1.,prey.z-HOME.z))+4.5*(1.-come),STAND)
		moon.rotation = Vector3(age*.3,age*.5+moon_x*1.5,.2)
		moon.scale = Vector3.ONE*MOON/.43*(1.+.03*sin(age*40.)*lit)
	elif spots_:
		var u := clampf(clock/FLASH[stage],0.,1.)
		var list := PackedVector4Array()
		for one in circles:
			list.append(Vector4(one.at.x,one.at.z,CIRCLE,one.left))
		Decor.tune(noon,{"heat":u*u*.8,"burn":(1.-smoothstep(.10,.55,blown)) if blown < 5. else 0.,"shown":1.,"spotted":1.,"spots":list})

func show_twin(_dt: float) -> void:
	var on := act == SHADOW and visible
	twin.visible = on and clock > .15
	if not on:
		if steps.get_instance_transform(0).origin.y > -5.:
			for i in steps.instance_count:
				gone(steps,i)
		return
	var up := smoothstep(.20,RISE,clock)*(1.-smoothstep(CHASE[stage]-.25,CHASE[stage],clock))
	var here := twin_at()
	var next := twin_at(.15)
	var way := Vector2(next.x-here.x,next.z-here.z)
	var yaw_ := atan2(way.x,way.y) if way.length() > .02 else atan2(prey.x-here.x,prey.z-here.z)
	twin_yaw = lerp_angle(twin_yaw,yaw_,.18)
	var walk := sin(age*9.)*smoothstep(.02,.15,way.length())
	# First it lies on the floor, and then it folds itself up.
	twin.position = here+Vector3(0.,1.12*up+.04*absf(walk),0.)
	twin.basis = Basis(Vector3.UP,twin_yaw)*Basis(Vector3.RIGHT,lerpf(-1.52,.10,up))*Basis(Vector3.BACK,.10*walk)*Basis.from_scale(Vector3(1.,1.,lerpf(.12,1.,up)))
	for i in steps.instance_count:
		var t: float = LAG[stage]*(i+.5)/steps.instance_count
		var spot := been(clock-t)
		var size_ := smoothstep(LAG[stage],0.,t)*.65+.35
		if clock-t < 0. or up < .05:
			gone(steps,i)
		else:
			steps.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*size_*(1.+.15*sin(age*8.-i))),spot+Vector3(0.,.03,0.)))

var twin_yaw := 0.

func show_spots() -> void:
	for i in 3:
		var one := circles[i]
		var it := pillars[i]
		it.visible = act == SPOTS and visible and clock < minf(one.off+.18,FLASH[stage]+.35)
		if it.visible:
			it.position = one.at+Vector3(0.,2.6,0.)
			# Before one goes out it flickers.
			var left: float = one.off-clock
			var shaky := 1. if left > .38 else (.35+.65*float(sin(clock*61.) > 0.) if left > 0. else 1.+left/.18)
			(it.material_override as ShaderMaterial).set_shader_parameter("shown",1.55*shaky*smoothstep(0.,.15,clock))

# Two parts of the shell fall off, and roll over the edge.
func lose_husks() -> void:
	for i in 2:
		var t: float = husk_age[i]
		var it := husks[i]
		it.visible = t < 1.6 and visible
		if it.visible:
			var s := -1. if i == 0 else 1.
			it.position = seat+Vector3(s*(.25+2.6*t),1.5*t-4.4*t*t,.4+1.1*t)
			it.rotation = Vector3(2.6*t,s*1.7*t,-s*3.1*t)

# The shell bursts, and it is only the sun after all. It turns around, looks at you, and goes to work.
func perish(t: float) -> void:
	fallen = t
	clear()
	var dt := 1./60.
	age += dt
	burst += dt
	night = move_toward(night,0.,dt*2.)
	var tremble := smoothstep(0.,.20,t)*(1.-smoothstep(.24,.28,t))
	var out := smoothstep(.255,.36,t)
	blaze = 1.2*exp(-pow((t-.27)*15.,2.))+.04*out
	scorch = blaze*.6
	seat = seat.lerp(HOME+Vector3(0.,.05,0.),.06)
	var rise := smoothstep(.70,1.,t)
	body.position = seat+Vector3(.07*sin(age*33.),.06*sin(age*29.),0.)*tremble+Vector3(0.,.18*absf(sin(age*3.2))*out*(1.-rise)+4.2*rise*rise,-5.0*rise)
	body.rotation = body.rotation*.94
	body.scale = Vector3.ONE*(1.+.10*tremble)
	parts.Jaw.rotation.x = .1+.5*tremble
	if t > .262 and not burst_open:
		burst_open = true
		burst = 0.
		burst_at = seat+Vector3(0.,0.,.6)
		parts.Body.hide()
		face.hide()
		for i in shards.size():
			shards[i].show()
	# The parts of the shell fly to all sides.
	var fly := (t-.262)*3.6
	for i in shards.size():
		var it := shards[i]
		if it.visible:
			var a := i*2.4
			var way := Vector3(cos(a),sin(a)*.9+.35,.35+.6*sin(i*1.9))
			it.position = seat+way*(1.05+3.4*fly)+Vector3(0.,-4.6*fly*fly,0.)
			it.rotation = Vector3(age*5.+i,age*4.,i)
			it.scale = Vector3.ONE*(1.5+.5*sin(i*1.3))*maxf(.001,1.-smoothstep(.9,1.5,fly))
	for i in crown.instance_count:
		if t < .25:
			continue
		gone(crown,i)
	for i in 2:
		var s := -1. if i == 0 else 1.
		var hand := hands[i]
		hand.position = hand.position.lerp(Vector3(s*2.3,-1.4 if t > .3 else seat.y-.3,.4),.05)
		hand.rotation = hand.rotation.lerp(Vector3(-1.6,0.,s*.8),.05)
		hand.scale = Vector3.ONE*maxf(.001,1.-smoothstep(.34,.48,t))
	# Who has been in there: the face comes to the front, and one golden ray after another pops out.
	core.rotation = Vector3(0.,PI*(1.-smoothstep(.36,.54,t))+.12*sin(age*2.)*out,.07*sin(age*2.6)*out)
	core.scale = Vector3.ONE*(1.+.14*out+.05*sin(age*3.2)*out)
	for i in beams.size():
		var grow := smoothstep(.40+.022*i,.47+.022*i,t)
		var it := beams[i]
		it.visible = grow > .01
		var a := TAU*i/beams.size()
		it.position = Vector3(sin(a),cos(a),0.)*1.00
		it.rotation = Vector3(0.,0.,-a+.05*sin(age*2.1+i))
		it.scale = Vector3(1.15,grow*(1.25+.18*sin(grow*PI))*(1.+.06*sin(age*3.+i)),1.15)*1.15
	halo.visible = true
	halo.position = body.position+Vector3(0.,0.,-.75)
	halo.scale = Vector3.ONE*(1.+.5*out)
	Decor.tune(halo_,{"power":.6+.25*out,"swell":.35+.35*out,"gold":1.,"disc":lerpf(1.34,1.13,out)})
	sparkle()
