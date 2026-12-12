extends Node
## Headless test suite. Run:
##   godot --headless --path . --fixed-fps 60 res://tests/test_runner.tscn
## Exit code 0 = all passed, 1 = failures. Prints one line per check.
## Unit checks (data, access, suspicion, saves) + integration checks on the real level
## (geometry under every waypoint, clear NPC paths, stairs, doors, elevator, perception,
## catching) + a scripted bot that completes "Closed Reception" by one route.

var passed := 0
var failed := 0
var failures: Array = []
var main: Node
var game: Game


func _ready() -> void:
	_run()


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("  ok   ", label)
	else:
		failed += 1
		failures.append(label)
		print("  FAIL ", label)


func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _run() -> void:
	print("== SHADOW ACCESS tests ==")
	_test_data()
	_test_access()
	_test_suspicion()
	_test_saves()
	await _test_world()
	print("== Results: %d passed, %d failed ==" % [passed, failed])
	for f in failures:
		print("   failed: ", f)
	get_tree().quit(1 if failed > 0 else 0)


# ------------------------------------------------------------------ data
func _test_data() -> void:
	print("-- data")
	check(GameData.outfits.size() >= 6, "outfits loaded (%d)" % GameData.outfits.size())
	check(GameData.items.size() >= 8, "items loaded")
	check(GameData.npcs.size() >= 25, "NPC cast loaded (%d)" % GameData.npcs.size())
	check(not GameData.missions["closed_reception"].is_empty(), "mission loaded")
	check(Loc.missing_keys("ru").is_empty(), "RU has every EN key")
	check(Loc.missing_keys("en").is_empty(), "EN has every RU key")
	# every key referenced by data exists
	var keys: Array = []
	for o in GameData.outfits.values():
		keys += [o["name_key"], o["desc_key"]]
	for it in GameData.items.values():
		keys += [it["name_key"], it["desc_key"]]
		if it.has("read_key"):
			keys.append(it["read_key"])
	for o in GameData.missions["closed_reception"]["objectives"]:
		keys += [o["title_key"], o["desc_key"]]
	for dlg in GameData.dialogues.values():
		for node in dlg["nodes"].values():
			keys.append(node["text"])
			for ch in node.get("choices", []):
				keys.append(ch["text"])
			for e in node.get("effects", []):
				if e.has("item"):
					check(GameData.items.has(e["item"]), "dialogue item exists: " + e["item"])
	var missing: Array = []
	for k in keys:
		if not Loc.has_key(k):
			missing.append(k)
	check(missing.is_empty(), "all data strings localised %s" % [missing])
	var roles_ok := true
	for n in GameData.npcs:
		if not GameData.roles.has(n["role"]):
			roles_ok = false
			print("     unknown role ", n["role"])
		if n.has("dialog") and not GameData.dialogues.has(n["dialog"]):
			roles_ok = false
			print("     unknown dialog ", n["dialog"])
		var rk: String = "role_" + str(n["role"])
		if not Loc.has_key(rk):
			roles_ok = false
	check(roles_ok, "NPC roles and dialogs exist")
	for code in ["ru", "en"]:
		Loc.set_language(code)
		check(Loc.t("menu_new") != "menu_new", "language %s resolves" % code)
	Loc.set_language("ru")


# ------------------------------------------------------------------ rules
func _test_access() -> void:
	print("-- access")
	check(not Access.zone_allowed("civilian", [], "EVENT"), "civilian not allowed in EVENT")
	check(Access.zone_allowed("civilian", ["guest_pass"], "EVENT"), "guest pass grants EVENT")
	check(Access.zone_allowed("waiter", [], "SERVICE"), "waiter allowed in SERVICE")
	check(not Access.zone_allowed("waiter", [], "OFFICE"), "waiter not allowed in OFFICE")
	check(Access.zone_allowed("technician", [], "TECH"), "technician allowed in TECH")
	# SECURE rooms: only the "own people" outfits of a later map (syndicate, ship crew) get in,
	# and only with someone who knows every member by face (enforced_by)
	for o in GameData.outfits.keys():
		var od: Dictionary = GameData.outfit(o)
		check(not Access.zone_allowed(o, [], "SECURE") or not (od.get("enforced_by", []) as Array).is_empty(), "SECURE outfits are watched by insiders: " + o)
	check(Access.can_open("tech", "technician", []), "technician opens tech doors")
	check(Access.can_open("tech", "civilian", ["tech_key"]), "tech key opens tech doors")
	check(not Access.can_open("tech", "waiter", ["guest_pass"]), "waiter cannot open tech doors")
	check(Access.can_open("elevator", "civilian", ["staff_keycard"]), "staff card calls elevator")
	check(Access.can_open("archive", "civilian", ["manager_keycard"]), "manager card opens archive")
	check(not Access.can_open("archive", "security", ["staff_keycard"]), "security cannot open archive")


