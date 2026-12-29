extends Node3D
# What the treasures from the trophy on (items.gd) do in a room. How much stronger they make you while something is true is counted in health.gd,
# and what they are worth to a shopkeeper in shop.gd. Whatever happens because you throw, hit, dodge or get hit happens here.
const Items := preload("res://items.gd")
const Health := preload("res://health.gd")
const Goods := preload("res://goods.gd")
const Footwork := preload("res://footwork.gd")
const Weapon := preload("res://weapon.gd")

const LOAD := 3.           # so long the panel lies in the sun
const REST := .30          # so long you have to stand still for the flower
const MOON := 20.
const CUCKOO := 15.
const STOP := 1.5
const TRAIN := 12.
const RIDE := 1.30
const PEACE := 4.          # the duck
const SICK := 1.0          # after this the garlic works
const DASH := 1.85         # how far the skateboard goes, and how long you wait for the next one
const WAIT := 2.4
const DRILLS := 2          # so many hits in a row count
const LOW := .12           # whoever has less than this goes out, and a boss with less than this
const LOW_BOSS := .04
const RAILS := 5.2

var game: Node3D
var h: Health:
	get:
		return game.health
var rested := 0.           # since your last throw
var still := 0.            # how long you have been standing
var place := Vector3.ZERO  # and where
var same := -1             # whom you have hit last, and how often in a row
var streak := 0.
var found := false         # this throw has hit somebody
var tens := {}             # hits since something last happened, by item
var painted := {}          # whom you have hit in this room
var safe := 0.
var bird := CUCKOO
var rails := TRAIN*.4      # until the train comes
var ride := -1.            # and since it came
var run_over := {}
var sick := -1.
var snapped := false       # the trap of this room
var peace := 0.
var quiet := 0.            # until there can be lightning again
var daze: Array[float] = [0.,0.,0.,0.]
var throws := 0
var stray := -1            # whom the second throw flies to
var wing := 0              # and which of the throws that is
var landings := 0
var rolling := 0.          # until the board is ready again
var falling: Array[int] = []   # who has fallen and takes somebody along
var toys := {}
var age := 0.
var stars: MultiMeshInstance3D
var touch_at := Vector3.ZERO   # where your weapon was when it hit

func _init() -> void:
	name = "Charms"

# Something from your bag that stands in the room. It is made when it is first needed.
func toy(item: int, size := 1.) -> Node3D:
	if not toys.has(item):
		var it := Goods.make(item)
		it.scale = Vector3.ONE*size
		add_child(it)
		it.hide()
		toys[item] = it
	return toys[item]

func living() -> Array:
	return range(game.cast.size()).filter(func(i: int) -> bool: return game.left_in(i) > 0)

# So many hits, small ones for less. With two of a kind it takes half as many.
func every(item: int, many: float, weight := 1.) -> bool:
	if h.count(item) == 0:
		return false
	tens[item] = tens.get(item,0.)+weight*h.count(item)
	if tens[item] < many-.001:
		return false
	tens[item] = fmod(tens[item],many)
	return true

func shout(words: String, long := .8) -> void:
	game.feedback = words
	game.feedback_left = long

# --- A new room ---

func arrive() -> void:
	painted.clear()
	falling.clear()
	run_over.clear()
	same = -1
	streak = 0.
	safe = 0.
	ride = -1.
	rails = TRAIN*.4
	bird = CUCKOO
	rested = 0.
	still = 0.
	rolling = 0.
	stray = -1
	snapped = false
	daze.fill(0.)
	for it in toys.values():
		it.hide()
	var fight := not living().is_empty()
	peace = PEACE*h.count(Items.DUCK) if fight and not h.again() else 0.
	sick = SICK if fight and not h.again() and h.count(Items.GARLIC) else -1.
	snapped = not fight or h.again()
	if h.again():
		# What works once in every room doesn't work again because you have been outside.
		h.stopped = h.count(Items.UMBRELLA)
		h.moon = MOON/h.count(Items.LITTLE_MOON) if h.count(Items.LITTLE_MOON) else 0.
		shout("The door fell shut behind you",1.8)
	if fight and h.level == Health.ECLIPSE and h.charges(Items.HELMET) > 0:
		h.own(Items.SHIELD,2*h.charges(Items.HELMET))
		h.used[Items.HELMET] = h.count(Items.HELMET)
		game.foley.play("helmet",1.,.9)
	if peace > 0.:
		game.breath = maxf(game.breath,peace)
		if game.boss():
			game.chief().pause += peace
	if h.unwrapped:
		for item in h.unwrapped:
			game.honours.collect("found",item)
		game.trophy.present(h.unwrapped[0],h.count(h.unwrapped[0]))
		game.foley.play("unwrap",1.,.5)
		h.unwrapped = []

