extends Node
## Campaign, mission 2 ("North Star") and navigation (radar / markers / hints) tests.
## godot --headless --path . --fixed-fps 60 res://tests/test_campaign.tscn

var passed := 0
var failed := 0
var failures: Array = []
var main: Node
var game: Game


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


func _start(mission_id: String) -> void:
	var old := GameState.world
	main.start_mission(mission_id)
	var t := 0
	await frames(3)
	while (GameState.world == null or GameState.world == old or not GameState.world.built) and t < 1500:
		await frames(1)
		t += 1
	game = GameState.world
	await frames(10)
	game.overlays.close_all()


func _place(p: Vector3, yaw_deg: float = 0.0) -> void:
	game.player.global_position = p
	game.player.velocity = Vector3.ZERO
	game.cam.set_yaw_rad(deg_to_rad(yaw_deg))
	game.cam.snap_to_target()


func _npcs_active(on: bool) -> void:
	for n in game.npcs:
		(n as NPC).set_physics_process(on)


func _interact_with(node: Node3D, approach: Vector3) -> bool:
	_place(approach + Vector3(0, 0.1, 0))
	await frames(12)
	game.player._scan_interactables()
	if game.player.focused != node:
		print("     focus is ", game.player.focused, " not ", node)
		return false
	game.player.try_interact()
	await frames(5)
	return true


