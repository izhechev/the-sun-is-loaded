extends "res://chief.gd"
# Baba Marta, the second boss of the Lower World. She has two faces, and with every one of them the weather changes.
#   broom     she sweeps the snow across the yard, from the left and from the right: jump over it.
#   noose     a red and a white thread fly around you and draw together: jump when they do, or be gone before.
#   seasons   winter comes back from one side, and ice shoots up out of the snow: stand where it is spring.
#   spindles  each of them sticks in the ground behind you and pulls a thread after it. When she has thrown the last one she pulls: don't stand on a thread.
#   sneeze    she draws breath for a blizzard, and her mouth is wide open: throw the sun in. If you don't, stay in the ray of sun that wanders through the storm.
# At two thirds of her health she loses the red half of her martenitsa, and at one third the white one. With every heart there is a little less snow.
const TITLE := "Baba Marta"
const CRY := "Thaw!"
const GULLET := Vector3(.52,.46,.46)
const HOME := Vector3(0.,1.93,-2.70)
enum { BROOM = 3, NOOSE, SEASONS, SPINDLES, SNEEZE, BLIZZARD }

const SWEEPS := [3,4,5]
const PACE := [1.32,1.20,1.08]       # from one wave to the next, where you stand
const RUSH := 4.6
const FAR := 3.7                     # it begins outside of what you see
const OVER := .40
const LUMPS := 20
const LOOPS := [3,4,4]
const SHOW := [1.20,1.05,.95]
const CLOSE := .24
const WIDE := 2.15
const ROUNDS := [2,3,4]
const COME := [1.36,1.20,1.06]       # from the first snow to the ice
const EDGE := .05
const THROWS := [4,5,5]
const EACH := [.56,.50,.44]
const HOLD := [1.05,.95,.88]
const THREAD := .38
const FLIGHT := .26
const STORM := [4.4,5.0,5.6]
const LIGHT := .68
const WANDER := [1.0,1.12,1.25]
const GRACE := 1.35                  # so long you have to get into the light
const FREEZE := .55                  # and so long you can stand outside of it

var WAVE := "Snow"                    # what the countdown counts down to
var seat := HOME
var hands: Array[Node3D] = []
var arms: MultiMesh
var broom: Node3D
var waves: Array[Dictionary] = []
var drift: MultiMesh
var loop: MultiMesh
var spikes: Array[Node3D] = []
var spindles: Array[Node3D] = []
var lines: Array[Dictionary] = []
var flower: Node3D
var zone := MeshInstance3D.new()
var ray := ShaderMaterial.new()
var sunlight := OmniLight3D.new()
var turn_ := 0.                      # her head: 0 is spring, PI is winter
var mood := 0.
var done := 0
var side := 1.
var next_at := 0.
var spot := Vector3.ZERO
var hold := 1.
var snow_from := 1.                  # the snow lies on the left (1) or on the right (-1), as far as snow_edge. Her yard reads both
var snow_edge := .9
var edge_to := .5
var iced := 9.
var storm := 0.                      # and how hard it blows
var cold := 0.
var where_ := Vector3.ZERO
var drawn := 0.                      # how far the noose has closed
var whip := 9.
var hinge := {}

func _init() -> void:
	super()
	nerves = Nerves.new(72)
	cues = ["marta_breath","marta_storm"]
	arrival = 3.2
	gulp = SNEEZE
	breaths = [2.4,2.15,1.95]
	stunned = 2.2

func voice(what: String) -> String:
	return "marta_"+what

