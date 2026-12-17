extends Node
## Soak test: every mode on every arena with scripted input, measures frame time and memory, looks for leaks.
var main: Node
func run(p_main: Node) -> void:
	main = p_main
	var modes := ["duel", "survival", "chaos", "coop", "training", "duel"]
	var secs := float(OS.get_environment("SOAK_SECS")) if OS.get_environment("SOAK_SECS") != "" else 40.0
	var mem0 := OS.get_static_memory_usage()
	for i in modes.size():
		var cfg := Screens.local_cfg(modes[i], i, 2)
		cfg.ships = [(i * 5 + 3) % 24, (i * 7 + 11) % 24]
		main.go("match", cfg)
		main.current.scripted = true
		var worst := 0.0
		var sum := 0.0
		var n := 0
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < secs * 1000.0:
			var f0 := Time.get_ticks_usec()
			await get_tree().process_frame
			var ft := (Time.get_ticks_usec() - f0) / 1000.0
			worst = maxf(worst, ft); sum += ft; n += 1
			var mt = main.current
			if mt and mt.get("sim") and mt.sim.state == "match_over" and mt.result_shown:
				main.go("match", cfg); main.current.scripted = true
		var mt2 = main.current
		print("SOAK %s arena=%d frames=%d avg=%.1fms worst=%.1fms projs=%d mem=%.1fMB" % [modes[i], i, n, sum / maxf(1, n), worst,
			mt2.sim.projs.size() if mt2 and mt2.sim else -1, OS.get_static_memory_usage() / 1048576.0])
	main.go("hangar"); await get_tree().create_timer(3).timeout
	main.go("lan"); await get_tree().create_timer(5).timeout
	main.go("settings"); await get_tree().create_timer(0.5).timeout
	main.go("log"); await get_tree().create_timer(0.5).timeout
	print("SOAK DONE mem start=%.1fMB end=%.1fMB" % [mem0 / 1048576.0, OS.get_static_memory_usage() / 1048576.0])
	get_tree().quit()
