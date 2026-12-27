extends MeshInstance3D

var paint := ShaderMaterial.new()

func _ready() -> void:
	var floor_mark := PlaneMesh.new()
	floor_mark.size = Vector2.ONE
	mesh = floor_mark
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	paint.shader = preload("res://charge.gdshader")
	material_override = paint
	hide()

func aim_at(start: Vector3, end: Vector3, radius: float) -> void:
	var offset := end-start
	offset.y = 0.
	var length := offset.length()+2.1
	position = start + offset.normalized()*length*.5
	position.y = .072
	rotation.y = atan2(offset.x,offset.z)
	scale = Vector3(radius*2.,1.,length)
	paint.set_shader_parameter("distance_to_player",length)
	paint.set_shader_parameter("reach",radius)
	show()

func timing(progress: float) -> void:
	paint.set_shader_parameter("progress",progress)
