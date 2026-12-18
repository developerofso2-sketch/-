class_name Sim
extends RefCounted
## Host-authoritative simulation of a STARLINK match. Pure logic (no nodes, no drawing), so it runs
## identically on the host phone, in single-device modes and in headless tests.
##
## World: width W, height 2*hh. Team 0 (host) owns the bottom half, team 1 (client) the top half.
## Each phone shows its own half; projectiles crossing y = hh pass from one phone to the other.

const W := 720.0
const VERSION := "4.0.0"
const ROUND_TIME := Balance.ROUND_TIME
const ROUNDS_TO_WIN := 2

var hh := 620.0
var mode := "duel"           # duel, training, survival, coop, chaos, team (2v2), capture (2v2 territory)
var arena := 0
var ships: Array[ShipState] = []
var projs: Array[Proj] = []
var zones: Array[Dictionary] = []
var obstacles: Array[Dictionary] = []   # {x,y,r} circles or {x,y,w,h,wall:true}
var events: Array = []                  # FX/sound events since the last drain
var time := 0.0
var round_time := ROUND_TIME
var round_no := 1
var score := [0, 0]
var state := "countdown"     # countdown, play, round_over, match_over
var state_t := 3.0
var winner := -1             # team, -2 = draw
var wave := 0
var wave_t := 0.0
var kills := 0
var chaos_mod := ""
var chaos_t := 0.0
var _next_id := 1
var rng := RandomNumberGenerator.new()
var player_ships := [0, 0]   # ship db index per team
var colors := [0.0, 0.0]     # hue shifts
# dynamic match events (MatchEvents)
var events_on := true
var ev_kind := ""
var ev_phase := ""          # "", "warn", "active"
var ev_t := 0.0
var ev_next := 25.0
var ev_pos := Vector2.ZERO
var ev_history: Array = []    # recent events (no repeats)
var ai_level := 1            # 0 easy, 1 normal, 2 hard, 3 expert (AIBrain.LEVELS)
var cap: Array = []          # capture points (TeamPlay)
var cap_score := [0.0, 0.0]

func _init(p_mode := "duel", p_arena := 0, p_hh := 620.0, seed_v := 67) -> void:
	mode = p_mode
	arena = p_arena
	hh = p_hh
	rng.seed = seed_v
	obstacles = ArenaDB.obstacles(arena, W, hh)

func nid() -> int:
	_next_id += 1
	return _next_id

func height() -> float:
	return hh * 2.0

# ---------------------------------------------------------------- setup
func start(ship0: int, ship1: int) -> void:
	player_ships = [ship0, ship1]
	ships.clear(); projs.clear(); zones.clear()
	var a := ShipState.new().setup(1, ship0, 0, ShipDB.get_ship(ship0))
	a.slot = 0
	a.color_shift = colors[0]
	ships.append(a)
	if mode in ["duel", "chaos", "training"]:
		var b := ShipState.new().setup(2, ship1, 1, ShipDB.get_ship(ship1))
		b.slot = 1
		b.color_shift = colors[1]
		ships.append(b)
		if mode == "training":
			b.ai = "dummy"
			b.max_hp = 9999; b.hp = 9999
	elif mode == "coop":
		var b2 := ShipState.new().setup(2, ship1, 1, ShipDB.get_ship(ship1))
		b2.slot = 1
		b2.color_shift = colors[1]
		ships.append(b2)
	_place_players()
	state = "countdown"; state_t = 3.0
	round_time = ROUND_TIME
	MatchEvents.reset(self)
	wave = 0; wave_t = 2.0
	if mode == "training":
		for s in ships: s.energy = s.max_energy

