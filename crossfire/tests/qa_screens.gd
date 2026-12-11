extends Node
## Visual QA: renders screenshots of menu panels and training moments.
## xvfb-run godot --rendering-driver opengl3 --path . --resolution 2400x1080 res://tests/qa_screens.tscn -- OUTDIR TAG

var out := "user://qa"
var tag := "x"

func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [out, tag, name])

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: out = a[0]
	if a.size() > 1: tag = a[1]
	DirAccess.make_dir_recursive_absolute(out)
	Settings.set_value("side", "CT"); Settings.set_value("target_count", 10); Settings.set_value("show_fps", true)
	var menu: MainMenu = load("res://scenes/menu/main_menu.tscn").instantiate()
	add_child(menu)
	for i in 40: await get_tree().process_frame
	await shot("menu_play")
	for p in ["modes", "agents", "settings"]:
		menu.show_panel(p)
		for i in 40: await get_tree().process_frame
		await shot("menu_" + p)
	menu.queue_free()
	await get_tree().process_frame
	var tr: Training = load("res://scenes/training/training.tscn").instantiate()
	add_child(tr)
	for i in 30: await get_tree().process_frame
	await shot("train_spawn")
	for wi in tr.player.loadout.size():
		tr.player.equip(wi, true)
		for i in 12: await get_tree().process_frame
		await shot("weapon_%s" % tr.player.weapon.id)
	tr.player.equip(0, true)
	if Settings.get_value("side") == "CT":
		Settings.set_value("side", "T")
		tr.player.set_loadout("T")
		for i in 12: await get_tree().process_frame
		await shot("weapon_%s" % tr.player.weapon.id)
		Settings.set_value("side", "CT")
		tr.player.set_loadout("CT")
	# aim at a visible dummy, hit it (white marker), then finish it (red marker)
	var d: TargetDummy = null
	var space := tr.player.get_world_3d().direct_space_state
	for x in tr.dummies:
		if x.moving: continue
		var r := HitDetection.cast(space, tr.player.camera.global_position, x.global_position + Vector3(0, 1.3, 0) - tr.player.camera.global_position, 300, [tr.player.get_rid()])
		if not r.is_empty() and r.hurtbox and r.hurtbox.get_receiver() == x:
			d = x
			break
	tr.player.weapon.spread_hip_deg = 0.0
	if d:
		await _aim(tr.player, d.global_position + Vector3(0, 1.2, 0))
		for i in 10: await get_tree().process_frame
		await shot("train_aim_dummy")
		Engine.time_scale = 0.02  # software GL in CI is ~3 FPS; freeze the marker animation for the capture
		tr.player.fire_once()
		await get_tree().process_frame
		await shot("train_hitmarker_white")
		Engine.time_scale = 1.0
		for i in 30: await get_tree().process_frame
		await _aim(tr.player, d.global_position + Vector3(0, 1.77, 0))
		Engine.time_scale = 0.02
		tr.player.fire_once()
		await get_tree().process_frame
		await shot("train_elimination_red")
		Engine.time_scale = 1.0
		for i in 40: await get_tree().process_frame
		await shot("train_after_kill")
	Input.action_press("aim"); await get_tree().physics_frame; await get_tree().physics_frame; Input.action_release("aim")
	for i in 30: await get_tree().process_frame
	await shot("train_aiming")
	Input.action_press("aim"); await get_tree().physics_frame; await get_tree().physics_frame; Input.action_release("aim")
	var views := [[Vector3(24, 3.3, 0), Vector3(60, 3, 0), "deck_view_far_hall"], [Vector3(15, 2, -25), Vector3(30, 4, -25), "crossing_ramp"],
		[Vector3(49, 2, 55), Vector3(49, 3, 130), "lane_c"], [Vector3(-20, 2, 30), Vector3(10, 2, -10), "zone_a_covers"]]
	for v in views:
		tr.player.global_position = v[0]
		tr.player.velocity = Vector3.ZERO
		await _aim(tr.player, v[1])
		for i in 20: await get_tree().process_frame
		await shot("train_" + v[2])
	tr.hud.set_paused(true)
	for i in 20: await get_tree().process_frame
	await shot("train_pause")
	tr.hud.set_paused(false)
	for x in tr.dummies:
		var info := HitInfo.new(); info.damage = 999; info.direction = Vector3.FORWARD
		x.receive_hit(info)
	await get_tree().create_timer(1.6).timeout
	await shot("train_complete")
	get_tree().quit()

func _aim(p: Player, point: Vector3) -> void:
	var dir := (point - p.camera.global_position).normalized()
	p.rotation.y = atan2(-dir.x, -dir.z)
	p._pitch = asin(clampf(dir.y, -1, 1))
	p.head.rotation.x = p._pitch
	await get_tree().physics_frame
