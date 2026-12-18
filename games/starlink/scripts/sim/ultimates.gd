class_name Ultimates
## 24 ship-specific ultimates. `power` is 1.0 for a full charge and ~0.5–0.85 for an early release.
## Persistent effects are zones (see Sim.ZONE_KINDS) updated by update_zone / zone_on_proj.

static func activate(sim: Sim, s: ShipState, power: float) -> void:
	var id: String = s.def.ult.id
	var fwd := s.forward()
	var col := s.idx
	match id:
		"lance":
			sim.add_zone({"k": "beam", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "a": s.angle(), "r": 22.0 + 14.0 * power, "t": 0.75, "dps": 150.0 * power, "col": col})
		"nova_burst":
			for k in 28:
				var d := Vector2.from_angle(TAU * k / 28.0)
				_shot(sim, s, d, 520.0, 7.0, 9.0 * power, "orb", {"life": 2.2})
			sim.add_zone({"k": "ring", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 0.0, "t": 0.6, "grow": 900.0, "col": col})
		"missiles":
			for k in 6:
				var a := (float(k) / 5.0 - 0.5) * 2.6
				var p := _shot(sim, s, fwd.rotated(a), 380.0, 6.0, 11.0 * power, "missile", {"life": 4.2})
				p.homing = 3.2
		"satellites":
			sim.add_zone({"k": "sat", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 44.0, "t": 3.0 + 4.5 * power, "a": 0.0, "col": col})
		"phase":
			s.status["phase"] = 1.2 + 1.8 * power
			sim.add_zone({"k": "ring", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 10.0, "t": 0.4, "grow": 300.0, "col": col})
		"ram":
			s.status["dash"] = 0.3
			s.status["invuln"] = 0.6
			for k in 9:
				var a := (float(k) / 8.0 - 0.5) * 0.9
				_shot(sim, s, fwd.rotated(a), 980.0, 5.0, 7.0 * power, "frag", {"life": 1.6})
		"cloak":
			s.status["cloak"] = 2.0 + 3.0 * power
		"blades":
			for k in 5:
				var a := (float(k) / 4.0 - 0.5) * 1.6
				var p := _shot(sim, s, fwd.rotated(a), 560.0, 9.0, 12.0 * power, "blade", {"life": 2.4})
				p.pierce = 3
				p.data = {"boomerang": 0.6, "owner": s.id}
		"barrier":
			sim.add_zone({"k": "barrier", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 90.0 + 30.0 * power, "t": 1.5 + 4.0 * power, "a": s.angle(), "col": col})
		"fortify":
			s.status["fortify"] = 1.5 + 3.5 * power
		"megashell":
			var p := _shot(sim, s, fwd, 300.0, 16.0 + 4.0 * power, 22.0 * power, "heavy", {"life": 3.0})
			p.data = {"split": 0.95, "n": 12, "fdmg": 7.0 * power}
		"turrets":
			for side in [-1.0, 1.0]:
				var tp := s.pos + Vector2(side * 70.0, 0.0)
				tp.x = clampf(tp.x, 30.0, Sim.W - 30.0)
				sim.add_zone({"k": "turret", "owner": s.id, "team": s.team, "x": tp.x, "y": tp.y, "r": 14.0, "t": 3.0 + 5.0 * power, "cd": 0.3, "dmg": 6.0, "col": col})
		"pulse_waves":
			for k in 3:
				var p := _shot(sim, s, fwd, 560.0 - 90.0 * k, 26.0 + 6.0 * k, 10.0 * power, "wave", {"life": 2.6})
				p.pierce = 9
		"chain":
			_chain(sim, s, power)
		"twin_beams":
			sim.add_zone({"k": "sweep", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 14.0, "t": 1.2 + 1.4 * power, "a": 0.0, "dps": 90.0 * power, "col": col})
		"emp":
			sim.add_zone({"k": "emp", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 0.0, "t": 0.7, "grow": 1600.0, "col": col})
			for e in sim.ships:
				if e.alive and not sim.allied(e.team, s.team):
					e.status["emp"] = 1.0 + 1.8 * power
					e.energy *= 0.5
					e.charging = false
					e.charge = 0.0
		"railgun":
			var p := _shot(sim, s, fwd, 2600.0, 6.0, 26.0 + 30.0 * power, "rail", {"life": 1.0})
			p.pierce = 9
			var end := s.pos + fwd * 1800.0
			sim.add_zone({"k": "rail", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "a": end.x, "b": end.y, "t": 0.45, "col": col})
		"decoys":
			for side in [-1.0, 1.0]:
				var d := ShipState.new().setup(sim.nid(), s.idx, s.team, s.def)
				d.decoy_of = s.id
				d.max_hp = 24.0; d.hp = 24.0
				d.pos = s.pos + Vector2(side * 70.0, 0.0)
				d.status["decoy"] = 2.5 + 4.0 * power
				d.color_shift = s.color_shift
				sim.ships.append(d)
		"gravity_well":
			var y := sim.hh * 0.5 if s.team == 0 else sim.hh * 1.5
			sim.add_zone({"k": "well", "owner": s.id, "team": s.team, "x": s.pos.x, "y": y, "r": 80.0, "t": 2.0 + 3.0 * power, "pull": 420.0, "dps": 16.0, "col": col})
		"darkness":
			sim.add_zone({"k": "dark", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 0.0, "t": 2.0 + 3.5 * power, "col": col})
			for e in sim.ships:
				if e.alive and not sim.allied(e.team, s.team):
					e.status["dark"] = 2.0 + 3.5 * power
					e.energy *= 0.4
		"helix_stream":
			sim.add_zone({"k": "helix", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 0.0, "t": 1.2 + 1.8 * power, "cd": 0.0, "dmg": 4.5 * power, "col": col})
		"prism_burst":
			for k in 7:
				var a := (float(k) / 6.0 - 0.5) * 1.25
				var p := _shot(sim, s, fwd.rotated(a), 1100.0, 4.0, 9.0 * power, "laser", {"life": 2.0})
				p.bounce = 2
				p.pierce = 1
		"nebula_cloud":
			var ty := sim.hh * 0.45 if s.team == 0 else sim.hh * 1.55
			var e := sim.player(1 - s.team) if s.team < 2 else null
			var tx := e.pos.x if e != null else s.pos.x
			sim.add_zone({"k": "cloud", "owner": s.id, "team": s.team, "x": tx, "y": ty, "r": 120.0 + 30.0 * power, "t": 2.5 + 4.0 * power, "col": col})
		"black_hole":
			sim.add_zone({"k": "hole", "owner": s.id, "team": s.team, "x": s.pos.x, "y": sim.hh, "r": 60.0 + 20.0 * power, "t": 1.6 + 2.8 * power, "pull": 260.0, "dps": 20.0, "col": col})
		# ---- ultimates introduced with ships 25–50
		"overdrive":
			s.status["overdrive"] = 2.0 + 3.0 * power
			sim.add_zone({"k": "ring", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 10.0, "t": 0.4, "grow": 260.0, "col": col})
		"repair":
			s.hp = minf(s.max_hp, s.hp + s.max_hp * 0.3 * power)
			s.status["regen"] = 2.0 + 2.5 * power
			sim.add_zone({"k": "ring", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 30.0, "t": 0.5, "grow": 160.0, "col": col})
		"mines":
			for k in 6:
				var a := (float(k) / 5.0 - 0.5) * 2.2
				var p := _shot(sim, s, fwd.rotated(a), 150.0 + 30.0 * (k % 2), 9.0, 16.0 * power, "mine", {"life": 7.0})
				p.data = {"mine": 1, "arm": 0.5}
		"starfall":
			var enemy := sim._nearest_enemy(s.team, s.pos)
			var cx := enemy.pos.x if enemy != null else s.pos.x
			var dir_y := -1.0 if s.team == 0 else 1.0
			for k in 10:
				var p := Proj.new()
				p.pos = Vector2(clampf(cx + sim.rng.randf_range(-170, 170), 20, Sim.W - 20), sim.hh - dir_y * 10.0)
				p.vel = Vector2(sim.rng.randf_range(-40, 40), dir_y * sim.rng.randf_range(300, 520))
				p.r = 10.0; p.dmg = 11.0 * power * Balance.ULT_DMG; p.kind = "meteor"
				p.team = s.team; p.owner = s.id; p.col = s.idx; p.life = 3.0; p.ult = true
				sim.spawn(p)
		"shockwave":
			sim.add_zone({"k": "ring", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 10.0, "t": 0.5, "grow": 700.0, "col": col})
			var reach := 260.0 + 80.0 * power
			for e in sim.ships:
				if e.alive and not sim.allied(e.team, s.team) and e.pos.distance_to(s.pos) < reach:
					var away := (e.pos - s.pos).normalized()
					e.vel += away * 900.0 * power
					sim.damage(e, 20.0 * power * Balance.ULT_DMG, s.id, e.pos)
			for q in sim.projs:
				if not sim.allied(q.team, s.team) and q.pos.distance_to(s.pos) < reach:
					q.dead = true
		"swarm":
			for k in 10:
				var a := (float(k) / 9.0 - 0.5) * 3.0
				var p := _shot(sim, s, fwd.rotated(a), 460.0, 4.0, 4.2 * power, "missile", {"life": 3.6})
				p.homing = 4.5
		_:
			push_warning("unknown ultimate " + id)

