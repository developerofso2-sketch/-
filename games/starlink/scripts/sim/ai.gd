class_name AIBrain
## Computer-controlled pilots: "bot" (duel opponent), "dummy" (training target), "drone" (survival / co-op enemies).

static func input(sim: Sim, s: ShipState, dt: float) -> Dictionary:
	match s.ai:
		"dummy":
			return {"mx": sin(sim.time * 0.7) * 0.6, "my": 0.0}
		"drone":
			return _drone(sim, s, dt)
		_:
			return _bot(sim, s, dt)

static func _bot(sim: Sim, s: ShipState, dt: float) -> Dictionary:
	var enemy: ShipState = null
	if sim.mode in ["coop", "survival"]:
		enemy = sim._nearest_enemy(s.team, s.pos)
	elif s.team < 2:
		enemy = sim.player(1 - s.team)
	var lvl := sim.ai_level
	var mx := 0.0
	var my := 0.0
	var home_y := sim.hh * 0.32 if s.team == 1 else sim.hh * 1.68
	if enemy != null:
		var aim_x := enemy.pos.x + sin(sim.time * 0.9 + s.id) * 50.0
		mx = clampf((aim_x - s.pos.x) / 90.0, -1.0, 1.0)
	my = clampf((home_y + sin(sim.time * 0.6) * 60.0 - s.pos.y) / 80.0, -1.0, 1.0)
	# dodge the most threatening incoming shot
	var threat: Proj = null
	var best := 1e9
	for p in sim.projs:
		if sim.allied(p.team, s.team): continue
		var to := s.pos - p.pos
		if to.dot(p.vel) <= 0.0: continue
		var tti := to.length() / maxf(60.0, p.vel.length())
		if tti > [0.3, 0.55, 0.8][lvl]: continue
		var miss := absf(to.normalized().cross(p.vel.normalized())) * to.length()
		if miss < s.radius() + p.r + 18.0 and tti < best:
			best = tti; threat = p
	if threat != null:
		var side := signf((s.pos - threat.pos).cross(threat.vel)) * -1.0
		if side == 0.0: side = 1.0
		mx = clampf(side * 1.2, -1.0, 1.0)
	var fire = enemy != null and absf(enemy.pos.x - s.pos.x) < [90.0, 140.0, 190.0][lvl]
	if lvl == 0 and fmod(sim.time + s.id, 3.0) < 0.9: fire = false
	var ult := false
	if s.charging:
		ult = s.charge < 1.0
	elif sim.ult_ready(s) and enemy != null and absf(enemy.pos.x - s.pos.x) < 120.0:
		ult = true
	return {"mx": mx, "my": my, "fire": fire, "ult": ult}

static func _drone(sim: Sim, s: ShipState, dt: float) -> Dictionary:
	s.ai_t -= dt
	if s.ai_t <= 0.0 or s.pos.distance_to(s.ai_target) < 20.0:
		s.ai_t = sim.rng.randf_range(1.5, 3.5)
		if sim.mode == "coop":
			s.ai_target = Vector2(sim.rng.randf_range(60, Sim.W - 60), sim.hh + sim.rng.randf_range(-170, 170))
		else:
			s.ai_target = Vector2(sim.rng.randf_range(60, Sim.W - 60), sim.rng.randf_range(60, sim.hh * 0.9))
	var d := (s.ai_target - s.pos)
	var m := d / maxf(1.0, d.length())
	return {"mx": m.x, "my": m.y, "fire": true}