## TEAM BATTLE / CAPTURE 2v2: slots 0,1 = team 0 (bottom half), slots 2,3 = team 1 (top half).
## `bot_slots`: slots flown by the computer (empty seats in a friends' room, or a single-phone game).
func start_team(ship_list: Array, hue_list: Array, bot_slots := []) -> void:
	player_ships = ship_list.duplicate()
	ships.clear(); projs.clear(); zones.clear()
	for i in 4:
		var si: int = int(ship_list[i]) if i < ship_list.size() else (i * 37) % ShipDB.count()   # never crash on a short list
		var sh := ShipState.new().setup(i + 1, si, 0 if i < 2 else 1, ShipDB.get_ship(si))
		sh.slot = i
		sh.color_shift = float(hue_list[i]) if i < hue_list.size() else 0.0
		if i in bot_slots: sh.ai = "bot"
		ships.append(sh)
	_next_id = 10
	_place_players()
	state = "countdown"; state_t = 3.0
	round_time = ROUND_TIME
	if mode == "capture": TeamPlay.setup_capture(self)
	MatchEvents.reset(self)

func players_of(team: int) -> Array:
	return ships.filter(func(s: ShipState) -> bool: return s.team == team and s.ai != "drone" and s.decoy_of < 0)

func _place_players() -> void:
	for s in ships:
		var x := W / 2
		if mode in ["team", "capture"] and s.slot >= 0:
			x = W * (0.3 if s.slot % 2 == 0 else 0.7)
		if s.team == 0:
			s.pos = Vector2(x, hh * 2 - 150)
		elif s.team == 1:
			s.pos = Vector2(W - x, 150)
		s.vel = Vector2.ZERO
		s.bank = 0.0
		s.status["invuln"] = 1.5

func allied(a: int, b: int) -> bool:
	if a == b: return true
	if mode in ["coop", "survival"] and a < 2 and b < 2: return true
	return false

func ship_by_id(i: int) -> ShipState:
	for s in ships:
		if s.id == i: return s
	return null

func player(team: int) -> ShipState:
	for s in ships:
		if s.team == team and s.ai != "drone" and s.decoy_of < 0:
			return s
	return null

func ev(e: Dictionary) -> void:
	events.append(e)

func drain_events() -> Array:
	var e := events
	events = []
	return e

# ---------------------------------------------------------------- step
## inputs: team -> {"mx": float, "my": float, "fire": bool, "ult": bool}
func step(dt: float, inputs: Dictionary) -> void:
	time += dt
	match state:
		"countdown":
			state_t -= dt
			if state_t <= 0.0:
				state = "play"
				ev({"e": "go"})
			_update_ships(dt, {}, true)
			return
		"round_over":
			state_t -= dt
			_update_projs(dt)
			if state_t <= 0.0:
				if state == "round_over":
					_next_round()
			return
		"match_over":
			_update_projs(dt)
			return
	# play
	if mode in ["duel", "chaos", "coop", "team", "capture"]:
		round_time -= dt
	_update_mode(dt)
	if mode in ["team", "capture"]:
		TeamPlay.update(self, dt)
	MatchEvents.update(self, dt)
	_update_ships(dt, inputs, false)
	_update_zones(dt)
	_update_projs(dt)
	_check_round()

func _update_mode(dt: float) -> void:
	if mode == "chaos":
		chaos_t -= dt
		if chaos_t <= 0.0:
			var mods := ["gravity", "speed", "giant", "bounce", "meteors", "slowmo"]
			var nm: String = mods[rng.randi() % mods.size()]
			while nm == chaos_mod:
				nm = mods[rng.randi() % mods.size()]
			chaos_mod = nm
			chaos_t = 12.0
			ev({"e": "chaos", "mod": chaos_mod})
		if chaos_mod == "meteors" and rng.randf() < dt * 1.5:
			var p := Proj.new()
			p.id = nid(); p.kind = "meteor"; p.team = 3; p.col = -9
			p.pos = Vector2(-20 if rng.randf() < 0.5 else W + 20, rng.randf_range(80, hh * 2 - 80))
			p.vel = Vector2(260.0 * (1.0 if p.pos.x < 0 else -1.0), rng.randf_range(-60, 60))
			p.r = 11; p.dmg = 12; p.life = 4.0
			projs.append(p)
	if mode in ["survival", "coop"]:
		var drones := 0
		for s in ships:
			if s.ai == "drone" and s.alive: drones += 1
		wave_t -= dt
		if drones == 0 and wave_t <= 0.0:
			wave += 1
			_spawn_wave()
			wave_t = 2.5

