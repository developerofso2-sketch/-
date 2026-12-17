extends Node
## Visual QA: walks through the main screens and saves PNGs to user://shots/ (run under xvfb).

var main: Node

func run(p_main: Node) -> void:
	main = p_main
	Game.settings.tilt_calibrated = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://shots"))
	await _wait(0.5)
	main.go("menu"); await _shot("01_menu", 1.5)
	main.go("play"); await _shot("02_play", 0.8)
	main.go("hangar"); await _shot("03_hangar", 2.5)
	main.current._pick(21); await _shot("04_hangar_singularity", 3.5)
	main.go("hangar", {"collection": true}); main.current._pick(8); await _shot("05_collection", 3.0)
	main.go("lan"); await _shot("06_lan", 1.0)
	main.go("settings"); await _shot("07_settings", 0.6)
	main.go("achievements"); await _shot("08_achievements", 0.6)
	main.go("credits"); await _shot("09_credits", 0.6)
	main.go("calibrate"); await _shot("09b_calibrate", 0.8)
	Net.host("Pilot"); main.go("lobby"); await _shot("09c_lobby", 1.2)
	Net.stop()
	var arenas := [0, 1, 2, 3, 4, 5]
	var i := 0
	for mode in ["duel", "survival", "chaos", "training", "coop", "duel"]:
		var cfg := Screens.local_cfg(mode, arenas[i], 2)
		cfg.ships = [i * 4 + 1, i * 3 + 2]
		main.go("match", cfg)
		main.current.scripted = true
		await _shot("1%d_match_%s_%s" % [i, mode, ArenaDB.get_arena(arenas[i]).id], 7.0)
		i += 1
	# results screen
	var cfg2 := Screens.local_cfg("duel", 0, 0)
	main.go("match", cfg2)
	main.current.scripted = true
	await _wait(1.0)
	var s: Sim = main.current.sim
	s.score = [1, 0]; s.player(1).hp = 0; s.player(1).alive = false
	await _shot("20_results", 5.0)
	get_tree().quit()

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _shot(name: String, delay: float) -> void:
	await _wait(delay)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://shots/%s.png" % name)
	print("shot ", name)