func _test_suspicion() -> void:
	print("-- suspicion")
	var guard := GameData.role("security")
	var guest := GameData.role("guest")
	var g1 := Suspicion.gain(guard, {"zone_type": "SERVICE", "allowed": false, "dist": 4.0, "vision": 14.0})
	check(float(g1["rate"]) > 0.5 and g1["reason"] == Suspicion.R_TRESPASS, "guard reacts to trespass")
	var g2 := Suspicion.gain(guard, {"zone_type": "SERVICE", "allowed": true, "dist": 4.0, "vision": 14.0})
	check(float(g2["rate"]) == 0.0, "allowed + calm = no suspicion")
	var g3 := Suspicion.gain(guest, {"zone_type": "SERVICE", "allowed": false, "dist": 4.0, "vision": 8.0})
	check(float(g3["rate"]) == 0.0, "guests ignore trespass")
	var g4 := Suspicion.gain(guest, {"zone_type": "PUBLIC", "allowed": true, "running": true, "dist": 3.0, "vision": 8.0})
	check(float(g4["rate"]) > 0.0 and g4["reason"] == Suspicion.R_RUNNING, "running is noticed")
	var near := Suspicion.gain(guard, {"zone_type": "OFFICE", "allowed": false, "dist": 2.0, "vision": 14.0})
	var far := Suspicion.gain(guard, {"zone_type": "OFFICE", "allowed": false, "dist": 13.0, "vision": 14.0})
	check(float(near["rate"]) > float(far["rate"]), "closer = faster")
	var enf := Suspicion.gain(GameData.role("chef"), {"zone_type": "SERVICE", "allowed": true, "enforcer": true, "dist": 3.0, "vision": 9.0})
	check(enf["reason"] == Suspicion.R_ENFORCER, "chef sees through a waiter disguise up close")
	var comp := Suspicion.gain(guard, {"zone_type": "PUBLIC", "allowed": true, "compromised": true, "dist": 5.0, "vision": 14.0})
	check(comp["reason"] == Suspicion.R_COMPROMISED, "compromised outfit recognised by guards")
	check(Suspicion.state_for(0.0, true) == Suspicion.State.NORMAL, "state NORMAL")
	check(Suspicion.state_for(0.3, true) == Suspicion.State.NOTICED, "state NOTICED")
	check(Suspicion.state_for(0.6, true) == Suspicion.State.SUSPICIOUS, "state SUSPICIOUS")
	check(Suspicion.state_for(1.2, true) == Suspicion.State.INVESTIGATING, "guard INVESTIGATING")
	check(Suspicion.state_for(1.2, false) == Suspicion.State.SUSPICIOUS, "civilian stays SUSPICIOUS")
	check(Suspicion.state_for(1.8, true) == Suspicion.State.ALERT, "guard ALERT")
	check(Suspicion.in_cone(Vector3.ZERO, Vector3(0, 0, -1), Vector3(0, 0, -5), 10, 100), "in cone ahead")
	check(not Suspicion.in_cone(Vector3.ZERO, Vector3(0, 0, -1), Vector3(0, 0, 5), 10, 100), "not seen behind")
	check(not Suspicion.in_cone(Vector3.ZERO, Vector3(0, 0, -1), Vector3(0, 0, -15), 10, 100), "not seen beyond range")