# --- What you do ---

# A throw leaves your hand. Every third one may bring another that flies to somebody else.
func thrown(pointer: Vector2) -> void:
	if h.charged and rested < LOAD:
		h.charged = false
	rested = 0.
	if not found:
		# Whoever misses starts over.
		streak = 0.
	found = false
	stray = -1
	if h.count(Items.BOOMERANG):
		throws += h.count(Items.BOOMERANG)
		if throws >= 3:
			throws %= 3
			var others := living()
			if others.size() > 1:
				others.sort_custom(func(a: int, b: int) -> bool: return game.camera.unproject_position(game.center_of(a)).distance_to(pointer) > game.camera.unproject_position(game.center_of(b)).distance_to(pointer))
			if others:
				stray = others[0]

func stray_at() -> Vector3:
	return game.center_of(stray)

# What this one hit has on top, in edges.
func sharpen(i: int) -> float:
	var more := 0.
	if game.boss():
		more += 2*h.count(Items.TROPHY)
	if painted.has(i):
		more += h.count(Items.PAINT)
	if same == i:
		more += h.count(Items.DRILL)*minf(DRILLS,floorf(streak+.001))
	more += h.count(Items.BOWLING)*game.struck.keys().filter(func(j: int) -> bool: return j != i).size()
	if h.count(Items.ICE_CREAM) and (game.sticky[i] > 0. or game.chill[i] > 0. or daze[i] > 0.):
		more += 2*h.count(Items.ICE_CREAM)
	if h.count(Items.DARTBOARD) and middle(i):
		more += h.count(Items.DARTBOARD)
		game.foley.play("dart")
	if h.count(Items.SLOTS) and randf() < 1/6.:
		more += 5*h.count(Items.SLOTS)
		game.foley.play("jackpot")
	return more

# Seen from where you stand.
func middle(i: int) -> bool:
	var off: Vector3 = touch_at-game.center_of(i)
	var size: Vector3 = game.girth_of(i)
	return Vector2(off.x/maxf(.1,size.x),off.y/maxf(.1,size.y)).length() < .40

# After a hit.
func landed(i: int, weight: float) -> void:
	# What a whole throw is worth counts once, however many suns there are in it.
	var first := not found
	found = true
	painted[i] = true
	if same == i:
		streak += weight
	else:
		same = i
		streak = weight
	if first and every(Items.LUCKY_CAT,5.):
		game.foley.play("coin_cat")
		game.make_pickup(Items.COIN,game.center_of(i),Vector3(clampf(game.center_of(i).x,-1.4,1.4)*.8,0.,game.spawn.z+3.3))
	if game.left_in(i) == 0 or h.depleted():
		return
	if every(Items.ICE_CREAM,5.,weight):
		if game.sticky[i] <= 0.:
			game.foley.play("honey",1.25)
		game.sticky[i] = maxf(game.sticky[i],2.)
	if first and every(Items.GLOVE,5.):
		knock_out(i,.5 if game.boss() else 1.2)
	var most: int = Health.full(game.cast[i],game.cast.size(),h.day)
	var low: float = most*(minf(LOW_BOSS*h.count(Items.SNUFFER),.16) if game.boss() else minf(LOW*h.count(Items.SNUFFER),.48))
	if low > 0. and game.left_in(i) <= low:
		game.foley.play("snuff")
		h.wound(game.left_in(i),i)

