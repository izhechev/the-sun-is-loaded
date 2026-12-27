extends Node3D
# Where something is about to come down. You can't see your own feet, so it is a round curtain that you see from inside, and a ring on the floor.
const HIGH := 2.5
var wall := MeshInstance3D.new()
var ground := MeshInstance3D.new()
var veil := ShaderMaterial.new()
var mark := ShaderMaterial.new()

func _init(reach := .8) -> void:
	var pipe := CylinderMesh.new()
	pipe.top_radius = reach
	pipe.bottom_radius = reach
	pipe.height = HIGH
	pipe.cap_top = false
	pipe.cap_bottom = false
	pipe.radial_segments = 40
	pipe.rings = 1
	wall.mesh = pipe
	veil.shader = preload("res://curtain.gdshader")
	veil.set_shader_parameter("reach",reach)
	wall.material_override = veil
	wall.position.y = HIGH*.5+.05
	var disc := PlaneMesh.new()
	disc.size = Vector2.ONE*reach*2.
	ground.mesh = disc
	mark.shader = preload("res://landing.gdshader")
	ground.material_override = mark
	ground.position.y = .066
	for part in [wall,ground]:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(part)
	hide()

# `progress` runs from 0 to 1, when it lands. `locked` says that it no longer follows you.
func timing(progress: float, locked: bool, shown := 1.) -> void:
	for paint in [veil,mark]:
		paint.set_shader_parameter("progress",progress)
		paint.set_shader_parameter("locked",1. if locked else 0.)
		paint.set_shader_parameter("shown",shown)
