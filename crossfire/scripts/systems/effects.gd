class_name Effects
## Tiny, cheap one-shot visual effects (no particles: friendlier to weak mobile GPUs).

static var _tracer_mat: StandardMaterial3D
static var _spark_mat: StandardMaterial3D

static func tracer(parent: Node, from: Vector3, to: Vector3, color := Color(1, 0.95, 0.6)) -> void:
	var len := from.distance_to(to)
	if len < 0.3:
		return
	if _tracer_mat == null:
		_tracer_mat = StandardMaterial3D.new()
		_tracer_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_tracer_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_tracer_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(0.025, 0.025, len)
	mi.mesh = bm
	var mat: StandardMaterial3D = _tracer_mat.duplicate()
	mat.albedo_color = color
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.look_at_from_position((from + to) * 0.5, to, Vector3.UP if absf((to - from).normalized().y) < 0.99 else Vector3.RIGHT)
	var t := mi.create_tween()
	t.tween_property(mat, "albedo_color:a", 0.0, 0.07)
	t.tween_callback(mi.queue_free)

static func impact(parent: Node, pos: Vector3, normal: Vector3, color := Color(1, 1, 1)) -> void:
	if _spark_mat == null:
		_spark_mat = StandardMaterial3D.new()
		_spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_spark_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(0.22, 0.22)
	mi.mesh = q
	var mat: StandardMaterial3D = _spark_mat.duplicate()
	mat.albedo_color = color
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.global_position = pos + normal * 0.03
	mi.rotation.z = randf() * TAU
	var t := mi.create_tween().set_parallel()
	t.tween_property(mi, "scale", Vector3.ONE * 1.8, 0.16)
	t.tween_property(mat, "albedo_color:a", 0.0, 0.16)
	t.chain().tween_callback(mi.queue_free)
