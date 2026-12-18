extends SceneTree
## Bot-vs-bot duels: measures round/match length and per-ship win rates. godot --headless -s res://tools/measure_balance.gd
func _init() -> void:
	if OS.get_environment("WD") != "": Balance.WEAPON_DMG = float(OS.get_environment("WD"))
	if OS.get_environment("UD") != "": Balance.ULT_DMG = float(OS.get_environment("UD"))
	var rng := RandomNumberGenerator.new(); rng.seed = 11 + int(OS.get_environment("SEED") if OS.get_environment("SEED") != "" else "0")
	var n := int(OS.get_environment("PAIRS")) if OS.get_environment("PAIRS") != "" else 60
	var match_times := []
	var round_times := []
	var wins := {}
	var plays := {}
	for i in n:
		var a := rng.randi() % ShipDB.count()
		var b := rng.randi() % ShipDB.count()
		var s := Sim.new("duel", rng.randi() % 6, 620.0, rng.randi())
		s.ai_level = int(OS.get_environment("LVL")) if OS.get_environment("LVL") != "" else 2
		s.start(a, b)
		var human := OS.get_environment("HUMAN") != ""
		if not human:
			s.player(0).ai = "bot"; s.player(1).ai = "bot"
		var t := 0.0
		var tap := [0.0, 0.0]
		var lag := [Vector2.ZERO, Vector2.ZERO]
		var last_round_start := 0.0
		var prev := s.state
		while s.state != "match_over" and t < 400.0:
			var inputs := {}
			if human:
				# "human-like" player: bot intentions, but fire only by taps (~3/s), 0.25 s reaction lag, aim error
				for team in 2:
					var me := s.player(team)
					if me == null or not me.alive: continue
					var want := AIBrain.input(s, me, 1.0 / 60.0)
					lag[team] = lag[team].lerp(Vector2(want.get("mx", 0.0) + rng.randf_range(-0.5, 0.5), want.get("my", 0.0)), 0.07)
					tap[team] -= 1.0 / 60.0
					var fire := false
					if want.get("fire", false) and tap[team] <= -0.12 and rng.randf() < 0.75:
						tap[team] = Balance.TAP_PULSE
					fire = tap[team] > 0.0
					inputs[team] = {"mx": lag[team].x, "my": lag[team].y, "fire": fire, "ult": want.get("ult", false)}
			s.step(1.0 / 60.0, inputs)
			t += 1.0 / 60.0
			if s.state == "play" and prev == "countdown": last_round_start = t
			if (s.state == "round_over" or s.state == "match_over") and prev == "play": round_times.append(t - last_round_start)
			prev = s.state
		match_times.append(t)
		plays[a] = plays.get(a, 0) + 1; plays[b] = plays.get(b, 0) + 1
		if s.winner == 0: wins[a] = wins.get(a, 0) + 1
		elif s.winner == 1: wins[b] = wins.get(b, 0) + 1
	match_times.sort(); round_times.sort()
	print("matches=%d  match median=%.1fs  p10=%.1f p90=%.1f" % [n, match_times[n / 2], match_times[n / 10], match_times[n * 9 / 10]])
	print("rounds=%d  round median=%.1fs  p10=%.1f p90=%.1f  timeouts=%d" % [round_times.size(), round_times[round_times.size() / 2], round_times[round_times.size() / 10], round_times[round_times.size() * 9 / 10], round_times.filter(func(x): return x > 98.0).size()])
	quit()
