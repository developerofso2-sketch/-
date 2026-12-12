extends Node
## Dev tool: builds one mission headless and prints counts and graph checks.
## godot --headless --path . res://tools/dev/level_probe.tscn -- <mission_id>
func _ready() -> void:
	var mid: String = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "red_lotus"
	GameState.mission_id = mid
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	for i in 5: await get_tree().process_frame
	var t0 := Time.get_ticks_msec()
	main.start_mission(mid)
	var t := 0
	while (GameState.world == null or not GameState.world.built) and t < 3000:
		await get_tree().process_frame
		t += 1
	var g: Game = GameState.world
	if g == null or not g.built:
		print("PROBE FAIL: not built ", g.build_error if g else "no world")
		get_tree().quit(1)
		return
	print("PROBE built in ", Time.get_ticks_msec() - t0, " ms; npcs ", g.npcs.size(), " shapes ", g.level.b.shape_count, " waypoints ", g.graph.ids.size(), " props ", g.level.interactables.size())
	# every waypoint reachable from the spawn's nearest point
	var ids: Array = g.graph.ids.keys()
	var start: String = ids[0]
	var unreachable: Array = []
	for id in ids:
		if g.graph.path(start, id).is_empty() and id != start:
			unreachable.append(id)
	print("PROBE unreachable: ", unreachable)
	get_tree().quit(0)