static func _shot(sim: Sim, s: ShipState, dir: Vector2, speed: float, r: float, dmg: float, kind: String, ex := {}) -> Proj:
	var p := Proj.new()
	p.pos = s.pos + dir * s.radius()
	p.vel = dir * speed
	p.r = r; p.dmg = dmg * Balance.ULT_DMG; p.kind = kind
	p.team = s.team; p.owner = s.id; p.col = s.idx
	p.life = float(ex.get("life", 2.5))
	p.ult = true
	sim.spawn(p)
	return p

static func _chain(sim: Sim, s: ShipState, power: float) -> void:
	var from := s.pos
	var hit := {}
	var dmg := 26.0 * power
	for hop in 4:
		var best: ShipState = null
		var bd := INF
		for e in sim.ships:
			if not e.alive or sim.allied(e.team, s.team) or hit.has(e.id): continue
			var d := e.pos.distance_to(from)
			if hop > 0 and d > 340.0: continue
			if d < bd:
				bd = d; best = e
		if best == null: break
		hit[best.id] = true
		sim.add_zone({"k": "chain", "owner": s.id, "team": s.team, "x": from.x, "y": from.y, "a": best.pos.x, "b": best.pos.y, "t": 0.5, "col": s.idx})
		sim.damage(best, dmg * Balance.ULT_DMG, s.id, best.pos)
		best.status["slow"] = 1.5
		from = best.pos
		dmg *= 0.7
	# also fries enemy projectiles near the shooter
	for p in sim.projs:
		if not sim.allied(p.team, s.team) and p.pos.distance_to(s.pos) < 220.0:
			p.dead = true

