extends Node3D
# What you just found, held up in front of you for a moment. The card under it says what it does.
# While a treasure still floats over its chest, the same card says what you are about to take.
const Goods := preload("res://goods.gd")
const Items := preload("res://items.gd")
const HOLD := 2.9
const TELL := 2.6
const HERE := Vector3(0.,.05,-1.25)
const AWAY := Vector3(-.92,.36,-1.25)   # into the satchel, top left

class Card extends Control:
	const Trim := preload("res://trim.gd")
	var title := ""
	var line := ""
	var extra := ""
	var hue := Color.WHITE
	var bad := false
	var shown := 0.

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hide()

	func write(kind: int, owned: int) -> void:
		title = Items.ALL[kind].name
		line = Items.ALL[kind].does
		extra = "×%d" % owned if owned > 1 else ""
		hue = Items.ALL[kind].hue
		accessibility_name = "%s. %s%s" % [title,line,". You have %d" % owned if owned > 1 else ""]
		queue_redraw()

	func fade(much: float) -> void:
		shown = much
		visible = much > .001
		modulate.a = much
		queue_redraw()

	# The part of the screen it covers.
	func area() -> Rect2:
		var wide := maxf(Trim.wide(Trim.TITLE,title,40)+(Trim.wide(Trim.BOLD,extra,24)+30. if extra else 0.),Trim.wide(Trim.BOLD,line,21))+64.
		return Rect2(roundf((size.x-wide)*.5),roundf(size.y*.672),wide,98.) if visible else Rect2()

	func _draw() -> void:
		var wide := area().size.x
		var at := area().position+Vector2(0.,10.*(1.-shown))
		Trim.panel(self,Rect2(at,Vector2(wide,98)),26,hue.lerp(Trim.EDGE,.25))
		var words := Trim.wide(Trim.TITLE,title,40)
		var x := at.x+wide*.5-(words+(Trim.wide(Trim.BOLD,extra,24)+30. if extra else 0.))*.5
		Trim.say(self,Trim.TITLE,Vector2(x,at.y+49.),title,40,hue.lerp(Color.WHITE,.55))
		if extra:
			var chip := Rect2(x+words+12.,at.y+18.,Trim.wide(Trim.BOLD,extra,24)+18.,34.)
			draw_style_box(Trim.box(Trim.GOLD,15),chip)
			Trim.say(self,Trim.BOLD,chip.position+Vector2(9.,25.),extra,24,Trim.NIGHT)
		Trim.say(self,Trim.BOLD,Vector2(at.x+(wide-Trim.wide(Trim.BOLD,line,21))*.5,at.y+79.),line,21,Trim.BAD if bad else Trim.CREAM)

var card := Card.new()
var thing: Node3D
var glory := MeshInstance3D.new()
var shine := ShaderMaterial.new()
var lamp := OmniLight3D.new()
var age := 99.
var from := HERE
var offered := 0        # the treasure over the chest, if there is one
var offer := 0.
var telling := 0.

func _ready() -> void:
	var sheet := QuadMesh.new()
	sheet.size = Vector2.ONE*1.5
	glory.mesh = sheet
	shine.shader = preload("res://rays.gdshader")
	glory.material_override = shine
	glory.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glory.position = HERE+Vector3(0,0,-.35)
	add_child(glory)
	lamp.light_energy = 0.
	lamp.omni_range = 1.7
	lamp.position = Vector3(.25,.45,-.75)
	add_child(lamp)
	hide()

# `at` is where it was in the room, so that it flies into your hand from there.
func present(kind: int, owned: int, at := Vector3.INF) -> void:
	put_away()
	thing = Goods.make(kind)
	add_child(thing)
	from = to_local(at) if at != Vector3.INF else Vector3(.10,-.75,-1.0)
	var hue := Goods.hue(kind)
	shine.set_shader_parameter("hue",Vector3(hue.r,hue.g,hue.b))
	lamp.light_color = hue.lerp(Color.WHITE,.5)
	card.write(kind,owned)
	age = 0.
	offered = 0
	show()
	advance(0.)

# Something you have swallowed: only words, in its colour. What went wrong has a red line.
func tell(title: String, line: String, hue: Color, good := true) -> void:
	put_away()
	card.title = title
	card.line = line
	card.extra = ""
	card.hue = hue
	card.bad = not good
	card.accessibility_name = title+". "+line
	telling = TELL

# Where there are several, it is always the one closest to you.
func offer_up(kind: int, owned: int) -> void:
	if offered != kind and age >= HOLD:
		offer = 0. if offered == 0 else .55
		offered = kind
		card.write(kind,owned)

func put_away() -> void:
	age = 99.
	offered = 0
	telling = 0.
	card.bad = false
	if thing:
		thing.queue_free()
		thing = null
	card.fade(0.)
	hide()

func advance(dt: float) -> void:
	if offered:
		offer = minf(1.,offer+dt*3.)
		card.fade(smoothstep(0.,1.,offer))
	if telling > 0.:
		telling = maxf(0.,telling-dt)
		show()
		card.fade(smoothstep(TELL,TELL-.2,telling)*smoothstep(0.,.35,telling))
		if telling == 0.:
			put_away()
		return
	if not thing:
		return
	age += dt
	if age >= HOLD:
		put_away()
		return
	var come := 1.-pow(1.-minf(1.,age/.42),3.)
	var go := smoothstep(HOLD-.42,HOLD,age)
	thing.position = from.lerp(HERE+Vector3(0,.014*sin(age*2.4),0),come).lerp(AWAY,go*go)
	# It swells a little when it arrives, like something you hold up to the light.
	thing.scale = Vector3.ONE*lerpf(.78,.66,smoothstep(.30,.75,age))*lerpf(.7,1.,come)*(1.-.92*go)
	thing.rotation.y = -.35+1.5*maxf(0.,age-.3)-3.*pow(1.-come,2.)
	var glow := smoothstep(.10,.50,age)*(1.-smoothstep(HOLD-.7,HOLD-.2,age))
	shine.set_shader_parameter("power",glow)
	lamp.light_energy = 1.1*glow
	card.fade(maxf(smoothstep(.05,.30,age),offer)*(1.-smoothstep(HOLD-.55,HOLD-.15,age)))
	if age > .5:
		offer = 0.
