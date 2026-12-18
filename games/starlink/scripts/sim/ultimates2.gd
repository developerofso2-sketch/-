class_name Ultimates2
## Interactive ultimates added in the 4.0 ability overhaul. None of them is a plain stat boost: each one acts on
## the enemy, on projectiles or on the arena. `power` is 1.0 for a full charge, less for an early release.
## Persistent parts are zones (Sim.ZONE_KINDS); zones with an effect when they end use on_end().

## zone kinds whose projectile handling lives here (they may act on shots of BOTH teams)
const KINDS := ["shell", "portal", "mirror", "pillar", "pursuer", "stasis", "vortex", "rod"]

static func activate(sim: Sim, s: ShipState, power: float) -> void:
	var fwd := s.forward()
	var col := s.idx
	var enemy := sim._nearest_enemy(s.team, s.pos)
	match str(s.def.ult.id):
		"reflect":   # Payback: store all damage taken for 3–5 s, then send 115 % of it back to the attackers
			var dur := 3.0 + 2.0 * power
			s.status["reflect"] = dur
			s.reflect_store = {}
			sim.add_zone({"k": "shell", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": s.radius() + 30.0, "t": dur, "a": 0.0, "col": col})
		"hijack":    # seize every enemy shot near you and fire it back at its owner's side
			var n := 0
			for p in sim.projs:
				if p.dead or sim.allied(p.team, s.team) or p.kind == "meteor": continue
				if p.pos.distance_to(s.pos) < 210.0 + 60.0 * power:
					var tgt: Vector2 = enemy.pos if enemy != null else s.pos + fwd * 600.0
					p.vel = (tgt - p.pos).normalized() * maxf(520.0, p.vel.length())
					p.team = s.team; p.owner = s.id; p.ult = true; p.hit_ids.clear()
					p.dmg *= 1.1; p.life = maxf(p.life, 1.6); p.homing = 0.0
					n += 1
					sim.ev({"e": "reflect", "x": p.pos.x, "y": p.pos.y})
			sim.add_zone({"k": "ring", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 20.0, "t": 0.45, "grow": 560.0, "col": col})
		"portal":    # a gate in front of you; your shots that enter it come out right next to the enemy
			var a := s.pos + fwd * 110.0
			var bx: float = enemy.pos.x if enemy != null else Sim.W - s.pos.x
			var by: float = sim.hh + (sim.hh * 0.55 if s.team == 1 else -sim.hh * 0.55)
			if enemy != null: by = clampf(enemy.pos.y - fwd.y * 150.0, 40.0, sim.hh * 2.0 - 40.0)
			sim.add_zone({"k": "portal", "owner": s.id, "team": s.team, "x": a.x, "y": a.y, "r": 34.0, "t": 3.5 + 2.5 * power, "a": bx, "b": by, "col": col})
		"mirror":    # a wide mirror wall: enemy shots that hit it bounce back as yours
			sim.add_zone({"k": "mirror", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 120.0 + 30.0 * power, "t": 2.5 + 2.0 * power, "a": s.angle(), "col": col})
		"bulwark":   # three crystal pillars: block shots of both sides, burst into shards toward the enemy when they break
			for k in 3:
				var px := clampf(s.pos.x + (k - 1) * 120.0, 40.0, Sim.W - 40.0)
				var py := s.pos.y + fwd.y * 130.0
				sim.add_zone({"k": "pillar", "owner": s.id, "team": s.team, "x": px, "y": py, "r": 26.0, "t": 4.0 + 2.0 * power, "a": 1.0, "hp": 40.0 * power, "col": col})
		"splinter":  # for a few seconds every normal shot ricochets off the walls and splits on each bounce
			s.status["splinter"] = 3.0 + 2.0 * power
			sim.add_zone({"k": "ring", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 10.0, "t": 0.4, "grow": 260.0, "col": col})
		"siphon":    # a draining beam: hurts the target and gives back part of what it drains
			sim.add_zone({"k": "siphon", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 9.0, "t": 1.6 + 1.2 * power, "a": s.angle(), "dps": 38.0 * power, "col": col})
		"tether":    # an energy chain to the nearest enemy: drags it toward you and burns while it holds
			if enemy != null:
				sim.add_zone({"k": "tether", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 0.0, "t": 2.5 + 1.5 * power, "a": enemy.pos.x, "b": enemy.pos.y, "tgt": enemy.id, "dps": 13.0 * power, "col": col})
			else:
				_fizzle(sim, s)
		"snare":     # a slow wide net: whoever it catches can barely move
			var p := _shot(sim, s, fwd, 470.0, 15.0, 8.0 * power, "net", 3.0)
			p.data = {"snare": 1.3 + 0.7 * power}
		"echo":      # marks where the enemy is heading; the marks detonate a moment later
			if enemy != null:
				for k in 3:
					var at := enemy.pos + enemy.vel * (0.35 * k)
					at.x = clampf(at.x, 30.0, Sim.W - 30.0)
					sim.add_zone({"k": "mark", "owner": s.id, "team": s.team, "x": at.x, "y": at.y, "r": 62.0, "t": 0.9 + 0.25 * k, "dmg": 17.0 * power, "col": col})
			else:
				_fizzle(sim, s)
		"orbital":   # a targeting circle follows the enemy, locks, then the strike lands
			if enemy != null:
				sim.add_zone({"k": "orbital", "owner": s.id, "team": s.team, "x": enemy.pos.x, "y": enemy.pos.y, "r": 85.0, "t": 2.1, "a": 0.0, "tgt": enemy.id, "dmg": 30.0 * power, "col": col})
			else:
				_fizzle(sim, s)
		"hook":      # grappling hook: drags the enemy toward the centre line and stuns it for a moment
			var p := _shot(sim, s, fwd, 1150.0, 9.0, 12.0 * power, "hook", 1.4)
			p.data = {"hook": 0.4 + 0.3 * power}
		"jammer":    # a dart that jams the target's guns and fizzles its shots in flight
			var p := _shot(sim, s, fwd, 900.0, 8.0, 10.0 * power, "jam", 2.0)
			p.data = {"jam": 1.8 + 1.0 * power}
			p.pierce = 0
		"sticky":    # a sticky bomb: clings to the ship it hits and blows up 2 s later, hurting anyone close
			var p := _shot(sim, s, fwd, 760.0, 10.0, 4.0 * power, "sticky", 2.4)
			p.data = {"sticky": 26.0 * power}
		"invert":    # a confusion wave: the enemy's controls are flipped for a few seconds
			var p := _shot(sim, s, fwd, 560.0, 30.0, 6.0 * power, "invert", 2.2)
			p.data = {"invert": 1.4 + 1.0 * power}
			p.pierce = 3
		"reverse":   # every enemy shot on the field stops dead, then flies back as yours
			for p in sim.projs:
				if p.dead or sim.allied(p.team, s.team) or p.kind == "meteor": continue
				p.data["freeze"] = 0.7
				p.data["fvel"] = -p.vel * 1.15
				p.vel = Vector2.ZERO
				p.life = maxf(p.life, 2.2)
				p.team = s.team; p.owner = s.id; p.ult = true; p.hit_ids.clear()
				p.dmg *= 0.8 * power + 0.2
			sim.add_zone({"k": "ring", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 10.0, "t": 0.6, "grow": 1400.0, "col": col})
		"grid":      # a laser grid sweeps the enemy half; there is always a gap to slip through
			sim.add_zone({"k": "grid", "owner": s.id, "team": s.team, "x": 0.0, "y": 0.0, "r": 0.0,
				"t": 2.2, "a": sim.rng.randf_range(0.0, 1000.0), "b": 0.0, "dps": 60.0 * power, "col": col})
		"pursuer":   # a hunter drone that shadows the enemy and fires at it until shot down
			if enemy != null:
				sim.add_zone({"k": "pursuer", "owner": s.id, "team": s.team, "x": s.pos.x, "y": s.pos.y, "r": 14.0, "t": 4.0 + 2.5 * power, "a": 0.0, "b": 0.0, "hp": 30.0, "cd": 0.6, "tgt": enemy.id, "dmg": 5.5, "col": col})
			else:
				_fizzle(sim, s)
		"bouncer":   # a heavy orb that ricochets around the enemy half
			var p := _shot(sim, s, fwd.rotated(sim.rng.randf_range(-0.35, 0.35)), 430.0, 18.0, 13.0 * power, "bouncer", 4.5 + 1.0 * power)
			p.bounce = 9
			p.pierce = 4
			p.data = {"bouncer": 1}
		"stasis":    # a bubble of slow time around the enemy: its ship and its shots crawl
			var at: Vector2 = enemy.pos if enemy != null else Vector2(s.pos.x, sim.hh * (0.5 if s.team == 0 else 1.5))
			sim.add_zone({"k": "stasis", "owner": s.id, "team": s.team, "x": at.x, "y": at.y, "r": 110.0 + 25.0 * power, "t": 2.5 + 1.5 * power, "col": col})
		"vortex":    # a vortex on the centre line catches every shot nearby, then flings them all at the enemy
			sim.add_zone({"k": "vortex", "owner": s.id, "team": s.team, "x": s.pos.x, "y": sim.hh, "r": 170.0 + 40.0 * power, "t": 2.4 + 1.2 * power, "a": 0.0, "col": col})
		"rod":       # a lightning rod: zaps the nearest enemy and burns enemy shots that pass close to it
			var at := s.pos + fwd * 90.0
			sim.add_zone({"k": "rod", "owner": s.id, "team": s.team, "x": at.x, "y": at.y, "r": 70.0, "t": 4.0 + 2.5 * power, "cd": 0.3, "a": at.x, "b": at.y, "dmg": 7.0 * power, "col": col})
		_:
			push_warning("unknown ultimate " + str(s.def.ult.id))

static func _fizzle(sim: Sim, s: ShipState) -> void:
	# no target in play (e.g. the enemy is already down): give most of the energy back
	s.energy = s.max_energy * 0.6
	s.ult_cd = 1.0
	sim.ev({"e": "fizzle", "s": s.id})

static func _shot(sim: Sim, s: ShipState, dir: Vector2, speed: float, r: float, dmg: float, kind: String, life: float) -> Proj:
	return Ultimates._shot(sim, s, dir, speed, r, dmg, kind, {"life": life})

static func _owner(sim: Sim, z: Dictionary) -> ShipState:
	var o := sim.ship_by_id(int(z.owner))
	return o if o != null and o.alive else null

static func _boom(sim: Sim, z: Dictionary, at: Vector2, radius: float, dmg: float) -> void:
	sim.ev({"e": "boom", "x": at.x, "y": at.y, "s": 0, "big": false})
	for e in sim.ships:
		if e.alive and not sim.allied(e.team, z.team) and e.pos.distance_to(at) < radius + e.radius() * 0.6:
			sim.damage(e, dmg * Balance.ULT_DMG, int(z.owner), e.pos)

# ---------------------------------------------------------------- zones
static func update_zone(sim: Sim, z: Dictionary, dt: float) -> void:
	match z.k:
		"shell":
			var o := _owner(sim, z)
			if o == null:
				z.t = 0.0          # owner destroyed: the shell releases at once
				return
			z.x = o.pos.x; z.y = o.pos.y
			var total := 0.0
			for v in o.reflect_store.values(): total += float(v)
			z.a = total          # stored damage -> drives the visual intensity on every phone
		"portal":
			pass
		"mirror":
			var o := _owner(sim, z)
			if o != null:
				z.x = o.pos.x; z.y = o.pos.y; z.a = o.angle()
		"siphon":
			var o := _owner(sim, z)
			if o == null:
				z.t = 0.0; return
			z.x = o.pos.x; z.y = o.pos.y; z.a = o.angle()
			var origin := Vector2(z.x, z.y)
			var end := origin + Vector2.from_angle(z.a) * 1800.0
			for e in sim.ships:
				if e.alive and not sim.allied(e.team, z.team) and Ultimates._seg_dist(e.pos, origin, end) < z.r + e.radius() * 0.7:
					var before := e.hp
					sim.damage(e, float(z.dps) * dt * Balance.ULT_DMG, o.id, e.pos)
					o.hp = minf(o.max_hp, o.hp + maxf(0.0, before - e.hp) * 0.6)   # gives back 60 % of what it drains
		"tether":
			var o := _owner(sim, z)
			var tg := sim.ship_by_id(int(z.tgt))
			if o == null or tg == null or not tg.alive or tg.pos.distance_to(o.pos) > 1600.0:
				z.t = 0.0; return
			z.x = o.pos.x; z.y = o.pos.y; z.a = tg.pos.x; z.b = tg.pos.y
			var pull := (o.pos - tg.pos).normalized()
			tg.vel += pull * 900.0 * dt
			sim.damage(tg, float(z.dps) * dt * Balance.ULT_DMG, o.id, tg.pos)
		"orbital":
			var tg := sim.ship_by_id(int(z.tgt))
			if z.t > 0.6 and tg != null and tg.alive:      # tracking phase
				z.x = lerpf(z.x, tg.pos.x, clampf(dt * 4.0, 0.0, 1.0))
				z.y = lerpf(z.y, tg.pos.y, clampf(dt * 4.0, 0.0, 1.0))
			else:
				z.a = 1.0                                   # locked: dodge now
		"grid":
			var life: float = 1.0 - z.t / z.dur
			z.b = 1.0 if life > 0.4 else 0.0               # 0 = warning lines, 1 = burning
			if z.b > 0.5:
				for e in sim.ships:
					if not e.alive or sim.allied(e.team, int(z.team)): continue
					for ln in grid_lines(sim.hh, int(z.team), float(z.a)):
						var y: float = ln[0]
						var gap_c: float = ln[1]
						if absf(e.pos.y - y) < e.radius() * 0.7 + 5.0 and absf(e.pos.x - gap_c) > 70.0:
							sim.damage(e, float(z.dps) * dt * Balance.ULT_DMG, int(z.owner), e.pos)
		"pursuer":
			var tg := sim.ship_by_id(int(z.tgt))
			if tg == null or not tg.alive: tg = sim._nearest_enemy(z.team, Vector2(z.x, z.y))
			if tg == null:
				z.t = 0.0; return
			var side := 1.0 if tg.pos.x < Sim.W / 2.0 else -1.0
			var want := tg.pos + Vector2(side * 110.0, (sim.hh - tg.pos.y) * 0.45)
			var p0 := Vector2(z.x, z.y)
			var p1 := p0.move_toward(want, 380.0 * dt)
			z.x = p1.x; z.y = p1.y
			z.cd -= dt
			if z.cd <= 0.0:
				z.cd = 0.55
				var p := Proj.new()
				p.pos = p1
				p.vel = (tg.pos - p1).normalized() * 680.0
				p.r = 4.0; p.dmg = float(z.dmg) * Balance.ULT_DMG; p.kind = "bolt"; p.team = z.team; p.owner = int(z.owner); p.col = int(z.col); p.life = 1.6; p.ult = true
				sim.spawn(p)
				z.a = p.vel.angle()
		"vortex":
			z.a = float(z.a) + dt * 5.0
		"rod":
			z.cd -= dt
			if z.cd <= 0.0:
				z.cd = 0.6
				var c := Vector2(z.x, z.y)
				var tg := sim._nearest_enemy(z.team, c)
				if tg != null and tg.pos.distance_to(c) < 420.0:
					sim.damage(tg, float(z.dmg) * Balance.ULT_DMG, int(z.owner), tg.pos)
					z.a = tg.pos.x; z.b = tg.pos.y
					sim.add_zone({"k": "chain", "owner": z.owner, "team": z.team, "x": c.x, "y": c.y, "a": tg.pos.x, "b": tg.pos.y, "t": 0.25, "col": z.col})
		"pulse":
			pass   # the Energy Pulse match event moves outward (MatchEvents)

## the grid's lines on the enemy half: [y, centre of the safe gap]
## (shared with the renderer, which only has the snapshot values)
static func grid_lines(hh: float, team: int, seed_v: float) -> Array:
	var out := []
	var top := team == 0          # caster at the bottom -> grid on the top half
	for k in 3:
		var f := 0.25 + 0.25 * k
		var y := hh * f if top else hh * (2.0 - f)
		var gx := 90.0 + fposmod(seed_v * (k + 1) * 37.7, Sim.W - 180.0)
		out.append([y, gx])
	return out

static func zone_on_proj(sim: Sim, z: Dictionary, p: Proj, dt: float) -> void:
	var c := Vector2(z.x, z.y)
	var enemy_shot := not sim.allied(p.team, z.team)
	match z.k:
		"portal":
			if not enemy_shot and not p.data.has("ported") and p.pos.distance_to(c) < z.r + p.r:
				p.pos = Vector2(z.a, z.b)
				p.data["ported"] = 1
				p.life = maxf(p.life, 1.0)
				sim.ev({"e": "spark", "x": z.a, "y": z.b})
		"mirror":
			if not enemy_shot: return
			var front := c + Vector2.from_angle(z.a) * 50.0
			var side := Vector2.from_angle(z.a + PI / 2)
			var rel := p.pos - front
			if absf(rel.dot(side)) < z.r * 0.75 and absf(rel.dot(Vector2.from_angle(z.a))) < 10.0 + p.r:
				var n := Vector2.from_angle(z.a)
				p.vel = p.vel.bounce(n) if p.vel.dot(n) < 0.0 else p.vel
				p.pos = front + n * (12.0 + p.r) + side * rel.dot(side)
				p.team = z.team; p.owner = int(z.owner); p.ult = true; p.hit_ids.clear()
				sim.ev({"e": "reflect", "x": p.pos.x, "y": p.pos.y})
		"pillar":
			if p.kind == "meteor": return
			if p.pos.distance_to(c) < z.r + p.r:
				p.dead = true
				sim.ev({"e": "spark", "x": p.pos.x, "y": p.pos.y})
				if enemy_shot:
					z.hp = float(z.hp) - p.dmg
					z.a = clampf(float(z.hp) / 40.0, 0.0, 1.0)
					if z.hp <= 0.0: z.t = 0.0
		"pursuer":
			if enemy_shot and p.pos.distance_to(c) < z.r + p.r:
				p.dead = true
				z.hp = float(z.hp) - p.dmg
				sim.ev({"e": "spark", "x": p.pos.x, "y": p.pos.y})
				if z.hp <= 0.0:
					z.t = 0.0
					sim.ev({"e": "boom", "x": c.x, "y": c.y, "s": 0, "big": false})
		"stasis":
			if p.pos.distance_to(c) < z.r:
				if enemy_shot:
					p.vel = p.vel.move_toward(p.vel.normalized() * 140.0, p.vel.length() * 3.0 * dt)
		"vortex":
			if p.kind == "meteor" or p.data.has("flung"): return
			var d := p.pos - c
			if d.length() < z.r:
				# caught: orbit the centre (shots of both teams)
				p.data["caught"] = int(z.id)
				var tang := Vector2(-d.y, d.x).normalized()
				p.vel = tang * 420.0 - d.normalized() * 60.0
				p.life = maxf(p.life, z.t + 0.6)
		"rod":
			if enemy_shot and p.pos.distance_to(c) < z.r and not p.ult:
				p.dead = true
				sim.add_zone({"k": "chain", "owner": z.owner, "team": z.team, "x": c.x, "y": c.y, "a": p.pos.x, "b": p.pos.y, "t": 0.15, "col": z.col})

## effects that happen when a zone ends
static func on_end(sim: Sim, z: Dictionary) -> void:
	match z.k:
		"shell":
			_release_reflect(sim, z)
		"mark":
			_boom(sim, z, Vector2(z.x, z.y), z.r, float(z.dmg))
			sim.add_zone({"k": "ring", "owner": z.owner, "team": z.team, "x": z.x, "y": z.y, "r": 10.0, "t": 0.35, "grow": 300.0, "col": z.col})
		"orbital":
			_boom(sim, z, Vector2(z.x, z.y), z.r, float(z.dmg))
			sim.add_zone({"k": "ring", "owner": z.owner, "team": z.team, "x": z.x, "y": z.y, "r": 20.0, "t": 0.5, "grow": 420.0, "col": z.col})
		"pillar":
			# shards fly toward the enemy side
			var dir_y := -1.0 if z.team == 0 else 1.0
			for k in 5:
				var p := Proj.new()
				p.pos = Vector2(z.x, z.y)
				p.vel = Vector2.from_angle(atan2(dir_y, 0.0) + (k - 2) * 0.22) * 620.0
				p.r = 5.0; p.dmg = 5.0 * Balance.ULT_DMG; p.kind = "frag"; p.team = z.team; p.owner = int(z.owner); p.col = int(z.col); p.life = 1.4; p.ult = true
				sim.spawn(p)
			sim.ev({"e": "boom", "x": z.x, "y": z.y, "s": 0, "big": false})
		"vortex":
			var tgt := sim._nearest_enemy(z.team, Vector2(z.x, z.y))
			for p in sim.projs:
				if p.dead or int(p.data.get("caught", -1)) != int(z.id): continue
				var aim: Vector2 = tgt.pos if tgt != null else Vector2(z.x, sim.hh * (0.3 if z.team == 0 else 1.7))
				p.vel = (aim - p.pos).normalized().rotated(sim.rng.randf_range(-0.18, 0.18)) * 760.0
				p.team = z.team; p.owner = int(z.owner); p.ult = true; p.hit_ids.clear()
				p.data.erase("caught"); p.data["flung"] = 1
				p.life = 1.8
			sim.add_zone({"k": "ring", "owner": z.owner, "team": z.team, "x": z.x, "y": z.y, "r": 20.0, "t": 0.4, "grow": 500.0, "col": z.col})

## Reflector payback: 100 % + 15 % of the stored damage goes back to each attacker, as reflected damage
## (never stored again by another Reflector). Each attacker can lose at most 45 % of its hull to one release.
static func _release_reflect(sim: Sim, z: Dictionary) -> void:
	var o := sim.ship_by_id(int(z.owner))
	if o == null: return
	var store: Dictionary = o.reflect_store
	o.reflect_store = {}
	o.status.erase("reflect")
	var total := 0.0
	for v in store.values(): total += float(v)
	var c := Vector2(z.x, z.y)
	sim.ev({"e": "payback", "x": c.x, "y": c.y, "s": o.id, "d": snappedf(total, 0.1)})
	sim.add_zone({"k": "ring", "owner": o.id, "team": o.team, "x": c.x, "y": c.y, "r": 30.0, "t": 0.7, "grow": 1500.0, "col": z.col})
	for aid in store.keys():
		var a := sim.ship_by_id(int(aid))
		if a == null or not a.alive or sim.allied(a.team, o.team): continue
		var back := minf(float(store[aid]) * 1.15, a.max_hp * 0.45)
		sim.add_zone({"k": "chain", "owner": o.id, "team": o.team, "x": c.x, "y": c.y, "a": a.pos.x, "b": a.pos.y, "t": 0.55, "col": z.col})
		sim.damage(a, back, o.id, a.pos, true)

## per-frame behaviour of the new projectile kinds (called from Ultimates.proj_step)
static func proj_step(sim: Sim, p: Proj, dt: float) -> void:
	if p.data.has("freeze"):
		p.data.freeze -= dt
		p.vel = Vector2.ZERO
		if p.data.freeze <= 0.0:
			p.vel = p.data.fvel
			p.data.erase("freeze"); p.data.erase("fvel")

## a shot from one of these ultimates hits ship `s`
static func on_hit(sim: Sim, p: Proj, s: ShipState) -> void:
	if p.data.has("snare"):
		s.status["rooted"] = float(p.data.snare)
	if p.data.has("hook"):
		s.status["stun"] = float(p.data.hook)
		var to_line := Vector2(0, sim.hh - s.pos.y).normalized()
		s.vel = to_line * 1100.0
	if p.data.has("jam"):
		s.status["jam"] = float(p.data.jam)
		for q in sim.projs:
			if q.owner == s.id and not q.ult: q.dead = true
	if p.data.has("sticky"):
		s.status["bomb"] = 2.0
		s.bomb_from = p.owner
		s.bomb_dmg = float(p.data.sticky)
	if p.data.has("invert"):
		s.status["invert"] = float(p.data.invert)