## Extra behaviour for projectiles that carry data (boomerang blades, splitting shells)
static func proj_step(sim: Sim, p: Proj, dt: float) -> void:
	if p.data.has("mine"):
		p.vel *= maxf(0.0, 1.0 - 1.5 * dt)      # drifts to a stop
		p.data.arm -= dt
		if p.data.arm <= 0.0:
			for e in sim.ships:
				if e.alive and not sim.allied(e.team, p.team) and e.pos.distance_to(p.pos) < 70.0:
					p.dead = true
					sim.ev({"e": "boom", "x": p.pos.x, "y": p.pos.y, "s": 0, "big": false})
					for k in 8:
						var q := Proj.new()
						q.pos = p.pos
						q.vel = Vector2.from_angle(TAU * k / 8.0) * 420.0
						q.r = 5.0; q.dmg = p.dmg * 0.5; q.kind = "frag"; q.team = p.team; q.owner = p.owner; q.col = p.col
						q.life = 0.5; q.ult = true
						sim.spawn(q)
					break
	if p.data.has("boomerang"):
		p.data.boomerang -= dt
		if p.data.boomerang <= 0.0:
			var o := sim.ship_by_id(int(p.data.owner))
			if o != null and o.alive:
				var back := (o.pos - p.pos).normalized() * 620.0
				p.vel = p.vel.lerp(back, clampf(4.0 * dt, 0.0, 1.0))
				if p.pos.distance_to(o.pos) < 20.0:
					p.dead = true
	if p.data.has("split"):
		p.data.split -= dt
		if p.data.split <= 0.0 and not p.dead:
			p.dead = true
			var n := int(p.data.n)
			for k in n:
				var q := Proj.new()
				q.pos = p.pos
				q.vel = Vector2.from_angle(TAU * k / n + 0.13) * 480.0
				q.r = 5.0; q.dmg = float(p.data.fdmg) * Balance.ULT_DMG; q.kind = "frag"; q.team = p.team; q.owner = p.owner; q.col = p.col
				q.life = 1.4; q.ult = true
				sim.spawn(q)
			sim.ev({"e": "boom", "x": p.pos.x, "y": p.pos.y, "s": 0, "big": false})

static func _follow(sim: Sim, z: Dictionary) -> ShipState:
	var o := sim.ship_by_id(int(z.owner))
	if o != null and o.alive:
		z.x = o.pos.x; z.y = o.pos.y
	return o

static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	return Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p)

static func _beam_hits(sim: Sim, z: Dictionary, origin: Vector2, ang: float, width: float, dps: float, dt: float) -> void:
	var end := origin + Vector2.from_angle(ang) * 1800.0
	for e in sim.ships:
		if e.alive and not sim.allied(e.team, z.team) and _seg_dist(e.pos, origin, end) < width + e.radius() * 0.7:
			sim.damage(e, dps * dt * Balance.ULT_DMG, int(z.owner), e.pos)
	for p in sim.projs:
		if not sim.allied(p.team, z.team) and _seg_dist(p.pos, origin, end) < width:
			p.dead = true

