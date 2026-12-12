extends Node
## The five-mission campaign of 0.5: every mission loads (no endless loading), has its own
## map, atmosphere and cast, a connected route graph, working story props (lure, accident,
## blinds), the sniper shot through glass, and the chain of missions continues.
## godot --headless --path . --fixed-fps 60 res://tests/test_missions.tscn

var passed := 0
var failed := 0
var failures: Array = []
var main: Node
var game: Game
const ORDER := ["closed_reception", "red_lotus", "monolith", "north_star", "last_contract"]


func check(c: bool, label: String) -> void:
	if c:
		passed += 1
		print("  ok   ", label)
	else:
		failed += 1
		failures.append(label)
		print("  FAIL ", label)


func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _ready() -> void:
	_run()


func _start(mission_id: String) -> int:
	var old := GameState.world
	var t0 := Time.get_ticks_msec()
	main.start_mission(mission_id)
	var t := 0
	await frames(3)
	while (GameState.world == null or GameState.world == old or not GameState.world.built) and t < 1500:
		await frames(1)
		t += 1
	game = GameState.world
	var ms := Time.get_ticks_msec() - t0
	await frames(10)
	if game:
		game.overlays.close_all()
		get_tree().paused = false
	return ms


func _place(p: Vector3, yaw_deg: float = 0.0) -> void:
	game.player.global_position = p
	game.player.velocity = Vector3.ZERO
	game.cam.set_yaw_rad(deg_to_rad(yaw_deg))
	game.cam.snap_to_target()


func _calm_all() -> void:
	for n in game.npcs:
		var c: NPC = n
		c.set_physics_process(false)


func _npc(id: String) -> NPC:
	return game.get_node_or_null(id) as NPC


func _prop(id: String) -> StoryProp:
	return game.level.root.get_node_or_null("Prop_" + id) as StoryProp