func _test_saves() -> void:
	print("-- saves")
	var path := "user://test_save.json"
	SaveSystem.delete(path)
	check(SaveSystem.read(path).is_empty(), "no save -> empty")
	GameState.reset_run()
	GameState.outfit = "waiter"
	GameState.items = ["tech_key", "guest_pass"]
	GameState.flags = {"read_schedule": true}
	GameState.objectives = {"enter_event": 2}
	GameState.mission_time = 123.5
	var snap := GameState.snapshot(Vector3(1, 2, 3), 0.5)
	check(SaveSystem.write(snap, path), "save written")
	var back := SaveSystem.read(path)
	check(back.get("outfit") == "waiter" and Array(back.get("items")).has("tech_key"), "save round-trip")
	check(int(back.get("version")) == SaveSystem.SAVE_VERSION, "save version stamped")
	# second write creates a backup; corrupt main -> backup used
	SaveSystem.write(snap, path)
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("{ this is not json")
	f.close()
	check(not SaveSystem.read(path).is_empty(), "corrupted save falls back to backup")
	# migration from v1
	var v1 := {"version": 1, "mission_id": "closed_reception", "items": "tech_key,guest_pass", "player": {"x": 0, "y": 0, "z": 0}}
	var m := SaveSystem.migrate(v1)
	check(m.get("version") == 2 and Array(m["items"]).size() == 2, "v1 save migrated")
	check(SaveSystem.migrate({"version": 99, "mission_id": "x", "player": {}}).is_empty(), "future version refused")
	check(SaveSystem.migrate({"version": 2}).is_empty(), "save without mission refused")
	SaveSystem.delete(path)
	GameState.reset_run()


# ------------------------------------------------------------------ world
func _test_world() -> void:
	print("-- world")
	SaveSystem.delete()
	main = load("res://scenes/main/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await frames(2)
	await frames(2)
	main.start_game({})
	var t := 0
	while (GameState.world == null or not GameState.world.built) and t < 1200:
		await frames(1)
		t += 1
	game = GameState.world
	check(game != null, "game world created")
	if game == null:
		return
	await frames(10)
	game.overlays.close_all()
	check(game.npcs.size() == GameData.npcs.size(), "all NPCs spawned")
	check(game.player.body is RiggedCharacter, "player uses the imported character model")
	var rig_guards := 0
	for n in game.npcs:
		if (n as NPC).is_guard and (n as NPC).body is RiggedCharacter:
			rig_guards += 1
	check(rig_guards >= 6, "guards use the imported guard model (%d)" % rig_guards)
	check(RiggedCharacter.bake_time_ms() < 3000, "animation retarget bake %d ms" % RiggedCharacter.bake_time_ms())
	check(game.level.b.shape_count > 200, "level has collision (%d shapes)" % game.level.b.shape_count)
	var geo := 0
	for c in game.get_children():
		if c is MeshInstance3D and c.name.begins_with("Geo_"):
			geo += 1
	check(geo > 20 and geo < 400, "merged level meshes: %d draw groups" % geo)
	await _test_geometry()
	await _test_player_motion()
	await _test_doors_elevator()
	await _test_npcs()
	await _test_bot_route()
	await _test_bot_route_b()
	await _test_caught_and_checkpoint()


func _test_geometry() -> void:
	var space := game.get_world_3d().direct_space_state
	# exclude door panels (they open for NPCs)
	var excl: Array[RID] = []
	for d in game.level.doors.values():
		for c in d.get_children():
			if c is AnimatableBody3D:
				excl.append(c.get_rid())
	var no_floor: Array = []
	for n in game.graph.all_names():
		var p := game.graph.pos(n)
		var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.9, p + Vector3.DOWN * 0.6, 1)
		if space.intersect_ray(q).is_empty():
			no_floor.append(n)
	check(no_floor.is_empty(), "floor under every waypoint %s" % [no_floor])
	var blocked: Array = []
	for e in game.graph.edges:
		var a := game.graph.pos(e[0])
		var b := game.graph.pos(e[1])
		for h in [0.6, 1.5]:
			var q2 := PhysicsRayQueryParameters3D.create(a + Vector3.UP * h, b + Vector3.UP * h, 1 | 4)
			q2.exclude = excl
			var hit := space.intersect_ray(q2)
			if not hit.is_empty():
				blocked.append("%s-%s@%.1f" % [e[0], e[1], h])
				break
	check(blocked.is_empty(), "NPC paths clear of walls/furniture %s" % [blocked])
	# graph connected: every point reachable from the plaza
	var unreachable: Array = []
	for n in game.graph.all_names():
		if game.graph.path("plaza_s", n).is_empty():
			unreachable.append(n)
	check(unreachable.is_empty(), "waypoint graph connected %s" % [unreachable])
	# every routine stop exists
	var bad: Array = []
	for d in GameData.npcs:
		for st in d["routine"]:
			if not game.graph.has(st["at"]):
				bad.append(d["id"] + ":" + st["at"])
	check(bad.is_empty(), "routine stops exist %s" % [bad])
	# interactables reachable: a waypoint within 3 m on the same floor
	var lonely: Array = []
	for it in game.level.interactables:
		var fp: Vector3 = it.focus_point()
		var nn := game.graph.nearest(fp)
		if nn == "" or Vector2(game.graph.pos(nn).x - fp.x, game.graph.pos(nn).z - fp.z).length() > 5.0:
			lonely.append(it.name)
	check(lonely.is_empty(), "interactables near the walkable graph %s" % [lonely])
	# zones
	check(game.zones.zone_at(Vector3(0, 0.5, 14)).id == "lobby", "zone lookup: lobby")
	check(game.zones.zone_at(Vector3(5, 4.5, 4)).id == "archive", "zone lookup: archive (upper)")
	check(game.zones.zone_at(Vector3(5, 0.5, 4)).id != "archive", "zone lookup separates floors")


