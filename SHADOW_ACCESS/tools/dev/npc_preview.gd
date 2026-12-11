extends SceneTree
## Dev tool: renders a row of Kenney-bodied NPCs in different outfits + the guard model.
func _initialize():
	var root := Node3D.new()
	get_root().add_child(root)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.22, 0.22, 0.24)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.65, 0.65, 0.65)
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 25, 0)
	root.add_child(sun)
	var K := "res://assets/models/kenney/"
	var looks := [
		{"model": K + "character-medium.glb", "skin": "humanMaleA", "style": "suit", "colors": {"jacket": "#1f2430", "shirt": "#e8e4da", "pants": "#1f2430", "accent": "#7a1f2b"}},
		{"model": K + "character-feminine.glb", "skin": "humanFemaleA", "style": "dress", "colors": {"jacket": "#6e1423", "pants": "#6e1423"}},
		{"model": K + "character-medium.glb", "skin": "survivorMaleB", "style": "waiter", "colors": {"jacket": "#16171b", "shirt": "#f1efe9", "pants": "#16171b", "accent": "#16171b"}},
		{"model": K + "character-large.glb", "skin": "criminal-masculine", "style": "technician", "colors": {"jacket": "#34495a", "pants": "#2b3a47"}},
		{"model": K + "character-feminine.glb", "skin": "skater-feminine", "style": "admin", "colors": {"jacket": "#1f2a44", "shirt": "#e9e6df", "pants": "#1f2a44", "accent": "#c9a227"}},
		{"model": K + "character-medium.glb", "skin": "adventurer", "style": "chef", "colors": {"jacket": "#f4f3ef", "pants": "#2b2b2b"}},
		{"style": "security"},
	]
	var chars := []
	for i in looks.size():
		var c := RiggedCharacter.new()
		root.add_child(c)
		c.build(looks[i])
		c.position = Vector3(-3.3 + i * 1.1, 0, 0)
		c.rotation.y = deg_to_rad(160)
		chars.append(c)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.1, 4.6)
	cam.current = true
	root.add_child(cam)
	for f in 30:
		for i in chars.size():
			chars[i].animate(1.0 / 60.0, 1.3 if i == 2 else 0.0, false, "talk" if i == 4 else "")
		await process_frame
	get_root().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	quit()
