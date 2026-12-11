extends SceneTree
## Dev tool: renders RiggedCharacter in several retargeted clips side by side.
func _initialize():
	var root := Node3D.new()
	get_root().add_child(root)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.2, 0.2, 0.22)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.7, 0.7)
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	root.add_child(sun)
	var cases := [[0.0, false, ""], [1.35, false, ""], [3.0, false, ""], [0.0, false, "sit"], [0.0, false, "talk"], [1.0, true, ""]]
	var chars: Array = []
	for i in cases.size():
		var c := RiggedCharacter.new()
		root.add_child(c)
		c.build({"style": "security"} if i % 2 == 0 else {"style": "suit"})
		c.position = Vector3(-3.0 + i * 1.2, 0, 0)
		c.rotation.y = deg_to_rad(-35)
		chars.append(c)
	print("bake ms ", RiggedCharacter.bake_time_ms())
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.1, 5.2)
	cam.current = true
	root.add_child(cam)
	for f in 45:
		for i in chars.size():
			chars[i].animate(1.0 / 60.0, cases[i][0], cases[i][1], cases[i][2])
		await process_frame
	get_root().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	print("clips ", chars.map(func(c): return c.current_clip()))
	quit()