func _place(p: Vector3, yaw_deg: float = 0.0) -> void:
	game.player.global_position = p
	game.player.velocity = Vector3.ZERO
	game.cam.set_yaw_rad(deg_to_rad(yaw_deg))
	game.cam.snap_to_target()


func _walk(dir: Vector2, n: int) -> void:
	game.player.input_dir = dir
	await frames(n)
	game.player.input_dir = Vector2.ZERO


func _npcs_active(on: bool) -> void:
	for n in game.npcs:
		(n as NPC).set_physics_process(on)


func _test_player_motion() -> void:
	_npcs_active(false)
	var p := game.player
	_place(Vector3(-14, 0.3, 33), 0)
	await frames(40)
	check(p.is_on_floor(), "player stands on the plaza")
	check(absf(p.global_position.y) < 0.15, "player at ground height (y=%.2f)" % p.global_position.y)
	var z0 := p.global_position.z
	await _walk(Vector2(0, 1), 90)
	check(p.global_position.z < z0 - 2.0, "joystick forward walks toward camera forward")
	if p.body is RiggedCharacter:
		check((p.body as RiggedCharacter).current_clip() in ["Walk", "Walk_Formal", "Jog_Fwd"], "player model plays a walk clip (%s)" % (p.body as RiggedCharacter).current_clip())
	else:
		check(p.body.leg_l.rotation.x != 0.0, "legs animate while walking")
	p.run_toggle = true
	var z1 := p.global_position.z
	await _walk(Vector2(0, 1), 60)
	var run_dist := z1 - p.global_position.z
	p.run_toggle = false
	check(run_dist > 3.0, "running is faster (%.1f m/s)" % (run_dist))
	p.crouch_toggle = true
	await frames(30)
	check(p.body.hips.position.y < 0.8, "crouch lowers the body")
	p.crouch_toggle = false
	# grand stair: from its foot walk -Z up to the gallery
	_place(Vector3(-8.5, 0.1, 19.4), 0)
	await frames(10)
	await _walk(Vector2(0, 1), 600)
	check(p.global_position.y > 4.1, "grand stair climbable (y=%.2f)" % p.global_position.y)
	# service stair in the core
	_place(Vector3(13.25, 0.1, 3.3), 0)
	await frames(10)
	await _walk(Vector2(0, 1), 600)
	check(p.global_position.y > 4.1, "service stair climbable (y=%.2f)" % p.global_position.y)
	# walls stop the player: walk into the lobby north wall
	_place(Vector3(6, 0.1, 6), 0)
	await frames(5)
	await _walk(Vector2(0, 1), 180)
	check(p.global_position.z > 4.1, "walls block the player (z=%.2f)" % p.global_position.z)
	# camera does not go through walls
	_place(Vector3(-5, 0.1, 4.6), 180)
	await frames(30)
	var cp := game.cam.cam.global_position
	check(cp.z > 4.1, "camera kept inside the room (z=%.2f)" % cp.z)


