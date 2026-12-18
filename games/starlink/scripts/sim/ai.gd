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
	# notice = chance to spot ONE given shot (rolled once per shot, not every frame); react = delay before the dodge
	# starts; dodge_cd = rest between two dodges (people do not dodge every bullet in a stream)
	{"think": 0.55, "notice": 0.10, "wrong": 0.30, "horizon": 0.35, "react": 0.38, "dodge_cd": 1.4, "aim_err": 110.0, "lead": 0.0, "duty": 0.45, "early_ult": 0.6, "range": 170.0, "name": "EASY"},
	{"think": 0.35, "notice": 0.30, "wrong": 0.18, "horizon": 0.50, "react": 0.30, "dodge_cd": 1.0, "aim_err": 65.0, "lead": 0.0, "duty": 0.65, "early_ult": 0.3, "range": 150.0, "name": "NORMAL"},
	{"think": 0.24, "notice": 0.42, "wrong": 0.10, "horizon": 0.60, "react": 0.24, "dodge_cd": 0.8, "aim_err": 38.0, "lead": 0.6, "duty": 0.80, "early_ult": 0.1, "range": 130.0, "name": "HARD"},
	{"think": 0.15, "notice": 0.55, "wrong": 0.06, "horizon": 0.70, "react": 0.19, "dodge_cd": 0.6, "aim_err": 8.0, "lead": 0.7, "duty": 0.95, "early_ult": 0.05, "range": 120.0, "name": "EXPERT"},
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
			"aim_off": 0.0, "lane_y": 0.0, "ult_target": 1.0, "judged": {}, "react": 0.0, "pend_dir": 0.0, "dodge_cd": 0.0}
	var enemy := _enemy_of(sim, s)
	var home_y := sim.hh * 0.32 if s.team == 1 else sim.hh * 1.68
	# team play: capture mode bots hold points on the centre line; team battle bots revive a downed ally
	var goal_x := INF
	if sim.mode == "capture" and not sim.cap.is_empty():
		var cp := TeamPlay.bot_point(sim, s)
		if not cp.is_empty():
			goal_x = float(cp.x) + (s.slot % 2 - 0.5) * 50.0
			home_y = sim.hh + (70.0 if s.team == 0 else -70.0)
	elif sim.mode == "team":
		for a in sim.ships:
			if a != s and not a.alive and a.team == s.team and a.decoy_of < 0 and not a.revived:
				goal_x = a.pos.x
				home_y = a.pos.y
				break
	mem.t -= dt
	mem.dodge = maxf(0.0, mem.dodge - dt)
	mem.dodge_cd = maxf(0.0, mem.dodge_cd - dt)
	# a dodge that was decided earlier starts only after the reaction delay
	if mem.react > 0.0:
		mem.react -= dt
		if mem.react <= 0.0:
			mem.dodge = sim.rng.randf_range(0.2, 0.35)
			mem.dodge_dir = mem.pend_dir
			mem.dodge_cd = L.dodge_cd * sim.rng.randf_range(0.8, 1.3)
	# ---- think: only every L.think seconds (reaction time); keep the plan in between
	if mem.t <= 0.0:
		mem.t = L.think * sim.rng.randf_range(0.7, 1.3)
		var target_x := s.pos.x
		if enemy != null:
			var lead_t := absf(enemy.pos.y - s.pos.y) / maxf(300.0, float(s.def.weapon.speed))
			target_x = enemy.pos.x + enemy.vel.x * lead_t * L.lead
		mem.aim_off = lerpf(mem.aim_off, sim.rng.randfn(0.0, L.aim_err), 0.6)
		var want_x = target_x + mem.aim_off
		if goal_x != INF:
			want_x = lerpf(goal_x, want_x, 0.25)    # mostly the objective, a little aiming
		mem.mx = clampf((want_x - s.pos.x) / 90.0, -1.0, 1.0)
		# drift in depth: weaker bots keep one lane longer, stronger ones vary distance
		if sim.rng.randf() < 0.35:
			mem.lane_y = sim.rng.randf_range(-90.0, 90.0) if sim.ai_level >= 2 else sim.rng.randf_range(-40.0, 40.0)
		if goal_x != INF: mem.lane_y *= 0.3
		mem.my = clampf((home_y + mem.lane_y - s.pos.y) / 80.0, -1.0, 1.0)
		# notice a dangerous shot? (not every time, and sometimes the wrong way)
		# each shot is judged ONCE: either the bot noticed it or it did not (no re-rolls every think)
		var threat := _threat(sim, s, L.horizon)
		if threat != null and not mem.judged.has(threat.id):
			mem.judged[threat.id] = true
			if mem.judged.size() > 64: mem.judged.clear()
			if mem.dodge <= 0.0 and mem.react <= 0.0 and mem.dodge_cd <= 0.0 and sim.rng.randf() < L.notice:
				var side := -signf((s.pos - threat.pos).cross(threat.vel))
				if side == 0.0: side = 1.0 if sim.rng.randf() < 0.5 else -1.0
				if sim.rng.randf() < L.wrong: side = -side
				mem.react = L.react * sim.rng.randf_range(0.8, 1.4)
				mem.pend_dir = side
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