func _ready() -> void:
	build("lower/marta","marta",["Body","Head","Spring","Winter","JawS","JawW","Tassel0","Tassel1"],
		[["EyeL",.150,"5ae08a","ffd0b0","8a3a2a"],["EyeR",.150,"5ae08a","ffd0b0","8a3a2a"],["EyeL2",.150,"5ac8ff","b8d0ff","2a3a9a"],["EyeR2",.150,"5ac8ff","b8d0ff","2a3a9a"]],{"rim_tone":Vector3(1.,.90,.92)})
	parts.Winter.rotation.y = PI
	for name in ["L","R"]:
		hands.append(free_piece("Hand"+name))
	broom = free_piece("Broom")
	flower = free_piece("Snowdrop")
	flower.hide()
	arms = string("Sleeve",16)
	drift = string("Puff",LUMPS*3)
	loop = string("Cord",44)
	spikes = copies("Spike",15)
	spindles = copies("Spindle",5)
	for i in 3:
		waves.append({"x":0.,"dir":1.,"live":false,"spent":true})
	var twine := CylinderMesh.new()
	twine.top_radius = 1.
	twine.bottom_radius = 1.
	twine.height = 1.
	twine.radial_segments = 8
	twine.rings = 1
	for i in 5:
		var cord := MeshInstance3D.new()
		cord.mesh = twine
		cord.material_override = Decor.finish("Glow",{"power":1.4,"tint":Vector3(1.4,.06,.12) if i%2 == 0 else Vector3(1.1,1.05,1.05)})
		cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cord)
		cord.hide()
		lines.append({"cord":cord,"to":Vector3.ZERO,"from":Vector3.ZERO,"born":-9.,"live":false})
	var pipe := CylinderMesh.new()
	pipe.top_radius = LIGHT*1.25
	pipe.bottom_radius = LIGHT
	pipe.height = 5.2
	pipe.cap_top = false
	pipe.cap_bottom = false
	pipe.radial_segments = 40
	pipe.rings = 1
	zone.mesh = pipe
	ray.shader = preload("res://sunbeam.gdshader")
	zone.material_override = ray
	zone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(zone)
	zone.hide()
	sunlight.light_color = Color("ffc870")
	sunlight.omni_range = 4.
	add_child(sunlight)
	sunlight.hide()

func settle() -> void:
	home = HOME
	seat = HOME
	turn_ = PI
	mood = 1.
	storm = 0.
	snow_from = 1.
	body.scale = Vector3.ONE
	flower.hide()
	for thing in hands+[broom]:
		thing.show()

func leave() -> void:
	super()
	flower.hide()
	for thing in hands+[broom]:
		thing.hide()
	for i in 16:
		gone(arms,i)

func clear() -> void:
	for wave in waves:
		wave.live = false
		wave.spent = true
	for thing in spikes+spindles:
		thing.hide()
	for line in lines:
		line.live = false
		line.cord.hide()
	zone.hide()
	sunlight.hide()
	iced = 9.
	whip = 9.
	if drift:
		for i in drift.instance_count:
			gone(drift,i)
		for i in loop.instance_count:
			gone(loop,i)

func trim() -> void:
	if parts.has("Tassel1"):
		parts.Tassel0.visible = stage < 1
		parts.Tassel1.visible = stage < 2

func loses(index: int) -> Vector3:
	return parts["Tassel%d" % index].global_position+Vector3(0,-.3,.2)

func center() -> Vector3:
	return body.position+Vector3(0.,.30,.10)

func radii() -> Vector3:
	return Vector3(1.05,1.55,.82) if age > arrival-1.2 else Vector3.ZERO

func crest() -> Vector3:
	return body.position+Vector3(-1.25,1.85,.4)

func mouth() -> Vector3:
	return parts.Head.global_position+Vector3(0.,-.36,.70)

func warning() -> float:
	match act:
		NOOSE:
			return clampf(clock/hold,0.,1.)
		SEASONS:
			return clampf(clock/COME[stage],0.,1.) if iced > 5. else -1.
		SPINDLES:
			return clampf((clock-pull_at()+HOLD[stage])/HOLD[stage],0.,1.) if done >= THROWS[stage] and whip > 5. else -1.
		SNEEZE:
			return breath_drawn()
	return -1.

func deck() -> Array:
	return [BROOM,NOOSE,SEASONS,SPINDLES,SNEEZE]

# Which face she makes for it.
func cold_one() -> bool:
	return act in [BROOM,SEASONS,SNEEZE,BLIZZARD,ROAR] or act == REST and stage == 0 or age < arrival-1.2

func begin(viewer: Vector3) -> void:
	done = 0
	WAVE = "Noose" if act == NOOSE else "Snow"
	match act:
		BROOM:
			side = 1. if rng.randf() < .5 else -1.
			next_at = .50
			made.emit("marta_turn")
		NOOSE:
			made.emit("marta_hum")
			throw_loop(viewer)
		SEASONS:
			made.emit("marta_turn")
			change(viewer)
		SPINDLES:
			made.emit("marta_hum")
		SNEEZE:
			made.emit("marta_breath")

