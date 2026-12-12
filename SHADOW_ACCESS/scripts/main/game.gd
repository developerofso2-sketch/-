class_name Game
extends Node3D
## One mission run: builds environment, level, player, camera, NPCs, mission and UI,
## routes events between them, applies graphics settings, runs the elevator, alarm
## and checkpoint logic.

var main: Node = null
var level: ComplexLevel
var zones: ZoneMap
var graph: WaypointGraph
var player: Player
var cam: FollowCamera
var npcs: Array = []
var mission: Mission
var hud: Hud
var markers: WorldMarkers
var hints: Hints
var touch: TouchControls
var overlays: Overlays
var sun: DirectionalLight3D
var world_env: WorldEnvironment
var speech_active := false
var takedown_active := false
var speaker: NPC = null
var _fade: ColorRect
var _riding := false
var _tick := 0.0
var _no_alert_time := 0.0
var _autosave := 0.0
var _caught := false
var _ui_layer: CanvasLayer
var _show_intro := false
var _save: Dictionary = {}


func setup(save: Dictionary, main_node: Node) -> void:
	main = main_node
	_save = save
	if save.is_empty():
		GameState.reset_run()
		_show_intro = true
	else:
		GameState.restore(save)


var built := false
var build_error := ""


func _ready() -> void:
	GameState.world = self
	# The world is built by build_async(), driven by the loader in main.gd.


## Builds the mission in stages, yielding a frame between them so the loading screen can
## draw real progress. progress(fraction, stage_key) is called after each stage.
## Returns true on success; on failure build_error says what broke.
func build_async(progress: Callable) -> bool:
	var q := int(GameState.settings["quality"])
	progress.call(0.05, "load_stage_env")
	await get_tree().process_frame
	_build_environment(q)
	progress.call(0.12, "load_stage_level")
	await get_tree().process_frame
	var mdef: Dictionary = GameData.missions.get(GameState.mission_id, {})
	level = make_level(str(mdef.get("level", "complex")))
	level.build(self, q)
	_apply_atmosphere(level.atmosphere(), q)
	zones = level.zones
	graph = level.graph
	if level.b.shape_count < 50 or graph.ids.is_empty():
		build_error = "level geometry"
		return false
	progress.call(0.45, "load_stage_player")
	await get_tree().process_frame
	player = Player.new()
	player.name = "Player"
	add_child(player)
	cam = FollowCamera.new()
	cam.name = "CameraRig"
	add_child(cam)
	cam.target = player
	player.cam_rig = cam
	var start := level.spawn
	var yaw := level.spawn_yaw
	if not _save.is_empty():
		var sp: Dictionary = _save.get("player", {})
		if not sp.is_empty():
			start = Vector3(float(sp.get("x", start.x)), float(sp.get("y", start.y)) + 0.05, float(sp.get("z", start.z)))
			yaw = float(sp.get("yaw", 0.0))
	player.global_position = start
	cam.set_yaw_rad(yaw)
	cam.snap_to_target()
	# NPCs in small batches
	var defs: Array = []
	for d in GameData.npcs_for(GameState.mission_id):
		if _npc_condition_ok(d):
			defs.append(d)
	for i in defs.size():
		var n := NPC.new()
		n.setup(defs[i], self, graph)
		add_child(n)
		npcs.append(n)
		if n.npc_id == "speaker":
			speaker = n
		if i % 4 == 3:
			progress.call(0.5 + 0.35 * float(i + 1) / defs.size(), "load_stage_npc")
			await get_tree().process_frame
	var dead_ids: Array = _save.get("dead_npcs", [])
	for n in npcs:
		if dead_ids.has((n as NPC).npc_id):
			(n as NPC)._die()
	GameState.stats["kills"] = int(_save.get("stats", {}).get("kills", GameState.stats.get("kills", 0)))
	if npcs.size() != defs.size():
		build_error = "npc"
		return false
	progress.call(0.88, "load_stage_mission")
	await get_tree().process_frame
	_spawn_props(mdef.get("props", []))
	for it in level.interactables:
		if it is Pickup:
			(it as Pickup).sync_from_state()
	if GameState.has_flag("archive_unlocked") and level.doors.has("archive"):
		level.doors["archive"].unlocked_by_code = true
	mission = Mission.new()
	mission.name = "Mission"
	add_child(mission)
	mission.setup(GameState.mission_id)
	if mission.objectives.is_empty():
		build_error = "mission data"
		return false
	# UI
	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 5
	add_child(_ui_layer)
	markers = WorldMarkers.new()
	markers.world = self
	_ui_layer.add_child(markers)
	hud = Hud.new()
	hud.world = self
	_ui_layer.add_child(hud)
	hints = Hints.new()
	hints.world = self
	add_child(hints)
	touch = TouchControls.new()
	touch.player = player
	touch.camera = cam
	_ui_layer.add_child(touch)
	touch.action.connect(_on_touch_action)
	overlays = Overlays.new()
	overlays.world = self
	_ui_layer.add_child(overlays)
	overlays.closed.connect(func(): touch.release_all())
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	UiTheme.full_rect(_fade)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_fade)
	Events.mission_completed.connect(_on_mission_completed)
	Events.settings_changed.connect(_apply_graphics)
	Events.alarm_raised.connect(func(_s): Sfx.set_music("music_alarm", -9.0))
	_apply_graphics()
	hud._rebuild_objectives()
	progress.call(0.97, "load_stage_warmup")
	# one rendered frame so shaders and meshes are uploaded before play starts
	await get_tree().process_frame
	await get_tree().process_frame
	built = true
	progress.call(1.0, "load_stage_done")
	return true