func _spawn_wave() -> void:
	ev({"e": "wave", "n": wave})
	var n := 2 + wave
	for k in n:
		var kind := 0 if k % 3 != 2 else 1
		if wave >= 3 and k == 0: kind = 2
		var d := ShipDB.drone(kind)
		var s := ShipState.new().setup(nid(), -1 - kind, 2, d)
		s.ai = "drone"
		s.max_hp = d.stats.hp * (1.0 + 0.12 * (wave - 1)); s.hp = s.max_hp
		if mode == "survival":
			s.pos = Vector2(rng.randf_range(60, W - 60), rng.randf_range(60, hh * 0.8))
		else:
			s.pos = Vector2(-30 if k % 2 == 0 else W + 30, hh + rng.randf_range(-140, 140))
		s.ai_target = Vector2(rng.randf_range(80, W - 80), rng.randf_range(hh - 160, hh + 160) if mode == "coop" else rng.randf_range(80, hh * 0.9))
		s.fire_cd = rng.randf_range(0.5, 2.0)
		ships.append(s)

func _bounds(s: ShipState) -> Rect2:
	var r := s.radius() + 4.0
	if s.team == 0:
		return Rect2(r, hh + r, W - 2 * r, hh - 2 * r)
	if s.team == 1:
		return Rect2(r, r, W - 2 * r, hh - 2 * r)
	return Rect2(-40, -40, W + 80, hh * 2 + 80)

func _update_ships(dt: float, inputs: Dictionary, frozen: bool) -> void:
	for s in ships:
		if not s.alive: continue
		for k in s.status.keys():
			s.status[k] = maxf(0.0, s.status[k] - dt)
		s.hit_flash = maxf(0.0, s.hit_flash - dt)
		s.fire_cd -= dt
		s.ult_cd = maxf(0.0, s.ult_cd - dt)
		var inp: Dictionary
		if s.decoy_of >= 0:
			inp = _decoy_input(s)
		elif s.ai != "":
			inp = AIBrain.input(self, s, dt)
		else:
			inp = inputs.get(s.slot if s.slot >= 0 else s.team, {})
		if frozen:
			inp = {}
		_move(s, inp, dt)
		if frozen: continue
		# passive energy
		if mode != "training" or s.team != 0:
			s.energy = minf(s.max_energy, s.energy + s.def.stats.ult_rate * dt * (1.4 if mode == "training" else 1.0))
		else:
			s.energy = s.max_energy
		_weapon(s, inp, dt)
		_ultimate(s, inp, dt)
		_status_effects(s, dt)
	ships = ships.filter(func(x: ShipState) -> bool: return x.alive or (x.decoy_of < 0 and x.ai != "drone"))

## damage over time and delayed blasts that sit on a ship
func _status_effects(s: ShipState, dt: float) -> void:
	if s.has("burn") and s.burn_from >= 0:
		damage(s, 4.0 * dt, s.burn_from, s.pos)
	if s.bomb_dmg > 0.0 and not s.has("bomb"):
		var dmg := s.bomb_dmg
		var from := s.bomb_from
		s.bomb_dmg = 0.0
		ev({"e": "boom", "x": s.pos.x, "y": s.pos.y, "s": 0, "big": false})
		add_zone({"k": "ring", "owner": from, "team": 3, "x": s.pos.x, "y": s.pos.y, "r": 10.0, "t": 0.4, "grow": 380.0, "col": s.idx})
		var src := ship_by_id(from)
		var src_team: int = src.team if src != null else 1 - s.team
		for e in ships:
			if e.alive and not allied(e.team, src_team) and e.pos.distance_to(s.pos) < 115.0:
				damage(e, dmg * Balance.ULT_DMG * (1.0 if e == s else 0.7), from, e.pos)

func _decoy_input(s: ShipState) -> Dictionary:
	var src := ship_by_id(s.decoy_of)
	if src == null or not s.has("decoy"):
		s.alive = false
		return {}
	return {"mx": src.vel.x / maxf(1.0, src.def.stats.speed), "my": src.vel.y / maxf(1.0, src.def.stats.speed), "fire": true}

