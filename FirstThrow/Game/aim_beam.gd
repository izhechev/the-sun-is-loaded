extends MeshInstance3D
# A beam through the air that shows where something is going to fly. It is red when it points at you, and violet when it doesn't.
const BEYOND := 1.4     # it goes on for a bit behind you
var paint := ShaderMaterial.new()

func _init() -> void:
	var rod := CylinderMesh.new()
	rod.top_radius = .030
	rod.bottom_radius = .048
	rod.height = 1.
	rod.radial_segments = 10
	rod.rings = 1
	rod.cap_top = false
	rod.cap_bottom = false
	mesh = rod
	paint.shader = preload("res://aimline.gdshader")
	material_override = paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()

# `progress` runs from 0 to 1 while it grows from its start to you.
func point(from: Vector3, to: Vector3, progress: float, hot: bool) -> void:
	to += (to-from).normalized()*BEYOND
	var way := (from-to).normalized()
	var side := way.cross(Vector3.BACK if absf(way.z) < .98 else Vector3.UP).normalized()
	transform = Transform3D(Basis(side,from-to,side.cross(way)),(from+to)*.5)
	paint.set_shader_parameter("span",from.distance_to(to))
	paint.set_shader_parameter("progress",progress)
	paint.set_shader_parameter("hot",1. if hot else 0.)
	show()