## Level registry: the mission file's "level" picks the map class.
const LEVELS := {
	"complex": "res://scripts/levels/complex_level.gd", "hotel": "res://scripts/levels/hotel_level.gd",
	"club": "res://scripts/levels/club_level.gd", "tower": "res://scripts/levels/tower_level.gd",
	"port": "res://scripts/levels/port_level.gd",
}


static func make_level(key: String) -> ComplexLevel:
	var path: String = LEVELS.get(key, LEVELS["complex"])
	if not ResourceLoader.exists(path):
		path = LEVELS["complex"]
	return (load(path) as GDScript).new()


## Story props from the mission file ("props"), see StoryProp.
func _spawn_props(list: Array) -> void:
	for d in list:
		var pd: Dictionary = d
		var pr := StoryProp.new()
		pr.name = "Prop_" + str(pd.get("id", ""))
		var pa: Array = pd.get("pos", [0, 0, 0])
		pr.position = Vector3(pa[0], pa[1], pa[2])
		pr.rotation.y = deg_to_rad(float(pd.get("yaw", 0.0)))
		pr.setup(pd, level.prop_visual(str(pd.get("visual", "box"))))
		level.root.add_child(pr)
		level.interactables.append(pr)
		if GameState.has_flag("prop_used_" + str(pd.get("id", ""))):
			pr.used = true


# ------------------------------------------------------------------ accidents
var traps: Array = []          # armed accident traps


## Arms an accident (from a StoryProp): {"id", "at": [x,y,z], "radius", "npc": id or "",
## "toast": key, "sound": name}. The first matching person to enter the radius dies.
func arm_trap(t: Dictionary) -> void:
	var a: Array = t.get("at", [0, 0, 0])
	var tr := t.duplicate()
	tr["pos"] = Vector3(a[0], a[1], a[2])
	traps.append(tr)
	GameState.set_flag("trap_" + str(t.get("id", "")))


func _check_traps() -> void:
	for tr in traps.duplicate():
		var p: Vector3 = tr["pos"]
		var r := float(tr.get("radius", 1.5))
		var who := str(tr.get("npc", ""))
		for n in npcs:
			var npc: NPC = n
			if npc.is_dead() or (who != "" and npc.npc_id != who):
				continue
			var d := npc.global_position - p
			if absf(d.y) < 1.5 and Vector2(d.x, d.z).length() < r:
				traps.erase(tr)
				Sfx.play_at(str(tr.get("sound", "metal_drop")), p + Vector3.UP, 0.0, 1.0, 30.0)
				npc.die_accident()
				GameState.set_flag("trap_fired_" + str(tr.get("id", "")))
				if tr.has("toast"):
					Events.toast(Loc.t(str(tr["toast"])), "objective")
				break


# ------------------------------------------------------------------ atmosphere
var weather: Node3D = null
var _atmo: Dictionary = {}
var _thunder_t := 0.0
var _horn_t := 15.0