func perform(dt: float, viewer: Vector3, height: float) -> void:
	match act:
		BROOM:
			if done < SWEEPS[stage]:
				if clock >= next_at:
					sweep(viewer)
			elif not waves.any(func(wave: Dictionary) -> bool: return wave.live):
				rest()
		NOOSE:
			tighten(viewer,height)
		SEASONS:
			freeze_over(dt,viewer)
		SPINDLES:
			spin(dt,viewer)
		SNEEZE:
			if clock >= breaths[stage]:
				hushed.emit()
				go(BLIZZARD)
				fired.emit()
				cold = 0.
				where_ = Vector3(viewer.x,0.,viewer.z)
				# The ray never wanders to where you already are.
				var longest := -1.
				for i in 8:
					var kept := hold
					hold = rng.randf()*TAU
					var away := 0.
					for k in 12:
						away += float(beam_at(GRACE+.25*k).distance_to(where_) > LIGHT+.1)
					if away > longest:
						longest = away
					else:
						hold = kept
				made.emit("marta_storm")
		BLIZZARD:
			blow(dt,viewer)

func meanwhile(dt: float, viewer: Vector3, height: float) -> void:
	for i in waves.size():
		if waves[i].live:
			run(i,dt,viewer,height)
	storm = move_toward(storm,1. if act == BLIZZARD and clock < STORM[stage]-.3 else 0.,dt*2.4)
	iced += dt
	whip += dt
	if act != SEASONS:
		# Between two attacks there is as much snow as there is health.
		if snow_from < 0.:
			snow_edge = move_toward(snow_edge,-3.,dt*6.)
			if snow_edge <= -3.:
				snow_from = 1.
		else:
			snow_edge = lerpf(snow_edge,lerpf(.95,-1.05,1.-hearts/float(maxi(1,most))),1.-exp(-dt*2.5))

# --- Broom ---

func sweep(viewer: Vector3) -> void:
	var wave := waves[done%waves.size()]
	wave.dir = side
	wave.x = -side*FAR
	wave.live = true
	wave.spent = false
	done += 1
	made.emit("marta_sweep")
	# The next one comes from the other side, most of the time, and gets to you a while after this one.
	var there: float = clock+(viewer.x*side+FAR)/RUSH
	side = -side if rng.randf() < .75 else side
	next_at = maxf(clock+.35,there+PACE[stage]-(viewer.x*side+FAR)/RUSH)

func run(i: int, dt: float, viewer: Vector3, height: float) -> void:
	var wave := waves[i]
	var before: float = wave.x
	wave.x += wave.dir*RUSH*dt
	if not wave.spent and (viewer.x-before)*wave.dir >= 0. and (viewer.x-wave.x)*wave.dir <= 0.:
		wave.spent = true
		land(height < OVER)
	if absf(wave.x) > FAR and wave.x*wave.dir > 0.:
		wave.live = false
		for k in LUMPS:
			gone(drift,i*LUMPS+k)
		return
	for k in LUMPS:
		var z := -2.0+k*.58
		var grow := smoothstep(FAR,FAR-.7,absf(wave.x))
		var roll_ := Basis(Vector3.BACK,-wave.dir*age*6.+k)*Basis(Vector3.UP,k*1.7)
		drift.set_instance_transform(i*LUMPS+k,Transform3D(Basis.from_scale(Vector3(1.15,1.0+.18*sin(age*13.+k*1.9),1.15)*maxf(.01,grow))*Basis(Vector3.UP,k*1.7+age*wave.dir),Vector3(wave.x+.20*sin(z*1.3+age*3.),.04+.10*absf(sin(age*9.+k)),z)))

func wave_eta(viewer: Vector3) -> float:
	if act == NOOSE:
		return maxf(0.,hold+CLOSE-clock)
	var soonest := 99.
	for wave in waves:
		if wave.live and not wave.spent:
			soonest = minf(soonest,(viewer.x-wave.x)*wave.dir/RUSH)
	return maxf(0.,soonest) if soonest < 90. else -1.

# --- Noose ---

func throw_loop(viewer: Vector3) -> void:
	clock = 0.
	spot = Vector3(viewer.x,0.,viewer.z)
	hold = SHOW[stage]+rng.randf_range(0.,.30)
	made.emit("marta_loop")