func _run() -> void:
	print("== missions tests ==")
	Campaign.reset()
	SaveSystem.delete()
	check(Campaign.missions().size() == 5, "campaign has 5 missions (%d)" % Campaign.missions().size())
	for i in ORDER.size():
		var m: Dictionary = Campaign.missions()[i]
		check(str(m.get("id", "")) == ORDER[i] and bool(m.get("playable", false)), "mission %d is %s and playable" % [i + 1, ORDER[i]])
	main = load("res://scenes/main/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await frames(5)
	var seen_levels := {}
	var seen_sun := {}
	for id in ORDER:
		await _test_load(id, seen_levels, seen_sun)
	await _test_red_lotus()
	await _test_monolith()
	await _test_last_contract()
	await _test_chain()
	print("== Missions: %d passed, %d failed ==" % [passed, failed])
	for f in failures:
		print("   failed: ", f)
	SaveSystem.delete()
	Campaign.reset()
	get_tree().quit(1 if failed > 0 else 0)


func _test_load(id: String, seen_levels: Dictionary, seen_sun: Dictionary) -> void:
	print("-- load ", id)
	var ms := await _start(id)
	check(game != null and game.built, "%s builds (%d ms, no endless loading)" % [id, ms])
	if game == null or not game.built:
		return
	var cls := str((game.level.get_script() as Script).resource_path.get_file())
	check(not seen_levels.has(cls), "%s has its own map (%s)" % [id, cls])
	seen_levels[cls] = true
	var sun_key := "%s|%.2f|%.3f" % [game.sun.light_color.to_html(), game.sun.light_energy, game.world_env.environment.fog_density]
	check(not seen_sun.has(sun_key), "%s has its own light and fog" % id)
	seen_sun[sun_key] = true
	check(game.npcs.size() >= 20, "%s: %d NPCs" % [id, game.npcs.size()])
	# routes: every waypoint reachable from the first one
	var ids: Array = game.graph.ids.keys()
	var bad := 0
	for w in ids:
		if w != ids[0] and game.graph.path(ids[0], w).is_empty():
			bad += 1
	check(bad == 0, "%s: all %d waypoints connected" % [id, ids.size()])
	# every routine step exists in the graph and NPCs have different jobs
	var missing := 0
	var roles := {}
	for n in game.npcs:
		var npc: NPC = n
		roles[npc.role_id] = true
		for st in npc.routine:
			if not game.graph.has(str(st.get("at", ""))):
				missing += 1
	check(missing == 0, "%s: routines use existing waypoints" % id)
	check(roles.size() >= 6, "%s: %d different roles" % [id, roles.size()])
	# story props from the mission file are in the world
	var mdef: Dictionary = GameData.missions[id]
	var props_ok := true
	for p in mdef.get("props", []):
		if _prop(str(p["id"])) == null:
			props_ok = false
	check(props_ok, "%s: %d story props placed" % [id, mdef.get("props", []).size()])
	# NPCs walk: after a while someone has moved
	var start := {}
	for n in game.npcs:
		start[n] = (n as Node3D).global_position
	await frames(900)
	var moved := 0
	for n in game.npcs:
		if is_instance_valid(n) and (n as Node3D).global_position.distance_to(start[n]) > 1.0:
			moved += 1
	check(moved >= 4, "%s: NPCs move around (%d moved in 15 s)" % [id, moved])
	get_tree().paused = false
	game.overlays.close_all()


func _test_red_lotus() -> void:
	print("-- red lotus: lure and accident")
	await _start("red_lotus")
	_calm_all()
	var marat := _npc("marat")
	check(marat != null and (GameData.missions["red_lotus"]["targets"] as Array).has("marat"), "the Bai is the target")
	# the phone lure needs the overheard deal
	var phone := _prop("cloak_phone")
	check(not phone._needs_met(), "phone call locked until the deal is overheard")
	GameState.set_flag("rl_overheard")
	check(phone._needs_met(), "phone call available after overhearing")
	marat.state = NPC.S.OBSERVING
	phone.apply_effects(phone.def.get("effects", []))
	check(str(marat.current_step().get("at", "")) == "off_desk" and bool(marat.current_step().get("lure", false)), "the call sends the Bai to his office")
	# the balcony accident
	var rail := _prop("balcony_rail")
	check(not rail._needs_met(), "railing needs the wrench")
	GameState.add_item("wrench")
	rail.apply_effects(rail.def.get("effects", []))
	check(game.traps.size() == 1, "accident armed")
	marat.global_position = Vector3(-16.5, 4.2, -20.6)
	game._check_traps()
	await frames(5)
	check(marat.is_dead() and marat.accident, "the Bai falls (accident)")
	game.mission.evaluate()
	check(game.mission.state_of("elim_marat") == Mission.State.COMPLETED, "target objective done")
	check(game.mission.state_of("opt_accident") == Mission.State.COMPLETED, "accident objective done")
	check(int(GameState.stats.get("kills", 0)) == 0 and int(GameState.stats.get("accidents", 0)) == 1, "an accident is not counted as a kill")
	# the safe
	var safe := _prop("safe")
	GameState.add_item("safe_code")
	safe.apply_effects(safe.def.get("effects", []))
	game.overlays.close_all()
	game.mission.evaluate()
	check(game.mission.state_of("get_ledger") == Mission.State.COMPLETED, "ledger taken from the safe")
	check(game.mission.state_of("escape") == Mission.State.ACTIVE, "escape unlocked")
	_place(Vector3(16, 0.1, 24.5), 0)
	await frames(10)
	game.mission.evaluate()
	await frames(5)
	check(game.mission.finished and game.mission.exit_used == "exit_boat", "mission finished by boat")
	check(Campaign.is_unlocked("monolith"), "Monolith unlocked")
	get_tree().paused = false
	game.overlays.close_all()


func _test_monolith() -> void:
	print("-- monolith: sniper through glass")
	await _start("monolith")
	_calm_all()
	var r := _npc("rostov")
	var blinds: Node = game.level.root.find_child("Blinds_boardroom", true, false)
	check(blinds != null, "boardroom blinds are down")
	# sniper rifle at the nest
	check(game.level.root.get_node_or_null("Pickup_sniper") != null, "Horn's rifle lies at the site")
	GameState.add_item("sniper")
	var p := game.player
	_place(Vector3(42, 48.1, 3.4), -90)
	await frames(10)
	p.select_weapon("sniper")
	p.toggle_weapon()
	await get_tree().create_timer(0.7).timeout
	r.global_position = Vector3(16.6, 52.2, 5.6)
	r.state = NPC.S.OBSERVING
	await frames(3)
	var from := Vector3(41.0, 49.7, 3.4)
	var head := r.global_position + Vector3(0, 1.6, 0)
	var res := p.weapon.fire(from, from + (head - from).normalized() * 200.0)
	check(res.get("npc") != r, "blinds stop the shot")
	await get_tree().create_timer(1.6).timeout
	var bp := _prop("blinds")
	bp.apply_effects(bp.def.get("effects", []))
	await frames(3)
	check(game.level.root.find_child("Blinds_boardroom", true, false) == null, "blinds raised")
	var res2 := p.weapon.fire(from, from + (head - from).normalized() * 200.0)
	await frames(3)
	check(res2.get("npc") == r and r.is_dead(), "sniper shot through the window glass kills Rostov")
	check(bool(res2.get("glass", false)), "the window breaks")
	check(GameState.has_flag("long_shot_rostov"), "long shot recorded (%d m)" % int(GameState.stats.get("longest_kill", 0)))
	game.mission.evaluate()
	check(game.mission.state_of("opt_sniper") == Mission.State.COMPLETED, "clean-shot objective done")
	check(Mission.marksman_rank({"shots": 1, "longest_kill": 30, "alarms": 0, "kills": 1, "target_kills": 1}) == "rank_shadow", "marksman rating: one shot, far, quiet = Shadow")
	check(Mission.marksman_rank({"shots": 9, "longest_kill": 5, "alarms": 3, "kills": 3, "target_kills": 1}) == "rank_rookie", "marksman rating: spray and pray = Rookie")
	p.weapon.holster()
	get_tree().paused = false
	game.overlays.close_all()


func _test_last_contract() -> void:
	print("-- last contract: crane, traitor, archive")
	await _start("last_contract")
	_calm_all()
	var welz := _npc("welz")
	var horn := _npc("horn")
	check(welz != null and horn != null, "Welz and Horn are in the port")
	var radio := _prop("radio")
	check(not radio._needs_met(), "radio needs a port uniform")
	GameState.outfit = "dockworker"
	check(radio._needs_met(), "radio usable as a docker")
	welz.state = NPC.S.OBSERVING
	radio.apply_effects(radio.def.get("effects", []))
	check(str(welz.current_step().get("at", "")) == "archive_spot", "the radio call sends Welz to the container")
	var crane := _prop("crane")
	GameState.add_item("crane_key")
	crane.apply_effects(crane.def.get("effects", []))
	welz.global_position = Vector3(-3.8, 0, 25)
	game._check_traps()
	await frames(5)
	check(welz.is_dead() and welz.accident, "the crane load falls on Welz")
	game.mission.evaluate()
	check(game.mission.state_of("elim_welz") == Mission.State.COMPLETED and game.mission.state_of("archive") == Mission.State.COMPLETED, "target and archive objectives done")
	# the traitor: proof, then let him go
	GameState.add_item("horn_phone")
	game.overlays._dialog_npc = horn
	game.overlays._apply_effect({"flag": "horn_spared"})
	game.overlays._apply_effect({"walk_away": "exit_road"})
	game.overlays._dialog_npc = null
	await frames(5)
	game.mission.evaluate()
	check(game.mission.state_of("traitor") == Mission.State.COMPLETED and not horn.is_dead(), "traitor spared")
	check(str(horn.current_step().get("at", "")) == "exit_road", "Horn walks out of the port")
	_place(Vector3(52, 0.1, 40), 0)
	await frames(10)
	game.mission.evaluate()
	await frames(5)
	check(game.mission.finished, "final mission completed")
	get_tree().paused = false
	game.overlays.close_all()


func _test_chain() -> void:
	print("-- mission chain")
	for i in ORDER.size() - 1:
		check(Campaign.next_after(ORDER[i]) == ORDER[i + 1], "%s -> %s" % [ORDER[i], ORDER[i + 1]])
	# "next mission" from the end screen loads the next map without hanging
	Campaign.record("closed_reception", GameData.missions["closed_reception"], "rank_pro")
	var old := game
	game.start_next("red_lotus")
	var t := 0
	while (GameState.world == null or GameState.world == old or not GameState.world.built) and t < 1500:
		await frames(1)
		t += 1
	check(GameState.world != null and GameState.world != old and GameState.world.built and GameState.mission_id == "red_lotus", "Next mission loads Red Lotus")
	get_tree().paused = false