func _move(s: ShipState, inp: Dictionary, dt: float) -> void:
	var st: Dictionary = s.def.stats
	var want := Vector2(float(inp.get("mx", 0.0)), float(inp.get("my", 0.0))).limit_length(1.0)
	if s.has("invert"): want = -want            # Inverter ultimate: controls flipped
	var spd: float = st.speed
	if s.charging: spd *= 0.55
	if s.has("slow"): spd *= 0.55
	if s.has("rooted"): spd *= 0.15             # Snare net
	if s.has("stun"): spd = 0.0                  # Grapple hook
	for z in zones:                              # Stasis field
		if z.k == "stasis" and not allied(z.team, s.team) and s.pos.distance_to(Vector2(z.x, z.y)) < z.r:
			spd *= 0.4
			break
	if mode == "chaos" and chaos_mod == "speed": spd *= 1.3
	if s.has("dash"):
		s.vel = s.forward() * st.speed * 3.2
	else:
		var target := want * spd
		var acc: float = st.accel
		s.vel = s.vel.move_toward(target, acc * dt)
	# zones pulling the ship
	for z in zones:
		if z.k in ["well", "hole"] and not allied(z.team, s.team):
			var d: Vector2 = Vector2(z.x, z.y) - s.pos
			var l := d.length()
			if l < z.r * 2.2 and l > 1.0:
				s.vel += d / l * (z.get("pull", 380.0)) * dt
	s.pos += s.vel * dt
	var b := _bounds(s)
	s.pos.x = clampf(s.pos.x, b.position.x, b.end.x)
	s.pos.y = clampf(s.pos.y, b.position.y, b.end.y)
	for o in obstacles:
		if o.has("wall"): continue
		var d2: Vector2 = s.pos - Vector2(o.x, o.y)
		var minr: float = o.r + s.radius()
		if d2.length() < minr and d2.length() > 0.01:
			s.pos = Vector2(o.x, o.y) + d2.normalized() * minr
	# bank from lateral velocity (sign flips for the top player so "right" means the same on screen)
	var lat := s.vel.x / maxf(1.0, st.speed)
	if s.team == 1: lat = -lat
	var target_bank := clampf(lat, -1.0, 1.0) * float(st.bank)
	if s.team == 2:
		target_bank = 0.0
	s.bank = lerpf(s.bank, target_bank, 1.0 - exp(-10.0 * dt))

# ---------------------------------------------------------------- weapons
func _weapon(s: ShipState, inp: Dictionary, dt: float) -> void:
	var w: Dictionary = s.def.weapon
	if s.burst_left > 0:
		s.burst_t -= dt
		if s.burst_t <= 0.0:
			s.burst_left -= 1
			s.burst_t = 0.06
			Weapons.fire_one(self, s, w)
	if not bool(inp.get("fire", false)) or s.has("emp") or s.has("jam") or s.has("stun") or s.charging:
		return
	var rate: float = w.rate
	if s.fire_cd <= 0.0:
		s.fire_cd = 1.0 / rate
		Weapons.fire(self, s, w)

# ---------------------------------------------------------------- ultimate
func ult_ready(s: ShipState) -> bool:
	return s.energy >= s.max_energy - 0.01 and s.ult_cd <= 0.0 and not s.has("emp")

func _ultimate(s: ShipState, inp: Dictionary, dt: float) -> void:
	if s.ai == "drone" or s.decoy_of >= 0: return
	var held := bool(inp.get("ult", false))
	if held and not s.charging and ult_ready(s):
		s.charging = true
		s.charge = 0.0
		ev({"e": "charge", "s": s.id})
	if s.charging:
		if held:
			s.charge = minf(1.0, s.charge + dt / float(s.def.stats.charge))
			if s.has("emp"):
				s.charging = false
				s.charge = 0.0
		else:
			s.charging = false
			if s.charge >= 0.999:
				_activate(s, 1.0)
			elif s.charge >= 0.35:
				_activate(s, 0.35 + s.charge * 0.5)   # early release: weaker version
			else:
				ev({"e": "fizzle", "s": s.id})
			s.charge = 0.0