func tighten(viewer: Vector3, height: float) -> void:
	if clock < hold+CLOSE:
		if clock >= hold and clock-1./60. < hold:
			made.emit("marta_pull")
		return
	done += 1
	land(Vector2(viewer.x-spot.x,viewer.z-spot.z).length() < WIDE and height < OVER)
	if act != NOOSE or not alive:
		return
	if done >= LOOPS[stage]:
		rest()
	else:
		throw_loop(viewer)
		marked.emit()

# --- Seasons ---

func change(viewer: Vector3) -> void:
	clock = 0.
	iced = 9.
	snow_from = 1. if rng.randf() < .5 else -1.
	if snow_from*viewer.x > .55:
		snow_from = -snow_from
	edge_to = clampf(snow_from*viewer.x+rng.randf_range(.55,1.0),-.95,.95)
	snow_edge = -2.8
	made.emit("marta_frost")

func freeze_over(_dt: float, viewer: Vector3) -> void:
	var wait: float = COME[stage]
	snow_edge = lerpf(-2.8,edge_to,smoothstep(0.,.42,clock)) if iced > 5. else lerpf(edge_to,-2.8,smoothstep(.40,.60,iced))
	if clock < wait:
		return
	if iced > 5.:
		iced = 0.
		done += 1
		made.emit("marta_ice")
		grow_ice(viewer)
		land(snow_from*viewer.x < edge_to-EDGE)
		if act != SEASONS or not alive:
			return
	if iced >= .62:
		if done >= ROUNDS[stage]:
			rest()
		else:
			change(viewer)
			marked.emit()

func grow_ice(viewer: Vector3) -> void:
	for i in spikes.size():
		var it := spikes[i]
		var x := edge_to-.35-fposmod(i*.618,1.)*(edge_to+3.2)
		var z := lerpf(.4,viewer.z-1.1,fposmod(i*.382+.1,1.))
		it.position = Vector3(x*snow_from,0.,z)
		it.rotation.y = i*1.9
		it.show()

# --- Spindles ---

func pull_at() -> float:
	return .40+(THROWS[stage]-1)*EACH[stage]+FLIGHT+HOLD[stage]

func spin(_dt: float, viewer: Vector3) -> void:
	if done < THROWS[stage]:
		if clock >= .40+done*EACH[stage]:
			var line := lines[done]
			var hand := hands[done%2].position
			line.from = Vector3(clampf(hand.x,-1.3,1.3),2.0,-1.35)
			line.to = Vector3(viewer.x,.10,viewer.z+.35)
			line.born = clock
			line.live = true
			done += 1
			made.emit("marta_spindle")
		return
	if clock >= pull_at() and whip > 5.:
		whip = 0.
		made.emit("marta_snap")
		land(on_thread(viewer))
		if act != SPINDLES or not alive:
			return
	if whip < 5. and whip >= .45:
		rest()

# How far you are from the nearest thread.
func near_thread(viewer: Vector3) -> float:
	var least := 9.
	for line in lines:
		if line.live:
			var x: float = line.from.x+(line.to.x-line.from.x)*(viewer.z-line.from.z)/maxf(.1,line.to.z-line.from.z)
			least = minf(least,absf(viewer.x-x))
	return least

func on_thread(viewer: Vector3) -> bool:
	return near_thread(viewer) < THREAD

# --- Blizzard ---

func beam_at(t: float) -> Vector3:
	var w: float = WANDER[stage]
	return Vector3(.95*sin(w*t+hold),0.,6.6+1.15*sin(w*.71*t+hold*1.7))

func blow(dt: float, viewer: Vector3) -> void:
	# It starts not too far from you.
	var goal := beam_at(clock)
	var near := smoothstep(.2,2.2,clock)
	var first := where_+(goal-where_).limit_length(1.15)
	spot = first.lerp(goal,near)
	var inside := Vector2(viewer.x-spot.x,viewer.z-spot.z).length() < LIGHT
	if clock > GRACE and clock < STORM[stage]-.35:
		cold = maxf(0.,cold-dt*2.) if inside else cold+dt
		if cold > FREEZE:
			cold = 0.
			made.emit("marta_frozen")
			land(true)
			if act != BLIZZARD or not alive:
				return
	if clock >= STORM[stage]:
		if taken == 0:
			land(false)
		zone.hide()
		sunlight.hide()
		rest()

# --- What it tells you ---