## Per-map look: sky, sun, ambient, fog, exposure, weather, outdoor sound, music.
func _apply_atmosphere(a: Dictionary, q: int) -> void:
	_atmo = a
	if a.is_empty():
		return
	var env := world_env.environment
	var sm: ProceduralSkyMaterial = env.sky.sky_material
	sm.sky_top_color = a.get("sky_top", sm.sky_top_color)
	sm.sky_horizon_color = a.get("sky_horizon", sm.sky_horizon_color)
	sm.ground_horizon_color = a.get("ground", sm.ground_horizon_color)
	sm.ground_bottom_color = (a.get("ground", sm.ground_bottom_color) as Color).darkened(0.5)
	sm.sun_angle_max = float(a.get("sun_disc", 8.0))
	env.ambient_light_color = a.get("ambient", env.ambient_light_color)
	env.ambient_light_energy = float(a.get("ambient_energy", env.ambient_light_energy))
	env.fog_light_color = a.get("fog", env.fog_light_color)
	env.fog_density = float(a.get("fog_density", env.fog_density))
	env.tonemap_exposure = float(a.get("exposure", 1.0))
	env.glow_intensity = float(a.get("glow", env.glow_intensity))
	sun.rotation_degrees = a.get("sun_rot", sun.rotation_degrees)
	sun.light_color = a.get("sun_color", sun.light_color)
	sun.light_energy = float(a.get("sun_energy", sun.light_energy))
	if bool(a.get("rain", false)):
		weather = Rain.new()
		weather.name = "Rain"
		(weather as Rain).density = 1.0 if q > 0 else 0.5
		add_child(weather)


func _process_weather(delta: float) -> void:
	if weather and cam and cam.cam:
		weather.global_position = cam.cam.global_position
		# no rain under a roof: only shown while the camera is outdoors
		weather.visible = level.is_outdoors(cam.cam.global_position) or level.is_outdoors(player.global_position)
	if _atmo.has("horn_interval"):
		_horn_t -= delta
		if _horn_t <= 0.0:
			_horn_t = float(_atmo["horn_interval"]) * randf_range(0.8, 1.3)
			Sfx.play_at("ship_horn", Vector3(0, 8, 60), 2.0, 1.0, 400.0)
	if bool(_atmo.get("storm", false)):
		_thunder_t -= delta
		if _thunder_t <= 0.0:
			_thunder_t = randf_range(22.0, 45.0)
			Sfx.play_ui("thunder", -10.0)
			var e0 := sun.light_energy
			var tw := create_tween()
			tw.tween_property(sun, "light_energy", e0 + 2.5, 0.06)
			tw.tween_property(sun, "light_energy", e0, 0.35)


## NPC entries may depend on campaign consequences: "if_campaign": {"m1_no_alarm": false}.
func _npc_condition_ok(d: Dictionary) -> bool:
	var cond: Dictionary = d.get("if_campaign", {})
	for k in cond.keys():
		if Campaign.flag(k, null) != cond[k]:
			return false
	return true


## Called by the loader once the loading screen is gone.
func begin() -> void:
	Sfx.set_music("music_lounge", -14.0)
	if _show_intro:
		overlays.open_intro()


func _exit_tree() -> void:
	if GameState.world == self:
		GameState.world = null
	get_tree().paused = false


# ------------------------------------------------------------------ environment
func _build_environment(q: int) -> void:
	world_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.10, 0.14, 0.27)
	sm.sky_horizon_color = Color(0.86, 0.56, 0.42)
	sm.sky_curve = 0.12
	sm.ground_bottom_color = Color(0.05, 0.05, 0.06)
	sm.ground_horizon_color = Color(0.45, 0.33, 0.3)
	sm.sun_angle_max = 8.0
	sm.sun_curve = 0.08
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_64 if q < 2 else Sky.RADIANCE_SIZE_128
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.60, 0.60, 0.66)
	env.ambient_light_energy = 0.5
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0
	env.glow_enabled = q > 0
	env.glow_intensity = 0.55
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	env.fog_enabled = true
	env.fog_light_color = Color(0.48, 0.42, 0.45)
	env.fog_density = 0.0035
	env.fog_sky_affect = 0.25
	world_env.environment = env
	add_child(world_env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-21, -40, 0)
	sun.light_color = Color(1.0, 0.74, 0.52)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.2
	add_child(sun)


func _apply_graphics() -> void:
	var s := GameState.settings
	var vp := get_viewport()
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = clampf(float(s["render_scale"]), 0.5, 1.0)
	var sh := int(s["shadows"])
	sun.shadow_enabled = sh > 0
	if sh == 1:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.directional_shadow_max_distance = 28.0
		RenderingServer.directional_shadow_atlas_set_size(1024, true)
	elif sh == 2:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sun.directional_shadow_max_distance = 55.0
		RenderingServer.directional_shadow_atlas_set_size(2048, true)
	var vd := float(s["view_distance"])
	for n in npcs:
		(n as NPC).body.set_visibility_range(vd)
	if world_env:
		world_env.environment.fog_density = 0.0035 * (60.0 / maxf(vd, 30.0))


