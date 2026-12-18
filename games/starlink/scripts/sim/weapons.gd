class_name Weapons
## Normal fire. Each ship's "weapon" entry picks a pattern; extras: gap, count, spread, curve, burst, bounce, homing, sine, slow.
## The ship's passive trait (Traits) then changes how its shots behave.

static func aim_dir(sim: Sim, s: ShipState) -> Vector2:
	if s.ai == "drone":
		var t := sim._nearest_enemy(s.team, s.pos)
		if t != null:
			return (t.pos - s.pos).normalized()
		return Vector2.DOWN
	return s.forward()

static func make(sim: Sim, s: ShipState, w: Dictionary, dir: Vector2, offset := 0.0, kind := "") -> Proj:
	var p := Proj.new()
	var perp := Vector2(-dir.y, dir.x)
	p.pos = s.pos + dir * (s.radius() * 0.9) + perp * offset
	p.vel = dir * float(w.speed)
	p.r = float(w.size)
	p.dmg = float(w.dmg) * (Balance.WEAPON_DMG if s.team < 2 else 1.0)
	p.team = s.team
	p.owner = s.id if s.decoy_of < 0 else s.decoy_of
	p.col = s.idx
	p.life = 2.6
	var k: String = kind if kind != "" else str(w.kind)
	match k:
		"orb": p.kind = "orb"; p.life = 3.2
		"heavy": p.kind = "heavy"; p.life = 3.4
		"needle": p.kind = "needle"
		"wave": p.kind = "wave"; p.pierce = 6; p.life = 2.2
		_: p.kind = "bolt"
	p.bounce = int(w.get("bounce", 0))
	p.homing = float(w.get("homing", 0.0))
	p.sine = float(w.get("sine", 0.0))
	p.slow = float(w.get("slow", 0.0))
	Traits.apply(s, p)
	if s.has("splinter"):            # Splinter Rounds ultimate: shots ricochet and split on every wall bounce
		p.bounce += 2
		p.data["splinter"] = 1
	if s.decoy_of >= 0:
		p.dmg *= 0.25
	if s.ai == "drone":
		p.kind = "drone"
	return p

static func fire(sim: Sim, s: ShipState, w: Dictionary) -> void:
	var dir := aim_dir(sim, s)
	var kind: String = w.kind
	var shots: Array[Proj] = []
	match kind:
		"double":
			var g := float(w.get("gap", 10.0)) / 2.0
			shots.append(make(sim, s, w, dir, -g)); shots.append(make(sim, s, w, dir, g))
			if w.has("sine"):
				shots[0].phase = 0.0; shots[1].phase = PI
		"twin_alt":
			s.alt = not s.alt
			shots.append(make(sim, s, w, dir, float(w.get("gap", 20.0)) / 2.0 * (1.0 if s.alt else -1.0)))
		"spread", "scatter":
			var n := int(w.get("count", 3))
			var spread := deg_to_rad(float(w.get("spread", 20.0)))
			for k in n:
				var t := 0.0 if n == 1 else float(k) / (n - 1) - 0.5
				var d := dir.rotated(t * spread + (sim.rng.randf_range(-0.06, 0.06) if kind == "scatter" else 0.0))
				var p := make(sim, s, w, d)
				if w.has("curve"):
					p.curve = -t * float(w.curve) * 2.0
				shots.append(p)
		"burst":
			s.burst_left = int(w.get("burst", 3)) - 1
			s.burst_t = 0.06
			shots.append(make(sim, s, w, dir))
		_:
			shots.append(make(sim, s, w, dir))
	for p in shots:
		sim.spawn(p)
	sim.ev({"e": "fire", "s": s.id, "k": kind, "x": s.pos.x, "y": s.pos.y})

static func fire_one(sim: Sim, s: ShipState, w: Dictionary) -> void:
	sim.spawn(make(sim, s, w, aim_dir(sim, s)))
	sim.ev({"e": "fire", "s": s.id, "k": "burst", "x": s.pos.x, "y": s.pos.y})
