extends SceneTree
## Renders a model from 4 sides, camera auto-fitted to its bounds.
## xvfb-run godot --rendering-driver opengl3 --path . --script res://tools/view_glb.gd -- <model.glb> <out.png>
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
	var aabb := AABB(); var first := true
	for m in root.find_children("*", "MeshInstance3D", true, false):
		var bb: AABB = m.global_transform * m.get_aabb()
		if first: aabb = bb; first = false
		else: aabb = aabb.merge(bb)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.25, 0.3, 0.4)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.8, 0.8, 0.8)
	get_root().add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-40, 30, 0); get_root().add_child(sun)
	var cam := Camera3D.new(); cam.fov = 40; cam.far = 10000; cam.near = 0.001; get_root().add_child(cam)
	get_root().size = Vector2i(600, 600)
	var c := aabb.get_center(); var r := aabb.size.length() * 1.4
	var imgs := []
	for d in [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0.01, 1, 0)]:
		cam.look_at_from_position(c + d.normalized() * r, c)
		for f in 3: await process_frame
		imgs.append(get_root().get_texture().get_image())
	var out := Image.create(1200, 1200, false, Image.FORMAT_RGBA8)
	for i in 4:
		var im: Image = imgs[i]; im.convert(Image.FORMAT_RGBA8); im.resize(600, 600)
		out.blit_rect(im, Rect2i(0, 0, 600, 600), Vector2i((i % 2) * 600, (i / 2) * 600))
	out.save_png(a[1])
	print("AABB ", aabb)
	quit()