# ------------------------------------------------------------------ queries
func get_player_position() -> Vector3:
	return player.global_position if player else Vector3.ZERO


func get_player_transform() -> Array:
	return [player.global_position, cam.get_yaw()]


func is_outdoors(p: Vector3) -> bool:
	return level.is_outdoors(p)


# ------------------------------------------------------------------ loop
func _process(delta: float) -> void:
	if not built or player == null:
		return
	# action prompt
	var f := player.focused
	if f and is_instance_valid(f) and not player.controls_locked:
		touch.interact_prompt = f.call("get_prompt")
		touch.interact_detail = f.call("get_detail")
	else:
		touch.interact_prompt = ""
		touch.interact_detail = ""
	_process_weather(delta)
	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.5
		_update_audio_zone()
		_update_alarm(0.5)
		if not traps.is_empty():
			_check_traps()
	_autosave += delta
	if _autosave > 90.0 and not overlays.is_open() and not GameState.alarm_active:
		_autosave = 0.0
		GameState.save_checkpoint()


func _update_audio_zone() -> void:
	var z := zones.zone_at(player.global_position)
	var amb := str(z.get("amb", "amb_room"))
	# each map has its own outdoor bed (rain, wind on the roof, the sea)
	if amb == "amb_city" and _atmo.has("outdoor_amb"):
		amb = str(_atmo["outdoor_amb"])
	var vol := -8.0
	if amb == "amb_cafe":
		vol = -6.0 if str(z["id"]) == "restaurant" else -12.0
	Sfx.set_ambience(amb, vol)
	if not GameState.alarm_active:
		var id := str(z["id"])
		var mv := -26.0
		if id == "restaurant":
			mv = -11.0
		elif id in ["lobby", "gallery", "terrace", "lounge"]:
			mv = -17.0
		var mz: Dictionary = _atmo.get("music_zones", {})
		if mz.has(id):
			mv = float(mz[id])
		Sfx.set_music(str(_atmo.get("music", "music_lounge")), mv)


func _update_alarm(dt: float) -> void:
	if not GameState.alarm_active:
		return
	var any := false
	for n in npcs:
		if (n as NPC).state == NPC.S.ALERTED:
			any = true
			break
	_no_alert_time = 0.0 if any else _no_alert_time + dt
	if _no_alert_time > 12.0:
		GameState.clear_alarm()


func _unhandled_input(e: InputEvent) -> void:
	if not built:
		return
	if overlays.is_open():
		return
	if e.is_action_pressed("pause"):
		overlays.open_pause()
	elif e.is_action_pressed("inventory"):
		overlays.open_inventory()
	elif e.is_action_pressed("objectives"):
		hud.toggle_objectives()
	elif e.is_action_pressed("debug_toggle"):
		GameState.set_setting("debug_npc", not bool(GameState.settings["debug_npc"]))


func _on_touch_action(n: String) -> void:
	if overlays.is_open() or _caught:
		return
	match n:
		"interact":
			player.try_interact()
		"run":
			player.toggle_run()
		"crouch":
			player.toggle_crouch()
		"inventory":
			overlays.open_inventory()
		"weapon":
			player.toggle_weapon()
		"fire":
			player.trigger_held = true
			player.fire_weapon()
		"fire_up":
			player.trigger_held = false
		"swap":
			player.cycle_weapon()
		"garrote":
			player.start_garrote()
		"tool":
			player.use_tool()
		"reload":
			player.reload_weapon()
		"pause":
			overlays.open_pause()


# ------------------------------------------------------------------ systems
func set_speech_active(on: bool, npc: NPC) -> void:
	speech_active = on
	if on:
		var key := str(mission.data.get("listen", {}).get("speech_toast", "board_speech_now")) if mission else "board_speech_now"
		Events.toast(Loc.t(key), "info")


