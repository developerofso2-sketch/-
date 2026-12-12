extends Node3D
## Dev tool: renders every weapon model from data/items/weapons.json (or raw files) side by side.
## xvfb-run godot --path . res://tools/dev/weapon_preview.tscn -- out.png
func _ready() -> void:
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.56, 0.6)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.7, 0.7)
	add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-40, -30, 0); add_child(sun)
	var ids: Array = GameData.weapons.keys() if "weapons" in GameData else []
	var i := 0
	for id in ids:
		var w := Weapon.new()
		add_child(w)
		w.set_weapon(id)
		w.visible = true
		w.position = Vector3(0, 0.55 - i * 0.22, 0)
		var l := Label3D.new(); l.text = id; l.pixel_size = 0.0015; l.position = Vector3(-0.45, 0, 0); w.add_child(l)
		i += 1
	var cam := Camera3D.new(); add_child(cam)
	cam.position = Vector3(1.6, -0.1, 0.0)
	cam.look_at(Vector3(0, -0.1 - 0.0, 0))
	cam.fov = 50
	for k in 15: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