func instruction(viewer: Vector3) -> String:
	match act:
		CHOKE:
			return "She melts   ·   Keep throwing"
		BROOM:
			var eta := wave_eta(viewer)
			return "!Jump over the snow!" if eta >= 0. and eta < .50 else "Get ready to jump"
		NOOSE:
			return "!Jump!" if clock > hold-.20 else "It will draw together   ·   Get ready to jump"
		SEASONS:
			if iced < 5.:
				return ""
			return "Stay in the spring" if snow_from*viewer.x > edge_to+.05 else "!To the %s, where it is spring!" % ("right" if snow_from > 0. else "left")
		SPINDLES:
			if done < THROWS[stage]:
				return "Remember where the threads are"
			return "!Off the threads!" if near_thread(viewer) < THREAD+.06 and whip > 5. else "Stay here"
		SNEEZE:
			return "Throw the sun into her mouth!"
		BLIZZARD:
			return "Stay in the sun" if Vector2(viewer.x-spot.x,viewer.z-spot.z).length() < LIGHT else "!Into the ray of sun!"
	return "Aim for Baba Marta" if age > arrival-.4 else ""

# --- What you see ---

func figure(dt: float) -> void:
	var angry := 0.
	var bite := 0.
	var at := HOME+Vector3(.12*sin(age*.6),.05+.05*sin(age*1.15),0.)
	var time := .36
	var lean := .04
	var turn := 0.
	var idle := 1. if act == REST else 0.
	var goal: Array[Vector3] = [at+Vector3(-1.32,-.38+.07*sin(age*1.05),.72),at+Vector3(1.30,-.30+.05*sin(age*1.2),.70)]
	var twist_: Array[Vector3] = [Vector3(-.10,.25,.20+.08*sin(age*.9)),Vector3(-.10,-.15,-.10)]
	var quick := .18
	var stick := Vector3(.06,0.,-.10+.04*sin(age*1.2))              # how she holds the broom
	var sway := 0.
	match act:
		BROOM:
			angry = .8
			lean = .12
			var since := clock-(next_at if done == 0 else 0.)
			# The broom goes from one side to the other, and the snow goes with it.
			var beat := 0.
			for wave in waves:
				if wave.live:
					beat = maxf(beat,1.-absf(wave.x+wave.dir*1.6)/2.4) if beat == 0. else beat
					sway = clampf(wave.x*.55,-1.7,1.7) if absf(wave.x) < FAR else sway
			quick = .10
			goal[1] = at+Vector3(sway*.75,-.10,1.10)
			goal[0] = at+Vector3(sway*.60-.15,.55,.95)
			twist_[1] = Vector3(-.4,0.,sway*.3)
			stick = Vector3(-.35,0.,sway*.55)
			turn = sway*.16
			bite = .3
		NOOSE:
			var u := clampf(clock/hold,0.,1.)
			var pull := smoothstep(hold-.04,hold+CLOSE*.6,clock)
			angry = .4+.4*pull
			bite = .25+.4*pull
			lean = .10-.24*pull
			for i in 2:
				var s := -1. if i == 0 else 1.
				var a := age*5.+i*PI
				goal[i] = at+Vector3(s*(.95+.28*cos(a)*(1.-pull)),.75+.28*sin(a)*(1.-pull)-.45*pull,1.0-.55*pull)
				twist_[i] = Vector3(-.5,s*.3,-s*.2)
			quick = .08
			sway = u*0.
		SEASONS:
			angry = .9
			bite = .35+.4*float(iced < .3)
			lean = -.08+.35*smoothstep(COME[stage]-.18,COME[stage],clock)*float(iced > 5.)+.30*(1.-smoothstep(0.,.5,iced))*float(iced < 5.)
			var up := smoothstep(0.,.35,clock)*(1.-smoothstep(COME[stage]-.10,COME[stage],clock)) if iced > 5. else 0.
			goal[0] = at+Vector3(-1.30-snow_from*.15,.45+1.15*up,.75)
			goal[1] = at+Vector3(1.30-snow_from*.15,.45+1.15*up,.75)
			twist_[0] = Vector3(-.3,.2,.3)
			twist_[1] = Vector3(-.3,-.2,-.3)
			turn = -snow_from*.22
			quick = .09
			stick = Vector3(-.2,0.,-.45*up)
		SPINDLES:
			angry = .5
			bite = .25
			for i in 2:
				var s := -1. if i == 0 else 1.
				var t: float = clock-.40-(done-1)*EACH[stage]
				var mine := done > 0 and (done-1)%2 == i
				var cast := exp(-maxf(0.,t)*7.) if mine else 0.
				goal[i] = at+Vector3(s*1.12,.55+.25*float(not mine)-.45*cast,.85+.55*cast)
				twist_[i] = Vector3(-.7+.5*cast,s*.2,-s*.2)
			if done >= THROWS[stage]:
				var pull := 1. if whip < 5. else 0.
				var shake := smoothstep(pull_at()-HOLD[stage],pull_at(),clock)
				lean = .06-.30*pull
				bite = .3+.5*pull
				for i in 2:
					var s := -1. if i == 0 else 1.
					goal[i] = at+Vector3(s*.95,.35+.95*pull+.05*shake*sin(clock*41.+i),1.05-.75*pull)
			quick = .08
		SNEEZE:
			var breath := smoothstep(0.,breaths[stage]*.9,clock)
			angry = .6+.4*breath
			bite = .55+.45*breath
			lean = -.10-.24*breath+.02*sin(clock*24.)*breath
			at += Vector3(0.,.10*breath,-.10*breath)
			for i in 2:
				var s := -1. if i == 0 else 1.
				goal[i] = at+Vector3(s*(1.20+.25*breath),.35+.55*breath,.35)
				twist_[i] = Vector3(-.4,s*.3,-s*.5)
			quick = .12
		BLIZZARD:
			angry = 1.
			bite = .85*storm+.1
			lean = .26*storm+.03*sin(clock*21.)*storm
			for i in 2:
				var s := -1. if i == 0 else 1.
				goal[i] = at+Vector3(s*.72,.62+.03*sin(clock*23.+i),1.05)
				twist_[i] = Vector3(-.5,s*1.1,-s*.2)
			quick = .10
		CHOKE:
			var cough := maxf(0.,sin(clock*7.6))*exp(-clock*.6)
			lean = .26+.20*cough
			at += Vector3(0,-.20-.08*cough,.10)
			bite = .35+.6*cough
			for i in 2:
				var s := -1. if i == 0 else 1.
				goal[i] = at+Vector3(s*.55,.70+.08*cough,.85)
				twist_[i] = Vector3(-.4,s*1.2,-s*.4)
			quick = .16
		ROAR:
			var up := smoothstep(0.,.22,clock)*(1.-smoothstep(1.10,1.45,clock))
			at.y += .22*up
			lean = -.24*up
			bite = up
			angry = 1.
			goal[0] = at+Vector3(-1.4,1.0*up,.55)
			goal[1] = at+Vector3(1.4,1.05*up,.55)
	nerves.advance(dt,angry*.85,bite)
	if act == CHOKE:
		nerves.pain = .1
	# She comes gliding around the corner of her house, sweeping.
	var come := smoothstep(.1,arrival-1.3,age)
	var off := Vector3(-4.2,.10*absf(sin(age*3.4)),-2.6)*(1.-come)
	at += off
	seat = follow("seat",at,time,dt)
	var flinch := nerves.ease_to("flinch",smoothstep(0.,.12,hurt),.09 if hurt > 0. else .34,dt)
	var to := prey-seat
	var heading := nerves.ease_to("heading",clampf(atan2(to.x,maxf(.6,to.z)),-.6,.6)+turn,.30,dt)
	var bow := nerves.ease_to("lean",lean,.12,dt)
	var breath_ := sin(age*1.15)
	body.position = seat+Vector3(0.,0.,-.12*flinch)
	body.scale = Vector3(1.+.010*breath_,1.-.010*breath_,1.+.010*breath_)
	body.rotation = Vector3(bow*.45-.08*flinch,heading*.45,.025*sin(age*.8)+nerves.cock*.2*idle)
	# Whichever face she needs, she turns it to the front, and once around too far.
	var want := PI if cold_one() else 0.
	mood = move_toward(mood,want/PI,dt*4.2)
	turn_ = PI*(mood*mood*(3.-2.*mood))+.22*sin(mood*PI)*signf(want-1.)
	parts.Head.rotation = Vector3(0.,turn_+heading*.45,0.)
	# Before she sneezes, her mouth is so wide open that a sun fits in.
	var gape := nerves.ease_to("gape",1. if act in [SNEEZE,BLIZZARD] else 0.,.22,dt)
	var nod := -bow*.35-.16*flinch+.04*sin(age*1.05)-.20*gape
	var tilt := nerves.cock*1.3*(1.-.6*nerves.rage)+.05*sin(age*.7)
	parts.Head.rotation = (Basis(Vector3.RIGHT,nod)*Basis(Vector3.BACK,tilt)*Basis(Vector3.UP,turn_+heading*.45)).get_euler()
	parts.Head.position = Vector3(0.,1.02+.02*breath_,.04)
	parts.JawS.rotation.x = .03+.55*nerves.jaw*(1.-mood)+.03*sin(age*1.6)
	parts.JawW.rotation.x = lerpf(.03+.62*nerves.jaw*mood,.35,gape)+.03*sin(age*1.5)
	parts.JawW.position = Vector3(0.,-.24,.02).lerp(Vector3(0.,-.45,.22),gape)
	for i in 2:
		var tassel: Node3D = parts["Tassel%d" % i]
		tassel.rotation = Vector3(-bow*.5+.10*sin(age*1.7+i),0.,.14*sin(age*1.3+i*1.2)-body.rotation.z*2.)
	for i in 2:
		var hand := hands[i]
		hand.position = follow("hand%d" % i,goal[i]+off,quick,dt)
		hand.rotation = follow("turn%d" % i,twist_[i],.12,dt)
		var s := -1. if i == 0 else 1.
		var root := body.to_global(Vector3(s*.72,.14,.02))
		var wrist := hand.to_global(Vector3(.03*s,-.40,0.))
		thread(arms,i*8,8,root,(root+wrist)*.5+Vector3(s*.26,-.24,-.05),wrist,1.,.26)
	# The broom is in her right hand, and in spring it leans against the house.
	var held := act not in [NOOSE,SPINDLES,SNEEZE,BLIZZARD,CHOKE]
	var grip := nerves.ease_to("held",1. if held else 0.,.10,dt)
	var b := follow("stick",stick,.09,dt)
	broom.position = hands[1].position.lerp(Vector3(2.55,1.95,-3.15),1.-grip)+Vector3(0.,.05,.05)
	broom.rotation = b.lerp(Vector3(-.10,0.,-.16),1.-grip)
	lasso()
	ice_and_thread(dt)
	light_up()

