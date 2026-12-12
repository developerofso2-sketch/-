extends Node
## Development tool (not used in normal play): with `-- --shots=<json>` the game starts,
## moves the player/camera to each pose from the JSON list, waits for the frame to settle
## and saves a PNG. Used for visual QA from the command line.
## JSON: [{"name": "lobby", "pos": [x, y, z], "yaw": deg, "pitch": deg, "outfit": "waiter",
##         "frames": 40, "dist": 3.4, "menu": false, "inventory": false, "settle": 1.0,
##         "draw": true (pistol out), "marker": "hit"|"kill",
##         "freeze": true (NPCs stop reacting, for weapon shots)}]

var shots: Array = []
var out_dir := "user://shots"
var main: Node


func start(path: String, dir: String, m: Node) -> void:
	main = m
	out_dir = dir
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Array:
		shots = parsed
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame


func _run() -> void:
	var first: Dictionary = shots[0] if not shots.is_empty() else {}
	if first.get("menu", false):
		await _wait(30)
		_save("menu")
		shots.pop_front()
	if first.has("mission"):
		GameState.mission_id = str(first["mission"])
	main.start_game({})
	await _wait(20)
	while GameState.world == null or not GameState.world.built:
		await _wait(5)
	var g: Game = GameState.world
	await _wait(30)
	if g.overlays.is_open():
		g.overlays.close_all()
	for s in shots:
		var sd: Dictionary = s
		if sd.has("outfit"):
			GameState.outfit = str(sd["outfit"])
			Events.outfit_changed.emit(GameState.outfit)
		if sd.has("items"):
			for it in sd["items"]:
				GameState.add_item(str(it))
		var p: Array = sd.get("pos", [0, 0, 0])
		g.player.global_position = Vector3(p[0], p[1], p[2])
		g.player.velocity = Vector3.ZERO
		if sd.has("body_yaw"):
			g.player.body.rotation.y = deg_to_rad(float(sd["body_yaw"]))
		g.cam.yaw = float(sd.get("yaw", 0.0))
		g.cam.pitch = float(sd.get("pitch", -12.0))
		g.cam.distance = float(sd.get("dist", 3.4))
		g.cam.snap_to_target()
		if sd.has("time"):
			GameState.mission_time = float(sd["time"])
		g.player.visible = not sd.get("hide_player", false)
		if sd.has("ambient"):
			g.world_env.environment.ambient_light_energy = float(sd["ambient"])
			g.world_env.environment.glow_intensity = float(sd.get("glow", 0.9))
			g.world_env.environment.fog_enabled = false
			g.world_env.environment.tonemap_exposure = float(sd.get("exposure", 1.0))
		g.hud.visible = not sd.get("hide_hud", false)
		g.touch.visible = not sd.get("hide_hud", false)
		if sd.has("crouch"):
			g.player.crouch_toggle = bool(sd["crouch"])
		if sd.has("move"):
			var mv: Array = sd["move"]
			g.player.input_dir = Vector2(mv[0], mv[1])
		get_tree().paused = false
		await get_tree().create_timer(float(sd.get("settle", 0.8))).timeout
		await _wait(int(sd.get("frames", 10)))
		if sd.get("freeze", false):
			for n in g.npcs:
				n.set_physics_process(false)
		if sd.get("draw", false) and not g.player.weapon.drawn:
			g.player.toggle_weapon()
			await _wait(30)
		elif not sd.get("draw", false) and g.player.weapon.drawn:
			g.player.weapon.holster()
			await _wait(5)
		if sd.has("garrote_on"):
			# stage the fiber-wire scene on a named NPC: stand behind them and start it
			var t: NPC = g.get_node_or_null(str(sd["garrote_on"]))
			if t:
				t.set_physics_process(true)
				t.state = NPC.S.OBSERVING
				t.wait_timer = 60.0
				t.suspicion = 0.0
				t.sees_player = false
				var fwd := -t.global_transform.basis.z
				g.player.global_position = t.global_position - fwd * 0.9 + Vector3(0, 0.05, 0)
				g.player.body.rotation.y = t.rotation.y
				await _wait(6)
				g.player._scan_timer = 0.0
				await _wait(3)
				g.player.start_garrote()
				await get_tree().create_timer(float(sd.get("into", 1.5))).timeout
		if sd.has("marker"):
			Events.hit_marker.emit(str(sd["marker"]) == "kill")
			await _wait(3)
		if sd.get("inventory", false):
			g.overlays.open_inventory()
			await _wait(10)
		if sd.get("pause", false):
			g.overlays.open_pause()
			await _wait(10)
		if sd.get("settings", false):
			g.overlays.open_settings()
			await _wait(10)
		if sd.has("dialog"):
			var n: Node = g.get_node_or_null(str(sd["dialog"]))
			if n:
				Events.dialogue_requested.emit(n, str(n.get("dialog_id")))
				await _wait(10)
		if sd.get("end", false):
			g.overlays.open_end()
			await _wait(10)
		_save(str(sd.get("name", "shot")))
		g.player.input_dir = Vector2.ZERO
		g.overlays.close_all()
		g.cam.distance = 3.4
	get_tree().quit()


func _save(n: String) -> void:
	var img := get_viewport().get_texture().get_image()
	var path := out_dir.path_join(n + ".png")
	img.save_png(path)
	var dc := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var objs := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
	var vram := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)
	print("SHOT %s %s draws=%d prims=%d objects=%d vram=%.0fMB" % [path, img.get_size(), dc, prims, objs, vram / 1048576.0])