# It stands there and sees stars.
func knock_out(i: int, long: float) -> void:
	daze[i] = maxf(daze[i],long)
	game.foley.play("knock_out")

# Somebody is down. The next one follows when this is over (advance), because they fall in the middle of a hit.
func felled(i: int) -> void:
	if h.count(Items.DOMINO):
		falling.append(i)

func hurt(i: int, much: float) -> void:
	if h.depleted() or game.left_in(i) == 0:
		return
	if game.boss():
		game.chief().hit_on(0)
	game.flinch(i)
	h.wound(h.times(much),i)
	if game.left_in(i) == 0:
		game.bell.play()

func hurt_all(much: float) -> void:
	for i in living():
		hurt(i,much)

# --- What they do to you ---

# Something that keeps a blow away before your umbrella or a shield has to. `by` is whoever it came from, or below zero.
func ward(by: int) -> bool:
	if safe > 0.:
		shout("Soft!")
		game.foley.play("pillow")
		return true
	if h.count(Items.MIRROR) and randf() < 1.-pow(.75,h.count(Items.MIRROR)):
		shout("Bounced off!")
		game.foley.play("mirror_back")
		if by >= 0 and game.left_in(by) > 0:
			game.spark.jump(game.camera.to_global(Vector3(0,-.2,-.8)),game.center_of(by))
			hurt(by,2.)
		return true
	if h.count(Items.LITTLE_MOON) and h.moon <= 0.:
		h.moon = MOON/h.count(Items.LITTLE_MOON)
		shout("The moon took it!")
		game.foley.play("moon_block")
		game.update_tally()
		return true
	return false

# You are hit, and still there.
func suffered() -> void:
	safe = 2.*h.count(Items.PILLOW)
	if h.player == 1 and h.charges(Items.TEDDY) > 0:
		h.used[Items.TEDDY] = h.used.get(Items.TEDDY,0)+1
		h.player = mini(h.most(),h.player+2)
		game.foley.play("hug",1.,.25)
		shout("There, there",1.2)
		game.display_health()
	if h.count(Items.GONG):
		game.foley.play("gong")
		hurt_all(2.*h.count(Items.GONG))
	game.update_tally()

# Somebody has attacked you, and it may have missed.
func attacked(i: int, connected: bool) -> void:
	if not snapped and h.count(Items.MOUSETRAP) and i >= 0:
		snapped = true
		game.foley.play("snap")
		var trap := toy(Items.MOUSETRAP)
		if trap.visible:
			game.spark.jump(trap.position+Vector3.UP*.2,game.center_of(i))
		hurt(i,3.*h.count(Items.MOUSETRAP))
	if not connected and h.count(Items.CLOUD) and i >= 0 and quiet <= 0. and game.left_in(i) > 0 and not h.depleted():
		# Somebody who throws five things at once gets struck once.
		quiet = .8
		game.strike_down(i,1.*h.count(Items.CLOUD))

# --- How you move ---

# Away you go, where you are walking, or to the side where there is more room.
func dash(way: Vector2) -> bool:
	if not h.count(Items.SKATEBOARD) or rolling > 0. or h.player == 0 or game.footwork.push_time < Footwork.BUMP_DURATION:
		return false
	if way.length() < .1:
		way = Vector2(-1. if game.camera.position.x > 0. else 1.,0.)
	rolling = WAIT/h.count(Items.SKATEBOARD)
	game.footwork.push_time = 0.
	game.footwork.push = way.normalized().rotated(-game.yaw)*DASH
	game.foley.play("skate")
	return true

func on_landed() -> void:
	if living().is_empty() or h.depleted() or game.calm:
		return
	landings += h.count(Items.DRUM)
	if h.count(Items.DRUM) and landings >= 3:
		landings %= 3
		game.foley.play("drum")
		game.footwork.push_time = Footwork.BUMP_DURATION
		hurt_all(1.)

# How much of a pull or a push reaches you.
func grip() -> float:
	return pow(.4,h.count(Items.ANCHOR))

# How much longer they wait.
func patience() -> float:
	return 1.+.25*h.count(Items.HOURGLASS)

# --- A treasure again ---