func _run() -> void:
	print("== campaign / hotel / navigation tests ==")
	Campaign.reset()
	SaveSystem.delete()
	check(Campaign.missions().size() >= 2, "campaign lists missions")
	check(Campaign.is_unlocked("closed_reception"), "mission 1 unlocked")
	check(not Campaign.is_unlocked("north_star"), "mission 2 locked before mission 1")
	main = load("res://scenes/main/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await frames(5)
	await _test_mission1_to_campaign()
	await _test_hotel()
	print("== Campaign: %d passed, %d failed ==" % [passed, failed])
	for f in failures:
		print("   failed: ", f)
	Campaign.reset()
	SaveSystem.delete()
	get_tree().quit(1 if failed > 0 else 0)


# ------------------------------------------------------------------ mission 1 -> campaign
func _test_mission1_to_campaign() -> void:
	print("-- mission 1 completion feeds the campaign")
	await _start("closed_reception")
	check(game.level is ComplexLevel and not (game.level is HotelLevel), "mission 1 builds ALTAIR CENTER")
	_npcs_active(false)
	# radar mapping uses real coordinates
	_place(Vector3(0, 0.1, 13.5), 0)
	await frames(5)
	var mm: Minimap = game.hud.minimap
	check(mm.world_to_radar(game.player.global_position).distance_to(mm.size * 0.5) < 0.5, "radar: player at the centre")
	GameState.settings["radar_rotate"] = false
	var east := mm.world_to_radar(game.player.global_position + Vector3(5, 0, 0))
	check(east.x > mm.size.x * 0.5 + 5.0 and absf(east.y - mm.size.y * 0.5) < 0.5, "radar (fixed): +X maps to the right")
	GameState.settings["radar_rotate"] = true
	game.cam.set_yaw_rad(0.0)
	var ahead := mm.world_to_radar(game.player.global_position + Vector3(0, 0, -5))
	check(ahead.y < mm.size.y * 0.5 - 5.0, "radar (rotating): camera forward is up")
	game.cam.set_yaw_rad(PI * 0.5)
	var ahead2 := mm.world_to_radar(game.player.global_position + Vector3(-5, 0, 0))
	check(ahead2.y < mm.size.y * 0.5 - 5.0 and absf(ahead2.x - mm.size.x * 0.5) < 1.0, "radar (rotating): turns with the camera")
	var npc: NPC = game.npcs[0]
	var rel := npc.global_position - game.player.global_position
	GameState.settings["radar_rotate"] = false
	var np := mm.world_to_radar(npc.global_position)
	var scale := minf(mm.size.x, mm.size.y) * 0.5 / mm.radius_m
	check(np.distance_to(mm.size * 0.5 + Vector2(rel.x, rel.z) * scale) < 0.5, "radar: NPC drawn at its world position")
	GameState.settings["radar_rotate"] = true
	# markers
	var marks := mm.objective_markers()
	check(marks.size() >= 3, "objective markers come from the mission (%d)" % marks.size())
	var proj: Array = game.markers.projected_objectives()
	check(proj.size() == marks.size(), "every marker is projected on screen or to the edge")
	var up := false
	for p in proj:
		if p["id"] == "office_access" and p["floor"] == 1:
			up = true
	check(up, "office-floor objective shows an 'up' floor indicator")
	check(game.mission.recommended() != "", "a recommended next objective exists")
	# complete mission 1 by the fast route (state only), no alarm, talked to intern
	GameState.add_item("guest_pass")
	_place(Vector3(20, 0.1, 12.5))
	await frames(10)
	game.mission.evaluate()
	var still := false
	for mk in mm.objective_markers():
		if mk["id"] == "enter_event":
			still = true
	check(not still, "marker disappears once its objective is done")
	GameState.set_flag("talked_intern")
	GameState.add_item("document")
	GameState.set_flag("info_confirmed")
	game.mission.evaluate()
	_place(Vector3(-10, 0.1, 40))
	await frames(10)
	game.mission.evaluate()
	check(game.mission.finished, "mission 1 finished")
	check(mm.objective_markers().is_empty(), "no markers left after the mission ends")
	check(Campaign.completed.has("closed_reception"), "campaign records mission 1")
	check(Campaign.flag("m1_no_alarm") == true and Campaign.flag("m1_talked_intern") == true, "consequence flags stored")
	check(Campaign.is_unlocked(Campaign.next_after("closed_reception")), "mission 2 unlocked")
	await get_tree().create_timer(1.6).timeout
	# debrief choice on the end screen
	var chose := false
	for b in game.overlays.find_children("*", "Button", true, false):
		if (b as Button).text == Loc.t("m1_choice_press"):
			(b as Button).pressed.emit()
			chose = true
			break
	check(chose and Campaign.flag("m1_choice") == "journalists", "debrief choice stored (%s)" % str(Campaign.flag("m1_choice")))
	await frames(5)
	var next_btn := false
	for b in game.overlays.find_children("*", "Button", true, false):
		if (b as Button).text == Loc.t("end_next"):
			next_btn = true
	check(next_btn, "end screen offers the next mission")
	game.overlays.close_all()


# ------------------------------------------------------------------ mission 2
func _test_hotel() -> void:
	print("-- mission 2: North Star")
	await _start("north_star")
	check(game.level is HotelLevel, "mission 2 builds the hotel")
	check(GameState.mission_id == "north_star", "mission id set")
	var chief: NPC = game.get_node_or_null("h_security_chief")
	check(chief != null and float(chief.role["vision"]) > 15.5, "press choice made the security chief sharper (%.1f)" % float(chief.role["vision"]) if chief else 0.0)
	check(game.get_node_or_null("h_guard_extra_floor") == null, "no extra guards after a silent mission 1")
	check(game.npcs.size() >= 20, "hotel is populated (%d NPCs)" % game.npcs.size())
	# geometry checks for the NPC graph
	var space := game.get_world_3d().direct_space_state
	var excl: Array[RID] = []
	for d in game.level.doors.values():
		for c in d.get_children():
			if c is AnimatableBody3D:
				excl.append(c.get_rid())
	var no_floor: Array = []
	for n in game.graph.all_names():
		var p := game.graph.pos(n)
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.9, p + Vector3.DOWN * 0.6, 1)).is_empty():
			no_floor.append(n)
	check(no_floor.is_empty(), "hotel: floor under every waypoint %s" % [no_floor])
	var blocked: Array = []
	for e in game.graph.edges:
		var a := game.graph.pos(e[0])
		var b := game.graph.pos(e[1])
		for h in [0.6, 1.5]:
			var q := PhysicsRayQueryParameters3D.create(a + Vector3.UP * h, b + Vector3.UP * h, 1 | 4)
			q.exclude = excl
			if not space.intersect_ray(q).is_empty():
				blocked.append("%s-%s@%.1f" % [e[0], e[1], h])
				break
	check(blocked.is_empty(), "hotel: NPC paths clear %s" % [blocked])
	var unreach: Array = []
	for n in game.graph.all_names():
		if game.graph.path("plaza_c", n).is_empty():
			unreach.append(n)
	check(unreach.is_empty(), "hotel: graph connected %s" % [unreach])
	var bad: Array = []
	for d in GameData.npcs_for("north_star"):
		for st in d["routine"]:
			if not game.graph.has(st["at"]):
				bad.append(d["id"] + ":" + st["at"])
	check(bad.is_empty(), "hotel: routine stops exist %s" % [bad])
	# stairs
	_npcs_active(false)
	_place(Vector3(1.8, 0.1, -7.6), 180)
	await frames(10)
	game.player.input_dir = Vector2(0, 1)
	await frames(600)
	game.player.input_dir = Vector2.ZERO
	check(game.player.global_position.y > 4.1, "hotel: service stair climbable (y=%.2f)" % game.player.global_position.y)
	game.mission.evaluate()
	check(game.mission.state_of("reach_floor") == Mission.State.COMPLETED, "objective: reached floor 7")
	# radar shows the upper floor rooms and a 'down' arrow for ground targets
	# route: housekeeping uniform -> master key -> suite -> copy -> staff exit
	var hk: Locker = game.get_node("Locker_housekeeping")
	check(await _interact_with(hk, hk.global_position + Vector3(0.9, 0, 0)), "focus housekeeping locker")
	await get_tree().create_timer(1.4).timeout
	check(GameState.outfit == "housekeeping", "changed into housekeeping")
	game.mission.evaluate()
	check(game.mission.state_of("opt_one_suit") == Mission.State.FAILED, "'one look' fails after changing clothes")
	var mk: Pickup = game.get_node("Pickup_master_key")
	check(await _interact_with(mk, Vector3(-9.5, HotelLevel.HY, -4.3)), "focus master key")
	check(GameState.has_item("master_key"), "took the master key")
	check(not game.level.doors["suite"].is_locked_for_player(), "master key opens suite 701")
	game.mission.evaluate()
	check(game.mission.state_of("copy_data") == Mission.State.ACTIVE, "copy objective unlocked")
	var cp: Terminal = game.get_node("Terminal_copy")
	check(await _interact_with(cp, Vector3(23.5, HotelLevel.HY, 5.2)), "focus laptop")
	game.overlays.close_all()
	check(GameState.has_flag("registry_copied"), "data copied")
	# overhear the deal (scripted conversation running)
	_place(Vector3(19, 0.1, 11))
	await frames(5)
	game.set_speech_active(true, game.get_node("h_roza"))
	for i in 50:
		game.mission.evaluate(0.25)
	check(GameState.has_flag("m2_overheard"), "overheard the bar meeting")
	game.set_speech_active(false, game.get_node("h_roza"))
	# maid dialogue choice
	var maid: NPC = game.get_node("h_maid")
	Events.dialogue_requested.emit(maid, "h_maid")
	await frames(5)
	var warned := false
	for b in game.overlays.find_children("*", "Button", true, false):
		if (b as Button).text.contains(Loc.t("dlg_hm_c_warn")):
			(b as Button).pressed.emit()
			warned = true
			break
	await frames(5)
	check(warned and GameState.has_flag("maid_saved"), "warned the maid via dialogue")
	game.overlays.close_all()
	maid.end_dialog()
	game.mission.evaluate()
	check(game.mission.state_of("escape") == Mission.State.ACTIVE, "escape unlocked")
	_place(Vector3(32.5, 0.1, -10.5))
	await frames(10)
	game.mission.evaluate()
	check(game.mission.finished and game.mission.exit_used == "exit_alley", "mission 2 completed via the alley")
	check(Campaign.completed.has("north_star") and Campaign.flag("m2_maid_saved") == true, "mission 2 consequences stored")
	await get_tree().create_timer(1.6).timeout
	check(game.overlays.is_open(), "mission 2 end screen")
	game.overlays.close_all()