## Seconds until the chairman's speech starts (0 while it runs). Rough but live.
func speech_eta() -> float:
	if speaker == null:
		return 9999.0
	if speech_active:
		return 0.0
	var routine := speaker.routine
	var idx := speaker.step_i
	var t := 0.0
	var speed := maxf(speaker.walk_speed, 0.5)
	if speaker.state in [NPC.S.WALKING, NPC.S.RETURNING_TO_ROUTE]:
		var left := 0.0
		var prev := speaker.global_position
		for i in range(speaker.path_i, speaker.path.size()):
			left += prev.distance_to(speaker.path[i])
			prev = speaker.path[i]
		t += left / speed
	else:
		t += maxf(speaker.wait_timer, 0.0)
		idx = (idx + 1) % routine.size()
		t += 25.0
	var guard := 0
	while str(routine[idx].get("do", "")) != "speech" and guard < 8:
		if not (speaker.state in [NPC.S.WALKING, NPC.S.RETURNING_TO_ROUTE] and idx == speaker.step_i):
			pass
		t += float(routine[idx].get("wait", 10.0)) + 25.0
		idx = (idx + 1) % routine.size()
		guard += 1
	return t


func dead_npc_ids() -> Array:
	var out: Array = []
	for n in npcs:
		if (n as NPC).is_dead():
			out.append((n as NPC).npc_id)
	return out


func on_body_found(body_npc: NPC, finder: NPC) -> void:
	GameState.stats["bodies_found"] = int(GameState.stats.get("bodies_found", 0)) + 1
	Events.toast(Loc.t("msg_body_found", [finder.display_name]), "danger")
	if finder.is_guard:
		GameState.raise_alarm(finder.display_name)
		broadcast_alarm(body_npc.global_position, finder)


func report_to_guard(p: Vector3, reporter: NPC) -> void:
	var best: NPC = null
	var bd := INF
	for n in npcs:
		var g: NPC = n
		if not g.is_guard or g.state == NPC.S.ALERTED or g.is_dead():
			continue
		var d := g.global_position.distance_to(p) + absf(g.global_position.y - p.y) * 10.0
		if d < bd:
			bd = d
			best = g
	if best:
		best.order_investigate(p, 1.05)
		Events.toast(Loc.t("msg_reported", [reporter.display_name]), "warn")


func broadcast_alarm(p: Vector3, source: NPC) -> void:
	for n in npcs:
		var g: NPC = n
		if g == source or not g.is_guard or g.state == NPC.S.ALERTED or g.is_dead():
			continue
		if g.global_position.distance_to(p) < 32.0:
			g.order_investigate(p, 1.35)


func on_player_caught(by: NPC) -> void:
	if _caught:
		return
	_caught = true
	GameState.stats["caught"] = int(GameState.stats.get("caught", 0)) + 1
	Sfx.play_ui("alert")
	Events.player_caught.emit(by.display_name)
	player.controls_locked = true
	overlays.open_caught(by.display_name)


func ride_elevator(from_floor: int) -> void:
	if _riding:
		return
	_riding = true
	player.controls_locked = true
	touch.release_all()
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.35)
	await tw.finished
	var to_upper := from_floor == 0
	var car := level.elevator_car
	var target_y: float = level.up_y if to_upper else 0.0
	car.position.y = target_y
	var dest := level.elevator_upper if to_upper else level.elevator_ground
	player.global_position = dest + Vector3(0, 0.05, 0)
	player.velocity = Vector3.ZERO
	cam.set_yaw_rad(0.0 if to_upper else PI)
	cam.snap_to_target()
	Sfx.play_ui("elevator_ding", -4.0)
	await get_tree().create_timer(0.6).timeout
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.45)
	await tw2.finished
	player.controls_locked = false
	_riding = false


func respawn_player() -> void:
	player.global_position = level.spawn
	player.velocity = Vector3.ZERO


func _on_mission_completed() -> void:
	SaveSystem.delete()
	player.controls_locked = true
	await get_tree().create_timer(1.2).timeout
	overlays.open_end()


func load_checkpoint() -> void:
	var data := SaveSystem.read()
	if main and main.has_method("start_game"):
		main.start_game(data)


func restart_mission() -> void:
	SaveSystem.delete()
	if main and main.has_method("start_game"):
		main.start_game({})


func start_next(mission_id: String) -> void:
	if main and main.has_method("start_mission"):
		main.start_mission(mission_id)


func quit_to_menu() -> void:
	if not mission.finished and not _caught:
		GameState.save_checkpoint()
	if main and main.has_method("show_menu"):
		main.show_menu()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if mission and not mission.finished and not _caught:
			GameState.save_checkpoint()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if not built:
			return
		if overlays and not overlays.is_open():
			overlays.open_pause()
		elif overlays:
			overlays.pop()
