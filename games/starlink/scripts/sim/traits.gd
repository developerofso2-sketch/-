class_name Traits
## Passive weapon traits: every ship has one, and it changes how its normal shots behave in the fight
## (bounce off walls, pierce, slow, split, home, push, feed the ultimate, burn, shoot down enemy shots...).
## No trait raises plain numbers like damage or fire rate.

const LIST := ["none", "ricochet", "pierce", "frost", "split", "seeker", "kinetic", "leech", "wobble", "focus", "burn", "shred"]

static func of(s: ShipState) -> String:
	return str(s.def.get("trait", "none"))

## called for every normal shot when it is made
static func apply(s: ShipState, p: Proj) -> void:
	match of(s):
		"ricochet": p.bounce += 1
		"pierce": p.pierce += 1
		"frost": p.slow = 1.0
		"split": p.data["split2"] = 0.32
		"seeker": p.homing = maxf(p.homing, 0.9)
		"kinetic": p.data["knock"] = 240.0
		"leech": p.data["leech"] = 1
		"wobble": p.sine = maxf(p.sine, 0.55)
		"burn": p.data["burn"] = 1
		"shred": p.data["shred"] = 1
		"focus":
			s.shots_fired += 1
			if s.shots_fired % 5 == 0:      # every fifth shot is a heavy focused round (same damage per second overall)
				p.r *= 1.9
				p.dmg *= 2.2
				p.data["focus"] = 1

## per-frame behaviour of shots that carry trait data
static func step(sim: Sim, p: Proj, dt: float) -> void:
	if p.data.has("split2"):
		p.data.split2 -= dt
		if p.data.split2 <= 0.0 and not p.dead:
			p.data.erase("split2")
			p.dead = true
			for a in [-0.22, 0.22]:
				var q := _copy(p)
				q.vel = p.vel.rotated(a)
				q.dmg = p.dmg * 0.6
				q.r = p.r * 0.8
				sim.spawn(q)
	if p.data.has("shred"):
		for q in sim.projs:
			if q.dead or q == p or sim.allied(q.team, p.team) or q.ult: continue
			if q.pos.distance_squared_to(p.pos) < (q.r + p.r + 4.0) * (q.r + p.r + 4.0):
				q.dead = true
				p.dead = true
				sim.ev({"e": "spark", "x": q.pos.x, "y": q.pos.y})
				return

## after a shot hits ship `s`
static func on_hit(sim: Sim, p: Proj, s: ShipState) -> void:
	if p.data.has("knock"):
		s.vel += p.vel.normalized() * float(p.data.knock)
	if p.data.has("leech"):
		var a := sim.ship_by_id(p.owner)
		if a != null and not a.charging:
			a.energy = minf(a.max_energy, a.energy + p.dmg * 0.6)
	if p.data.has("burn"):
		s.status["burn"] = 1.6
		s.burn_from = p.owner

static func _copy(p: Proj) -> Proj:
	var q := Proj.new()
	q.pos = p.pos; q.vel = p.vel; q.r = p.r; q.dmg = p.dmg; q.kind = p.kind
	q.team = p.team; q.owner = p.owner; q.col = p.col; q.life = maxf(0.4, p.life)
	q.ult = p.ult; q.bounce = p.bounce; q.homing = p.homing; q.slow = p.slow
	return q