func _activate(s: ShipState, power: float) -> void:
	s.energy = 0.0
	s.ult_cd = float(s.def.stats.ult_cd) * (0.6 if mode == "training" else 1.0)
	s.ults_used += 1
	ev({"e": "ult", "s": s.id, "u": s.def.ult.id, "p": power, "x": s.pos.x, "y": s.pos.y})
	Ultimates.activate(self, s, power)

# ---------------------------------------------------------------- zones (persistent ult effects)
func add_zone(z: Dictionary) -> void:
	z["id"] = nid()
	z["dur"] = z.get("t", 1.0)
	zones.append(z)

func _update_zones(dt: float) -> void:
	for z in zones:
		z.t -= dt
		Ultimates.update_zone(self, z, dt)
	for z in zones.duplicate():
		if z.t <= 0.0 and not z.get("ended", false):
			z.ended = true
			Ultimates2.on_end(self, z)
	zones = zones.filter(func(z: Dictionary) -> bool: return z.t > 0.0)

# ---------------------------------------------------------------- projectiles
func spawn(p: Proj) -> void:
	p.id = nid()
	if mode == "chaos" and chaos_mod == "giant": p.r *= 1.8
	projs.append(p)

func _update_projs(dt: float) -> void:
	var slowmo := 0.5 if (mode == "chaos" and chaos_mod == "slowmo") else 1.0
	for p in projs:
		if p.dead: continue
		var pdt := dt * slowmo
		p.age += pdt
		p.life -= pdt
		if p.life <= 0.0:
			p.dead = true; continue
		if p.homing > 0.0:
			var tgt := _nearest_enemy(p.team, p.pos)
			if tgt != null:
				var want := (tgt.pos - p.pos).normalized() * p.vel.length()
				p.vel = p.vel.lerp(want, clampf(p.homing * pdt, 0.0, 1.0))
		if p.curve != 0.0:
			p.vel = p.vel.rotated(p.curve * pdt)
		if not p.data.is_empty():
			Ultimates.proj_step(self, p, pdt)
		var step_v := p.vel * pdt
		if p.sine != 0.0:
			var perp := Vector2(-p.vel.y, p.vel.x).normalized()
			step_v += perp * cos(p.age * 14.0 + p.phase) * p.sine * 160.0 * pdt
		# zones that act on projectiles
		for z in zones:
			Ultimates.zone_on_proj(self, z, p, pdt)
		if mode == "chaos" and chaos_mod == "gravity":
			p.vel.y += (hh - p.pos.y) * 0.8 * pdt
		if arena == 3:   # planetary orbit: gentle pull toward the planet at the centre
			var dc := Vector2(W / 2, hh) - p.pos
			p.vel += dc.normalized() * 2600.0 / maxf(120.0, dc.length()) * pdt
		p.pos += step_v
		# walls
		var bnc := p.bounce > 0 or (mode == "chaos" and chaos_mod == "bounce")
		if p.pos.x < p.r or p.pos.x > W - p.r:
			if bnc and p.kind != "meteor":
				p.vel.x = -p.vel.x
				p.pos.x = clampf(p.pos.x, p.r, W - p.r)
				if p.bounce > 0: p.bounce -= 1
				ev({"e": "bounce", "x": p.pos.x, "y": p.pos.y})
				if p.data.has("splinter") and projs.size() < 260:   # Splinter Rounds: a second shard on every bounce
					var q := Traits._copy(p)
					q.vel = p.vel.rotated(0.35 if p.vel.x > 0.0 else -0.35)
					q.dmg = p.dmg * 0.6
					q.bounce = 0
					spawn(q)
			elif p.kind == "meteor":
				if p.pos.x < -60 or p.pos.x > W + 60: p.dead = true
			else:
				p.dead = true
				continue
		if p.pos.y < -40 or p.pos.y > hh * 2 + 40:
			if bnc and p.kind != "meteor" and p.bounce > 0:
				p.vel.y = -p.vel.y; p.bounce -= 1
			else:
				p.dead = true
				continue
		# obstacles
		for o in obstacles:
			if o.has("wall"):
				if Rect2(o.x, o.y, o.w, o.h).grow(p.r).has_point(p.pos) and p.kind != "wave":
					p.dead = true
					ev({"e": "spark", "x": p.pos.x, "y": p.pos.y})
					break
			elif p.pos.distance_to(Vector2(o.x, o.y)) < o.r + p.r and p.kind != "wave":
				p.dead = true
				ev({"e": "spark", "x": p.pos.x, "y": p.pos.y})
				break
		if p.dead: continue
		_hit_ships(p)
	projs = projs.filter(func(p: Proj) -> bool: return not p.dead)