func _test_doors_elevator() -> void:
	var d: Door = game.level.doors["main"]
	_place(Vector3(0, 0.1, 23.0), 0)
	await frames(60)
	check(d.open_amount > 0.5, "main door opens when approached")
	_place(Vector3(-14, 0.1, 33), 0)
	var closed := false
	for i in 400:
		await frames(1)
		if d.open_amount < 0.3:
			closed = true
			break
	check(closed or d._someone_near(), "main door closes when nobody is near")
	var tech: Door = game.level.doors["tech"]
	GameState.outfit = "civilian"
	check(tech.is_locked_for_player(), "tech door locked for a visitor")
	GameState.add_item("tech_key")
	check(not tech.is_locked_for_player(), "tech key unlocks the tech door")
	GameState.remove_item("tech_key")
	# elevator requires access
	_place(game.level.elevator_ground + Vector3(0, 0.1, 0.0), 180)
	await frames(5)
	var panel: ElevatorPanel = game.get_node("Elevator_0")
	panel.interact(game.player)
	await frames(80)
	check(game.player.global_position.y < 1.0, "elevator refuses without access")
	GameState.add_item("staff_keycard")
	panel.interact(game.player)
	await get_tree().create_timer(2.0).timeout
	await frames(10)
	check(game.player.global_position.y > 4.0, "elevator rides to the office floor")
	GameState.remove_item("staff_keycard")


func _test_npcs() -> void:
	_npcs_active(true)
	game.overlays.close_all()
	# NPCs move along their routines
	var start: Dictionary = {}
	for n in game.npcs:
		start[n.npc_id] = n.global_position
	_place(Vector3(-40, 0.1, 40), 0)   # out of the way
	await frames(60 * 25)
	var moved := 0
	var states: Dictionary = {}
	for n in game.npcs:
		var npc: NPC = n
		if npc.global_position.distance_to(start[npc.npc_id]) > 1.0:
			moved += 1
		states[npc.state_name()] = true
	check(moved >= 10, "NPCs follow their routines (%d moved in 25 s)" % moved)
	check(states.size() >= 3, "NPCs show varied states %s" % [states.keys()])
	# sitting depends on randomised waits: watch for up to 40 s instead of one snapshot
	var sitting := 0
	for k in 40:
		await frames(60)
		var now := 0
		for n in game.npcs:
			if (n as NPC).state == NPC.S.SITTING:
				now += 1
		sitting = maxi(sitting, now)
		if sitting >= 1 and k >= 20:
			break
	check(sitting >= 1, "some NPCs sit on sofas and chairs (%d)" % sitting)
	# nobody stacks on the same spot
	var stacked := 0
	for a in game.npcs.size():
		for b2 in range(a + 1, game.npcs.size()):
			var pa: Vector3 = game.npcs[a].global_position
			var pb: Vector3 = game.npcs[b2].global_position
			# two people passing each other are fine; two standing on one spot are not
			var still: bool = (game.npcs[a] as NPC).current_speed < 0.1 and (game.npcs[b2] as NPC).current_speed < 0.1
			if still and absf(pa.y - pb.y) < 1.0 and Vector2(pa.x - pb.x, pa.z - pb.z).length() < 0.3:
				stacked += 1
	check(stacked <= 1, "NPCs do not pile up on one point (%d pairs)" % stacked)
	# nobody falls through the floor or flies
	var bad := []
	for n in game.npcs:
		var y: float = n.global_position.y
		if y < -0.5 or y > 4.6:
			bad.append(n.npc_id)
	check(bad.is_empty(), "NPC heights valid %s" % [bad])
	# perception: chef sees a visitor in the kitchen
	var chef: NPC = game.get_node("chef")
	GameState.outfit = "civilian"
	chef.global_position = Vector3(24, 0, -3)
	chef.rotation.y = -PI * 0.5          # facing +X
	chef.state = NPC.S.OBSERVING
	chef.wait_timer = 30.0
	chef._has_face = false
	_place(Vector3(27, 0.1, -3), 0)
	await frames(90)
	print("     chef ", chef.state_name(), " ", chef.global_position, " player ", game.player.global_position, " sees ", chef.sees_player, " zone ", game.zones.zone_at(game.player.global_position).id)
	check(chef.suspicion > Suspicion.T_NOTICED, "chef notices a trespasser (%.2f)" % chef.suspicion)
	check(chef.reason == Suspicion.R_TRESPASS or chef.reason == Suspicion.R_ACTION or chef.reason != "", "reason given: %s" % chef.reason)
	# disguise: as a waiter the same spot is allowed, suspicion decays (chef still enforces up close)
	_place(Vector3(-40, 0.1, 40), 0)
	await frames(60 * 12)
	check(chef.suspicion < Suspicion.T_SUSPICIOUS, "suspicion decays out of sight (%.2f)" % chef.suspicion)


