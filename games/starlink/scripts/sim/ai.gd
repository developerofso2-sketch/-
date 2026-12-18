class_name AIBrain
## Computer-controlled pilots: "bot" (duel opponent), "dummy" (training target), "drone" (survival / co-op enemies).
##
## Bots behave like people, not like perfect dodge machines. Difficulty is ONLY behaviour (same hull, same guns):
##   think     – reaction time: the bot re-decides only every `think` seconds and keeps its plan in between
##   notice    – chance to notice a dangerous shot at all; wrong – chance to dodge to the wrong side
##   horizon   – how far ahead (seconds) it looks for incoming shots
##   aim_err   – sideways aiming error in pixels; lead – how much it predicts the target's movement
##   duty      – share of time it keeps the trigger down (people fire in bursts)
##   early_ult – chance to release the ultimate too early
## All randomness uses the simulation RNG, so host and replays stay deterministic.

const LEVELS := [
	# think  notice wrong horizon aim_err lead duty early_ult  range
	{"think": 0.55, "notice": 0.30, "wrong": 0.30, "horizon": 0.35, "aim_err": 110.0, "lead": 0.0, "duty": 0.45, "early_ult": 0.6, "range": 170.0, "name": "EASY"},
	{"think": 0.35, "notice": 0.55, "wrong": 0.15, "horizon": 0.50, "aim_err": 65.0, "lead": 0.0, "duty": 0.65, "early_ult": 0.3, "range": 150.0, "name": "NORMAL"},
	{"think": 0.22, "notice": 0.75, "wrong": 0.08, "horizon": 0.65, "aim_err": 38.0, "lead": 0.6, "duty": 0.80, "early_ult": 0.1, "range": 130.0, "name": "HARD"},
	{"think": 0.14, "notice": 0.85, "wrong": 0.04, "horizon": 0.75, "aim_err": 24.0, "lead": 1.0, "duty": 0.88, "early_ult": 0.05, "range": 120.0, "name": "EXPERT"},
]

static func level_count() -> int:
	return LEVELS.size()

static func input(sim: Sim, s: ShipState, dt: float) -> Dictionary:
	match s.ai:
		"dummy":
			return {"mx": sin(sim.time * 0.7) * 0.6, "my": 0.0}
		"drone":
			return _drone(sim, s, dt)
		_:
			return _bot(sim, s, dt)

static func _enemy_of(sim: Sim, s: ShipState) -> ShipState:
	if sim.mode in ["coop", "survival"]:
		return sim._nearest_enemy(s.team, s.pos)
	if s.team < 2:
		return sim._nearest_enemy(s.team, s.pos)
	return null

static func _bot(sim: Sim, s: ShipState, dt: float) -> Dictionary:
	var L: Dictionary = LEVELS[clampi(sim.ai_level, 0, LEVELS.size() - 1)]
	var mem: Dictionary = s.ai_mem        # bot memory lives on the ship (not networked)
	if mem.is_empty():
		mem = {"t": 0.0, "mx": 0.0, "my": 0.0, "dodge": 0.0, "dodge_dir": 0.0, "fire_t": 0.0, "firing": false,
			"aim_off": 0.0, "lane_y": 0.0, "ult_target": 1.0}
	var enemy := _enemy_of(sim, s)
	var home_y := sim.hh * 0.32 if s.team == 1 else sim.hh * 1.68
	mem.t -= dt
	mem.dodge = maxf(0.0, mem.dodge - dt)
	# ---- think: only every L.think seconds (reaction time); keep the plan in between
	if mem.t <= 0.0:
		mem.t = L.think * sim.rng.randf_range(0.7, 1.3)
		var target_x := s.pos.x
		if enemy != null:
			var lead_t := absf(enemy.pos.y - s.pos.y) / maxf(300.0, float(s.def.weapon.speed))
			target_x = enemy.pos.x + enemy.vel.x * lead_t * L.lead
		mem.aim_off = lerpf(mem.aim_off, sim.rng.randfn(0.0, L.aim_err), 0.6)
		var want_x = target_x + mem.aim_off
		mem.mx = clampf((want_x - s.pos.x) / 90.0, -1.0, 1.0)
		# drift in depth: weaker bots keep one lane longer, stronger ones vary distance
		if sim.rng.randf() < 0.35:
			mem.lane_y = sim.rng.randf_range(-90.0, 90.0) if sim.ai_level >= 2 else sim.rng.randf_range(-40.0, 40.0)
		mem.my = clampf((home_y + mem.lane_y - s.pos.y) / 80.0, -1.0, 1.0)
		# notice a dangerous shot? (not every time, and sometimes the wrong way)
		var threat := _threat(sim, s, L.horizon)
		if threat != null and mem.dodge <= 0.0 and sim.rng.randf() < L.notice:
			var side := -signf((s.pos - threat.pos).cross(threat.vel))
			if side == 0.0: side = 1.0 if sim.rng.randf() < 0.5 else -1.0
			if sim.rng.randf() < L.wrong: side = -side
			mem.dodge = sim.rng.randf_range(0.25, 0.45)
			mem.dodge_dir = side
		# fire in bursts like a person tapping
		mem.firing = sim.rng.randf() < L.duty
	var mx: float = mem.mx
	if mem.dodge > 0.0: mx = clampf(mem.dodge_dir * 1.1, -1.0, 1.0)
	var fire: bool = enemy != null and mem.firing and absf(enemy.pos.x + float(mem.aim_off) * 0.5 - s.pos.x) < L.range
	# ---- ultimate
	var ult := false
	if s.charging:
		ult = s.charge < float(mem.ult_target)
	elif sim.ult_ready(s) and enemy != null:
		var aligned := absf(enemy.pos.x - s.pos.x) < 140.0
		var good := aligned
		if sim.ai_level >= 3:   # expert waits for a better moment: enemy hurt or enemy ultimate on cooldown
			good = aligned and (enemy.hp < enemy.max_hp * 0.7 or enemy.ult_cd > 0.0 or enemy.energy < enemy.max_energy * 0.5)
		if good or (sim.ai_level == 0 and sim.rng.randf() < 0.01):
			ult = true
			mem.ult_target = sim.rng.randf_range(0.45, 0.8) if sim.rng.randf() < L.early_ult else 1.0
	s.ai_mem = mem
	return {"mx": mx, "my": mem.my, "fire": fire, "ult": ult}

## the incoming enemy shot that would hit soonest within `horizon` seconds (or null)
static func _threat(sim: Sim, s: ShipState, horizon: float) -> Proj:
	var threat: Proj = null
	var best := 1e9
	for p in sim.projs:
		if sim.allied(p.team, s.team): continue
		var to := s.pos - p.pos
		if to.dot(p.vel) <= 0.0: continue
		var tti := to.length() / maxf(60.0, p.vel.length())
		if tti > horizon: continue
		var miss := absf(to.normalized().cross(p.vel.normalized())) * to.length()
		if miss < s.radius() + p.r + 14.0 and tti < best:
			best = tti; threat = p
	return threat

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
