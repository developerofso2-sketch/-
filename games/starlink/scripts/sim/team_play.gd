class_name TeamPlay
## Team rules on top of the Sim (host-authoritative, synced through the snapshot):
##  * REVIVE (2v2 Team Battle): a destroyed ship leaves a wreck; its ally can hover over it for 2.5 s to bring it
##    back with 40 % hull, once per ship per round. Teammates have a reason to stay together.
##  * CAPTURE ("Territory Control", team sizes 2v2 today, any size later): three points on the centre line, which
##    both halves touch. Standing inside a point moves its control toward your team; with ships of both teams
##    inside it is contested and stops. Every controlled point scores 1 point per second; first to CAP_TARGET or
##    the higher score when time runs out wins. Destroyed ships come back after RESPAWN seconds.
## Point layout is mirror-symmetric (x -> W - x), so neither team starts closer to more points.

const CAP_TARGET := 100.0
const CAPTURE_TIME := 180.0
const CAP_SPEED := 0.4          # control per second for one ship (two ships: faster, capped)
const RESPAWN := 4.0
const REVIVE_TIME := 2.5
const REVIVE_RANGE := 78.0

static func setup_capture(sim: Sim) -> void:
	sim.cap = []
	for f in [0.2, 0.5, 0.8]:
		sim.cap.append({"x": Sim.W * f, "y": sim.hh, "r": 96.0, "p": 0.0, "o": -1})
	sim.cap_score = [0.0, 0.0]
	sim.round_time = CAPTURE_TIME

static func update(sim: Sim, dt: float) -> void:
	if sim.mode == "capture":
		_capture(sim, dt)
		_respawn(sim, dt)
	elif sim.mode == "team":
		_revive(sim, dt)

static func _capture(sim: Sim, dt: float) -> void:
	for cp in sim.cap:
		var c := Vector2(cp.x, cp.y)
		var n := [0, 0]
		for s in sim.ships:
			if s.alive and s.team < 2 and s.decoy_of < 0 and s.pos.distance_to(c) < cp.r:
				n[s.team] += 1
		var before: int = cp.o
		if n[0] > 0 and n[1] == 0:
			cp.p = minf(1.0, float(cp.p) + CAP_SPEED * minf(1.6, 1.0 + 0.3 * (n[0] - 1)) * dt)
		elif n[1] > 0 and n[0] == 0:
			cp.p = maxf(-1.0, float(cp.p) - CAP_SPEED * minf(1.6, 1.0 + 0.3 * (n[1] - 1)) * dt)
		# ownership: taken at full control, lost when control swings past neutral
		if cp.p >= 1.0: cp.o = 0
		elif cp.p <= -1.0: cp.o = 1
		elif (cp.o == 0 and cp.p <= 0.0) or (cp.o == 1 and cp.p >= 0.0): cp.o = -1
		if cp.o != before:
			sim.ev({"e": "capture", "x": cp.x, "y": cp.y, "o": cp.o})
		if cp.o >= 0:
			sim.cap_score[cp.o] = float(sim.cap_score[cp.o]) + dt

static func _respawn(sim: Sim, dt: float) -> void:
	for s in sim.ships:
		if s.alive or s.team > 1 or s.decoy_of >= 0 or s.ai == "drone": continue
		if s.respawn_t <= 0.0:
			s.respawn_t = RESPAWN
		s.respawn_t -= dt
		if s.respawn_t <= 0.0:
			s.respawn_t = 0.0
			_bring_back(sim, s, 1.0, true)

static func _revive(sim: Sim, dt: float) -> void:
	for s in sim.ships:
		if s.alive or s.team > 1 or s.decoy_of >= 0 or s.ai == "drone" or s.revived: continue
		var helper := false
		for a in sim.ships:
			if a != s and a.alive and a.team == s.team and a.decoy_of < 0 and a.pos.distance_to(s.pos) < REVIVE_RANGE:
				helper = true
				break
		if helper:
			s.revive_p = minf(1.0, s.revive_p + dt / REVIVE_TIME)
			if s.revive_p >= 1.0:
				s.revived = true
				_bring_back(sim, s, 0.4, false)
		else:
			s.revive_p = maxf(0.0, s.revive_p - dt * 0.5)

static func _bring_back(sim: Sim, s: ShipState, hp_frac: float, at_spawn: bool) -> void:
	s.alive = true
	s.hp = s.max_hp * hp_frac
	s.status.clear()
	s.status["invuln"] = 1.5
	s.charging = false; s.charge = 0.0
	s.revive_p = 0.0
	s.reflect_store = {}
	s.bomb_dmg = 0.0
	if at_spawn:
		var x := Sim.W * (0.3 if s.slot % 2 == 0 else 0.7)
		s.pos = Vector2(x, sim.hh * 2.0 - 150.0) if s.team == 0 else Vector2(Sim.W - x, 150.0)
		s.vel = Vector2.ZERO
	sim.ev({"e": "revive", "s": s.id, "x": s.pos.x, "y": s.pos.y})

## capture mode ends on the score target or on time (single long round)
static func check_capture(sim: Sim) -> void:
	var a: float = sim.cap_score[0]
	var b: float = sim.cap_score[1]
	if a < CAP_TARGET and b < CAP_TARGET and sim.round_time > 0.0: return
	sim.state = "match_over"
	sim.winner = 0 if a > b + 0.001 else (1 if b > a + 0.001 else -2)
	if sim.winner >= 0: sim.score[sim.winner] = 1
	sim.ev({"e": "match_over", "w": sim.winner})

## for the snapshot: [[x, y, r, progress, owner], ...]
static func snap_points(sim: Sim) -> Array:
	var out := []
	for cp in sim.cap:
		out.append([cp.x, cp.y, cp.r, snappedf(cp.p, 0.01), cp.o])
	return out

## AI: which capture point a bot should go for (closest one its team does not hold yet; else the most contested)
static func bot_point(sim: Sim, s: ShipState) -> Dictionary:
	var best := {}
	var bd := INF
	for cp in sim.cap:
		var mine: bool = int(cp.o) == s.team
		var d: float = absf(float(cp.x) - s.pos.x) + (400.0 if mine else 0.0) + float(s.slot % 2) * absf(float(cp.x) - Sim.W * 0.5) * 0.3
		if d < bd:
			bd = d; best = cp
	return best
