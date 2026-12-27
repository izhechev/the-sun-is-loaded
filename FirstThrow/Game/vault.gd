extends Node3D
signal beat
# One rotunda, two moods: the Sun Vault in full light, and the same room eclipsed and overgrown.
const Decor := preload("res://decor.gd")
var lid: Node3D
var chest: Node3D
var jewel: Node3D
var gold: Node3D
var sky := Sky.new()
var night := ShaderMaterial.new()
var floor_paint := ShaderMaterial.new()
var shell := {}
var crystals := {}
var bright: Array[Node3D] = []
var gloom: Array[Node3D] = []
var age := 0.
var cursed := false
var open := 0.
var burst := 9.
var flare: OmniLight3D
var shaft: MeshInstance3D

func _ready() -> void:
	var ground := PlaneMesh.new()
	ground.size = Vector2(20.,20.)
	var slab := MeshInstance3D.new()
	slab.mesh = ground
	floor_paint.shader = preload("res://vault_floor.gdshader")
	slab.material_override = floor_paint
	slab.position = Vector3(0,.004,3.4)
	add_child(slab)
	Decor.place(self,preload("res://art/rotunda.glb"),shell)
	gold = Decor.place(self,preload("res://art/sun_vault.glb"),{},{"Glow":{"power":2.3}})
	jewel = Decor.place(self,preload("res://art/thorn_vault.glb"),crystals,{"Glow":{"power":2.6}})
	jewel.name = "Jewel"
	chest = gold.find_child("Chest",true,false)
	lid = gold.find_child("Lid",true,false)
	night.shader = preload("res://vault_sky.gdshader")
	sky.sky_material = night
	for spot in [Vector3(-2.5,1.18,.55),Vector3(2.5,1.18,.55),Vector3(-3.6,1.18,5.6),Vector3(3.6,1.18,5.6)]:
		bright.append(Decor.flame(self,spot,Vector2(.62,.86)))
		bright.append(Decor.flame(self,spot+Vector3(.07,.0,.05),Vector2(.42,.62)))
		bright.append(Decor.lamp(self,spot+Vector3.UP*.55,"ff9a3d",1.9,4.6))
	bright.append(Decor.beam(self,Vector3(.9,10.4,1.4),Vector3(0,.2,2.42),1.25,2.1,Vector3(1.,.74,.36),.055))
	var noon := SpotLight3D.new()
	noon.name = "VaultLight"
	noon.position = Vector3(1.2,9.6,1.2)
	noon.spot_range = 16.
	noon.spot_angle = 48.
	noon.spot_angle_attenuation = .7
	noon.light_color = Color("ffd9a0")
	noon.light_energy = 12.
	noon.shadow_enabled = true
	noon.shadow_blur = 1.6
	add_child(noon)
	noon.look_at_from_position(noon.position,Vector3(0,.4,2.9),Vector3.FORWARD)
	bright.append(noon)
	bright.append(Decor.lamp(self,Vector3(0,3.6,5.2),"ffe0ae",2.6,11.))
	bright.append(Decor.lamp(self,Vector3(0,4.2,-2.6),"ffb04a",3.4,6.5))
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

func enter(dark: bool, claimed: bool) -> void:
	show()
	cursed = dark
	chest.visible = not dark
	gold.visible = not dark
	jewel.visible = dark
	age = 0.
	open = 1. if claimed else .0
	burst = 9.
	flare.light_color = Color("ff4fb4") if dark else Color("ffb648")
	shaft.material_override.set_shader_parameter("tint",Vector3(1.,.20,.62) if dark else Vector3(1.,.68,.26))
	for item in bright:
		item.visible = not dark
	for item in gloom:
		item.visible = dark
	for paint in shell.values():
		paint.set_shader_parameter("night",1. if dark else 0.)
	floor_paint.set_shader_parameter("night",1. if dark else 0.)
	night.set_shader_parameter("night",1. if dark else 0.)

func animate(dt: float, claimed: bool) -> void:
	age += dt
	if claimed:
		if open == 0.:
			burst = 0.
		open = minf(1.,open+dt*1.38)
	lid.rotation.x = -1.96*smoothstep(.0,.36,open)
	chest.position.y = .76-2.25*smoothstep(.40,1.,open)
	# Whatever was in there lights up the room as it comes out.
	burst += dt
	var shine := smoothstep(0.,.13,burst)*(1.-smoothstep(.50,1.6,burst))
	flare.visible = shine > .002
	shaft.visible = flare.visible
	flare.light_energy = .95*shine
	shaft.material_override.set_shader_parameter("power",.19*shine)
	var stone := jewel.find_child("Stone",true,false) as Node3D
	# A heartbeat: two quick knocks, then a rest.
	var t := fposmod(age,1.25)
	if cursed and open == 0. and t >= .11 and t-dt < .11:
		beat.emit()
	var knock := exp(-60.*pow(t-.12,2.))+.7*exp(-60.*pow(t-.38,2.))
	stone.position = Vector3(0,1.70+.05*sin(age*1.6),2.42)
	stone.rotation.y = .55*sin(age*.62)
	stone.scale = Vector3.ONE*(1.+.075*knock)*(1.-.999*open)