func _nearest_enemy(team: int, at: Vector2) -> ShipState:
	var best: ShipState = null
	var bd := INF
	for s in ships:
		if not s.alive or allied(s.team, team): continue
		var d := s.pos.distance_squared_to(at)
		if d < bd:
			bd = d; best = s
	return best

func _hit_ships(p: Proj) -> void:
	for s in ships:
		if not s.alive or allied(s.team, p.team) or p.hit_ids.has(s.id): continue
		var rr := s.radius() * 0.8 + p.r
		if p.pos.distance_squared_to(s.pos) < rr * rr:
			damage(s, p.dmg, p.owner, p.pos)
			if p.slow > 0.0:
				s.status["slow"] = maxf(s.status.get("slow", 0.0), 1.2)
			if not p.data.is_empty():
				Traits.on_hit(self, p, s)
				Ultimates2.on_hit(self, p, s)
			if p.pierce > 0:
				p.pierce -= 1
				p.hit_ids[s.id] = true
			else:
				p.dead = true
			return

## `reflected` marks damage sent back by a Reflector: it is never stored again (no endless ping-pong)
func damage(s: ShipState, amount: float, attacker_id: int, at: Vector2, reflected := false) -> void:
	if not s.alive or state != "play": return
	if s.has("invuln"): return
	var dmg := amount
	if s.team < 2: dmg = minf(dmg, s.max_hp * Balance.MAX_HIT)   # no one-shot kills of player ships
	if s.has("reflect") and not reflected and attacker_id != s.id:
		s.reflect_store[attacker_id] = float(s.reflect_store.get(attacker_id, 0.0)) + dmg
		ev({"e": "absorb", "x": at.x, "y": at.y, "s": s.id})
	s.hp -= dmg
	s.hit_flash = 0.12
	ev({"e": "hit", "x": at.x, "y": at.y, "s": s.id, "a": attacker_id, "d": snappedf(dmg, 0.1)})
	var a := ship_by_id(attacker_id)
	if a != null and a.team != s.team:
		a.damage_dealt += dmg
		if not a.charging:
			a.energy = minf(a.max_energy, a.energy + dmg * Balance.ENERGY_PER_DMG * float(a.def.stats.ult_rate) / 10.0)
	if s.hp <= 0.0:
		s.hp = 0.0
		s.alive = false
		ev({"e": "boom", "x": s.pos.x, "y": s.pos.y, "s": s.id, "big": s.ai != "drone"})
		if s.ai == "drone":
			kills += 1
			for pl in ships:
				if pl.team < 2 and pl.alive:
					pl.energy = minf(pl.max_energy, pl.energy + 12.0)

# ---------------------------------------------------------------- rounds
func _team_hp(list: Array) -> float:
	var hp := 0.0
	var mx := 0.0
	for x in list:
		hp += maxf(0.0, x.hp) if x.alive else 0.0
		mx += x.max_hp
	return hp / maxf(1.0, mx)