# The two threads around you, first at the height of your waist, and then around your feet.
func lasso() -> void:
	if act != NOOSE:
		if loop.get_instance_transform(0).origin.y > -5.:
			for i in loop.instance_count:
				gone(loop,i)
		return
	var come := smoothstep(0.,.28,clock)
	var pull := smoothstep(0.,CLOSE,clock-hold)
	var r := lerpf(lerpf(4.2,WIDE,come),.30,pull)
	var y := lerpf(lerpf(2.6,1.05+.05*sin(age*7.),come),.18,pull)
	var n := loop.instance_count
	# It turns slowly around you, and a little further when it draws together. Red and white that run past any faster would be more than three
	# flashes a second (see curtain.gdshader).
	var turn := .55*age+.5*pull
	for i in n:
		var a := TAU*i/n+turn
		var wave := .10*sin(a*3.+age*6.)*(1.-pull)
		var p := Vector3(spot.x+(r+wave)*cos(a),y+.12*sin(a*2.+age*5.)*(1.-pull),spot.z+(r+wave)*sin(a))
		var way := Vector3(-sin(a),0.,cos(a))
		loop.set_instance_transform(i,Transform3D(along(way)*Basis(Vector3.BACK,i*PI)*Basis.from_scale(Vector3(.95,.95,TAU*r/n/.27)),p))

