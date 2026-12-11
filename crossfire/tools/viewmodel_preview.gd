extends Node3D
## Renders the first-person view of every weapon on a plain backdrop (for fitting hands).
## xvfb-run godot --rendering-driver opengl3 --path . --resolution 1600x720 res://tools/viewmodel_preview.tscn -- OUT_PREFIX
func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.55, 0.62, 0.72)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.85, 0.85, 0.9)
	add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50, -30, 0); add_child(sun)
	var cam := Camera3D.new(); cam.fov = 78; cam.near = 0.03; add_child(cam); cam.make_current()
	var vm := WeaponViewModel.new(); vm.debug_markers = true; cam.add_child(vm)
	var side := Camera3D.new(); side.fov = 40; side.near = 0.01; add_child(side)
	side.look_at_from_position(Vector3(1.1, -0.1, -0.2), Vector3(0, -0.18, -0.2))
	var top := Camera3D.new(); top.fov = 40; top.near = 0.01; add_child(top)
	top.look_at_from_position(Vector3(0.05, 1.1, -0.2), Vector3(0.05, -0.15, -0.2), Vector3.FORWARD)
	var ids: Array = ["m4a1", "ak47", "glock17", "m9"]
	if OS.get_cmdline_user_args().size() > 1: ids = [OS.get_cmdline_user_args()[1]]
	for id in ids:
		vm.set_weapon(load("res://data/weapons/%s.tres" % id))
		for aim in [false, true]:
			for i in 30:
				vm.update_view(0.05, aim, 0.0, true)
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s_%s_%s.png" % [out, id, "aim" if aim else "hip"])
			if not aim:
				for c in [[side, "side"], [top, "top"]]:
					c[0].make_current()
					for i in 3: await get_tree().process_frame
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png("%s_%s_%s.png" % [out, id, c[1]])
				cam.make_current()
	get_tree().quit()