func _check_round() -> void:
	if mode == "training":
		var d := player(1)
		if d != null and d.hp < 9000: d.hp = 9999
		return
	if mode == "capture":
		TeamPlay.check_capture(self)
		return
	if mode in ["survival", "coop"]:
		var any_alive := false
		for s in ships:
			if s.team < 2 and s.alive: any_alive = true
		if not any_alive:
			state = "match_over"; winner = 2
			ev({"e": "match_over", "w": 2})
		return
	# a side is out when every ship of that team is destroyed (duel: one ship each, team battle: two)
	var ta := players_of(0)
	var tb := players_of(1)
	var a_dead := ta.filter(func(x): return x.alive).is_empty()
	var b_dead := tb.filter(func(x): return x.alive).is_empty()
	var timeout := round_time <= 0.0
	if not (a_dead or b_dead or timeout): return
	var w := -2
	if a_dead and not b_dead: w = 1
	elif b_dead and not a_dead: w = 0
	elif timeout and not a_dead and not b_dead:
		var fa := _team_hp(ta)
		var fb := _team_hp(tb)
		w = 0 if fa > fb + 0.001 else (1 if fb > fa + 0.001 else -2)
	if w >= 0: score[w] += 1
	winner = w
	if score[0] >= ROUNDS_TO_WIN or score[1] >= ROUNDS_TO_WIN:
		state = "match_over"
		winner = 0 if score[0] > score[1] else 1
		ev({"e": "match_over", "w": winner})
	else:
		state = "round_over"; state_t = 2.5
		ev({"e": "round_over", "w": w})

func _next_round() -> void:
	round_no += 1
	projs.clear(); zones.clear()
	ships = ships.filter(func(s: ShipState) -> bool: return s.decoy_of < 0 and s.ai != "drone")
	for s in ships:
		s.alive = true; s.hp = s.max_hp; s.status.clear(); s.charging = false; s.charge = 0.0
		s.revived = false; s.revive_p = 0.0; s.respawn_t = 0.0; s.reflect_store = {}; s.bomb_dmg = 0.0
		s.energy = s.max_energy * 0.3; s.ult_cd = 0.0
	_place_players()
	round_time = ROUND_TIME
	MatchEvents.reset(self)
	state = "countdown"; state_t = 2.0

# ---------------------------------------------------------------- network snapshot
const ZONE_KINDS := ["beam", "mirror", "sat", "well", "cloud", "hole", "turret", "sweep", "ring", "dark", "emp", "helix", "chain", "rail", "anomaly", "rift", "warp",
	"shell", "portal", "pillar", "siphon", "tether", "mark", "orbital", "grid", "pursuer", "stasis", "vortex", "rod", "pulse"]

func snapshot() -> Dictionary:
	var sh := []
	for s in ships:
		sh.append([s.id, s.idx, s.team, s.pos.x, s.pos.y, s.angle(), s.hp, s.max_hp, s.energy, s.max_energy, s.charge, s.flags(), s.ult_cd, s.alive, s.color_shift, s.decoy_of, s.aux()])
	var pr := PackedFloat32Array()
	pr.resize(projs.size() * 9)
	var i := 0
	for p in projs:
		pr[i] = p.id; pr[i + 1] = p.pos.x; pr[i + 2] = p.pos.y; pr[i + 3] = p.vel.x; pr[i + 4] = p.vel.y
		pr[i + 5] = p.r; pr[i + 6] = p.team; pr[i + 7] = p.col; pr[i + 8] = Proj_kind_code(p.kind) + (100 if p.ult else 0)
		i += 9
	var zs := []
	for z in zones:
		zs.append([ZONE_KINDS.find(z.k), z.x, z.y, z.get("r", 0.0), z.t, z.dur, z.team, z.get("a", 0.0), z.get("b", 0.0), z.get("col", 0)])
	return {"t": time, "sh": sh, "pr": pr, "zs": zs, "st": state, "stt": state_t, "rt": round_time, "rn": round_no,
		"sc": score.duplicate(), "w": winner, "hh": hh, "md": mode, "ar": arena, "wv": wave, "k": kills, "cm": chaos_mod, "ob": obstacles,
		"evk": ev_kind, "evp": ev_phase, "evt": ev_t, "evx": ev_pos.x, "evy": ev_pos.y,
		"cp": TeamPlay.snap_points(self) if mode == "capture" else [], "cs": [snappedf(cap_score[0], 0.1), snappedf(cap_score[1], 0.1)]}

const PROJ_KINDS := ["bolt", "orb", "heavy", "needle", "wave", "missile", "blade", "rail", "frag", "laser", "helix", "meteor", "drone", "mine",
	"net", "hook", "sticky", "jam", "invert", "bouncer"]
static func Proj_kind_code(k: String) -> int:
	var i := PROJ_KINDS.find(k)
	return maxi(0, i)