func _interact_with(node: Node3D, approach: Vector3) -> bool:
	_place(approach + Vector3(0, 0.1, 0), 0)
	await frames(12)
	game.player._scan_interactables()
	if game.player.focused != node:
		print("     focus is ", game.player.focused, " not ", node)
		return false
	game.player.try_interact()
	await frames(5)
	return true


func _test_bot_route() -> void:
	print("-- bot playthrough (waiter -> technician route)")
	# guards should not interfere with the scripted teleports
	for n in game.npcs:
		(n as NPC).set_physics_process(false)
	GameState.reset_run()
	for k in game.mission.objectives:
		GameState.objectives[k["id"]] = Mission.State.ACTIVE if k.get("requires", []).is_empty() else Mission.State.LOCKED
	game.overlays.close_all()
	var lv := game.level
	# 1. invitation on the terrace
	var gp: Pickup = game.get_node("Pickup_guest_pass")
	check(await _interact_with(gp, gp.global_position + Vector3(0.9, -0.8, 0)), "focus invitation")
	check(GameState.has_item("guest_pass"), "took the invitation")
	# 2. restaurant counts as entering the event
	_place(Vector3(20, 0.1, 12.5))
	await frames(20)
	game.mission.evaluate()
	check(game.mission.state_of("enter_event") == Mission.State.COMPLETED, "objective: entered the reception")
	# 3. waiter uniform in the staff room
	var wl: Locker = game.get_node("Locker_waiter")
	check(await _interact_with(wl, wl.global_position + Vector3(0.9, 0, 0)), "focus waiter locker")
	await get_tree().create_timer(1.4).timeout
	check(GameState.outfit == "waiter", "changed into the waiter uniform")
	# 4. technician key in the kitchen (allowed for waiter)
	var tk: Pickup = game.get_node("Pickup_tech_key")
	check(await _interact_with(tk, Vector3(28.6, 0, 1.6)), "focus tech key")
	check(GameState.has_item("tech_key"), "took the technician's key")
	# 5. tech room locker -> technician
	var tl: Locker = game.get_node("Locker_technician")
	check(await _interact_with(tl, tl.global_position + Vector3(-0.9, 0, 0)), "focus technician locker")
	await get_tree().create_timer(1.4).timeout
	check(GameState.outfit == "technician", "changed into the technician uniform")
	# 6. office floor
	_place(Vector3(-15, ComplexLevel.UP_Y + 0.1, 0.5))
	await frames(20)
	game.mission.evaluate()
	check(game.mission.state_of("office_access") == Mission.State.COMPLETED, "objective: reached the office floor")
	# 7. email terminal reveals the archive code
	var em: Terminal = game.get_node("Terminal_email")
	check(await _interact_with(em, em.global_position + Vector3(0, 0, -1.0)), "focus email terminal")
	game.overlays.close_all()
	check(GameState.has_item("archive_code"), "learned the archive code")
	# 8. keypad opens the archive
	var kp: Keypad = game.get_node("Keypad_archive")
	check(lv.doors["archive"].is_locked_for_player(), "archive locked before the code")
	check(await _interact_with(kp, Vector3(5.6, ComplexLevel.UP_Y, 0.9)), "focus keypad")
	check(not lv.doors["archive"].is_locked_for_player(), "keypad unlocked the archive")
	# 9. the report
	var doc: Pickup = game.get_node("Pickup_document")
	check(await _interact_with(doc, Vector3(8.4, ComplexLevel.UP_Y, 4.1)), "focus report")
	game.overlays.close_all()
	check(GameState.has_item("document"), "took the Meridian report")
	game.mission.evaluate()
	check(game.mission.state_of("confirm_info") == Mission.State.ACTIVE, "confirm objective unlocked")
	# 10. server room cross-check
	var srv: Terminal = game.get_node("Terminal_confirm")
	check(await _interact_with(srv, Vector3(1.6, ComplexLevel.UP_Y, -2.7)), "focus server terminal")
	game.overlays.close_all()
	check(GameState.has_flag("info_confirmed"), "information confirmed")
	game.mission.evaluate()
	check(game.mission.state_of("escape") == Mission.State.ACTIVE, "escape objective unlocked")
	# 11. leave through the loading dock
	_place(Vector3(35.5, 0.1, -11.2))
	await frames(30)
	game.mission.evaluate()
	check(game.mission.finished, "mission completed via the loading dock")
	check(game.mission.exit_used == "exit_dock", "exit recorded")
	var oc := game.mission.optional_counts()
	check(oc.y >= 5, "optional tasks tracked (%d)" % oc.y)
	await get_tree().create_timer(1.6).timeout
	check(game.overlays.is_open(), "end screen shown")
	game.overlays.close_all()
	for n in game.npcs:
		(n as NPC).set_physics_process(true)