static func update_zone(sim: Sim, z: Dictionary, dt: float) -> void:
	match z.k:
		"beam":
			var o := _follow(sim, z)
			if o != null: z.a = o.angle()
			_beam_hits(sim, z, Vector2(z.x, z.y), z.a, z.r, z.dps, dt)
		"sweep":
			var o := _follow(sim, z)
			var base := o.angle() if o != null else -PI / 2
			var life = 1.0 - z.t / z.dur
			var sw := sin(life * PI * 2.0) * 0.9
			z.a = base + sw
			z.b = base - sw
			_beam_hits(sim, z, Vector2(z.x, z.y), z.a, z.r, z.dps * 0.5, dt)
			_beam_hits(sim, z, Vector2(z.x, z.y), z.b, z.r, z.dps * 0.5, dt)
		"sat", "barrier":
			var o := _follow(sim, z)
			if z.k == "sat":
				z.a += dt * 3.2
				for k in 3:
					var sp = Vector2(z.x, z.y) + Vector2.from_angle(z.a + TAU * k / 3.0) * z.r
					for e in sim.ships:
						if e.alive and not sim.allied(e.team, z.team) and e.pos.distance_to(sp) < 16.0 + e.radius() * 0.7:
							sim.damage(e, 30.0 * dt * Balance.ULT_DMG, int(z.owner), sp)
			elif o != null:
				z.a = o.angle()
		"ring", "emp":
			z.r += float(z.get("grow", 600.0)) * dt
		"turret":
			z.cd -= dt
			if z.cd <= 0.0:
				z.cd = 0.45
				var t := sim._nearest_enemy(z.team, Vector2(z.x, z.y))
				if t != null:
					var p := Proj.new()
					p.pos = Vector2(z.x, z.y)
					p.vel = (t.pos - p.pos).normalized() * 700.0
					p.r = 4.0; p.dmg = float(z.dmg) * Balance.ULT_DMG; p.kind = "bolt"; p.team = z.team; p.owner = int(z.owner); p.col = int(z.col); p.life = 2.0; p.ult = true
					sim.spawn(p)
					z.a = p.vel.angle()
		"helix":
			var o := _follow(sim, z)
			z.cd -= dt
			if z.cd <= 0.0 and o != null:
				z.cd = 0.075
				for ph in [0.0, PI]:
					var p := _shot(sim, o, o.forward(), 640.0, 4.5, float(z.dmg), "helix", {"life": 2.4})
					p.sine = 1.4
					p.phase = ph
		"well", "hole":
			for e in sim.ships:
				if e.alive and not sim.allied(e.team, z.team) and e.pos.distance_to(Vector2(z.x, z.y)) < z.r:
					sim.damage(e, float(z.dps) * dt * Balance.ULT_DMG, int(z.owner), e.pos)
		"cloud":
			for e in sim.ships:
				if not e.alive: continue
				var inside = e.pos.distance_to(Vector2(z.x, z.y)) < z.r
				if inside and not sim.allied(e.team, z.team):
					e.status["slow"] = maxf(e.status.get("slow", 0.0), 0.3)
			var o := sim.ship_by_id(int(z.owner))
			if o != null and o.alive:
				o.hp = minf(o.max_hp, o.hp + 2.5 * dt)
		"dark":
			_follow(sim, z)

static func zone_on_proj(sim: Sim, z: Dictionary, p: Proj, dt: float) -> void:
	if sim.allied(p.team, z.team): return
	var c := Vector2(z.x, z.y)
	match z.k:
		"barrier":
			var front := c + Vector2.from_angle(z.a) * 46.0
			var side := Vector2.from_angle(z.a + PI / 2)
			var rel := p.pos - front
			if absf(rel.dot(side)) < z.r * 0.75 and absf(rel.dot(Vector2.from_angle(z.a))) < 10.0 + p.r:
				p.dead = true
				sim.ev({"e": "spark", "x": p.pos.x, "y": p.pos.y})
		"sat":
			for k in 3:
				var sp = c + Vector2.from_angle(z.a + TAU * k / 3.0) * z.r
				if p.pos.distance_to(sp) < 11.0 + p.r:
					p.dead = true
					sim.ev({"e": "spark", "x": p.pos.x, "y": p.pos.y})
		"cloud":
			if p.pos.distance_to(c) < z.r:
				p.vel = p.vel.move_toward(p.vel * 0.35, p.vel.length() * 1.5 * dt)
		"hole":
			var d := p.pos.distance_to(c)
			if d < z.r * 2.4 and p.kind != "meteor":
				# reflect toward the enemy: the shot changes sides
				p.vel = -p.vel
				p.team = z.team
				p.owner = int(z.owner)
				p.ult = true
				p.hit_ids.clear()
				sim.ev({"e": "reflect", "x": p.pos.x, "y": p.pos.y})
