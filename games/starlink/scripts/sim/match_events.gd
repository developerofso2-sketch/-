class_name MatchEvents
## Random dynamic events during duels and team battles. Host-authoritative (only the host's Sim runs this),
## so every phone sees the same event through the snapshot. Fairness: every spatial effect is created in
## mirrored pairs, point-symmetric around the arena centre (x, y) -> (W - x, 2*hh - y), which is exactly how
## the two teams see the arena, so no side gets an advantage.
##
## Timeline: quiet 20–30 s after a round starts, then a 3 s warning, the event (8–12 s), and 25–40 s of quiet.

## To add an event: append its id to KINDS, give it a name in NAMES (and translations), start it in _start(),
## run it in _tick(); zones it needs go in Sim.ZONE_KINDS and are drawn by WorldView.
const KINDS := ["asteroid_storm", "gravity_anomaly", "energy_rift", "nebula", "distortion", "energy_pulse", "blackout"]
const NAMES := {"asteroid_storm": "ASTEROID STORM", "gravity_anomaly": "GRAVITY ANOMALY", "energy_rift": "ENERGY RIFT",
	"nebula": "NEBULA INTERFERENCE", "distortion": "SPACE DISTORTION", "energy_pulse": "ENERGY PULSE", "blackout": "BLACKOUT"}
const NO_REPEAT := 3            # an event never comes back within the next 3 events
const WARN_TIME := 3.0

static func enabled(sim: Sim) -> bool:
	return sim.events_on and sim.mode in ["duel", "team", "capture"]

static func reset(sim: Sim) -> void:
	sim.ev_kind = ""
	sim.ev_phase = ""
	sim.ev_t = 0.0
	sim.ev_next = sim.rng.randf_range(20.0, 30.0)
	sim.zones = sim.zones.filter(func(z): return not z.get("event", false))

static func mirror(sim: Sim, p: Vector2) -> Vector2:
	return Vector2(Sim.W - p.x, sim.hh * 2.0 - p.y)

static func update(sim: Sim, dt: float) -> void:
	if not enabled(sim): return
	match sim.ev_phase:
		"":
			sim.ev_next -= dt
			if sim.ev_next <= 0.0:
				var pool: Array = KINDS.filter(func(k): return not k in sim.ev_history)
				sim.ev_kind = pool[sim.rng.randi() % pool.size()]
				sim.ev_history.append(sim.ev_kind)
				if sim.ev_history.size() > NO_REPEAT: sim.ev_history.pop_front()
				sim.ev_phase = "warn"
				sim.ev_t = WARN_TIME
				# where it will happen: one spot in the bottom half, mirrored into the top half
				sim.ev_pos = Vector2(sim.rng.randf_range(140.0, Sim.W - 140.0), sim.rng.randf_range(sim.hh + 120.0, sim.hh * 2.0 - 180.0))
				sim.ev({"e": "event_warn", "k": sim.ev_kind})
		"warn":
			sim.ev_t -= dt
			if sim.ev_t <= 0.0:
				sim.ev_phase = "active"
				sim.ev_t = sim.rng.randf_range(8.0, 12.0)
				_start(sim)
				sim.ev({"e": "event_start", "k": sim.ev_kind})
		"active":
			sim.ev_t -= dt
			_tick(sim, dt)
			if sim.ev_t <= 0.0:
				sim.ev({"e": "event_end", "k": sim.ev_kind})
				sim.zones = sim.zones.filter(func(z): return not z.get("event", false))
				sim.ev_kind = ""
				sim.ev_phase = ""
				sim.ev_next = sim.rng.randf_range(25.0, 40.0)

static func _zone_pair(sim: Sim, kind: String, r: float) -> void:
	for p in [sim.ev_pos, mirror(sim, sim.ev_pos)]:
		sim.add_zone({"k": kind, "owner": -1, "team": -1, "x": p.x, "y": p.y, "r": r, "t": sim.ev_t + 0.2, "col": 0, "event": true, "a": 0.0})