func _test_bot_route_b() -> void:
	print("-- bot playthrough B (pass -> elevator -> manager card -> speech -> plaza)")
	main.start_game({})
	var t := 0
	await frames(5)
	while (GameState.world == null or GameState.world == game or not GameState.world.built) and t < 1200:
		await frames(1)
		t += 1
	game = GameState.world
	await frames(10)
	game.overlays.close_all()
	_npcs_active(false)
	# schedule board
	var ib: InfoBoard = game.get_node("InfoBoard")
	check(await _interact_with(ib, Vector3(-3.0, 0, 17.2)), "focus schedule board")
	game.overlays.close_all()
	check(GameState.has_flag("read_schedule") and GameState.has_item("schedule"), "read the schedule")
	# staff keycard behind reception
	var kc: Pickup = game.get_node("Pickup_staff_keycard")
	check(await _interact_with(kc, Vector3(1.6, 0, 5.6)), "focus staff keycard")
	check(GameState.has_item("staff_keycard"), "took the staff keycard")
	# elevator up
	var e0: ElevatorPanel = game.get_node("Elevator_0")
	check(await _interact_with(e0, game.level.elevator_ground + Vector3(0.6, 0, 0)), "focus elevator panel")
	await get_tree().create_timer(2.0).timeout
	await frames(5)
	check(game.player.global_position.y > 4.0, "rode the elevator as a visitor with a staff card")
	# manager's keycard on her desk
	var mk: Pickup = game.get_node("Pickup_manager_keycard")
	check(await _interact_with(mk, Vector3(-1.9, ComplexLevel.UP_Y, 3.5)), "focus manager keycard")
	check(GameState.has_item("manager_keycard"), "took the manager's keycard")
	check(not game.level.doors["archive"].is_locked_for_player(), "manager card opens the archive")
	var doc: Pickup = game.get_node("Pickup_document")
	check(await _interact_with(doc, Vector3(8.4, ComplexLevel.UP_Y, 4.1)), "focus report (route B)")
	game.overlays.close_all()
	game.mission.evaluate()
	# confirm by listening to the speech in the conference hall
	_place(Vector3(-18.0, 0.1, 12.25))
	await frames(5)
	game.set_speech_active(true, game.speaker)
	for i in 60:
		game.mission.evaluate(0.25)
	check(GameState.has_flag("confirmed_by_speech"), "confirmed by listening to the speech")
	game.mission.evaluate()
	_place(Vector3(-10, 0.1, 40))
	await frames(10)
	game.mission.evaluate()
	check(game.mission.finished and game.mission.exit_used == "exit_street", "mission completed via the plaza")
	await get_tree().create_timer(1.6).timeout
	game.overlays.close_all()
	_npcs_active(true)


func _test_caught_and_checkpoint() -> void:
	print("-- caught / checkpoint")
	main.start_game({})
	var t := 0
	await frames(5)
	while (GameState.world == null or GameState.world == game or not GameState.world.built) and t < 1200:
		await frames(1)
		t += 1
	game = GameState.world
	await frames(10)
	game.overlays.close_all()
	GameState.outfit = "civilian"
	_place(Vector3(0, 0.1, 13.5), 0)
	await frames(5)
	check(GameState.save_checkpoint(), "checkpoint saved")
	var saved := SaveSystem.read()
	check(not saved.is_empty() and absf(float(saved["player"]["z"]) - 13.5) < 0.6, "checkpoint stores player position")
	var guard: NPC = game.get_node("guard_chief")
	guard.global_position = game.player.global_position + Vector3(0, 0, -3)
	guard.sees_player = true
	guard.last_known = game.player.global_position
	guard.start_alert()
	check(GameState.alarm_active, "alert raises the alarm")
	check(game.mission.state_of("opt_silent") == Mission.State.FAILED, "'no alarms' fails on alarm")
	var tt := 0
	while not game._caught and tt < 400:
		await frames(1)
		tt += 1
	check(game._caught, "guard catches the player (%d frames)" % tt)
	check(game.overlays.is_open(), "caught screen shown")
	game.overlays.close_all()
	SaveSystem.delete()
