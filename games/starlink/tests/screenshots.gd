extends Node
## Visual QA: walks through the main screens and saves PNGs to user://shots/ (run under xvfb).

var main: Node

func run(p_main: Node) -> void:
	main = p_main
	Game.settings.tilt_calibrated = true
	if OS.get_environment("SHOTS_LANG") != "": Game.settings.lang = OS.get_environment("SHOTS_LANG")
	# demo ranked history so the RANK page has content (not saved)
	Game.settings.rating = 100
	Game.settings.rank_history = []
	Game.settings.match_ids = []
	var res := ["win", "win", "loss", "win", "win", "win", "loss", "win", "win", "win", "win", "loss", "win", "win", "win", "win", "win", "loss", "win", "win"]
	for i in res.size(): Rank.apply(Game.settings, "demo%d" % i, res[i], ["Sayan", "Aru", "Dana", "Timur"][i % 4], i % 50, (i * 7) % 50)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://shots"))
	await _wait(0.5)
	if OS.get_environment("SHOTS") == "online":
		# what the second (top) player sees in an online duel: the whole arena, own half at the bottom
		var c := Screens.local_cfg("duel", 0, 1)
		c.ships = [12, 33]
		c.online = true
		c.hh = minf(Calib.split_half_height(get_viewport().get_visible_rect().size, Net.CONTROL_H), 1400.0)
		main.go("match", c)
		main.current.scripted = true
		await _wait(5.0)
		var mt = main.current
		mt.team = 1
		mt.role = "client"
		mt.strip = Net.CONTROL_H
		mt.full_view = true
		mt.view.viewer_team = 1
		mt._apply_view()
		await _shot("o_client_view", 0.3)
		get_tree().quit()
		return
	if OS.get_environment("SHOTS") == "sweep":
		await _i18n_sweep()
		get_tree().quit()
		return
	if OS.get_environment("SHOTS") == "catalog":
		main.go("shipselect"); await _shot("c_shipselect", 1.2)
		main.current._pick(ShipDB.index_of("reflector")); main.current._open_details(); await _shot("c_details", 2.0)
		get_tree().quit()
		return
	if OS.get_environment("SHOTS") == "fleet":
		for page in 2:
			var c := FleetSheet.new()
			c.first = page * 76
			c.size = get_viewport().get_visible_rect().size
			main.add_child(c)
			await _shot("fleet_%d" % page, 0.5)
			c.queue_free()
		get_tree().quit()
		return
	if OS.get_environment("SHOTS") == "ults":
		await _ult_shots()
		get_tree().quit()
		return
	if OS.get_environment("SHOTS") == "match":
		await _match_shots()
		get_tree().quit()
		return
	main.go("menu"); await _shot("01_menu", 1.5)
	main.go("shipselect"); await _shot("02_shipselect", 1.2)
	main.current._pick(37); main.current._open_details(); await _shot("03_ship_details", 3.0)
	main.current._close_details(); main.current._filter(5); await _shot("04_shipselect_experimental", 0.8)
	main.go("rank"); await _shot("05_rank", 1.0)
	main.go("play"); await _shot("06_play_hub", 0.8)
	main.go("solo"); await _shot("06b_vs_bots", 0.8)
	main.go("lan"); await _shot("07_lan", 1.0)
	Net.host("Pilot"); main.go("lobby"); await _shot("08_lobby", 1.2)
	Net.stop()
	main.go("settings"); await _shot("09_settings", 0.6)
	main.go("customize"); await _shot("09b_customize", 1.5)
	main.go("online"); await _shot("09d_online", 1.5)
	Net.host_online("Pilot"); main.go("lobby"); await _shot("09e_online_lobby", 1.5)
	Net.stop()
	main.go("rank", {"tab": "online"}); await _shot("09f_rank_online", 2.5)
	await _match_shots()
	# results with the ranked panel animation
	var c3 := Screens.local_cfg("duel", 0, 0)
	main.go("match", c3)
	main.current.scripted = true
	await _wait(1.0)
	main.current.role = "client"
	main.current.cfg.ranked = true
	main.current.rank_info = {"before": 300, "after": 325, "delta": 25, "rank_before": Rank.index_for(300), "rank_after": Rank.index_for(325), "result": "win"}
	var fake: Dictionary = main.current.sim.snapshot()
	fake.w = 0; fake.sc = [2, 1]
	main.current.last_snap = fake
	main.current.ended = true
	main.current._show_results()
	await _shot("20_results_rank_up", 2.5)
	get_tree().quit()

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _shot(name: String, delay: float) -> void:
	await _wait(delay)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://shots/%s.png" % name)
	print("shot ", name)

