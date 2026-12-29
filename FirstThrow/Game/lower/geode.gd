extends "res://guest.gd"
# A geode. Three crystals shoot out of the floor in front of it, and then it gathers light. Two of the crystals burst. When it opens its mouth,
# everything that is not in the shadow of the last one burns.
const GROW := .45
const CRACK := .95           # when two of them burst
const PLACES := [-1.06,0.,1.06]
const SHADE := .50           # half as wide as the shadow, where you stand
const FRONT := 2.15          # so far in front of it the crystals stand
const FLASH := .34
var pillars: Array[Node3D] = []
var shade := MeshInstance3D.new()
var dark := StandardMaterial3D.new()
var sun_ := MeshInstance3D.new()
var shine := ShaderMaterial.new()
var glare := OmniLight3D.new()
var left := 1                # the one that stays
var xs := [0.,0.,0.]
var deep := 5.75
var broken := false
var spread := 0.

func _init(copy := 0) -> void:
	super(copy)
	nerves = Nerves.new(110+copy*20)
	cues = ["geode_gather"]
	bulk = 1.02
	seat = .66
	girth = Vector3(.68,.70,.60)
	rise = .10
	tall = 1.35
	wind = CRACK+1.62
	cooling = 1.2

func _ready() -> void:
	build("lower/geode","geode",["Upper","Lower"],[["EyeL",.132,"ff6af0","7a6ab8","2a1a5a"],["EyeR",.132,"ff6af0","7a6ab8","2a1a5a"]],{"rim_tone":Vector3(1.,.75,1.),"rough":.42})
	var mould: Node3D = model.find_child("Shard",true,false)
	for i in 3:
		var it: Node3D = mould.duplicate()
		add_child(it)
		it.hide()
		pillars.append(it)
	mould.hide()
	var sheet := PlaneMesh.new()
	sheet.size = Vector2.ONE
	shade.mesh = sheet
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dark.albedo_color = Color(.02,.0,.12,.0)
	shade.material_override = dark
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shade)
	var card := QuadMesh.new()
	card.size = Vector2.ONE*2.
	sun_.mesh = card
	shine.shader = preload("res://rays.gdshader")
	shine.set_shader_parameter("hue",Vector3(1.,.45,1.))
	sun_.material_override = shine
	sun_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sun_)
	glare.light_color = Color("ffb0ff")
	glare.omni_range = 14.
	add_child(glare)
	settle()

func title() -> String:
	return "Geode"

func clear() -> void:
	shade.hide()

func settle() -> void:
	broken = false
	spread = 0.
	sun_.hide()
	glare.hide()
	for it in pillars:
		it.hide()

func leave() -> void:
	super()
	settle()

func begin(viewer: Vector3) -> void:
	made.emit("geode_grow")
	broken = false
	deep = viewer.z
	# The crystals stand so that their shadows fall to your left, into the middle and to your right.
	for i in 3:
		xs[i] = home.x+(PLACES[i]-home.x)*FRONT/(deep-home.z)

func warn(_dt: float, viewer: Vector3, _height: float) -> void:
	if clock >= CRACK and not broken:
		broken = true
		made.emit("geode_crack")
		made.emit("geode_gather")
		# Not the one whose shadow you already stand in.
		var others := range(3).filter(func(i: int) -> bool: return absf(viewer.x-fall(i,viewer.z)) > SHADE)
		left = others[nerves.rng.randi_range(0,others.size()-1)]

# Where the shadow of crystal number i falls at this depth.
func fall(i: int, z: float) -> float:
	return home.x+(xs[i]-home.x)*(z-home.z)/FRONT

func strike_at(_viewer: Vector3) -> void:
	made.emit("geode_flash")

func attack(_dt: float, viewer: Vector3, _height: float) -> void:
	if clock < FLASH and not struck and clock > .04:
		if absf(viewer.x-fall(left,viewer.z)) > SHADE and not hit():
			return
	if clock >= .9:
		finish()

