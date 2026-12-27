extends Node3D
signal beat
# One round hall, two moods: the Sun Vault in full light, and the same room when its sun has gone out and roses grow in it.
const Decor := preload("res://decor.gd")
const DARK := Basis(Vector3(.16,.03,.26),Vector3(.14,.08,.28),Vector3(.06,.06,.24))
const ROSE := Basis(Vector3(.85,.10,.42),Vector3(.15,.12,.30),Vector3(.0,.0,.20))
var lid: Node3D
var chest: Node3D
var jewel: Node3D
var gold: Node3D
var sky := Sky.new()
var night := ShaderMaterial.new()
var floor_paint: ShaderMaterial
var shell := {}
var crystals := {}
var bright: Array[Node3D] = []
var gloom: Array[Node3D] = []
var age := 0.
var cursed := false
var open := 0.
var sunk := 0.   # the chest stays where it is until you have taken what floats over it
var burst := 9.
var flare: OmniLight3D
var shaft: MeshInstance3D

func _ready() -> void:
	floor_paint = Decor.plane(self,Vector2(20.,20.),Vector3(0,.004,3.4),preload("res://vault_floor.gdshader"))
	Decor.place(self,preload("res://art/rotunda.glb"),shell)
	gold = Decor.place(self,preload("res://art/sun_vault.glb"),{},{"Glow":{"power":1.3}})
	jewel = Decor.place(self,preload("res://art/thorn_vault.glb"),crystals,{"Glow":{"power":1.5},"Crystal":{"glow":.30,"velvet":1.0}})
	jewel.name = "Jewel"
	chest = gold.find_child("Chest",true,false)
	lid = gold.find_child("Lid",true,false)
	night.shader = preload("res://vault_sky.gdshader")
	sky.sky_material = night
	for spot in [Vector3(-2.5,1.18,.55),Vector3(2.5,1.18,.55),Vector3(-3.6,1.18,5.6),Vector3(3.6,1.18,5.6)]:
		bright.append(Decor.flame(self,spot,Vector2(.66,.92),Vector3(1.7,1.15,.30),Vector3(1.25,.30,.03)))
		bright.append(Decor.lamp(self,spot+Vector3.UP*.55,"ff9a3d",1.9,4.6))
	bright.append(Decor.beam(self,Vector3(.9,10.4,1.4),Vector3(0,.2,2.42),1.25,2.1,Vector3(1.,.84,.56),.030))
	var noon := SpotLight3D.new()
	noon.name = "VaultLight"
	noon.position = Vector3(1.2,9.6,1.2)
	noon.spot_range = 16.
	noon.spot_angle = 48.
	noon.spot_angle_attenuation = .7
	noon.light_color = Color("fff0d0")
	noon.light_energy = 6.5
	noon.shadow_enabled = true
	noon.shadow_blur = 2.6
	add_child(noon)
	noon.look_at_from_position(noon.position,Vector3(0,.4,2.9),Vector3.FORWARD)
	bright.append(noon)
	bright.append(Decor.lamp(self,Vector3(0,3.6,5.2),"fff0d8",2.0,11.))
	bright.append(Decor.lamp(self,Vector3(0,4.2,-2.6),"ffc070",1.8,6.5))
	gloom.append(Decor.beam(self,Vector3(.9,10.4,1.4),Vector3(0,.2,2.42),.9,1.7,Vector3(.95,.16,.80),.07))
	gloom.append(Decor.lamp(self,Vector3(0,2.1,2.9),"ff2f9c",4.2,6.5))
	gloom.append(Decor.lamp(self,Vector3(0,5.2,-2.8),"ff3bb4",3.2,7.))
	gloom.append(Decor.lamp(self,Vector3(-4.6,2.6,4.6),"7a45ff",4.4,8.5))
	gloom.append(Decor.lamp(self,Vector3(4.6,2.6,4.6),"5a4bff",4.0,8.5))
	gloom.append(Decor.lamp(self,Vector3(0,3.4,8.2),"c653ff",3.4,6.))
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-58,24,0)
	moon.light_color = Color("b79cff")
	moon.light_energy = .75
	add_child(moon)
	gloom.append(moon)
	flare = Decor.lamp(self,Vector3(0,1.55,2.75),"ffffff",0.,4.6)
	# Wide enough to stand around the whole open chest, so its edge never cuts across the lid.
	shaft = Decor.beam(self,Vector3(0,6.2,2.1),Vector3(0,-.2,2.3),2.3,1.22,Vector3.ONE,0.)
	hide()

func enter(dark: bool, claimed: bool, taken := true) -> void:
	show()
	cursed = dark
	chest.visible = not dark
	gold.visible = not dark
	jewel.visible = dark
	age = 0.
	open = 1. if claimed else .0
	sunk = 1. if claimed and taken else 0.
	burst = 9.
	flare.light_color = Color("ff4fb4") if dark else Color("ffb648")
	shaft.material_override.set_shader_parameter("tint",Vector3(1.,.20,.62) if dark else Vector3(1.,.68,.26))
	for item in bright:
		item.visible = not dark
	for item in gloom:
		item.visible = dark
	for name in shell:
		shell[name].set_shader_parameter("dye",(ROSE if name == "Gilt" else DARK) if dark else Basis.IDENTITY)
	floor_paint.set_shader_parameter("night",1. if dark else 0.)
	night.set_shader_parameter("night",1. if dark else 0.)

func animate(dt: float, claimed: bool, taken := true) -> void:
	age += dt
	if claimed:
		if open == 0.:
			burst = 0.
		open = minf(1.,open+dt*1.38)
		if taken:
			sunk = minf(1.,sunk+dt*1.1)
	lid.rotation.x = -1.96*smoothstep(.0,.36,open)
	chest.position.y = .76-2.25*smoothstep(.10,1.,sunk)
	# Whatever was in there lights up the room as it comes out.
	burst += dt
	var shine := smoothstep(0.,.13,burst)*(1.-smoothstep(.50,1.6,burst))
	flare.visible = shine > .002
	# As long as a treasure floats there, it stands in a column of light.
	var column := 0. if cursed or not claimed else smoothstep(.3,1.4,burst)*(1.-smoothstep(0.,.25,sunk))
	shaft.visible = flare.visible or column > .002
	flare.light_energy = .95*shine
	shaft.material_override.set_shader_parameter("power",maxf(.19*shine,.055*column))
	var stone := jewel.find_child("Stone",true,false) as Node3D
	# A heartbeat: two quick knocks, then a rest.
	var t := fposmod(age,1.25)
	if cursed and open == 0. and t >= .11 and t-dt < .11:
		beat.emit()
	var knock := exp(-60.*pow(t-.12,2.))+.7*exp(-60.*pow(t-.38,2.))
	stone.position = Vector3(0,1.70+.05*sin(age*1.6),2.42)
	stone.rotation.y = .55*sin(age*.62)
	stone.scale = Vector3.ONE*(1.+.075*knock)*(1.-.999*open)