func ice_and_thread(_dt: float) -> void:
	for i in spikes.size():
		var it := spikes[i]
		if it.visible:
			var up := smoothstep(0.,.07,iced)*(1.+.25*exp(-iced*9.)*sin(iced*40.))*(1.-smoothstep(.40,.60,iced))
			it.scale = Vector3(1.1,maxf(.01,up)*(.8+.35*fposmod(i*.7,1.)),1.1)*(1.+.2*fposmod(i*.37,1.))
			if iced > .62:
				it.hide()
	for i in lines.size():
		var line := lines[i]
		var cord: MeshInstance3D = line.cord
		var spindle := spindles[i]
		cord.visible = line.live and visible and act == SPINDLES
		spindle.visible = cord.visible
		if not cord.visible:
			continue
		var t := clampf((clock-line.born)/FLIGHT,0.,1.)
		var hand := hands[i%2].position+Vector3(0.,.10,.10)
		var end: Vector3 = (line.from as Vector3).lerp(line.to,t)+Vector3(0.,.5*sin(PI*t),0.)
		var taut := smoothstep(pull_at()-HOLD[stage],pull_at(),clock)
		var up := 0.
		if whip < 5.:
			# It flies back to her hand.
			up = smoothstep(0.,.10,whip)
			end = end.lerp(hand,smoothstep(0.,.26,whip))
		var buzz := Vector3(sin(age*61.+i*2.),cos(age*53.+i),0.)*.030*taut
		var a: Vector3 = hand
		var way := end+buzz-a
		var y := way.normalized()
		var x := y.cross(Vector3.BACK).normalized()
		var fat := .020+.022*taut+.02*up
		cord.transform = Transform3D(Basis(x*fat,way,x.cross(y)*fat),(a+end+buzz)*.5)
		(cord.material_override as ShaderMaterial).set_shader_parameter("power",1.1+1.4*taut)
		spindle.position = end
		spindle.basis = along(way)*Basis(Vector3.BACK,age*(22. if t < 1. else 0.))
		spindle.scale = Vector3.ONE*(1.15 if whip > 5. else maxf(.01,lerpf(1.15,.55,smoothstep(0.,.05,whip))*(1.-smoothstep(.15,.40,whip))))