func advice(viewer: Vector3) -> String:
	if act != Act.WARN:
		return ""
	if not broken:
		return "Only one of the crystals will stay"
	var goal := fall(left,viewer.z)
	return "You are in the shadow   ·   Stay here" if absf(viewer.x-goal) < SHADE-.06 else "!Behind the crystal, to the %s!" % ("right" if goal > viewer.x else "left")

func bite() -> float:
	return 1. if act == Act.STRIKE and clock < .6 else 0.

func gesture(dt: float, hot: float) -> void:
	var charge := smoothstep(CRACK,wind,clock) if act == Act.WARN else 0.
	spread = nerves.ease_to("spread",1. if act == Act.STRIKE and clock < .65 else .30*charge,.05,dt)
	var roll := sin(age*1.1+number)
	body.position = Vector3(home.x,(seat*bulk+.02*sin(age*1.6)+.10*spread)*size,home.z)
	body.scale = Vector3.ONE*(1.+.05*charge+.10*spread)*maxf(.001,born)*size*bulk
	body.rotation = Vector3(-.10*spread-.14*flinch,heading*.8,.05*roll+nerves.cock*.5)
	parts.Upper.rotation = Vector3(-.55*spread-.03*sin(age*1.4),0.,0.)
	parts.Upper.position = Vector3(0.,.10*spread,-.06*spread)
	parts.Lower.rotation = Vector3(.10+.34*spread+.20*nerves.jaw,0.,0.)
	var flash := (1.-smoothstep(.10,.55,clock))*smoothstep(0.,.05,clock) if act == Act.STRIKE else 0.
	sun_.visible = visible and (charge > .02 or flash > .01) and fallen == 0.
	glare.visible = sun_.visible
	if sun_.visible:
		sun_.position = body.position+Vector3(0.,-.02,.80)*size
		sun_.scale = Vector3.ONE*((1.0+.8*charge)*(1.+.05*sin(age*25.))+7.*flash)*size
		shine.set_shader_parameter("power",1.5*charge+5.5*flash)
		glare.position = sun_.position+Vector3(0,.6,.6)
		glare.light_energy = 1.6*charge+11.*flash
	for i in 3:
		var it := pillars[i]
		var up := 0.
		if act == Act.WARN:
			up = smoothstep(.06*i,GROW+.06*i,clock)
			if broken and i != left:
				up *= 1.-smoothstep(0.,.16,clock-CRACK)
		elif act == Act.STRIKE:
			up = 1. if i == left else 0.
		elif act == Act.COOL and i == left and not struck:
			up = 1.-smoothstep(0.,.4,clock)
		it.visible = visible and up > .01 and fallen == 0.
		if it.visible:
			var shiver := .02*sin(age*41.+i*3.)*float(act == Act.WARN and clock > CRACK-.3)
			it.position = Vector3(xs[i]+shiver,(.28*4.1-.35)*up-.6*(1.-up),home.z+FRONT)
			it.rotation = Vector3(.06,i*.7,(-.05+.05*i))
			it.scale = Vector3(3.3,4.6*up+.01,3.3)
	if broken and act == Act.WARN or act == Act.STRIKE and clock < FLASH:
		# Its shadow lies on the floor behind it.
		var a := home.z+FRONT+.1
		var b := prey.z+1.5
		var end := fall(left,b)
		var way := Vector3(end-xs[left],0.,b-a)
		shade.show()
		shade.position = Vector3((xs[left]+end)*.5,.075,(a+b)*.5)
		shade.rotation = Vector3(0.,atan2(way.x,way.z),0.)
		shade.scale = Vector3(SHADE*1.7,1.,way.length())
		dark.albedo_color.a = .55*smoothstep(CRACK,CRACK+.2,clock) if act == Act.WARN else .85
	else:
		shade.hide()

func fade(_t: float) -> void:
	settle()
	shade.hide()