func can_roll() -> bool:
	return h.charges(Items.DICE) > 0 and game.treasure() != null and game.treasure().ready_to_take() and h.player > 0

func roll() -> bool:
	if not can_roll():
		return false
	h.used[Items.DICE] = h.used.get(Items.DICE,0)+1
	var old: Node3D = game.treasure()
	var hat := Items.TREASURES.filter(func(item: int) -> bool: return item != old.kind and item != Items.DICE)
	var kind: int = hat.pick_random()
	var at: Vector3 = old.landing
	old.part_ways()
	game.make_pickup(kind,at+Vector3.UP*.62,at,true)
	game.loot[-1].high = old.high
	game.foley.play("dice")
	game.trophy.put_away()
	game.update_tally()
	return true

# --- Time goes by ---

func advance(dt: float, fighting: bool, frozen: bool) -> void:
	age += dt
	rested += dt
	rolling = maxf(0.,rolling-dt)
	quiet = maxf(0.,quiet-dt)
	feel_yourself(dt)
	for i in falling.duplicate():
		falling.erase(i)
		var others := living()
		if others and not h.depleted():
			others.sort_custom(func(a: int, b: int) -> bool: return game.center_of(a).distance_to(game.center_of(i)) < game.center_of(b).distance_to(game.center_of(i)))
			game.foley.play("domino")
			hurt(others[0],1.5*h.count(Items.DOMINO))
	if fighting and not frozen:
		safe = maxf(0.,safe-dt)
		peace = maxf(0.,peace-dt)
		if h.moon > 0.:
			h.moon = maxf(0.,h.moon-dt)
			if h.moon == 0.:
				game.foley.play("moon_back")
				game.update_tally()
		if sick > 0. and game.respawn_age > .5:
			sick -= dt
			if sick <= 0.:
				game.foley.play("garlic")
				hurt_all(1.*h.count(Items.GARLIC))
		if h.count(Items.CUCKOO):
			bird -= dt*h.count(Items.CUCKOO)
			if bird <= 0.:
				bird += CUCKOO
				h.freeze = maxf(h.freeze,STOP)
				game.foley.play("cuckoo")
				for creature in game.everybody():
					game.foley.hush(creature.cues)
				game.update_tally()
		if h.count(Items.TRAIN):
			rails -= dt*h.count(Items.TRAIN)
			if rails <= 0. and ride < 0.:
				rails += TRAIN
				ride = 0.
				run_over.clear()
				game.foley.play("train")
	for i in daze.size():
		daze[i] = maxf(0.,daze[i]-dt*float(not frozen))
	drive(dt)
	stand_around(dt,fighting)
	twinkle()

# Whether you stand, fly or have waited long enough. The number next to your coins knows it at once.
func feel_yourself(dt: float) -> void:
	var here: Vector3 = game.camera.position
	var moved := Vector2(here.x-place.x,here.z-place.z).length() > .002
	place = here
	still = 0. if moved else still+dt
	var before := [h.steady,h.aloft,h.charged]
	h.steady = still >= REST
	h.aloft = game.footwork.airborne
	if rested >= LOAD and h.count(Items.SOLAR) and not h.charged:
		h.charged = true
		game.foley.play("solar")
	if before != [h.steady,h.aloft,h.charged] and h.count(Items.SUNFLOWER)+h.count(Items.CAPE)+h.count(Items.SOLAR) > 0:
		game.update_tally()

# The train comes out of one wall, runs under everybody and is gone in the other.
func drive(dt: float) -> void:
	if ride < 0.:
		return
	ride += dt
	var train := toy(Items.TRAIN,2.5)
	var x := lerpf(-RAILS,RAILS,ride/RIDE)
	train.visible = ride < RIDE
	# In the bag it stands at an angle, and here it looks where it goes.
	train.transform = Transform3D(Basis.from_euler(Vector3(-.12,.46+.03*sin(ride*40.),0.)).scaled(Vector3.ONE*2.5),Vector3(x,.40+.02*sin(ride*50.),game.spawn.z+.75))
	for i in living():
		if not run_over.has(i) and x >= game.center_of(i).x:
			run_over[i] = true
			hurt(i,1.)
	if ride >= RIDE:
		ride = -1.