func _match_shots() -> void:
	# two-screen view of a duel: the enemy is on the "other phone" -> edge arrow
	var cfg := Screens.local_cfg("duel", 1, 1)
	cfg.ships = [44, 27]
	main.go("match", cfg)
	main.current.scripted = true
	await _wait(0.2)
	var mt = main.current
	var vp: Vector2 = mt.get_viewport_rect().size
	mt.view.set_view(Calib.view_for(0, mt.hh, vp, 0.0), vp, true)
	await _shot("10_match_enemy_arrow", 5.0)
	var i := 0
	for mode in ["duel", "survival", "chaos", "coop", "team", "capture"]:
		var c2 := Screens.local_cfg(mode, i + 2, 2)
		if not mode in ["team", "capture"]: c2.ships = [25 + i * 6, 30 + i * 5]
		main.go("match", c2)
		main.current.scripted = true
		await _shot("1%d_match_%s" % [i + 1, mode], 6.0 if mode != "capture" else 14.0)
		i += 1
	# 2v2 HUD: a local team battle with bots in the other three slots (visual check only)
	var c4 := Screens.local_cfg("duel", 1, 1)
	c4.ships = [12, 33]
	main.go("match", c4)
	main.current.scripted = true
	await _wait(0.2)
	var tm = main.current
	tm.team_battle = true
	tm.cfg.names = ["Pilot", "Aru", "Dana", "Timur Kassymbekov"]
	tm.sim.mode = "team"
	tm.sim.start_team([12, 7, 33, 41], [0.0, 0.0, 0.0, 0.0])
	for k in range(1, 4): tm.sim.ships[k].ai = "bot"
	tm.view.my_id = 1
	tm.view.team_rings = true
	await _shot("15_match_team_hud", 6.0)

## one frame of every new ultimate in action (visual QA)
func _ult_shots() -> void:
	var ids := ["reflect", "hijack", "portal", "mirror", "bulwark", "splinter", "siphon", "tether", "snare", "echo", "orbital", "hook",
		"jammer", "sticky", "invert", "reverse", "grid", "pursuer", "bouncer", "stasis", "vortex", "rod"]
	for uid in ids:
		var c := Screens.local_cfg("duel", 0, 1)
		c.ships = [3, 8]
		main.go("match", c)
		main.current.scripted = true
		await _wait(3.6)
		var mt = main.current
		var sim: Sim = mt.sim
		var p0 := sim.player(0)
		var p1 := sim.player(1)
		var d: Dictionary = p0.def.duplicate(true)
		d.ult.id = uid
		p0.def = d
		p1.pos.x = p0.pos.x + 30.0
		for k in 6:   # some enemy fire in the air for the projectile tricks
			var q := Proj.new()
			q.pos = Vector2(p0.pos.x - 100 + k * 40, p0.pos.y - 260 - k * 30); q.vel = Vector2(0, 380); q.r = 4; q.dmg = 3; q.team = 1; q.owner = p1.id; q.col = p1.idx; q.life = 3
			sim.spawn(q)
		Ultimates.activate(sim, p0, 1.0)
		if uid == "reflect":
			for k in 5: sim.damage(p0, 8.0, p1.id, p0.pos)
		await _shot("u_" + uid, 0.7 if uid != "grid" else 1.3)

class FleetSheet extends Control:
	var first := 0
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.03, 0.1))
		var cols := 7
		var cw := size.x / cols
		var ch := size.y / 11.0
		for k in 77:
			var i := first + k
			if i >= ShipDB.count(): break
			var c := Vector2(cw * (k % cols) + cw / 2.0, ch * (k / cols) + ch / 2.0 - 8)
			Art.draw_ship(self, i, 0.0, c, -PI / 2, 1.25, 0.0)
			var n: String = "%d %s" % [i + 1, ShipDB.get_ship(i).name]
			draw_string(UIK.body_font, c + Vector2(-cw / 2.0 + 4, ch / 2.0 - 2), n, HORIZONTAL_ALIGNMENT_LEFT, cw - 6, 11, Color(1, 1, 1, 0.7))

## walks every screen and every mode with miss-tracking on, writes the untranslated texts to user://i18n_misses.json
func _i18n_sweep() -> void:
	Game.settings.lang = OS.get_environment("SHOTS_LANG") if OS.get_environment("SHOTS_LANG") != "" else "kk"
	Loc.track_misses = true
	Loc.misses.clear()
	for scr in ["menu", "play", "solo", "shipselect", "rank", "settings", "customize", "online", "lan", "achievements", "credits", "calibrate", "diag"]:
		main.go(scr)
		await _wait(0.4)
	main.go("rank", {"tab": "online"}); await _wait(0.4)
	main.go("shipselect"); await _wait(0.3)
	main.current._open_details(); await _wait(0.3)
	Net.host("Pilot"); main.go("lobby"); await _wait(0.5); Net.stop()
	Net.host_squad("Pilot", "capture"); main.go("squad"); await _wait(0.5); Net.stop()
	for mode in ["duel", "survival", "chaos", "coop", "training", "team", "capture"]:
		var c := Screens.local_cfg(mode, 0, 1)
		main.go("match", c)
		main.current.scripted = true
		await _wait(4.0)
		var mt = main.current
		if mt.sim != null and mode != "training":
			for k in MatchEvents.KINDS:
				mt.sim.ev_kind = k; mt.sim.ev_phase = "warn"; mt.sim.ev_t = 0.05
				await _wait(0.2)
			mt.sim.state = "match_over"; mt.sim.winner = 0
			var snap: Dictionary = mt.sim.snapshot()
			mt.last_snap = snap
			mt.ended = true
			mt._show_results()
			await _wait(0.6)
	main.go("menu")
	await _wait(0.3)
	var f := FileAccess.open("user://i18n_misses.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(Loc.misses.keys()))
	f.close()
	print("misses ", Loc.misses.size())
