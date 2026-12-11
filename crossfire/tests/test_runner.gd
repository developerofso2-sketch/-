extends Node
## Headless functional tests. Run:
##   godot --headless --path . res://tests/test_runner.tscn
## Exits 0 when every check passes, 1 otherwise.

var passed := 0
var failed := 0
var training: Training

func check(cond: bool, what: String) -> void:
	if cond:
		passed += 1
		print("  PASS  ", what)
	else:
		failed += 1
		print("  FAIL  ", what)

func _ready() -> void:
	await get_tree().process_frame
	print("== CROSSFIRE tests")
	await _test_settings()
	await _test_resources()
	await _test_training_side("CT", 8)
	await _test_hits_and_markers()
	await _test_wall_blocks_shot()
	await _test_restart()
	await _test_movement_and_walls()
	await _test_mobile_controls()
	await _test_weapons()
	await _test_navigation()
	await _test_training_side("T", 16)
	await _test_completion()
	print("== RESULT: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed else 0)

func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

# ---------------------------------------------------------------- settings
func _test_settings() -> void:
	print("-- settings persist")
	Settings.set_value("look_sensitivity", 1.75)
	Settings.set_value("master_volume", 0.35)
	Settings.set_value("invert_y", true)
	Settings.load_settings()
	check(is_equal_approx(float(Settings.get_value("look_sensitivity")), 1.75), "look sensitivity saved and reloaded")
	check(is_equal_approx(float(Settings.get_value("master_volume")), 0.35), "master volume saved and reloaded")
	check(Settings.get_value("invert_y") == true, "invert Y saved and reloaded")
	var db := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master"))
	Settings.apply_all()
	db = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master"))
	check(absf(db - linear_to_db(0.35)) < 0.1, "master volume applied to audio bus")
	check(AudioServer.get_bus_index("SFX") != -1 and AudioServer.get_bus_index("UI") != -1, "SFX and UI buses exist")
	Settings.reset_to_defaults()
	check(is_equal_approx(float(Settings.get_value("look_sensitivity")), 1.0), "reset to defaults")
	check(GameManager.enemy_team_of("T") == "CT" and GameManager.enemy_team_of("CT") == "T", "T faces CT dummies, CT faces T dummies")
	for s in ["ui_click", "shot", "hit", "kill", "reload", "complete"]:
		check(AudioManager.has_sound(s), "sound '%s' synthesised" % s)

# ---------------------------------------------------------------- missing resources
func _test_resources() -> void:
	print("-- referenced resources exist")
	var re := RegEx.new()
	re.compile("res://[A-Za-z0-9_./-]+\\.(gdshader|gd|tscn|tres|glb|ttf|svg|png)\\b")
	var missing := []
	for f in _walk("res://"):
		if not (f.ends_with(".gd") or f.ends_with(".tscn") or f.ends_with(".tres") or f.ends_with(".godot")):
			continue
		var txt := FileAccess.get_file_as_string(f)
		for m in re.search_all(txt):
			var p := m.get_string()
			if not ResourceLoader.exists(p) and not FileAccess.file_exists(p):
				missing.append("%s -> %s" % [f, p])
	for m in missing: print("     missing: ", m)
	check(missing.is_empty(), "no missing res:// references")
	check(ResourceLoader.exists("res://assets/models/maps/polygon.glb"), "user polygon model present")

func _walk(d: String) -> Array:
	var out := []
	if d.begins_with("res://.godot") or d.begins_with("res://export"):
		return out
	for f in DirAccess.get_files_at(d): out.append(d.path_join(f))
	for s in DirAccess.get_directories_at(d):
		if s.begins_with("."): continue
		out += _walk(d.path_join(s))
	return out

# ---------------------------------------------------------------- training session
func _load_training() -> void:
	if training:
		training.queue_free()
		await get_tree().process_frame
	training = load("res://scenes/training/training.tscn").instantiate()
	add_child(training)
	for i in 8: await get_tree().process_frame
	await _frames(4)

func _test_training_side(side: String, count: int) -> void:
	print("-- training as %s with %d targets" % [side, count])
	Settings.set_value("side", side)
	Settings.set_value("target_count", count)
	Settings.set_value("moving_targets", true)
	await _load_training()
	var polygon := training.map.polygon
	check(polygon != null and polygon.scene_file_path.ends_with("polygon.glb"), "map core is the user's polygon.glb")
	check(training.map.solid_bodies.size() >= 9, "polygon has trimesh collisions (%d bodies)" % training.map.solid_bodies.size())
	var black := 0
	for mi: MeshInstance3D in polygon.find_children("*", "MeshInstance3D", true, false):
		var m = mi.get_surface_override_material(0)
		if m == null or m.metallic > 0.01: black += 1
	check(black == 0, "polygon materials fixed (metallic 0)")
	check(training.dummies.size() == count, "spawned %d dummies" % training.dummies.size())
	var enemy := GameManager.enemy_team_of(side)
	var all_enemy := true
	for d in training.dummies:
		if d.team != enemy: all_enemy = false
	check(all_enemy, "all dummies are team %s" % enemy)
	var sp := training.map.player_spawn().global_position
	check(training.player.global_position.distance_to(sp) < 0.6, "player at spawn point")
	check(training.player.is_on_floor(), "player stands on the polygon floor")
	check(training.hud.targets_label.text == "%d/%d" % [count, count], "HUD shows targets %s" % training.hud.targets_label.text)
	check(training.hud.side_badge.find_child("SideLabel", true, false).text.begins_with(side), "HUD shows side")

func _aim_at(p: Player, point: Vector3) -> void:
	var cam_pos := p.camera.global_position
	var dir := (point - cam_pos).normalized()
	p.rotation.y = atan2(-dir.x, -dir.z)
	p._pitch = asin(clampf(dir.y, -1, 1))
	p.head.rotation.x = p._pitch
	await get_tree().physics_frame

func _visible_dummy() -> TargetDummy:
	var p := training.player
	var space := p.get_world_3d().direct_space_state
	for d in training.dummies:
		if not d.alive or d.moving: continue
		var target := d.global_position + Vector3(0, 1.3, 0)
		var r := HitDetection.cast(space, p.camera.global_position, target - p.camera.global_position, 300.0, [p.get_rid()])
		if not r.is_empty() and r.hurtbox and r.hurtbox.get_receiver() == d:
			return d
	return null

func _test_hits_and_markers() -> void:
	print("-- hits, damage, markers, elimination")
	var p := training.player
	var cfg := GameManager.config
	var d := _visible_dummy()
	check(d != null, "a dummy is visible from spawn")
	if d == null: return
	var hits_before := training.hits
	var w0: WeaponData = p.weapon
	var spread0 := w0.spread_hip_deg
	w0.spread_hip_deg = 0.0  # deterministic for the test
	var got_damage := [false]
	d.damaged.connect(func(_x, _i): got_damage[0] = true, CONNECT_ONE_SHOT)
	await _aim_at(p, d.global_position + Vector3(0, 1.25, 0))
	var info := p.fire_once()
	await get_tree().process_frame
	check(info != null and info.zone == "body", "body hit registered (zone=%s)" % (info.zone if info else "none"))
	check(got_damage[0], "damaged signal emitted")
	check(is_equal_approx(d.health, cfg.dummy_max_health - w0.damage), "%s: dummy lost %.0f HP -> %.0f" % [w0.display_name, w0.damage, d.health])
	check(training.hits == hits_before + 1, "hit counter updated")
	check(training.hud.hit_marker.is_showing(), "WHITE hitmarker shown on hit")
	check(not training.hud.elim_marker.is_showing(), "red marker NOT shown on plain hit")
	await get_tree().create_timer(cfg.hitmarker_duration + 0.15).timeout
	check(not training.hud.hit_marker.is_showing(), "white hitmarker fades out")
	# headshot to finish it
	var got_elim := [false]
	d.eliminated.connect(func(_x, _i): got_elim[0] = true, CONNECT_ONE_SHOT)
	await _aim_at(p, d.global_position + Vector3(0, 1.77, 0))
	info = p.fire_once()
	await get_tree().process_frame
	check(info != null and info.zone == "head", "headshot registered")
	check(info != null and info.eliminated and not d.alive, "dummy eliminated")
	check(got_elim[0], "eliminated signal emitted")
	check(training.hud.elim_marker.is_showing(), "RED elimination marker shown")
	check(training.targets_left() == training.dummies.size() - 1, "targets-left counter decreased")
	await _frames(40)
	check(d.pivot.rotation.x > deg_to_rad(60), "death animation played (dummy fell)")
	# a downed dummy cannot be hit again
	await _aim_at(p, d.global_position + Vector3(0, 1.25, 0))
	var again := p.fire_once()
	check(again == null or again.target != d, "eliminated dummy ignores further hits")
	w0.spread_hip_deg = spread0

func _test_wall_blocks_shot() -> void:
	print("-- world geometry blocks shots")
	var space := training.player.get_world_3d().direct_space_state
	# barrier between halls: shoot from the west hall floor at eye height through the barrier
	var r := HitDetection.cast(space, Vector3(20, 3.4, 40), Vector3(1, 0, 0), 60.0)
	check(not r.is_empty() and r.hurtbox == null and r.position.x < 29.5, "range barrier stops the ray at x=%.1f" % (r.position.x if not r.is_empty() else -1.0))

func _test_restart() -> void:
	print("-- restart")
	training.player.global_position += Vector3(5, 0, 5)
	training.restart()
	await _frames(4)
	var all_alive := true
	for d in training.dummies:
		if not d.alive or d.health < d.max_health: all_alive = false
	check(all_alive, "all dummies restored")
	check(training.hits == 0 and training.shots == 0 and training.elapsed < 0.5, "stats and timer reset")
	check(training.player.global_position.distance_to(training.map.player_spawn().global_position) < 0.6, "player back at spawn")
	check(training.player.ammo == training.player.weapon.magazine_size, "ammo refilled (%d/%d %s)" % [training.player.ammo, training.player.weapon.magazine_size, training.player.weapon.id])

func _test_movement_and_walls() -> void:
	print("-- movement, jump, crouch, walls")
	var p := training.player
	var start := p.global_position
	p.rotation.y = deg_to_rad(-90)  # face +X
	Input.action_press("move_forward")
	await _frames(60)
	Input.action_release("move_forward")
	await _frames(10)
	check(p.global_position.x - start.x > 3.0, "walks forward (%.1f m in 1 s)" % (p.global_position.x - start.x))
	# jump
	Input.action_press("jump"); await _frames(2); Input.action_release("jump")
	var peak := p.global_position.y
	for i in 20:
		await get_tree().physics_frame
		peak = maxf(peak, p.global_position.y)
	check(peak - start.y > 0.5, "jump height %.2f m" % (peak - start.y))
	await _frames(40)
	check(p.is_on_floor(), "lands back on the floor")
	# crouch toggle
	Input.action_press("crouch"); await _frames(2); Input.action_release("crouch"); await _frames(20)
	check(p.crouching and p.capsule.height < 1.3, "crouch toggles on (capsule %.2f)" % p.capsule.height)
	Input.action_press("crouch"); await _frames(2); Input.action_release("crouch"); await _frames(5)
	check(not p.crouching, "crouch toggles off")
	# aim toggle changes FOV
	Input.action_press("aim"); await _frames(2); Input.action_release("aim"); await _frames(30)
	check(p.aiming and p.camera.fov < GameManager.config.fov_default - 15, "aim zooms FOV to %.0f" % p.camera.fov)
	Input.action_press("aim"); await _frames(2); Input.action_release("aim"); await _frames(5)
	# walk into the west outer wall: must stop
	p.global_position = Vector3(-55, 2.1, 0)
	p.velocity = Vector3.ZERO
	p.rotation.y = deg_to_rad(90)  # face -X
	Input.action_press("move_forward")
	await _frames(240)
	Input.action_release("move_forward")
	check(p.global_position.x > -75.0 and p.global_position.y > 1.5, "outer wall stops the player (x=%.1f)" % p.global_position.x)
	# barrier crossing ramp: walk up the north crossing
	p.global_position = Vector3(18, 2.1, -25)
	p.velocity = Vector3.ZERO
	p.rotation.y = deg_to_rad(-90)
	Input.action_press("move_forward")
	await _frames(300)
	Input.action_release("move_forward")
	check(p.global_position.x > 33.0, "crosses the barrier via the ramp (x=%.1f)" % p.global_position.x)
	# walk from the far hall into the long lane (over the threshold bridge)
	p.global_position = Vector3(52, 2.1, 40)
	p.velocity = Vector3.ZERO
	p.rotation.y = PI  # face +Z
	Input.action_press("move_forward")
	await _frames(200)
	Input.action_release("move_forward")
	check(p.global_position.z > 56.0, "walks into the long lane (z=%.1f)" % p.global_position.z)
	# reload
	p.ammo = 3
	p.start_reload()
	await get_tree().create_timer(p.weapon.reload_time + 0.2).timeout
	check(p.ammo == p.weapon.magazine_size, "reload refills magazine")
	training.restart()
	await _frames(3)

func _touch(idx: int, pos: Vector2, pressed: bool) -> void:
	# controls work in canvas units; events arrive in window pixels
	var e := InputEventScreenTouch.new(); e.index = idx; e.position = get_viewport().get_final_transform() * pos; e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await get_tree().process_frame

func _drag(idx: int, pos: Vector2, rel: Vector2) -> void:
	var xf := get_viewport().get_final_transform()
	var e := InputEventScreenDrag.new(); e.index = idx; e.position = xf * pos; e.relative = xf.basis_xform(rel)
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await get_tree().process_frame

func _test_mobile_controls() -> void:
	print("-- mobile controls (multi-touch)")
	var c := training.controls
	var p := training.player
	var vs := c.get_viewport().get_visible_rect().size
	# joystick (finger 0) pushes forward
	var jp := Vector2(300, vs.y - 300)
	await _touch(0, jp, true)
	await _drag(0, jp + Vector2(0, -110), Vector2(0, -110))
	check(Input.get_action_strength("move_forward") > 0.7, "joystick drives move_forward (%.2f)" % Input.get_action_strength("move_forward"))
	# look (finger 1) on the right side while the joystick is held
	var yaw := p.rotation.y
	var lp := Vector2(vs.x * 0.62, vs.y * 0.35)
	await _touch(1, lp, true)
	await _drag(1, lp + Vector2(120, 0), Vector2(120, 0))
	await _frames(2)
	check(absf(p.rotation.y - yaw) > deg_to_rad(5), "look drag turns camera while moving")
	# fire button (finger 2)
	var fr := c.button_rect("fire")
	await _touch(2, fr.get_center(), true)
	print("     touch owners: ", c._touch_owner, " fire rect ", fr, " blockers ", c.blockers, " enabled ", c.enabled, " paused ", get_tree().paused)
	check(Input.is_action_pressed("fire"), "ACTION button holds fire")
	await _frames(12)
	check(training.shots >= 2, "holding ACTION fires automatically (%d shots)" % training.shots)
	await _touch(2, fr.get_center(), false)
	check(not Input.is_action_pressed("fire"), "releasing ACTION stops fire")
	# release all
	await _touch(1, lp, false)
	await _touch(0, jp, false)
	check(Input.get_action_strength("move_forward") == 0.0, "joystick release stops movement")
	# toggle buttons
	for id in ["aim", "crouch"]:
		var r := c.button_rect(id)
		await _touch(3, r.get_center(), true)
		await _frames(2)
		await _touch(3, r.get_center(), false)
		await _frames(2)
	check(p.aiming and p.crouching, "AIM and CROUCH buttons toggle")
	var jr := c.button_rect("jump")
	p.crouching = false; p._set_crouch(false)
	await _touch(3, jr.get_center(), true); await _frames(3); await _touch(3, jr.get_center(), false)
	await _frames(3)
	check(p.velocity.y > 0.5 or not p.is_on_floor(), "JUMP button jumps")
	p.ammo = 5
	var rr := c.button_rect("reload")
	await _touch(3, rr.get_center(), true); await _frames(2); await _touch(3, rr.get_center(), false)
	check(p.reloading, "RELOAD button starts reload")
	# HUD buttons are not stolen by the look area
	var blk := training.hud.touch_blockers()
	check(blk.size() == 2 and blk[0].size.x > 50, "HUD buttons registered as touch blockers")
	training.restart()
	await _frames(40)

func _test_weapons() -> void:
	print("-- weapons: user's models, loadout, switching, knife, semi-auto")
	var p := training.player
	var side := GameManager.player_side()
	check(p.loadout.size() == 3, "loadout has 3 weapons")
	check(p.loadout[0].id == ("ak47" if side == "T" else "m4a1"), "primary for %s is %s" % [side, p.loadout[0].display_name])
	check(p.loadout[1].id == "glock17" and p.loadout[2].id == "m9", "secondary Glock-17, melee M9 bayonet")
	var arms := p.view.find_children("Arms", "", true, false)
	check(arms.size() == 1 and arms[0].scene_file_path.ends_with("fps_arms.glb"), "first-person arms are the user's fps_arms.glb")
	check(p.view.find_children("ArmIK", "TwoBoneIK3D", true, false).size() == 1, "arms driven by TwoBoneIK3D")
	var model: Node = p.view.find_children("Model", "", true, false)[0]
	check(model.scene_file_path == p.weapon.model.resource_path, "held model is %s" % model.scene_file_path.get_file())
	# switch via action
	Input.action_press("switch_weapon"); await _frames(2); Input.action_release("switch_weapon"); await _frames(2)
	check(p.weapon.id == "glock17", "SWAP goes to Glock-17")
	model = p.view.find_children("Model", "", true, false)[0]
	check(model.scene_file_path.ends_with("glock-17.glb"), "Glock model shown")
	check(training.hud.weapon_label.text == "GLOCK-17" and training.hud.ammo_max_label.text == "/ 17", "HUD shows Glock and 17 rounds")
	await get_tree().create_timer(GameManager.config.switch_time + 0.1).timeout
	# semi-auto: holding fire shoots once
	var s0 := training.shots
	Input.action_press("fire"); await _frames(30); Input.action_release("fire"); await _frames(2)
	check(training.shots - s0 == 1, "Glock is semi-automatic (1 shot per press, got %d)" % (training.shots - s0))
	# knife
	Input.action_press("weapon_3"); await _frames(2); Input.action_release("weapon_3")
	await get_tree().create_timer(GameManager.config.switch_time + 0.1).timeout
	check(p.weapon.melee and training.hud.ammo_label.text == "—", "knife equipped, no ammo shown")
	var d: TargetDummy = null
	for x in training.dummies:
		if x.alive and not x.moving: d = x; break
	p.global_position = d.global_position - d.global_transform.basis.z * -1.5 + Vector3(0, 0.1, 0)
	p.velocity = Vector3.ZERO
	await _frames(3)
	await _aim_at(p, d.global_position + Vector3(0, 1.3, 0))
	var info := p.fire_once()
	check(info != null and is_equal_approx(info.damage, p.weapon.damage), "knife hits at 1.5 m for %.0f" % (info.damage if info else 0.0))
	p.global_position = d.global_position + (p.global_position - d.global_position).normalized() * 6.0
	await _frames(3)
	await _aim_at(p, d.global_position + Vector3(0, 1.3, 0))
	check(p.fire_once() == null, "knife does not reach 6 m")
	Input.action_press("weapon_1"); await _frames(2); Input.action_release("weapon_1"); await _frames(2)
	check(p.weapon.slot == "primary", "key 1 returns to the primary")
	training.restart()
	await _frames(4)

func _test_navigation() -> void:
	print("-- navigation flood fill (map passable, no leaks)")
	var space := training.player.get_world_3d().direct_space_state
	var cap := CapsuleShape3D.new(); cap.radius = 0.36; cap.height = 1.75
	var q := PhysicsShapeQueryParameters3D.new(); q.shape = cap; q.collision_mask = 1
	var step := 1.0
	var start := training.map.player_spawn().global_position
	# 2.5D cells: (x, z, height band) so a ramp above a floor is a separate cell
	var key := func(v: Vector3) -> Vector3i: return Vector3i(roundi(v.x / step), roundi(v.z / step), roundi(v.y / 0.75))
	var floor_at := func(x: float, z: float, from_y: float):
		var r := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, from_y + 1.2, z), Vector3(x, from_y - 2.5, z), 1))
		return null if r.is_empty() else r.position.y
	var seen := {}
	var queue := [Vector3(start.x, start.y, start.z)]
	seen[key.call(queue[0])] = queue[0].y
	var leak := false
	var guard := 0
	while not queue.is_empty() and guard < 60000:
		guard += 1
		var c: Vector3 = queue.pop_front()
		for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			var nx: float = c.x + d.x * step; var nz: float = c.z + d.y * step
			var fy = floor_at.call(nx, nz, c.y)
			if fy != null and seen.has(key.call(Vector3(nx, fy, nz))): continue
			if fy == null:
				if absf(nx) > 0 : leak = leak or (nx < -90 or nx > 100 or nz < -60 or nz > 145)
				continue
			if fy - c.y > 0.6 or c.y - fy > 1.5: continue  # too steep a step / drop handled as wall
			q.transform = Transform3D(Basis(), Vector3(nx, fy + 0.05 + cap.height * 0.5, nz))
			if not space.intersect_shape(q, 1).is_empty(): continue
			# the segment between cells must be clear too
			var mid := Vector3((c.x + nx) * 0.5, maxf(c.y, fy) + 0.05 + cap.height * 0.5, (c.z + nz) * 0.5)
			q.transform = Transform3D(Basis(), mid)
			if not space.intersect_shape(q, 1).is_empty(): continue
			seen[key.call(Vector3(nx, fy, nz))] = fy
			if nx < -90 or nx > 100 or nz < -60 or nz > 145: leak = true
			queue.append(Vector3(nx, fy, nz))
	print("     walkable cells reached: ", seen.size())
	check(seen.size() > 8000, "large walkable area reached (%d m²)" % seen.size())
	check(not leak, "no path leads outside the polygon")
	var unreachable := []
	for m in training.map.dummy_spawns():
		var k: Vector3i = key.call(m.global_position)
		var ok := false
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				if seen.has(k + Vector3i(dx, dz, 0)): ok = true
		if not ok: unreachable.append(m.name)
	check(unreachable.is_empty(), "every dummy spawn is reachable on foot %s" % str(unreachable))
	var far_hall := false; var lane := false
	for k in seen:
		if k.x > 35: far_hall = true
		if k.y > 80: lane = true  # k = (x, z, band)
	check(far_hall and lane, "far hall and long lane reachable (barrier crossings work)")

func _test_completion() -> void:
	print("-- completion")
	var completed := [false]
	training.session_completed.connect(func(): completed[0] = true, CONNECT_ONE_SHOT)
	for d in training.dummies:
		var info := HitInfo.new(); info.damage = 1000; info.zone = "body"; info.direction = Vector3.FORWARD
		d.receive_hit(info)
	await get_tree().create_timer(1.2).timeout
	check(completed[0] and training.hud.complete_overlay.visible, "all targets down -> TRAINING COMPLETE")
	check(not training.running, "timer stops on completion")
	training.restart()
	await _frames(3)
	check(not training.hud.complete_overlay.visible and training.targets_left() == training.dummies.size(), "restart from completion works")
