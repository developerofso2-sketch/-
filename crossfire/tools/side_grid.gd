extends SceneTree
## Orthographic side view of a model with a labelled grid (model units) to pick grip points.
## args: <model.glb> <out.png> view_axis(x|z) grid_step
func _init():
	var a := OS.get_cmdline_user_args()
	var root: Node3D = load(a[0]).instantiate()
	get_root().add_child(root)
	for m in root.find_children("*", "MeshInstance3D", true, false):
		for s in m.mesh.get_surface_count():
			var mat = m.mesh.surface_get_material(s)
			if mat is StandardMaterial3D:
				mat = mat.duplicate(); mat.metallic = 0.0; m.set_surface_override_material(s, mat)
	await process_frame
	var bb := AABB(); var first := true
	for m in root.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = m.global_transform * m.get_aabb()
		if first: bb = b; first = false
		else: bb = bb.merge(b)
	var step := float(a[3])
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.2, 0.22, 0.3)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(1, 1, 1)
	get_root().add_child(env)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var c := bb.get_center()
	var horiz := Vector3.RIGHT if a[2] == "z" else Vector3.BACK
	var span: float = maxf(bb.size.dot(horiz.abs()), bb.size.y) * 1.15
	cam.size = span; cam.near = 0.001; cam.far = 1000
	get_root().add_child(cam)
	var dir := Vector3(0, 0, 1) if a[2] == "z" else Vector3(1, 0, 0)
	cam.look_at_from_position(c + dir * span * 3, c)
	var im := ImmediateMesh.new(); var gm := MeshInstance3D.new(); gm.mesh = im
	var mat := StandardMaterial3D.new(); mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mat.vertex_color_use_as_albedo = true
	mat.no_depth_test = true
	im.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	var front := c + dir * span
	var lo: int = -int(ceil(span / step)); var hi: int = int(ceil(span / step))
	for i in range(lo, hi + 1):
		var col := Color(1, 0.2, 0.5, 0.8) if i == 0 else Color(1, 1, 0, 0.35)
		for p in [[horiz * i * step + Vector3(0, -span, 0), horiz * i * step + Vector3(0, span, 0)], [Vector3(0, i * step, 0) - horiz * span, Vector3(0, i * step, 0) + horiz * span]]:
			im.surface_set_color(col); im.surface_add_vertex(Vector3(p[0].x, p[0].y, p[0].z) * Vector3(1, 1, 1) + dir * span)
			im.surface_set_color(col); im.surface_add_vertex(Vector3(p[1].x, p[1].y, p[1].z) + dir * span)
	im.surface_end(); get_root().add_child(gm)
	get_root().size = Vector2i(1000, 1000)
	for f in 3: await process_frame
	get_root().get_texture().get_image().save_png(a[1])
	print("bb ", bb, " horiz=", horiz, " grid=", step, " (pink lines = 0)")
	quit()
