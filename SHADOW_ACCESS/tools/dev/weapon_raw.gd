extends Node3D
## Dev tool: raw imported weapon models in a row, seen along -Z (X right, Y up), plus their AABBs.
func _ready() -> void:
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.56, 0.6)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.8, 0.8, 0.8)
	add_child(env)
	var i := 0
	for f in ["pistol", "revolver", "p90", "rifle", "shotgun", "sniperrifle"]:
		var m: Node3D = (load("res://assets/models/weapons/%s.fbx" % f) as PackedScene).instantiate()
		add_child(m)
		var aabb := AABB()
		var first := true
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			var a: AABB = Weapon._rel_xf(m, mi) * (mi as MeshInstance3D).get_aabb()
			aabb = a if first else aabb.merge(a)
			first = false
		var s := 1.0 / aabb.size[aabb.get_longest_axis_index()]
		m.scale = Vector3.ONE * s
		m.position = Vector3((i % 3) * 1.3 - 1.3, 0.7 - (i / 3) * 1.4, 0) - aabb.get_center() * s
		print(f, " size ", aabb.size, " centre ", aabb.get_center())
		i += 1
	var cam := Camera3D.new(); add_child(cam)
	cam.position = Vector3(0, 0, 4.5)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 3.4
	for k in 10: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