func light_up() -> void:
	var on := act == BLIZZARD and clock > .15
	zone.visible = on and visible
	sunlight.visible = zone.visible
	if on:
		var shown := smoothstep(.15,.6,clock)*(1.-smoothstep(STORM[stage]-.3,STORM[stage],clock))
		zone.position = spot+Vector3(0.,2.6,0.)
		ray.set_shader_parameter("shown",shown*1.25)
		sunlight.position = spot+Vector3(0.,2.2,0.)
		sunlight.light_energy = 2.6*shown

# Her head turns faster and faster, from one season to the other. Then she melts, and where she stood a snowdrop comes up.
func perish(t: float) -> void:
	fallen = t
	clear()
	var dt := 1./60.
	age += dt
	burst += dt
	storm = move_toward(storm,0.,dt*3.)
	var spin_ := smoothstep(0.,.45,t)
	var melt := smoothstep(.34,.66,t)
	turn_ += dt*(3.+26.*spin_)*(1.-smoothstep(.62,.70,t))
	seat = seat.lerp(HOME,.05)
	body.position = Vector3(seat.x+.06*sin(age*19.)*spin_*(1.-melt),lerpf(seat.y,.10,melt),lerpf(seat.z,-1.9,melt))
	body.scale = Vector3(1.+.55*melt,maxf(.02,1.-.97*melt),1.+.55*melt)*maxf(.001,1.-smoothstep(.74,.90,t))
	body.rotation = Vector3(0.,body.rotation.y*.95,.05*sin(age*11.)*(1.-melt))
	parts.Head.rotation = Vector3(0.,turn_,0.)
	parts.JawS.rotation.x = .5
	parts.JawW.rotation.x = .5
	snow_from = 1.
	snow_edge = lerpf(snow_edge,-9.,.03)
	for k in 16:
		gone(arms,k)
	for i in 2:
		var s := -1. if i == 0 else 1.
		var hand := hands[i]
		hand.position = hand.position.lerp(Vector3(s*(1.1+.6*melt),lerpf(2.0,.12,melt),-1.4),.10)
		hand.rotation = hand.rotation.lerp(Vector3(-1.4,0.,s*.4),.08)
		hand.scale = Vector3.ONE*maxf(.001,1.-smoothstep(.70,.86,t))
	broom.position = broom.position.lerp(Vector3(2.3,.16,-1.0),.06)
	broom.rotation = broom.rotation.lerp(Vector3(-1.45,.5,0.),.05)
	broom.scale = Vector3.ONE*maxf(.001,1.-smoothstep(.86,.98,t))
	var grow := smoothstep(.62,.92,t)
	flower.visible = grow > .01
	flower.position = Vector3(0.,0.,-1.75)
	flower.scale = Vector3(grow,grow*(1.+.12*sin(grow*PI*2.)),grow)*1.7
	flower.rotation = Vector3(0.,.4*sin(age*.9),.06*sin(age*1.7))
	if t > .64 and burst > 2.:
		burst = 0.
		burst_at = Vector3(0.,1.0,-1.6)
	sparkle()
