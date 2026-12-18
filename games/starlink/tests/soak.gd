extends Node
## Stability soak test (the 12-point list in docs/TEST_REPORT.md):
## every mode/arena with scripted play (rapid taps, repeated ultimates), a long idle match with no input,
## 60 rapid screen transitions, repeated match restarts; tracks frame time, memory, node/object counts and
## every engine/script error caught by Diag.
var main: Node
func _stats(tag: String) -> String:
	return "%s mem=%.1fMB nodes=%d objects=%d errors=%d" % [tag, OS.get_static_memory_usage() / 1048576.0,
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT), Diag.error_count]

func run(p_main: Node) -> void:
	main = p_main
	Game.settings.tilt_calibrated = true
	var secs := float(OS.get_environment("SOAK_SECS")) if OS.get_environment("SOAK_SECS") != "" else 40.0
	await get_tree().create_timer(1.0).timeout
	print("SOAK " + _stats("start"))
	var modes := ["duel", "survival", "chaos", "coop", "training", "team", "capture", "duel"]
	for i in modes.size():
		var cfg := Screens.local_cfg(modes[i], i, i % 4)
		if not modes[i] in ["team", "capture"]: cfg.ships = [(i * 5 + 3) % 24, (i * 7 + 11) % 24]
		main.go("match", cfg)
		main.current.scripted = true
		var r := await _measure(secs, cfg)
		print("SOAK %s arena=%d frames=%d avg=%.1fms worst=%.1fms restarts=%d %s" % [modes[i], i, r[0], r[1], r[2], r[3], _stats("")])
	# idle: a whole match with no input at all (the CPU plays, the player does nothing)
	var idle := Screens.local_cfg("duel", 1, 2)
	main.go("match", idle)
	var ri := await _measure(secs * 2.0, idle)
	print("SOAK idle frames=%d avg=%.1fms worst=%.1fms restarts=%d %s" % [ri[0], ri[1], ri[2], ri[3], _stats("")])
	# every one of the 50 ships: pick it on the select screen, confirm, then fly it in a short match
	var spawned := 0
	for idx in ShipDB.count():
		main.go("shipselect")
		await get_tree().process_frame
		main.current._pick(idx)
		main.current._confirm()
		await get_tree().process_frame
		var c := Screens.local_cfg("duel", idx % 6, 1)
		main.go("match", c)
		main.current.scripted = true
		await get_tree().create_timer(1.2).timeout
		var mp = main.current.sim.player(0)
		if mp != null and mp.idx == idx and int(Game.settings.ship) == idx: spawned += 1
	print("SOAK all ships selected and spawned: %d/%d %s" % [spawned, ShipDB.count(), _stats("")])
	# rapid button mashing: every button on the menu pressed 5 times in one frame
	for k in 10:
		main.go("menu")
		await get_tree().process_frame
		var btns: Array = main.current.find_children("*", "BaseButton", true, false)
		var b: BaseButton = btns[k % btns.size()]
		for n in 5:
			if is_instance_valid(b): b.pressed.emit()
		await get_tree().process_frame
		await get_tree().process_frame
		if main.current_name == "menu" and main.has_method("_confirm_exit"): pass
		main.back(); main.back(); main.back()
		await get_tree().process_frame
	if main.exit_box != null and is_instance_valid(main.exit_box): main.exit_box.queue_free()
	Net.stop()
	print("SOAK " + _stats("after button mashing"))
	# rapid transitions between all screens
	var screens := ["menu", "play", "solo", "shipselect", "rank", "lan", "settings", "achievements", "credits", "customize", "online", "calibrate", "diag", "menu"]
	var total := int(OS.get_environment("SOAK_TRANS")) if OS.get_environment("SOAK_TRANS") != "" else 60
	for k in total:
		main.go(screens[k % screens.size()], {"collection": k % 3 == 0})
		await get_tree().process_frame
		await get_tree().process_frame
		if k % 60 == 59: print("SOAK " + _stats("transitions %d" % (k + 1)))
	Net.stop()
	main.go("menu")
	await get_tree().create_timer(1.0).timeout
	print("SOAK " + _stats("after 60 transitions"))
	print("SOAK DONE errors=%d" % Diag.error_count)
	if OS.get_environment("SOAK_TREE") != "": get_tree().root.print_tree_pretty()
	get_tree().quit()

## runs for `secs`; restarts the match whenever it ends (repeated play); returns [frames, avg, worst, restarts]
func _measure(secs: float, cfg: Dictionary) -> Array:
	var worst := 0.0
	var sum := 0.0
	var n := 0
	var restarts := 0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < secs * 1000.0:
		var f0 := Time.get_ticks_usec()
		await get_tree().process_frame
		var ft := (Time.get_ticks_usec() - f0) / 1000.0
		if n > 5: worst = maxf(worst, ft)
		sum += ft; n += 1
		var mt = main.current
		if mt and mt.get("result_shown"):
			var scripted: bool = mt.scripted
			main.go("match", cfg)
			main.current.scripted = scripted
			restarts += 1
	return [n, sum / maxf(1, n), worst, restarts]