static func _start(sim: Sim) -> void:
	match sim.ev_kind:
		"gravity_anomaly": _zone_pair(sim, "anomaly", 150.0)
		"energy_rift": _zone_pair(sim, "rift", 95.0)
		"distortion": _zone_pair(sim, "warp", 140.0)
		"energy_pulse":
			# one ring from the arena centre: perfectly symmetric for both halves
			sim.add_zone({"k": "pulse", "owner": -1, "team": -1, "x": Sim.W / 2.0, "y": sim.hh, "r": 0.0, "t": sim.ev_t + 0.2, "col": 0, "event": true, "a": 0.0})
		_: pass

static func _tick(sim: Sim, dt: float) -> void:
	match sim.ev_kind:
		"asteroid_storm":
			if sim.rng.randf() < dt * 2.2:
				# a rock in the bottom half, and its mirror in the top half: same danger for both sides
				var from_left := sim.rng.randf() < 0.5
				var y := sim.rng.randf_range(sim.hh + 60.0, sim.hh * 2.0 - 60.0)
				var pos := Vector2(-20.0 if from_left else Sim.W + 20.0, y)
				var vel := Vector2(sim.rng.randf_range(200.0, 290.0) * (1.0 if from_left else -1.0), sim.rng.randf_range(-40.0, 40.0))
				for k in 2:
					var p := Proj.new()
					p.kind = "meteor"; p.team = 3; p.col = -9
					p.pos = pos if k == 0 else mirror(sim, pos)
					p.vel = vel if k == 0 else -vel
					p.r = 12.0; p.dmg = 10.0; p.life = 4.5
					sim.spawn(p)
		"gravity_anomaly":
			for z in sim.zones:
				if z.get("k") != "anomaly": continue
				var c := Vector2(z.x, z.y)
				for s in sim.ships:
					if not s.alive: continue
					var d := c - s.pos
					var l := d.length()
					if l < z.r and l > 1.0: s.vel += d / l * 520.0 * (1.0 - l / z.r) * dt
				for p in sim.projs:
					var d2 := c - p.pos
					var l2 := d2.length()
					if l2 < z.r and l2 > 1.0: p.vel = p.vel.rotated(signf(p.vel.cross(d2)) * 1.6 * dt)
		"energy_rift":
			for z in sim.zones:
				if z.get("k") != "rift": continue
				for s in sim.ships:
					if s.alive and s.team < 2 and s.pos.distance_to(Vector2(z.x, z.y)) < z.r:
						s.energy = minf(s.max_energy, s.energy + 16.0 * dt)       # charge your ultimate fast…
						sim.damage(s, 5.0 * dt, -1, s.pos)                         # …but it burns
		"distortion":
			for z in sim.zones:
				if z.get("k") != "warp": continue
				z.a = float(z.a) + dt * 3.0
				var c := Vector2(z.x, z.y)
				for p in sim.projs:
					if p.pos.distance_to(c) < z.r: p.vel = p.vel.rotated(sin(sim.time * 7.0 + p.id) * 2.2 * dt)
				for s in sim.ships:
					if s.alive and s.pos.distance_to(c) < z.r:
						s.vel += Vector2(cos(sim.time * 2.0), sin(sim.time * 1.6)) * 260.0 * dt
		"energy_pulse":
			for z in sim.zones:
				if z.get("k") != "pulse": continue
				var before := float(z.r)
				z.r = fposmod(float(z.r) + 520.0 * dt, 900.0)       # a new wave every ~1.7 s
				var c := Vector2(z.x, z.y)
				for s in sim.ships:
					if not s.alive or s.team > 1: continue
					var d := s.pos.distance_to(c)
					if (d >= before and d < z.r) or (z.r < before and (d >= before or d < z.r)):
						s.vel += (s.pos - c).normalized() * 520.0        # the wave pushes ships outward…
						s.status["slow"] = maxf(s.status.get("slow", 0.0), 0.6)   # …and jolts them
				for p in sim.projs:
					var d2 := p.pos.distance_to(c)
					if d2 >= before and d2 < z.r and p.kind != "meteor":
						p.vel = p.vel.rotated(0.35 * (1.0 if int(p.id) % 2 == 0 else -1.0))
		_: pass   # nebula, blackout: visibility only (drawn by each phone from the snapshot)