# What stands around in the room as long as it has something to do.
func stand_around(_dt: float, fighting: bool) -> void:
	if h.count(Items.DUCK):
		var duck := toy(Items.DUCK,1.9)
		var left := smoothstep(0.,.35,peace)
		duck.visible = left > .01 and h.level in Health.ARENAS+[Health.ECLIPSE,Health.SHOP] and not h.depleted()
		duck.position = Vector3(1.25,.36+.05*absf(sin(age*3.)),game.spawn.z+.70)
		duck.rotation.y = .5+.7*sin(age*1.4)
		duck.scale = Vector3.ONE*1.9*maxf(.001,left)
	if h.count(Items.MOUSETRAP):
		var trap := toy(Items.MOUSETRAP,1.7)
		trap.visible = not snapped and not h.depleted()
		trap.position = Vector3(-1.25,.22,game.spawn.z+.62)
	if h.count(Items.LITTLE_MOON):
		var moon := toy(Items.LITTLE_MOON,.6)
		var full := 1.-smoothstep(.0,.5,h.moon)
		moon.visible = full > .01 and h.player > 0
		moon.global_position = game.camera.to_global(Vector3(.95+.05*sin(age*.9),.42+.04*sin(age*1.7),-1.95))
		moon.rotation = Vector3(0.,game.yaw-.35+.2*sin(age*.7),.1*sin(age*1.1))
		moon.scale = Vector3.ONE*.52*maxf(.001,full)
	if h.count(Items.GARLIC) and sick > 0. and fighting:
		var clove := toy(Items.GARLIC,1.3)
		clove.visible = true
		clove.position = Vector3(0.,.5+1.2*(1.-sick/SICK),game.spawn.z+1.9)
		clove.rotation.y = age*4.
		clove.scale = Vector3.ONE*1.3*(1.-.5*(1.-sick/SICK))
	elif toys.has(Items.GARLIC):
		toys[Items.GARLIC].hide()

# Three stars go around the head of whoever was knocked out.
func twinkle() -> void:
	var out := range(game.cast.size()).filter(func(i: int) -> bool: return daze[i] > 0. and game.left_in(i) > 0)
	if out.is_empty():
		if stars:
			stars.hide()
		return
	if stars == null:
		stars = MultiMeshInstance3D.new()
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.mesh = star()
		many.instance_count = 12
		stars.multimesh = many
		var paint := StandardMaterial3D.new()
		paint.albedo_color = Color("ffe05a")
		paint.emission_enabled = true
		paint.emission = Color("ffb020")
		paint.emission_energy_multiplier = .8
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		stars.material_override = paint
		stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stars.custom_aabb = AABB(Vector3(-9,-2,-9),Vector3(18,12,24))
		add_child(stars)
	stars.show()
	for k in 12:
		var i := k/3
		if i not in out:
			stars.multimesh.set_instance_transform(k,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-9,0)))
			continue
		var size: Vector3 = game.girth_of(i)
		var a := age*4.2+k*TAU/3.
		var at: Vector3 = game.center_of(i)+Vector3(cos(a)*size.x*.75,size.y*1.05+.05*sin(age*7.+k),sin(a)*size.z*.75)
		stars.multimesh.set_instance_transform(k,Transform3D(Basis.from_euler(Vector3(0.,age*5.,.3*sin(age*6.+k))).scaled(Vector3.ONE*.20*smoothstep(0.,.2,daze[i])),at))

# A thick star with five points.
static func star() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.,1.]:
		for k in 10:
			var a := PI*.5+TAU*k/10.
			var b := PI*.5+TAU*(k+1)/10.
			var p := Vector3(cos(a),sin(a),0.)*(1. if k%2 == 0 else .46)
			var q := Vector3(cos(b),sin(b),0.)*(.46 if k%2 == 0 else 1.)
			var top := Vector3(0,0,.42*side)
			for v in ([p,q,top] if side < 0. else [q,p,top]):
				tool.add_vertex(v)
	tool.generate_normals()
	return tool.commit()
