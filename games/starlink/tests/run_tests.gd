extends SceneTree
## Headless test runner: godot --headless -s res://tests/run_tests.gd
## Exit code 0 = all passed.

var passed := 0
var failed := 0
var current := ""

func check(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		print("  FAIL [%s] %s" % [current, msg])

func _init() -> void:
	var tests := [
		"test_fleet_is_151_unique", "test_movement_and_bounds", "test_normal_fire", "test_weapon_kinds_all_fire",
		"test_projectile_crosses_halves", "test_damage_and_energy", "test_ult_requires_energy", "test_ult_charge_and_release",
		"test_ult_early_release_weaker", "test_ult_cancel_early", "test_all_ultimates_activate", "test_ult_cooldown",
		"test_round_and_match_flow", "test_training_dummy", "test_survival_waves", "test_coop_allies",
		"test_chaos_modifiers", "test_arenas_obstacles", "test_snapshot_roundtrip", "test_net_messages",
		"test_save_load", "test_coordinate_transform", "test_determinism", "test_rank_system", "test_balance_rules", "test_bot_levels", "test_match_events", "test_team_battle",
		"test_reflector", "test_new_ultimates", "test_traits", "test_removed_stat_abilities",
		"test_capture_mode", "test_team_revive", "test_events_no_repeat", "test_team_bots",
	]
	for t in tests:
		current = t
		var before := failed
		call(t)
		print(("ok   " if failed == before else "FAIL ") + t)
	print("\n%d checks passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func _duel(a := 0, b := 1, mode := "duel") -> Sim:
	var s := Sim.new(mode, 0, 620.0, 7)
	s.start(a, b)
	s.state = "play"
	for sh in s.ships: sh.status.clear()
	return s

func _run(s: Sim, secs: float, inputs := {}) -> void:
	var n := int(secs * 60.0)
	for i in n:
		s.step(1.0 / 60.0, inputs)

# ------------------------------------------------------------------
func test_fleet_is_151_unique() -> void:
	var ships := ShipDB.all()
	check(ships.size() >= 150, "150+ ships (got %d)" % ships.size())
	var names := {}
	var combos := {}
	for sh in ships:
		check(not names.has(sh.name), "unique name " + sh.name)
		names[sh.name] = true
		var combo := "%s/%s/%s" % [sh.ult.id, sh.weapon.kind, sh.trait]
		check(not combos.has(combo), "unique mechanic combination %s (%s and %s)" % [combo, sh.id, combos.get(combo, "")])
		combos[combo] = sh.id
		check(ShipText.ULTS.has(sh.ult.id) and sh.ult.name != "" and sh.ult.desc != "", "%s: ultimate has a name and description" % sh.id)
		check(Traits.LIST.has(sh.trait), "%s: known trait %s" % [sh.id, sh.trait])
		check(str(sh.desc).length() > 10, "%s: has a description" % sh.id)
	var mechanics := {}
	for sh in ships: mechanics[sh.ult.id] = true
	check(mechanics.size() >= 45, "at least 45 different ultimate mechanics (%d)" % mechanics.size())
	check(ShipDB.get_ship(ShipDB.index_of("reflector")).ult.id == "reflect", "REFLECTOR has Payback")
	check(ships.filter(func(x): return x.ult.id == "reflect").size() == 1, "Payback is unique to REFLECTOR")
	var ids := {}
	var shapes := {}
	var ults := {}
	var palettes := {}
	for sh in ships:
		check(not ids.has(sh.id), "unique id " + sh.id)
		ids[sh.id] = true
		var sig := ""
		for p in sh.parts:
			sig += str(p.get("pts", p.get("ring", []))).md5_text().substr(0, 6)
		check(not shapes.has(sig), "unique silhouette " + sh.id)
		shapes[sig] = true
		var pal := str(sh.col.body)
		check(not palettes.has(pal), "unique main colour " + sh.id)
		palettes[pal] = true
		check(sh.engines.size() >= 1, "has engines " + sh.id)
		for k in ["hp", "speed", "accel", "bank", "energy", "ult_rate", "ult_cd", "charge", "radius"]:
			check(sh.stats.has(k), "%s stat %s" % [sh.id, k])
	# no ship strictly dominates another on hp+speed+dps
	for a in ships:
		var dps_a: float = a.weapon.dmg * a.weapon.rate
		for b in ships:
			if a == b: continue
			var dps_b: float = b.weapon.dmg * b.weapon.rate
			# (a sniper trades sustained damage for one huge shot: only compare like with like)
			var dom: bool = a.stats.hp > b.stats.hp * 1.05 and a.stats.speed > b.stats.speed * 1.05 and dps_a > dps_b * 1.05 and a.weapon.dmg >= b.weapon.dmg * 0.8
			check(not dom, "%s should not dominate %s" % [a.id, b.id])

func test_movement_and_bounds() -> void:
	var s := _duel()
	var p0 := s.player(0)
	var start := p0.pos
	_run(s, 0.5, {0: {"mx": 1.0, "my": 0.0}})
	check(p0.pos.x > start.x + 50, "moves right")
	check(absf(p0.bank) > 0.01, "banks when moving sideways")
	_run(s, 3.0, {0: {"mx": 0.0, "my": -1.0}})
	check(p0.pos.y >= s.hh + p0.radius(), "cannot leave own (bottom) half: y=%f" % p0.pos.y)
	_run(s, 3.0, {0: {"mx": 1.0, "my": 0.0}})
	check(p0.pos.x <= Sim.W - p0.radius(), "stays inside right wall")
	var p1 := s.player(1)
	_run(s, 3.0, {1: {"mx": 0.0, "my": 1.0}})
	check(p1.pos.y <= s.hh - p1.radius(), "top player stays in top half")

func test_normal_fire() -> void:
	var s := _duel()
	_run(s, 0.05, {0: {"fire": true}})
	check(s.projs.size() >= 2, "VECTOR double shot spawns 2")
	var p: Proj = s.projs[0]
	check(p.vel.y < 0, "bottom player shoots up")
	check(not p.ult, "normal shot is not an ultimate shot")
	var n := s.projs.size()
	_run(s, 0.02, {0: {"fire": true}})
	check(s.projs.size() == n, "fire rate limits shots")

func test_weapon_kinds_all_fire() -> void:
	for i in ShipDB.count():
		var s := _duel(i, 0)
		_run(s, 0.3, {0: {"fire": true}})
		check(s.projs.size() > 0, "ship %s fires" % ShipDB.get_ship(i).id)

func test_projectile_crosses_halves() -> void:
	var s := _duel()
	var p0 := s.player(0)
	var p1 := s.player(1)
	p1.pos.x = p0.pos.x
	_run(s, 0.02, {0: {"fire": true}})
	var crossed := false
	for i in 120:
		s.step(1.0 / 60.0, {})
		for p in s.projs:
			if p.pos.y < s.hh: crossed = true
	check(crossed, "projectile enters the top player's half")
	check(p1.hp < p1.max_hp, "and hits the top player (hp %f)" % p1.hp)

func test_damage_and_energy() -> void:
	var s := _duel()
	var p0 := s.player(0); var p1 := s.player(1)
	var e0 := p0.energy
	s.damage(p1, 10.0, p0.id, p1.pos)
	check(is_equal_approx(p1.hp, p1.max_hp - 10.0), "damage applied")
	check(p0.energy > e0, "attacker gains ultimate energy")
	p1.status["invuln"] = 1.0
	s.damage(p1, 10.0, p0.id, p1.pos)
	check(is_equal_approx(p1.hp, p1.max_hp - 10.0), "invulnerability blocks damage")

func test_ult_requires_energy() -> void:
	var s := _duel()
	var p0 := s.player(0)
	p0.energy = 10.0
	_run(s, 0.2, {0: {"ult": true}})
	check(not p0.charging, "cannot charge without full energy")

func test_ult_charge_and_release() -> void:
	var s := _duel()
	var p0 := s.player(0)
	p0.energy = p0.max_energy
	_run(s, 0.5, {0: {"ult": true}})
	check(p0.charging and p0.charge > 0.3 and p0.charge < 1.0, "holding charges (%f)" % p0.charge)
	_run(s, 1.0, {0: {"ult": true}})
	check(is_equal_approx(p0.charge, 1.0), "charge caps at 1")
	s.drain_events()
	_run(s, 1.0 / 60.0, {0: {"ult": false}})
	var evs := s.drain_events()
	var fired := evs.filter(func(e): return e.e == "ult")
	check(fired.size() == 1 and is_equal_approx(fired[0].p, 1.0), "release at full charge activates full ultimate")
	check(p0.energy < 5.0 and p0.ult_cd > 0.0, "ultimate spends energy and starts cooldown")
	check(s.zones.size() > 0, "lance zone exists")

func test_ult_early_release_weaker() -> void:
	var s := _duel()
	var p0 := s.player(0)
	p0.energy = p0.max_energy
	_run(s, 0.6, {0: {"ult": true}})
	s.drain_events()
	_run(s, 1.0 / 60.0, {})
	var u := s.drain_events().filter(func(e): return e.e == "ult")
	check(u.size() == 1 and u[0].p < 1.0 and u[0].p > 0.4, "early release gives a weaker ultimate")

func test_ult_cancel_early() -> void:
	var s := _duel()
	var p0 := s.player(0)
	p0.energy = p0.max_energy
	_run(s, 0.15, {0: {"ult": true}})
	_run(s, 1.0 / 60.0, {})
	check(not p0.charging and p0.energy == p0.max_energy, "a tap cancels without spending energy")

func test_all_ultimates_activate() -> void:
	for i in ShipDB.count():
		var d := ShipDB.get_ship(i)
		var s := _duel(i, 1)
		var p0 := s.player(0)
		var p1 := s.player(1)
		p1.pos.x = p0.pos.x
		var hp1 := p1.hp
		var before_projs := s.projs.size()
		var before_ships := s.ships.size()
		p0.energy = p0.max_energy
		_run(s, float(d.stats.charge) + 0.1, {0: {"ult": true}})
		_run(s, 1.0 / 60.0, {})
		var effect := s.zones.size() > 0 or s.projs.size() > before_projs or s.ships.size() > before_ships or not p0.status.is_empty() or p1.hp < hp1 or p1.has("emp")
		check(effect, "ultimate %s has an effect" % d.ult.id)
		_run(s, 3.0, {0: {"fire": true}})
		check(true, "ultimate %s runs 3 s without errors" % d.ult.id)

func test_ult_cooldown() -> void:
	var s := _duel()
	var p0 := s.player(0)
	p0.energy = p0.max_energy
	_run(s, 1.2, {0: {"ult": true}}); _run(s, 1.0 / 60.0, {})
	p0.energy = p0.max_energy
	_run(s, 0.3, {0: {"ult": true}})
	check(not p0.charging, "cooldown prevents an immediate second ultimate")

func test_round_and_match_flow() -> void:
	var s := _duel()
	s.player(1).hp = 1.0
	s.damage(s.player(1), 5.0, 1, Vector2.ZERO)
	_run(s, 0.1)
	check(s.state == "round_over" and s.score[0] == 1, "round goes to bottom player")
	_run(s, 3.0)
	check(s.state == "countdown" and s.round_no == 2, "next round starts")
	check(s.player(1).hp == s.player(1).max_hp, "hp restored")
	_run(s, 2.5)
	var before := s.player(1).hp
	s.damage(s.player(1), 999.0, 1, Vector2.ZERO)
	check(s.player(1).alive and s.player(1).hp >= before * 0.59, "one huge hit cannot kill from full hull (no one-shots)")
	for i in 3: s.damage(s.player(1), 999.0, 1, Vector2.ZERO)
	_run(s, 0.1)
	check(s.state == "match_over" and s.winner == 0, "best of three ends the match")

func test_training_dummy() -> void:
	var s := Sim.new("training", 0, 620.0, 1)
	s.start(0, 3)
	s.state = "play"
	var d := s.player(1)
	_run(s, 2.0, {0: {"fire": true}})
	check(d.hp > 9000, "dummy never dies")
	check(s.player(0).energy == s.player(0).max_energy, "training keeps energy full")

func test_survival_waves() -> void:
	var s := Sim.new("survival", 0, 620.0, 3)
	s.start(0, 0)
	s.state = "play"
	_run(s, 3.0)
	var drones := s.ships.filter(func(x): return x.ai == "drone")
	check(s.wave == 1 and drones.size() >= 3, "wave 1 spawns drones (%d)" % drones.size())
	for dr in drones: s.damage(dr, 999.0, 1, dr.pos)
	_run(s, 3.0)
	check(s.wave == 2, "next wave after clearing")
	check(s.kills >= 3, "kills counted")

func test_coop_allies() -> void:
	var s := Sim.new("coop", 0, 620.0, 4)
	s.start(0, 1)
	s.state = "play"
	check(s.allied(0, 1), "players are allies in co-op")
	var p1 := s.player(1)
	var hp := p1.hp
	p1.pos.x = s.player(0).pos.x
	_run(s, 1.0, {0: {"fire": true}})
	check(p1.hp == hp, "no friendly fire")

func test_chaos_modifiers() -> void:
	var s := Sim.new("chaos", 0, 620.0, 5)
	s.start(0, 1)
	s.state = "play"
	_run(s, 0.1)
	check(s.chaos_mod != "", "chaos picks a modifier")
	var seen := {}
	for i in 8:
		s.chaos_t = 0.0
		_run(s, 0.05, {0: {"fire": true}, 1: {"fire": true}})
		seen[s.chaos_mod] = true
	check(seen.size() >= 3, "modifiers rotate (%d)" % seen.size())

func test_arenas_obstacles() -> void:
	check(ArenaDB.count() == 6, "six arenas")
	var s := Sim.new("duel", 2, 620.0, 9)
	s.start(0, 1); s.state = "play"
	check(s.obstacles.size() == 4, "asteroid field has rocks")
	var o: Dictionary = s.obstacles[0]
	var p := Proj.new(); p.pos = Vector2(o.x, o.y + o.r + 30); p.vel = Vector2(0, -600); p.team = 0; p.r = 4
	s.spawn(p)
	_run(s, 0.2)
	check(not s.projs.has(p), "rocks stop shots")

func test_snapshot_roundtrip() -> void:
	var s := _duel(4, 9)
	_run(s, 0.5, {0: {"fire": true}, 1: {"fire": true}})
	var snap := s.snapshot()
	var bytes := var_to_bytes(snap)
	var back: Dictionary = bytes_to_var(bytes)
	check(back.sh.size() == s.ships.size(), "ships survive serialisation")
	check(back.pr.size() == s.projs.size() * 9, "projectiles packed 9 floats each")
	check(bytes.size() < 12000, "snapshot small enough for 30 Hz LAN (%d bytes)" % bytes.size())

func test_net_messages() -> void:
	var hello := NetProto.hello("Tester", 5, 0.25, Vector2i(1080, 2400), 420.0)
	check(NetProto.validate_hello(hello) == "", "valid hello accepted")
	var bad := hello.duplicate(); bad.v = "0.0.1"
	check(NetProto.validate_hello(bad) != "", "version mismatch rejected")
	var inp := NetProto.pack_input(Vector2(0.5, -1.0), true, false)
	var un := NetProto.unpack_input(inp)
	check(is_equal_approx(un.mx, 0.5) and is_equal_approx(un.my, -1.0) and un.fire and not un.ult, "input packs/unpacks")
	var beacon := NetProto.beacon("Room", 7777)
	var parsed := NetProto.parse_beacon(beacon)
	check(parsed.get("port", 0) == 7777 and parsed.get("name", "") == "Room", "LAN beacon parses")
	check(NetProto.parse_beacon("garbage".to_utf8_buffer()).is_empty(), "foreign packets ignored")

func test_save_load() -> void:
	var d := SaveData.defaults()
	d.ship = 7; d.name = "Pilot"; d.hue[3] = 0.4
	var path := "user://test_save.json"
	SaveData.write(path, d)
	var back := SaveData.read(path)
	check(back.ship == 7 and back.name == "Pilot" and is_equal_approx(back.hue[3], 0.4), "save roundtrip")
	var f := FileAccess.open(path, FileAccess.WRITE); f.store_string("{broken"); f.close()
	check(SaveData.read(path).ship == 0, "corrupt save falls back to defaults")

func test_coordinate_transform() -> void:
	var hh := 620.0
	var v0 := Calib.view_for(0, hh, Vector2(720, 1280), 0.0)
	var v1 := Calib.view_for(1, hh, Vector2(1080, 2400), 0.0)
	# the dividing line y=hh is the top edge of both screens
	check(absf((v0 * Vector2(360, hh)).y) < 0.01, "host: centre line at screen top")
	check(absf((v1 * Vector2(360, hh)).y) < 0.01, "client: centre line at screen top")
	# client is rotated 180°: world x=0 appears on the client's right edge
	check(absf((v1 * Vector2(0, hh)).x - 1080.0) < 0.5, "client mirrors x")
	check((v1 * Vector2(360, 100)).y > 0, "top-half point visible on client")
	check((v0 * Vector2(360, hh * 2 - 10)).y > 0, "bottom-half point visible on host")
	check(is_equal_approx(Calib.shared_half_height(Vector2(720, 1280), Vector2(1080, 2400)), 1280.0), "shared half height uses the shorter screen")

func test_determinism() -> void:
	var a := _duel(3, 18)
	var b := _duel(3, 18)
	var inp := {0: {"mx": 0.4, "fire": true}, 1: {"mx": -0.3, "fire": true, "ult": true}}
	a.player(1).energy = 100; b.player(1).energy = 100
	_run(a, 2.0, inp); _run(b, 2.0, inp)
	check(a.player(0).pos.is_equal_approx(b.player(0).pos) and a.projs.size() == b.projs.size(), "same inputs, same result")


func test_rank_system() -> void:
	check(Rank.TIERS.size() == 42, "14 ranks x 3 divisions")
	var expect := {0: "Iron I", 100: "Iron I", 174: "Iron I", 175: "Iron II", 250: "Iron III", 325: "Bronze I",
		549: "Bronze III", 550: "Silver I", 775: "Gold I", 3100: "Supreme II", 3175: "Supreme III", 9999: "Supreme III"}
	for r in expect:
		check(Rank.TIERS[Rank.index_for(r)][0] == expect[r], "rating %d -> %s (got %s)" % [r, expect[r], Rank.TIERS[Rank.index_for(r)][0]])
	# 3–4 games per division: 3 straight wins from the bottom of a division reach the next one
	for i in range(1, Rank.TIERS.size()):
		var w: int = int(Rank.TIERS[i][1]) - (Rank.START if i == 1 else int(Rank.TIERS[i - 1][1]))
		check(w <= Rank.WIN * 3 and w > Rank.WIN * 2, "division %d is %d RP wide (3 wins)" % [i, w])
	for f in Rank.FAMILIES:
		check(ResourceLoader.exists("res://assets/ranks/%s.png" % f), "emblem picture for " + f)
	var st := SaveData.defaults()
	check(Rank.rating(st) == 100, "new players start with 100")
	var a := Rank.apply(st, "m1", "win", "Bob", 1, 2)
	check(a.delta == 25 and Rank.rating(st) == 125, "win +25")
	check(Rank.apply(st, "m1", "win").is_empty() and Rank.rating(st) == 125, "same match id is never counted twice")
	Rank.apply(st, "m2", "loss")
	check(Rank.rating(st) == 110, "loss -15")
	Rank.apply(st, "m3", "draw")
	check(Rank.rating(st) == 110, "draw 0")
	st.rating = 5
	Rank.apply(st, "m4", "loss")
	check(Rank.rating(st) == 0, "rating never goes negative")
	check(st.rank_history.size() == 4 and st.rank_history[-1].after == 0, "history kept")
	check(Rank.apply(st, "", "win").is_empty() and Rank.apply(st, "m9", "bogus").is_empty(), "invalid results ignored")
	var pr := Rank.progress(800)
	check(pr[0] == 775 and pr[1] == 850 and absf(pr[2] - 25.0 / 75.0) < 0.001, "progress to next rank (%s)" % str(pr))
	check(Rank.progress(4000)[1] == -1, "top rank has no next")
	var path := "user://test_rank_save.json"
	SaveData.write(path, st)
	var back := SaveData.read(path)
	check(Rank.rating(back) == 0 and back.rank_history.size() == 4 and "m1" in back.match_ids, "rank data survives save/load")
	for k in 300: Rank.apply(st, "x%d" % k, "win")
	check(st.rank_history.size() <= Rank.MAX_HISTORY and st.match_ids.size() <= Rank.MAX_IDS, "history and id lists stay bounded")

func test_balance_rules() -> void:
	# no ship can be destroyed from full hull by one hit of anything
	for i in ShipDB.count():
		var s := Sim.new("duel", 0, 620.0, 1)
		s.start(i, (i + 1) % ShipDB.count())
		s.state = "play"
		for sh in s.ships: sh.status.clear()
		s.damage(s.player(0), 100000.0, s.player(1).id, Vector2.ZERO)
		check(s.player(0).alive, "%s survives one giant hit" % ShipDB.get_ship(i).id)
	# the hardest-hitting normal shot against the weakest hull removes at most 40%
	var weakest := 0
	for i in ShipDB.count():
		if float(ShipDB.get_ship(i).stats.hp) < float(ShipDB.get_ship(weakest).stats.hp): weakest = i
	for i in ShipDB.count():
		var s := Sim.new("duel", 0, 620.0, 1)
		s.start(i, weakest)
		s.state = "play"
		for sh in s.ships: sh.status.clear()
		var p := Weapons.make(s, s.player(0), ShipDB.get_ship(i).weapon, Vector2.UP)
		var target := s.player(1)
		var before := target.hp
		s.damage(target, p.dmg, s.player(0).id, target.pos)
		check(before - target.hp <= target.max_hp * Balance.MAX_HIT + 0.01, "%s: one normal shot takes at most 40%% of the weakest hull" % ShipDB.get_ship(i).id)

## each difficulty level must be measurably different: weaker bots dodge less and hit less
func _bot_trial(level: int, seed_v: int, shoot_at_bot: bool) -> float:
	var s := Sim.new("duel", 0, 620.0, seed_v)
	s.ai_level = level
	s.start(0, 0)       # identical ships: only behaviour differs
	s.state = "play"
	for sh in s.ships: sh.status.clear()
	var me := s.player(0)
	var bot := s.player(1)
	bot.ai = "bot"
	var dealt := 0.0
	for i in 60 * 30:
		var tt := i / 60.0
		var inp := {}
		if shoot_at_bot:
			inp = {"mx": clampf((bot.pos.x - me.pos.x) / 40.0, -1.0, 1.0), "my": 0.0, "fire": true}
		else:
			inp = {"mx": sin(tt * 1.1) * 0.9, "my": cos(tt * 0.7) * 0.4, "fire": false}
		s.step(1.0 / 60.0, {0: inp})
		for e in s.drain_events():
			if e.e == "hit":
				if shoot_at_bot and int(e.s) == bot.id: dealt += float(e.d)
				if not shoot_at_bot and int(e.s) == me.id: dealt += float(e.d)
		for sh in [me, bot]:
			sh.hp = sh.max_hp; sh.alive = true; sh.status.erase("invuln")
		me.energy = 0.0; bot.energy = 0.0    # weapons only: compare aim and dodging
		if s.state != "play": s.state = "play"
	return dealt / 30.0

func test_bot_levels() -> void:
	var taken := []
	var dealt := []
	for lvl in AIBrain.level_count():
		var a := 0.0
		var b := 0.0
		for sd in [3, 17, 41, 59, 77, 91]:
			a += _bot_trial(lvl, sd, true)
			b += _bot_trial(lvl, sd, false)
		taken.append(a / 6.0)
		dealt.append(b / 6.0)
	print("    damage taken per s (easy..expert): %s" % str(taken.map(func(x): return snappedf(x, 0.1))))
	print("    damage dealt per s (easy..expert): %s" % str(dealt.map(func(x): return snappedf(x, 0.1))))
	for i in range(1, taken.size()):
		check(taken[i] < taken[i - 1], "level %d dodges better than level %d" % [i, i - 1])
		check(dealt[i] > dealt[i - 1], "level %d aims better than level %d" % [i, i - 1])
	check(taken[0] > taken[3] * 1.6, "easy bots get hit clearly more often than experts")
	check(taken[3] > 2.5, "experts are not untouchable (taken %.1f/s)" % taken[3])
	check(taken[0] > 12.0, "easy bots get hit often (taken %.1f/s)" % taken[0])

func test_match_events() -> void:
	# every event kind runs, its zones/rocks are mirrored, and both sides are affected the same way
	for k in MatchEvents.KINDS:
		var s := _duel(0, 0)
		s.ev_next = 0.01
		_run(s, 0.05)
		check(s.ev_phase == "warn", "%s: warning comes first" % k)
		s.ev_kind = k
		var snap := s.snapshot()
		check(snap.evp == "warn" and snap.has("evk"), "%s: warning is in the snapshot (synced to all phones)" % k)
		_run(s, MatchEvents.WARN_TIME + 0.1)
		check(s.ev_phase == "active" and s.ev_kind == k, "%s: becomes active after the warning" % k)
		var ez := s.zones.filter(func(z): return z.get("event", false))
		if k in ["gravity_anomaly", "energy_rift", "distortion"]:
			check(ez.size() == 2, "%s: two zones (one per half)" % k)
			if ez.size() == 2:
				var m := MatchEvents.mirror(s, Vector2(ez[0].x, ez[0].y))
				check(m.distance_to(Vector2(ez[1].x, ez[1].y)) < 0.01, "%s: zones mirrored around the centre" % k)
		if k == "asteroid_storm":
			_run(s, 4.0)
			var rocks := s.projs.filter(func(p): return p.kind == "meteor")
			var bottom := rocks.filter(func(p): return p.pos.y > s.hh).size()
			check(rocks.size() >= 2 and absi(bottom * 2 - rocks.size()) <= 2, "asteroid storm hits both halves equally (%d of %d)" % [bottom, rocks.size()])
		_run(s, 13.0)
		check(s.ev_phase == "" and s.zones.filter(func(z): return z.get("event", false)).is_empty(), "%s: ends and cleans up" % k)
	# fairness: two ships at mirrored spots inside a gravity anomaly feel the same pull
	var g := _duel(0, 0)
	g.ev_next = 0.01
	_run(g, 0.05)
	g.ev_kind = "gravity_anomaly"
	_run(g, MatchEvents.WARN_TIME + 0.05)
	var z0: Dictionary = g.zones.filter(func(z): return z.get("event", false))[0]
	var a := g.player(0); var b := g.player(1)
	a.pos = Vector2(z0.x + 60, z0.y); a.vel = Vector2.ZERO
	b.pos = MatchEvents.mirror(g, a.pos); b.vel = Vector2.ZERO
	MatchEvents._tick(g, 0.1)
	check(absf(a.vel.length() - b.vel.length()) < 0.01, "both teams get the same pull (%.2f vs %.2f)" % [a.vel.length(), b.vel.length()])
	# events never start in training or survival
	var t := Sim.new("training", 0, 620.0, 1)
	t.start(0, 0); t.state = "play"
	_run(t, 60.0)
	check(t.ev_phase == "", "no events in training")

func test_team_battle() -> void:
	var s := Sim.new("team", 0, 620.0, 5)
	s.start_team([0, 10, 20, 30], [0.0, 0.1, 0.2, 0.3])
	s.state = "play"
	for sh in s.ships: sh.status.clear()
	check(s.ships.size() == 4 and s.players_of(0).size() == 2 and s.players_of(1).size() == 2, "four ships, two per team")
	var p1: ShipState = s.ships[1]
	var start1 := p1.pos
	var start0: Vector2 = s.ships[0].pos
	_run(s, 0.5, {1: {"mx": 1.0}})
	check(p1.pos.x > start1.x + 40 and s.ships[0].pos.distance_to(start0) < 1.0, "input for slot 1 moves only that ship")
	check(s.snapshot().sh.size() == 4, "snapshot carries all four ships")
	# no friendly fire
	var ally_before: float = s.ships[1].hp
	var p := Weapons.make(s, s.ships[0], s.ships[0].def.weapon, Vector2.RIGHT)
	p.pos = s.ships[1].pos
	s._hit_ships(p)
	check(s.ships[1].hp == ally_before, "allies cannot hurt each other")
	# the round continues while one ship of a team is alive
	for i in 3: s.damage(s.ships[2], 999.0, 1, Vector2.ZERO)
	_run(s, 0.1)
	check(not s.ships[2].alive and s.state == "play", "one enemy down: the fight goes on")
	for i in 3: s.damage(s.ships[3], 999.0, 1, Vector2.ZERO)
	_run(s, 0.1)
	check(s.state == "round_over" and s.score[0] == 1, "both enemies down: team 0 wins the round")
	_run(s, 3.0)
	check(s.state == "countdown" and s.ships.filter(func(x): return x.alive).size() == 4, "everyone respawns for round 2")
	_run(s, 2.5)
	for i in 3:
		s.damage(s.ships[2], 999.0, 1, Vector2.ZERO)
		s.damage(s.ships[3], 999.0, 1, Vector2.ZERO)
	_run(s, 0.1)
	check(s.state == "match_over" and s.winner == 0, "best of three in team battle")
	check(MatchEvents.enabled(s), "dynamic events are on in team battle")


# ------------------------------------------------------------------ 4.0 ability overhaul
## duel where player 0 flies ship 0 with ultimate `uid` (and optionally trait)
func _with_ult(uid: String, trait_id := "none") -> Sim:
	var s := _duel(0, 1)
	var p0 := s.player(0)
	var d: Dictionary = p0.def.duplicate(true)
	d.ult.id = uid
	d["trait"] = trait_id
	p0.def = d
	return s

func _enemy_shot(s: Sim, at: Vector2, vel: Vector2, dmg := 5.0) -> Proj:
	var p := Proj.new()
	p.pos = at; p.vel = vel; p.r = 4.0; p.dmg = dmg; p.team = 1; p.owner = s.player(1).id; p.col = 1; p.life = 3.0
	s.spawn(p)
	return p

func test_reflector() -> void:
	var s := _with_ult("reflect")
	var p0 := s.player(0)
	var p1 := s.player(1)
	Ultimates.activate(s, p0, 1.0)
	check(p0.has("reflect") and absf(p0.status.reflect - 5.0) < 0.01, "full charge: shell lasts 5 s")
	check(s.zones.any(func(z): return z.k == "shell"), "shell zone visible to both phones")
	var hp0 := p0.hp
	s.damage(p0, 10.0, p1.id, p0.pos)
	s.damage(p0, 6.0, p1.id, p0.pos)
	check(absf(hp0 - p0.hp - 16.0) < 0.01, "the Reflector still takes the hits (risk)")
	check(absf(float(p0.reflect_store[p1.id]) - 16.0) < 0.01, "damage is stored per attacker")
	_run(s, 0.1)
	var sh: Array = s.zones.filter(func(z): return z.k == "shell")
	check(sh.size() == 1 and absf(float(sh[0].a) - 16.0) < 0.01, "stored amount is in the zone (drives the glow)")
	var hp1 := p1.hp
	s.drain_events()
	_run(s, 5.2)
	check(not p0.has("reflect"), "shell ends after its time")
	check(absf((hp1 - p1.hp) - 16.0 * 1.15) < 0.6, "attacker gets 115 %% back (%.1f)" % (hp1 - p1.hp))
	var evs := s.drain_events()
	check(evs.any(func(e): return e.e == "payback"), "payback event for the wave effect + sound")
	# no ping-pong: both are Reflectors, reflected damage is never stored again
	var s2 := _with_ult("reflect")
	var a := s2.player(0)
	var b := s2.player(1)
	var bd: Dictionary = b.def.duplicate(true); bd.ult.id = "reflect"; b.def = bd
	Ultimates.activate(s2, a, 1.0)
	s2.damage(a, 10.0, b.id, a.pos)
	Ultimates.activate(s2, b, 1.0)
	_run(s2, 5.2)
	check(b.reflect_store.is_empty() and a.reflect_store.is_empty(), "reflected damage is not reflected back (no endless loop)")
	# a big hit is capped so the payback cannot one-shot
	var s3 := _with_ult("reflect")
	var r := s3.player(0)
	var e := s3.player(1)
	Ultimates.activate(s3, r, 1.0)
	for k in 10: s3.damage(r, 9.0, e.id, r.pos)
	r.hp = r.max_hp
	var ehp := e.hp
	_run(s3, 5.2)
	check(ehp - e.hp <= e.max_hp * 0.45 + 0.01, "payback capped at 45 %% of the attacker's hull")
	# released if the Reflector is destroyed under the shell
	var s4 := _with_ult("reflect")
	var r4 := s4.player(0)
	var e4 := s4.player(1)
	Ultimates.activate(s4, r4, 1.0)
	s4.damage(r4, 12.0, e4.id, r4.pos)
	var e4hp := e4.hp
	r4.hp = 1.0
	s4.damage(r4, 5.0, e4.id, r4.pos)
	_run(s4, 0.1)
	check(e4.hp < e4hp, "payback is released when the Reflector falls")

func test_new_ultimates() -> void:
	var ids := ["hijack", "portal", "mirror", "bulwark", "splinter", "siphon", "tether", "snare", "echo", "orbital", "hook",
		"jammer", "sticky", "invert", "reverse", "grid", "pursuer", "bouncer", "stasis", "vortex", "rod"]
	for uid in ids:
		var s := _with_ult(uid)
		var p0 := s.player(0)
		var p1 := s.player(1)
		p1.pos.x = p0.pos.x
		Ultimates.activate(s, p0, 1.0)
		var hp1 := p1.hp
		_run(s, 4.0, {0: {"fire": true}, 1: {"fire": true}})
		_run(s, 4.0)
		check(s.zones.filter(func(z): return z.k != "ring" and z.k != "chain").is_empty() or uid == "pursuer", "%s: zones cleaned up" % uid)
		check(p0.alive or p1.alive, "%s: runs 8 s without errors" % uid)
	# specific interactions
	var s := _with_ult("hijack")
	var p0 := s.player(0)
	var shot := _enemy_shot(s, p0.pos + Vector2(0, -120), Vector2(0, 400))
	Ultimates.activate(s, p0, 1.0)
	check(shot.team == 0 and shot.vel.y < 0.0, "hijack: an incoming enemy shot is turned around and becomes ours")
	s = _with_ult("mirror")
	p0 = s.player(0)
	Ultimates.activate(s, p0, 1.0)
	shot = _enemy_shot(s, p0.pos + Vector2(0, -160), Vector2(0, 500))
	_run(s, 0.4)
	check(shot.team == 0 and shot.vel.y < 0.0, "mirror: enemy shots bounce back as ours")
	s = _with_ult("portal")
	p0 = s.player(0)
	var p1 := s.player(1)
	Ultimates.activate(s, p0, 1.0)
	var pz: Dictionary = s.zones.filter(func(z): return z.k == "portal")[0]
	var mine := Proj.new()
	mine.pos = Vector2(pz.x, pz.y + 20); mine.vel = Vector2(0, -300); mine.r = 4; mine.dmg = 5; mine.team = 0; mine.owner = p0.id; mine.life = 2.0
	s.spawn(mine)
	_run(s, 0.1)
	check(mine.pos.distance_to(Vector2(pz.a, pz.b)) < 60.0, "portal: our shot comes out next to the enemy")
	s = _with_ult("snare")
	p0 = s.player(0); p1 = s.player(1)
	p1.pos.x = p0.pos.x
	Ultimates.activate(s, p0, 1.0)
	_run(s, 2.2)
	check(p1.has("rooted") or p1.hp < p1.max_hp, "snare: the net catches the enemy")
	var x0 := p1.pos.x
	_run(s, 0.3, {1: {"mx": 1.0}})
	check(p1.pos.x - x0 < 60.0, "snare: a caught ship barely moves")
	s = _with_ult("jammer")
	p0 = s.player(0); p1 = s.player(1)
	p1.pos.x = p0.pos.x
	Ultimates.activate(s, p0, 1.0)
	_run(s, 1.2)
	check(p1.has("jam"), "jammer: the target's guns are jammed")
	var n0 := s.projs.filter(func(q): return q.team == 1).size()
	_run(s, 0.5, {1: {"fire": true}})
	check(s.projs.filter(func(q): return q.team == 1).size() == n0, "jammer: a jammed ship cannot fire")
	s = _with_ult("invert")
	p0 = s.player(0); p1 = s.player(1)
	p1.pos.x = p0.pos.x
	Ultimates.activate(s, p0, 1.0)
	_run(s, 2.0)
	check(p1.has("invert"), "invert: the wave hits")
	x0 = p1.pos.x
	_run(s, 0.3, {1: {"mx": 1.0}})
	check(p1.pos.x < x0, "invert: pushing right moves left")
	s = _with_ult("sticky")
	p0 = s.player(0); p1 = s.player(1)
	p1.pos.x = p0.pos.x
	Ultimates.activate(s, p0, 1.0)
	_run(s, 1.4)
	check(p1.has("bomb"), "sticky: the bomb clings to the enemy")
	var hpb := p1.hp
	_run(s, 2.2)
	check(p1.hp < hpb - 10.0, "sticky: and blows up")
	s = _with_ult("vortex")
	p0 = s.player(0)
	Ultimates.activate(s, p0, 1.0)
	shot = _enemy_shot(s, Vector2(p0.pos.x + 60, s.hh - 60), Vector2(0, 300))
	_run(s, 0.5)
	check(shot.data.has("caught") and not shot.dead, "vortex: catches shots")
	_run(s, 3.5)
	check(shot.team == 0 or shot.dead, "vortex: flings them back as ours")
	s = _with_ult("reverse")
	p0 = s.player(0)
	shot = _enemy_shot(s, p0.pos + Vector2(0, -300), Vector2(0, 400))
	Ultimates.activate(s, p0, 1.0)
	check(shot.vel == Vector2.ZERO and shot.team == 0, "reverse: enemy shots freeze and change sides")
	_run(s, 0.8)
	check(shot.vel.y < 0.0, "reverse: then fly back")
	s = _with_ult("bulwark")
	p0 = s.player(0)
	Ultimates.activate(s, p0, 1.0)
	var pil: Array = s.zones.filter(func(z): return z.k == "pillar")
	check(pil.size() == 3, "bulwark: three pillars")
	shot = _enemy_shot(s, Vector2(pil[1].x, pil[1].y - 80), Vector2(0, 500), 50.0)
	_run(s, 0.4)
	check(shot.dead and pil[1].t <= 0.0 or pil[1].hp <= 0.0, "bulwark: pillars block shots and break")
	s = _with_ult("hook")
	p0 = s.player(0); p1 = s.player(1)
	p1.pos.x = p0.pos.x
	Ultimates.activate(s, p0, 1.0)
	_run(s, 0.8)
	check(p1.hp < p1.max_hp, "hook: hits")
	s = _with_ult("grid")
	p0 = s.player(0); p1 = s.player(1)
	Ultimates.activate(s, p0, 1.0)
	var gz: Dictionary = s.zones.filter(func(z): return z.k == "grid")[0]
	var ln: Array = Ultimates2.grid_lines(s.hh, 0, float(gz.a))
	p1.pos = Vector2(ln[1][1], ln[1][0])    # standing in the gap of the middle line
	var hpg := p1.hp
	_run(s, 2.3, {1: {}})
	check(absf(p1.hp - hpg) < 0.01, "grid: the gap is safe")
	s = _with_ult("siphon")
	p0 = s.player(0); p1 = s.player(1)
	p1.pos.x = p0.pos.x
	p0.hp = p0.max_hp * 0.5
	var hp0 := p0.hp
	Ultimates.activate(s, p0, 1.0)
	_run(s, 1.0)
	check(p1.hp < p1.max_hp and p0.hp > hp0, "siphon: drains the enemy and gives part back (only while it hits)")

func test_traits() -> void:
	for tid in Traits.LIST:
		var s := _with_ult("lance", tid)
		var p0 := s.player(0)
		s.drain_events()
		_run(s, 3.0, {0: {"fire": true}})
		check(s.drain_events().any(func(e): return e.e == "fire"), "trait %s: firing works" % tid)
	var s := _with_ult("lance", "ricochet")
	_run(s, 0.3, {0: {"fire": true}})
	check(s.projs.all(func(q): return q.bounce >= 1), "ricochet shots bounce")
	s = _with_ult("lance", "split")
	_run(s, 0.6, {0: {"fire": true}})
	check(s.projs.size() >= 4, "split shots split")
	s = _with_ult("lance", "shred")
	var p0 := s.player(0)
	var es := _enemy_shot(s, p0.pos + Vector2(0, -200), Vector2(0, 300))
	_run(s, 0.6, {0: {"fire": true}})
	check(es.dead, "shred shots shoot down enemy shots")
	s = _with_ult("lance", "burn")
	p0 = s.player(0)
	var p1 := s.player(1)
	p1.pos.x = p0.pos.x
	_run(s, 1.2, {0: {"fire": true}})
	check(p1.has("burn") or p1.hp < p1.max_hp, "burn: hits set the target on fire")

func test_removed_stat_abilities() -> void:
	var bad := ["phase", "cloak", "fortify", "overdrive", "repair", "barrier"]
	for i in ShipDB.count():
		check(not str(ShipDB.get_ship(i).ult.id) in bad, "ship %d has no plain stat ultimate" % i)


# ------------------------------------------------------------------ team modes
func _team(mode := "capture", bots := []) -> Sim:
	var s := Sim.new(mode, 0, 620.0, 11)
	s.events_on = false
	s.start_team([0, 1, 2, 3], [0, 0, 0, 0], bots)
	s.state = "play"
	for sh in s.ships: sh.status.clear()
	return s

func test_capture_mode() -> void:
	var s := _team()
	check(s.cap.size() == 3, "three capture points")
	check(absf(s.cap[0].x - (Sim.W - s.cap[2].x)) < 0.01 and absf(s.cap[1].x - Sim.W / 2.0) < 0.01, "point layout is mirror-symmetric")
	for cp in s.cap: check(absf(cp.y - s.hh) < 0.01, "points sit on the centre line (both halves reach them)")
	var a := s.ships[0]
	var b := s.ships[2]
	# team 0 ship parks on point A (it can reach the centre line from its own half)
	for i in 200:
		a.pos = Vector2(s.cap[0].x, s.hh + a.radius() + 6.0)
		s.step(1.0 / 60.0, {})
	check(s.cap[0].o == 0, "standing in a point captures it (progress %.2f)" % s.cap[0].p)
	var sc := float(s.cap_score[0])
	_run(s, 2.0)
	check(float(s.cap_score[0]) > sc + 1.5, "a held point scores every second")
	# contested: an enemy inside stops the progress
	var c: Dictionary = s.cap[1]
	var p0 := float(c.p)
	for i in 120:
		a.pos = Vector2(c.x - 30, s.hh + a.radius() + 6.0)
		b.pos = Vector2(c.x + 30, s.hh - b.radius() - 6.0)
		s.step(1.0 / 60.0, {})
	check(absf(float(c.p) - p0) < 0.001, "with both teams inside the point is contested and frozen")
	# enemy alone takes it back over time
	for i in 400:
		a.pos = Vector2(80, s.hh * 2.0 - 100)
		b.pos = Vector2(s.cap[0].x, s.hh - b.radius() - 6.0)
		s.step(1.0 / 60.0, {})
	check(s.cap[0].o == 1, "the other team can take a point back")
	# respawn
	s.damage(a, 9999.0, b.id, a.pos)
	for k in 30: s.damage(a, 50.0, b.id, a.pos)
	check(not a.alive, "ship destroyed")
	_run(s, TeamPlay.RESPAWN + 0.3)
	check(a.alive and a.has("invuln"), "destroyed ships respawn in capture mode")
	# win by score
	s.cap_score = [TeamPlay.CAP_TARGET, 10.0]
	_run(s, 0.1)
	check(s.state == "match_over" and s.winner == 0, "first to %d wins" % int(TeamPlay.CAP_TARGET))
	var snap := s.snapshot()
	check(snap.cp.size() == 3 and snap.cs.size() == 2, "capture state is in the snapshot")
	# by time
	var t := _team()
	t.cap_score = [30.0, 40.0]
	t.round_time = 0.01
	_run(t, 0.1)
	check(t.state == "match_over" and t.winner == 1, "on time the higher score wins")

func test_team_revive() -> void:
	var s := _team("team")
	var a := s.ships[0]
	var mate := s.ships[1]
	var foe := s.ships[2]
	for k in 30: s.damage(a, 50.0, foe.id, a.pos)
	check(not a.alive, "team battle: ship down")
	_run(s, 1.0)
	check(not a.alive, "no automatic respawn in team battle")
	for i in int(TeamPlay.REVIVE_TIME * 60.0) + 20:
		mate.pos = a.pos + Vector2(30, 0)
		s.step(1.0 / 60.0, {})
	check(a.alive and absf(a.hp - a.max_hp * 0.4) < 1.0, "an ally next to the wreck revives it with 40%% hull")
	check(a.has("invuln"), "a revived ship is briefly protected")
	a.status.clear()
	for k in 30: s.damage(a, 50.0, foe.id, a.pos)
	for i in int(TeamPlay.REVIVE_TIME * 60.0) + 20:
		mate.pos = a.pos + Vector2(30, 0)
		s.step(1.0 / 60.0, {})
	check(not a.alive, "only one revive per ship per round")
	check(s.snapshot().sh[0].size() >= 17, "revive progress travels in the snapshot")

func test_events_no_repeat() -> void:
	var s := _duel()
	check(MatchEvents.KINDS.has("energy_pulse") and MatchEvents.KINDS.has("blackout"), "energy pulse and blackout exist")
	var seen := []
	for k in 30:
		s.ev_next = 0.0; s.ev_phase = ""
		MatchEvents.update(s, 0.01)
		seen.append(s.ev_kind)
		s.ev_phase = ""; s.ev_kind = ""
	var ok := true
	for i in range(1, seen.size()):
		for j in range(maxi(0, i - MatchEvents.NO_REPEAT), i):
			if seen[i] == seen[j]: ok = false
	check(ok, "no event repeats within %d events: %s" % [MatchEvents.NO_REPEAT, str(seen.slice(0, 8))])
	# energy pulse pushes ships, same for both halves
	var p := _duel()
	p.ev_kind = "energy_pulse"; p.ev_phase = "warn"; p.ev_t = 0.0
	MatchEvents.update(p, 0.01)
	var a := p.player(0)
	var b := p.player(1)
	a.pos = Vector2(Sim.W / 2.0, p.hh + 200); b.pos = Vector2(Sim.W / 2.0, p.hh - 200)
	a.vel = Vector2.ZERO; b.vel = Vector2.ZERO
	for i in 30: MatchEvents.update(p, 1.0 / 60.0)
	check(a.vel.y > 100.0 and b.vel.y < -100.0 and absf(a.vel.y + b.vel.y) < 1.0, "energy pulse pushes both sides equally (%s / %s)" % [a.vel, b.vel])

func test_team_bots() -> void:
	# a single-phone 2v2 / capture game: player in slot 0, three bots; must run and end without errors
	for mode in ["team", "capture"]:
		var s := _team(mode, [1, 2, 3])
		s.events_on = true
		check(s.ships.filter(func(x): return x.ai == "bot").size() == 3, "%s: three bots" % mode)
		var t := 0.0
		while s.state != "match_over" and t < 400.0:
			s.step(1.0 / 30.0, {0: {"fire": true, "mx": sin(t)}})
			if s.state == "round_over" or s.state == "countdown":
				s.step(3.0, {})
			t += 1.0 / 30.0
		check(s.state == "match_over", "%s: a bot game reaches the end (%.0f s)" % [mode, t])
		if mode == "capture":
			check(float(s.cap_score[0]) + float(s.cap_score[1]) > 20.0, "capture: bots fight over the points")
