extends SceneTree
## Dev tool: renders imported models side by side to a PNG.
## xvfb-run godot --path . --script res://tools/dev/model_preview.gd -- out.png
func _initialize():
	var root := Node3D.new()
	get_root().add_child(root)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.2, 0.2, 0.22)
	env.environment.ambient_light_color = Color(0.7, 0.7, 0.7)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	root.add_child(sun)
	var x := -0.8
	for p in ["res://assets/models/characters/security_guard.glb", "res://assets/animations/ual_standard.glb"]:
		var n: Node3D = (load(p) as PackedScene).instantiate()
		n.position.x = x
		root.add_child(n)
		x += 1.6
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.0, 3.6)
	cam.current = true
	root.add_child(cam)
	for i in 20:
		await process_frame
	var img := get_root().get_texture().get_image()
	var out := OS.get_cmdline_user_args()[0]
	img.save_png(out)
	print("saved ", out)
	quit()
