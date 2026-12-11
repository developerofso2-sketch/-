extends Node3D
## Sweep wrist offsets for one weapon: args OUT weapon_id "rx,ry,rz|lx,ly,lz;..."
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.55, 0.62, 0.72)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.85, 0.85, 0.9)
	add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50, -30, 0); add_child(sun)
	var cam := Camera3D.new(); cam.fov = 78; cam.near = 0.03; add_child(cam)
	var vm := WeaponViewModel.new(); cam.add_child(vm)
	var side := Camera3D.new(); side.fov = 30; side.near = 0.01; add_child(side)
	side.look_at_from_position(Vector3(0.9, -0.05, -0.3), Vector3(0.1, -0.2, -0.3))
	var w: WeaponData = load("res://data/weapons/%s.tres" % a[1]).duplicate()
	var combos := a[2].split(";")
	var i := 0
	for c in combos:
		var parts := c.split("|")
		var r := parts[0].split_floats(","); var l := parts[1].split_floats(",")
		w.right_hand_rot_deg = Vector3(r[0], r[1], r[2]); w.left_hand_rot_deg = Vector3(l[0], l[1], l[2])
		vm.set_weapon(w)
		for cc in [[cam, "fps"], [side, "side"]]:
			cc[0].make_current()
			for k in 6:
				vm.update_view(0.05, false, 0.0, true)
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s_%d_%s.png" % [a[0], i, cc[1]])
		i += 1
	get_tree().quit()
