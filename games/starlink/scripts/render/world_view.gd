class_name WorldView
extends Node2D
## Draws one view of the shared arena from snapshots. Used by the host, the client and single-device modes.
## The node's transform is the world->screen transform (Calib). Interpolates ships between snapshots and
## extrapolates projectiles, spawns particles from events, shakes, and applies darkness / cloak per viewer.

signal sound(name: String, pitch: float, vol: float)
signal vibrate(ms: int)

var viewer_team := 0
var interpolate := false
var base_xform := Transform2D.IDENTITY
var screen_size := Vector2(720, 1280)
var two_screen := false          # true = this device shows only its own half

var prev := {}                   # decoded snapshot
var cur := {}
var prev_t := 0.0
var cur_t := 0.0
var now := 0.0
var hh := 620.0
var arena := 0
var stars: Array = []
var blobs: Array = []
var rocks: Dictionary = {}
var particles: Array = []        # [pos, vel, life, max_life, color, size, kind]
var rings: Array = []            # [pos, r, grow, life, max_life, color, width]
var shake := 0.0
var flash := 0.0
var flash_col := Color.WHITE
var my_ship_id := -1
var cos_by_ship := {}           # ship id -> Cosmetics dict (visual only)
var trails := {}                # ship id -> PackedVector2Array of recent positions
var _last_st := ""
var override_pos := {}          # ship id -> position (client-side prediction of the own ship)
var hp_shown := {}               # ship id -> [shown fraction, ghost fraction] for smooth health bars
var bg_tex: Texture2D
var low := false                 # graphics quality LOW: fewer particles and glows

const MAX_PARTICLES := 700

func setup(p_viewer_team: int, p_interp: bool, p_arena: int, p_hh: float) -> void:
	viewer_team = p_viewer_team
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	low = Game.settings.get("quality", "high") == "low"
	interpolate = p_interp
	arena = p_arena
	hh = p_hh
	_make_background()

func set_view(xf: Transform2D, screen: Vector2, p_two_screen: bool) -> void:
	base_xform = xf
	screen_size = screen
	two_screen = p_two_screen
	transform = xf

# ---------------------------------------------------------------- snapshots
static func decode(s: Dictionary) -> Dictionary:
	var ships := {}
	for a in s.sh:
		ships[int(a[0])] = {"id": int(a[0]), "idx": int(a[1]), "team": int(a[2]), "pos": Vector2(a[3], a[4]), "ang": float(a[5]),
			"hp": float(a[6]), "mhp": float(a[7]), "en": float(a[8]), "men": float(a[9]), "ch": float(a[10]), "fl": int(a[11]),
			"cd": float(a[12]), "alive": bool(a[13]), "hue": float(a[14]), "decoy": int(a[15]), "aux": float(a[16]) if a.size() > 16 else 0.0}
	var projs := {}
	var pr: PackedFloat32Array = s.pr
	for i in range(0, pr.size() - 8, 9):
		var code := int(pr[i + 8])
		projs[int(pr[i])] = {"pos": Vector2(pr[i + 1], pr[i + 2]), "vel": Vector2(pr[i + 3], pr[i + 4]), "r": pr[i + 5],
			"team": int(pr[i + 6]), "col": int(pr[i + 7]), "kind": Sim.PROJ_KINDS[code % 100], "ult": code >= 100}
	var out := s.duplicate()
	out.ships = ships
	out.projs = projs
	return out

var _obstacles: Array = []
func push(snap: Dictionary) -> void:
	if not snap.has("ob"):
		# network snapshots leave out the static obstacles: rebuild them from the arena (same on every phone)
		if _obstacles.is_empty(): _obstacles = ArenaDB.obstacles(arena, Sim.W, float(snap.get("hh", hh)))
		snap["ob"] = _obstacles
	var d := decode(snap)
	if cur.is_empty() or not interpolate:
		prev = d
		prev_t = now
	else:
		prev = cur
		prev_t = cur_t
	cur = d
	cur_t = now
	var st := str(d.get("st", ""))
	if st == "countdown" and _last_st != "countdown":
		for sh in d.ships.values():
			if int(sh.team) < 2 and sh.alive: _spawn_fx(sh)
		trails.clear()
		if not cos_by_ship.is_empty(): sound.emit("spawn_warp", 1.0, 0.5)
	_last_st = st
	if hp_shown.size() > 48:   # forget bars of ships that no longer exist (survival drones)
		for k in hp_shown.keys():
			if not d.ships.has(k): hp_shown.erase(k)
	if absf(float(d.hh) - hh) > 0.5 or int(d.ar) != arena:
		hh = float(d.hh); arena = int(d.ar)
		_make_background()

var spectate_id := -1            # co-op: the partner this phone is watching (highlighted)
var team_rings := false         # team battle: a coloured ring under every ship (ally / enemy)
var my_id := -1                  # team battle: the own ship is found by id (two ships per team)

func my_ship() -> Dictionary:
	if cur.is_empty(): return {}
	if my_id > 0:
		return cur.ships.get(my_id, {})
	for s in cur.ships.values():
		if s.team == viewer_team and s.decoy < 0 and s.idx >= 0:
			return s
	return {}

func enemy_ship() -> Dictionary:
	if cur.is_empty(): return {}
	for s in cur.ships.values():
		if s.team != viewer_team and s.team < 2 and s.decoy < 0:
			return s
	return {}

# ---------------------------------------------------------------- events -> particles / sound
func handle_events(evs: Array) -> void:
	var me := my_ship()
	for e in evs:
		match e.e:
			"fire":
				var s := _ship(int(e.s))
				if not s.is_empty() and s.idx >= 0:
					_burst(Vector2(e.x, e.y) + Vector2.from_angle(s.ang) * 20.0, Art.palette(s.idx, s.hue).glow, 3, 120.0, 0.18, 2.0)
				if not s.is_empty() and s.team < 2 and s.decoy < 0:
					sound.emit("fire_" + str(e.k), 1.0 + randf_range(-0.05, 0.05), 0.55 if s.team == viewer_team else 0.35)
			"hit":
				var s := _ship(int(e.s))
				var col := Color.WHITE
				if not s.is_empty(): col = Art.palette(s.idx, s.hue).glow
				var atk := _ship(int(e.get("a", -1)))
				if not atk.is_empty(): col = Art.palette(atk.idx, atk.hue).glow
				_hit_fx(Vector2(e.x, e.y), col, str(cos_by_ship.get(int(e.get("a", -1)), {}).get("hit", "sparks")))
				if not me.is_empty() and int(e.s) == me.id:
					shake = minf(shake + 0.25, 1.0)
					flash = 0.25; flash_col = Color(1, 0.2, 0.2)
					vibrate.emit(25)
					sound.emit("hurt", 1.0, 0.8)
				else:
					sound.emit("hit", randf_range(0.9, 1.15), 0.5)
			"boom":
				var s := _ship(int(e.s))
				var col := Color(1, 0.6, 0.2)
				if not s.is_empty(): col = Art.palette(s.idx, s.hue).glow
				var big: bool = e.big
				var style := str(cos_by_ship.get(int(e.s), {}).get("death", "classic")) if big else "classic"
				_death_fx(Vector2(e.x, e.y), col, big, style)
				shake = minf(shake + (0.8 if big else 0.2), 1.0)
				sound.emit("explode_big" if big else "explode", 1.0, 1.0 if big else 0.6)
				if big: vibrate.emit(120)
			"spark", "reflect", "bounce":
				_burst(Vector2(e.x, e.y), Color(0.7, 0.9, 1), 5, 200.0, 0.25, 2.0)
				if e.e != "bounce": sound.emit("deflect", randf_range(0.9, 1.2), 0.45)
			"ult":
				var s := _ship(int(e.s))
				var col := Color.WHITE
				if not s.is_empty(): col = Art.palette(s.idx, s.hue).glow
				var p: float = e.p
				rings.append([Vector2(e.x, e.y), 20.0, 700.0 * p, 0.5, 0.5, col, 8.0 * p])
				_burst(Vector2(e.x, e.y), col, int(30 * p), 380.0, 0.7, 3.5)
				shake = minf(shake + 0.35 * p, 1.0)
				flash = 0.18 * p; flash_col = col
				sound.emit("ult_" + str(e.u), 1.0, 1.0)
				if str(e.u) in ["mirror", "bulwark", "satellites", "reflect"]: sound.emit("shield", 1.0, 0.7)
				if not s.is_empty() and s.team == viewer_team: vibrate.emit(60)
			"absorb":    # a hit soaked into a Reflector shell
				_burst(Vector2(e.x, e.y), Color(1, 1, 1), 4, 140.0, 0.2, 2.0)
				sound.emit("reflect_absorb", randf_range(0.9, 1.2), 0.5)
			"payback":   # the Reflector releases its stored damage
				var s := _ship(int(e.s))
				var col := Color.WHITE
				if not s.is_empty(): col = Art.palette(s.idx, s.hue).glow
				var k2 := clampf(float(e.get("d", 0.0)) / 60.0, 0.2, 1.0)
				rings.append([Vector2(e.x, e.y), 30.0, 1400.0, 0.7, 0.7, col, 14.0 * k2 + 4.0])
				rings.append([Vector2(e.x, e.y), 10.0, 900.0, 0.5, 0.5, Color.WHITE, 5.0])
				_burst(Vector2(e.x, e.y), col, int(20 + 40 * k2), 520.0, 0.8, 4.0)
				shake = minf(shake + 0.5 * k2, 1.0)
				flash = 0.3 * k2; flash_col = col
				sound.emit("reflect_release", 1.0, 1.0)
			"charge":
				sound.emit("charge", 1.0, 0.7)
			"fizzle":
				sound.emit("fizzle", 1.0, 0.6)
			"go":
				sound.emit("go", 1.0, 0.9)
			"round_over":
				sound.emit("round", 1.0, 0.9)
			"wave":
				sound.emit("wave", 1.0, 0.8)
			"chaos":
				flash = 0.3; flash_col = Color(1, 0.3, 0.9)
				sound.emit("chaos", 1.0, 0.8)
			"event_warn":
				sound.emit("event_warn", 1.0, 0.8)
			"capture":
				var o := int(e.get("o", -1))
				rings.append([Vector2(e.x, e.y), 40.0, 260.0, 0.6, 0.6, UIK.CYAN if o == viewer_team else (Color(1, 0.3, 0.38) if o >= 0 else Color.WHITE), 6.0])
				sound.emit("event_start" if o >= 0 else "deflect", 1.2, 0.7)
			"revive":
				rings.append([Vector2(e.x, e.y), 10.0, 200.0, 0.5, 0.5, UIK.GREEN, 5.0])
				_burst(Vector2(e.x, e.y), UIK.GREEN, 18, 260.0, 0.6, 3.0)
				sound.emit("ult_ready", 1.0, 0.8)
			"event_start":
				flash = 0.25; flash_col = Color(0.6, 0.4, 1.0)
				shake = minf(shake + 0.2, 1.0)
				sound.emit("event_start", 1.0, 0.9)

func _ship(id: int) -> Dictionary:
	if cur.is_empty(): return {}
	return cur.ships.get(id, {})

## cosmetic hit effects (chosen by the shooter)
func _hit_fx(at: Vector2, col: Color, style: String) -> void:
	match style:
		"rings": rings.append([at, 4.0, 160.0, 0.3, 0.3, col, 3.0])
		"stars":
			for k in 5:
				var v := Vector2.from_angle(k * TAU / 5.0 + randf()) * 180.0
				particles.append([at, v, 0.4, 0.4, Color.WHITE.lerp(col, 0.4), 3.5])
		"pixels":
			for k in 8:
				particles.append([at, Vector2(randf_range(-160, 160), randf_range(-160, 160)), 0.35, 0.35, col, 2.0])
		_: _burst(at, col, 6, 220.0, 0.35, 2.5)

## cosmetic destruction effects (chosen by the destroyed ship)
func _death_fx(at: Vector2, col: Color, big: bool, style: String) -> void:
	match style:
		"shatter":
			for k in 22:
				var v := Vector2.from_angle(randf() * TAU) * randf_range(120, 420)
				particles.append([at, v, 1.1, 1.1, col.lerp(Color.WHITE, randf() * 0.5), randf_range(3.0, 6.0)])
			rings.append([at, 10.0, 300.0, 0.4, 0.4, Color.WHITE, 3.0])
		"supernova":
			_burst(at, Color.WHITE, 30, 650.0, 0.8, 3.0)
			_burst(at, col, 50, 380.0, 1.4, 4.5)
			for k in 3: rings.append([at, 10.0 + k * 30.0, 600.0 - k * 120.0, 0.9, 0.9, col if k != 1 else Color.WHITE, 7.0])
			flash = 0.3; flash_col = col
		_:
			_burst(at, col, 60 if big else 18, 420.0 if big else 260.0, 1.2 if big else 0.6, 4.0 if big else 3.0)
			_burst(at, Color.WHITE, 20 if big else 6, 600.0, 0.5, 2.0)
			rings.append([at, 10.0, 520.0 if big else 260.0, 0.6, 0.6, col, 5.0])

## cosmetic spawn effects at the start of every round
func _spawn_fx(s: Dictionary) -> void:
	var at: Vector2 = s.pos
	var col = Art.palette(int(s.idx), float(s.hue)).glow
	match str(cos_by_ship.get(int(s.id), {}).get("spawn", "warp")):
		"ring": for k in 2: rings.append([at, 70.0 - k * 30.0, -90.0, 0.7, 0.7, col, 4.0])
		"flash":
			_burst(at, Color.WHITE, 16, 300.0, 0.5, 3.0)
			rings.append([at, 6.0, 400.0, 0.35, 0.35, Color.WHITE, 6.0])
		_:
			for k in 14:
				var v := Vector2.from_angle(k * TAU / 14.0) * 260.0
				particles.append([at + v * 0.35, -v, 0.35, 0.35, col, 3.0])

func _burst(at: Vector2, col: Color, n: int, spd: float, life: float, size: float) -> void:
	for i in n:
		if particles.size() >= (250 if low else MAX_PARTICLES): particles.pop_front()
		var v := Vector2.from_angle(randf() * TAU) * spd * randf_range(0.2, 1.0)
		var l := life * randf_range(0.5, 1.0)
		particles.append([at, v, l, l, col, size * randf_range(0.6, 1.3)])

# ---------------------------------------------------------------- update
func _process(dt: float) -> void:
	now += dt
	for p in particles:
		p[0] += p[1] * dt
		p[1] *= 0.93
		p[2] -= dt
	particles = particles.filter(func(p): return p[2] > 0.0)
	for r in rings:
		r[1] += r[2] * dt
		r[3] -= dt
	rings = rings.filter(func(r): return r[3] > 0.0)
	shake = maxf(0.0, shake - dt * 1.8)
	flash = maxf(0.0, flash - dt)
	var xf := base_xform
	if shake > 0.0 and Game.settings.get("shake", true):
		var amt := shake * shake * 14.0
		xf.origin += Vector2(randf_range(-amt, amt), randf_range(-amt, amt))
	transform = xf
	queue_redraw()

# ---------------------------------------------------------------- background
func _make_background() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1000 + arena
	stars.clear(); blobs.clear()
	var h := hh * 2.0
	var pal := Backdrop.palette(arena)
	var n := 40 if low else 110
	for i in n:
		stars.append([Vector2(rng.randf_range(-60, Sim.W + 60), rng.randf_range(-60, h + 60)), rng.randf_range(0.6, 2.0), rng.randf_range(0.25, 0.9), rng.randf() * TAU])
	# glowing bokeh dots in the accent colours (like floating lights)
	for i in (6 if low else 16):
		blobs.append([Vector2(rng.randf_range(0, Sim.W), rng.randf_range(0, h)), rng.randf_range(3.0, 7.0), pal[5] if i % 3 else pal[2], rng.randf() * TAU])
	bg_tex = Backdrop.texture(arena, not low)
	rocks.clear()

func _rock_poly(o: Dictionary) -> PackedVector2Array:
	var key := "%d_%d" % [int(o.x), int(o.y)]
	if rocks.has(key): return rocks[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var pts := PackedVector2Array()
	for k in 11:
		pts.append(Vector2(o.x, o.y) + Vector2.from_angle(TAU * k / 11.0) * float(o.r) * rng.randf_range(0.82, 1.08))
	rocks[key] = pts
	return pts

func _draw() -> void:
	var a: Dictionary = ArenaDB.get_arena(arena)
	var h := hh * 2.0
	var world_rect := Rect2(-400, -400, Sim.W + 800, h + 800)
	var pal := Backdrop.palette(arena)
	draw_rect(world_rect, pal[1])
	if bg_tex: draw_texture_rect(bg_tex, Rect2(-60, -60, Sim.W + 120, h + 120), false)
	for b in blobs:
		var pulse: float = 0.6 + 0.4 * sin(now * 1.3 + b[3])
		var bp: Vector2 = b[0] + Vector2(sin(now * 0.3 + b[3]) * 10.0, 0)
		if not low: draw_circle(bp, b[1] * 2.6, Color(b[2], 0.10 * pulse))
		draw_circle(bp, b[1], Color(b[2], 0.55 * pulse))
		draw_circle(bp, b[1] * 0.45, Color(1, 1, 1, 0.7 * pulse))
	for s in stars:
		var tw: float = 0.55 + 0.45 * sin(now * 1.7 + s[3])
		var p: Vector2 = s[0] + Vector2(0, fposmod(now * 6.0 * s[1], 1.0))
		draw_circle(p, s[1], Color(1, 1, 1, s[2] * tw))
	if arena == 3:   # planet in the middle bends shots
		var c := Vector2(Sim.W / 2.0, hh)
		for k in (2 if low else 5): draw_circle(c, 120.0 + k * 26.0, Color(a.b, 0.06))
		draw_circle(c, 95.0, Color(pal[4], 1.0))
		draw_circle(c + Vector2(-22, -22), 60.0, Color(1, 1, 1, 0.08))
		draw_arc(c, 95.0, 0, TAU, 48, Color(a.b, 0.9), 3.0)
		draw_arc(c, 150.0, 0, TAU, 64, Color(a.b, 0.25), 2.0)
	# arena edge and the centre gate
	draw_rect(Rect2(0, 0, Sim.W, h), Color(pal[5], 0.35), false, 2.0)
	var gate := Color(a.b, 0.25 + 0.15 * sin(now * 3.0))
	draw_line(Vector2(0, hh), Vector2(Sim.W, hh), gate, 3.0)
	for k in 12:
		var x := fposmod(now * 60.0 + k * 60.0, Sim.W)
		draw_line(Vector2(x, hh - 3), Vector2(x + 18, hh - 3), Color(a.b, 0.35), 2.0)
	# obstacles
	if not cur.is_empty():
		for o in cur.ob:
			if o.get("wall", false):
				var r := Rect2(o.x - o.w / 2.0, o.y - o.h / 2.0, o.w, o.h)
				draw_rect(r, Color(a.a, 1.0))
				draw_rect(r, Color(a.b, 0.9), false, 2.0)
				for k in int(o.w / 24.0):
					draw_line(Vector2(r.position.x + 12 + k * 24, r.position.y + 4), Vector2(r.position.x + 12 + k * 24, r.end.y - 4), Color(a.b, 0.25), 1.0)
			else:
				var pts := _rock_poly(o)
				draw_colored_polygon(pts, Color(a.a, 1.0))
				var cl := pts.duplicate(); cl.append(pts[0])
				draw_polyline(cl, Color(a.b, 0.8), 2.0)
	if cur.is_empty(): return
	var alpha := 1.0
	if interpolate:
		alpha = clampf((now - cur_t) / maxf(0.016, cur_t - prev_t), 0.0, 1.0)
	if blackout():
		# lights out: the arena goes dark, but ships, shots and points stay lit so nobody plays blind
		draw_rect(Rect2(-400, -400, Sim.W + 800, h + 800), Color(0, 0, 0, 0.8))
		draw_line(Vector2(0, hh), Vector2(Sim.W, hh), Color(a.b, 0.35), 2.0)
	_draw_capture()
	_draw_zones(cur.zs)
	_draw_projs(alpha)
	_draw_ships(alpha)
	for r in rings:
		var f: float = r[3] / r[4]
		draw_arc(r[0], r[1], 0, TAU, 48, Color(r[5], f * 0.8), r[6] * f + 1.0)
	for p in particles:
		var f: float = p[2] / p[3]
		draw_circle(p[0], p[5] * (0.4 + f), Color(p[4], f))
	_draw_overlays()

func blackout() -> bool:
	return not cur.is_empty() and str(cur.get("evk", "")) == "blackout" and str(cur.get("evp", "")) == "active"

## capture points: a ring per point, filled toward the team that is taking it, letter A/B/C
func _draw_capture() -> void:
	var cps: Array = cur.get("cp", [])
	for i in cps.size():
		var cp: Array = cps[i]
		var c := Vector2(cp[0], cp[1])
		var r: float = cp[2]
		var prog: float = cp[3]
		var owner: int = int(cp[4])
		var t0 := Color(UIK.CYAN) if viewer_team == 0 else Color(1.0, 0.3, 0.38)   # team 0 colour as this phone sees it
		var t1 := Color(1.0, 0.3, 0.38) if viewer_team == 0 else Color(UIK.CYAN)
		var oc: Color = Color(1, 1, 1, 0.5) if owner < 0 else (t0 if owner == 0 else t1)
		draw_circle(c, r, Color(oc, 0.10 + (0.06 * sin(now * 3.0) if owner >= 0 else 0.0)))
		draw_arc(c, r, 0, TAU, 48, Color(oc, 0.8), 3.0)
		# control progress arc (toward team 0 = clockwise, team 1 = counter-clockwise)
		if absf(prog) > 0.01:
			var pc := t0 if prog > 0.0 else t1
			draw_arc(c, r - 8.0, -PI / 2.0, -PI / 2.0 + TAU * prog, 40, pc, 6.0)
		var letter := "ABC"[i] if i < 3 else str(i + 1)
		var f: Font = UIK.heavy_font
		var w := f.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
		draw_set_transform(c, 0.0 if viewer_team != 1 else PI, Vector2.ONE)
		draw_string(f, Vector2(-w / 2.0, 12), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(oc, 0.9))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _zone_col(z: Array) -> Color:
	var idx := int(z[9])
	return Art.palette(idx, 0.0).glow

func _draw_zones(zs: Array) -> void:
	for z in zs:
		var k: String = Sim.ZONE_KINDS[int(z[0])] if int(z[0]) >= 0 else ""
		var c := Vector2(z[1], z[2])
		var r := float(z[3])
		var t := float(z[4])
		var dur := maxf(0.001, float(z[5]))
		var life := t / dur
		var col := _zone_col(z)
		var mine := int(z[6]) == viewer_team
		match k:
			"beam":
				var d := Vector2.from_angle(float(z[7]))
				var end := c + d * 2600.0
				draw_line(c, end, Color(col, 0.25), r * 2.4)
				draw_line(c, end, Color(col, 0.7), r * 1.2)
				draw_line(c, end, Color(1, 1, 1, 0.9), r * 0.4)
			"sweep":
				for ang in [float(z[7]), float(z[8])]:
					var end := c + Vector2.from_angle(ang) * 2600.0
					draw_line(c, end, Color(col, 0.35), r * 2.0)
					draw_line(c, end, Color(1, 1, 1, 0.85), r * 0.5)
			"rail":
				var end := Vector2(z[7], z[8])
				draw_line(c, end, Color(col, 0.4 * life), 26.0 * life)
				draw_line(c, end, Color(1, 1, 1, life), 6.0 * life)
			"chain":
				var end := Vector2(z[7], z[8])
				var pts := PackedVector2Array([c])
				for i in range(1, 8):
					pts.append(c.lerp(end, i / 8.0) + Vector2(randf_range(-12, 12), randf_range(-12, 12)))
				pts.append(end)
				draw_polyline(pts, Color(col, life), 4.0)
				draw_polyline(pts, Color(1, 1, 1, life), 1.5)
			"mirror":    # mirror wall: silver pane with a moving sheen
				var a := float(z[7])
				var front := c + Vector2.from_angle(a) * 50.0
				var side := Vector2.from_angle(a + PI / 2) * r * 0.75
				draw_line(front - side, front + side, Color(col, 0.3), 18.0)
				draw_line(front - side, front + side, Color(0.85, 0.95, 1.0, 0.9), 5.0)
				var sh := fposmod(now * 1.4, 1.0)
				draw_line(front - side + side * 2.0 * sh, front - side + side * 2.0 * minf(1.0, sh + 0.15), Color.WHITE, 7.0)
			"shell":     # Reflector shell: brighter, thicker and faster the more damage it holds
				var stored := float(z[7])
				var k2 := clampf(stored / 60.0, 0.0, 1.0)
				var pulse := 1.0 + (0.04 + 0.08 * k2) * sin(now * (6.0 + 14.0 * k2))
				var rr := r * pulse
				draw_circle(c, rr, Color(col, 0.08 + 0.22 * k2))
				var hexp := PackedVector2Array()
				for i in 7: hexp.append(c + Vector2.from_angle(TAU * i / 6.0 + now * (0.8 + 2.5 * k2)) * rr)
				draw_polyline(hexp, Color(col.lerp(Color.WHITE, 0.4 * k2), 0.6 + 0.4 * k2), 2.5 + 4.0 * k2)
				draw_arc(c, rr + 6.0, 0, TAU, 36, Color(1, 1, 1, 0.15 + 0.45 * k2), 1.5 + 2.0 * k2)
				for i in int(3 + 9 * k2):      # stored energy crackles around the hull
					var a0 := now * 5.0 + i * 2.39
					var p0 := c + Vector2.from_angle(a0) * rr * 0.55
					draw_line(p0, c + Vector2.from_angle(a0 + 0.5) * rr * 0.95, Color(1, 1, 1, 0.35 + 0.5 * k2), 1.5)
				if life < 0.25:                # about to release: warning flicker
					draw_arc(c, rr + 14.0, 0, TAU, 36, Color(1, 0.3, 0.3, 0.6 * (1.0 if int(now * 16.0) % 2 == 0 else 0.3)), 3.0)
			"portal":
				for pp in [c, Vector2(z[7], z[8])]:
					for i in 3:
						var rr2 := r * (0.5 + 0.25 * i) + 3.0 * sin(now * 6.0 + i)
						draw_arc(pp, rr2, now * (2.0 + i), now * (2.0 + i) + 4.6, 28, Color(col, 0.75 - i * 0.2), 3.0)
					draw_circle(pp, r * 0.42, Color(0.05, 0.0, 0.1, 0.85))
			"pillar":
				var hpf := float(z[7])
				var cr := PackedVector2Array()
				for i in 6: cr.append(c + Vector2.from_angle(TAU * i / 6.0 + PI / 6.0) * r)
				draw_colored_polygon(cr, Color(col.darkened(0.3), 0.55 + 0.35 * hpf))
				cr.append(cr[0])
				draw_polyline(cr, Color(1, 1, 1, 0.85), 2.5)
				if hpf < 0.5:
					draw_line(c + Vector2(-r * 0.5, -r * 0.4), c + Vector2(r * 0.3, r * 0.5), Color(1, 1, 1, 0.8), 2.0)
			"siphon":
				var d := Vector2.from_angle(float(z[7]))
				var end := c + d * 2600.0
				var n2 := d.orthogonal()
				var pts := PackedVector2Array()
				for i in 40:
					var f := float(i) / 39.0
					pts.append(c.lerp(end, f) + n2 * sin(f * 80.0 - now * 18.0) * r)
				draw_line(c, end, Color(col, 0.2), r * 2.4)
				draw_polyline(pts, Color(0.4, 1.0, 0.6, 0.9), 3.0)
			"tether":
				var end := Vector2(z[7], z[8])
				var pts := PackedVector2Array()
				for i in 13:
					var f := float(i) / 12.0
					pts.append(c.lerp(end, f) + (end - c).orthogonal().normalized() * sin(f * PI) * 18.0 * sin(now * 9.0))
				draw_polyline(pts, Color(col, 0.5), 9.0)
				draw_polyline(pts, Color(1, 1, 1, 0.9), 2.5)
				for i in 4:
					draw_circle(c.lerp(end, fposmod(now * 1.5 + i * 0.25, 1.0)), 4.0, Color.WHITE)
			"mark":
				var fuse := clampf(1.0 - life, 0.0, 1.0)
				draw_circle(c, r, Color(1, 0.25, 0.3, 0.08 + 0.2 * fuse))
				draw_arc(c, r, 0, TAU, 32, Color(1, 0.3, 0.35, 0.9), 2.5)
				draw_arc(c, r * (1.0 - fuse), 0, TAU, 32, Color(1, 1, 1, 0.8), 2.0)
				draw_line(c - Vector2(10, 0), c + Vector2(10, 0), Color(1, 0.4, 0.4), 2.0)
				draw_line(c - Vector2(0, 10), c + Vector2(0, 10), Color(1, 0.4, 0.4), 2.0)
			"orbital":
				var locked := float(z[7]) > 0.5
				var oc := Color(1, 0.25, 0.25) if locked else Color(1, 0.85, 0.3)
				draw_circle(c, r, Color(oc, 0.1 if not locked else 0.18 + 0.1 * sin(now * 30.0)))
				draw_arc(c, r, now * 2.0, now * 2.0 + TAU, 40, Color(oc, 0.9), 3.0)
				for i in 4:
					var a := now * 1.5 + i * PI / 2.0
					draw_line(c + Vector2.from_angle(a) * r * 0.55, c + Vector2.from_angle(a) * r * 1.15, oc, 3.0)
			"grid":
				var burning := float(z[8]) > 0.5
				for ln in Ultimates2.grid_lines(cur.get("hh", 600.0), int(z[6]), float(z[7])):
					var y: float = ln[0]
					var gx: float = ln[1]
					var lc := Color(1, 0.2, 0.3, 0.95) if burning else Color(1, 0.6, 0.6, 0.35 + 0.3 * sin(now * 20.0))
					var w := 5.0 if burning else 2.0
					draw_line(Vector2(0, y), Vector2(gx - 70.0, y), lc, w)
					draw_line(Vector2(gx + 70.0, y), Vector2(Sim.W, y), lc, w)
					if burning:
						draw_line(Vector2(0, y), Vector2(gx - 70.0, y), Color(1, 1, 1, 0.8), 1.5)
						draw_line(Vector2(gx + 70.0, y), Vector2(Sim.W, y), Color(1, 1, 1, 0.8), 1.5)
			"pursuer":
				var a := float(z[7])
				var tri := PackedVector2Array([c + Vector2.from_angle(a) * 16.0, c + Vector2.from_angle(a + 2.5) * 11.0, c + Vector2.from_angle(a - 2.5) * 11.0])
				draw_circle(c, 18.0, Color(col, 0.2))
				draw_colored_polygon(tri, col)
				draw_arc(c, 13.0, now * 6.0, now * 6.0 + 4.0, 16, Color.WHITE, 2.0)
			"stasis":
				draw_circle(c, r, Color(0.45, 0.75, 1.0, 0.10))
				for i in 3:
					var rr2 := r * (0.4 + 0.3 * i)
					draw_arc(c, rr2, now * 0.3 * (i + 1), now * 0.3 * (i + 1) + 5.0, 36, Color(0.6, 0.85, 1.0, 0.45), 2.0)
				for i in 12:
					var a := TAU * i / 12.0
					draw_line(c + Vector2.from_angle(a) * r * 0.92, c + Vector2.from_angle(a) * r, Color(1, 1, 1, 0.6), 2.0)
			"vortex":
				var spin := float(z[7])
				for i in 6:
					var a := spin + i * TAU / 6.0
					draw_arc(c, r * (0.3 + 0.12 * i), a, a + 2.2, 24, Color(col, 0.55 - i * 0.06), 3.0)
				draw_circle(c, 16.0, Color(0, 0, 0, 0.8))
				draw_arc(c, 16.0, 0, TAU, 20, Color.WHITE, 2.0)
			"rod":
				draw_line(c + Vector2(0, 18), c - Vector2(0, 26), Color(0.85, 0.9, 1.0), 4.0)
				draw_circle(c - Vector2(0, 26), 6.0 + 2.0 * sin(now * 20.0), Color(0.7, 0.9, 1.0))
				draw_arc(c, r, 0, TAU, 32, Color(0.7, 0.9, 1.0, 0.25), 1.5)
			"sat":
				for i in 3:
					var sp := c + Vector2.from_angle(float(z[7]) + TAU * i / 3.0) * r
					draw_circle(sp, 13.0, Color(col, 0.3))
					draw_circle(sp, 7.0, col)
					draw_circle(sp, 3.0, Color.WHITE)
				draw_arc(c, r, 0, TAU, 40, Color(col, 0.2), 1.5)
			"well":
				for i in 4:
					var rr := r * fposmod(1.0 - now * 0.8 - i * 0.25, 1.0)
					draw_arc(c, rr, 0, TAU, 32, Color(col, 0.5), 2.0)
				draw_circle(c, 14.0, Color(0, 0, 0))
				draw_arc(c, 14.0, 0, TAU, 24, col, 3.0)
			"hole":
				draw_circle(c, r * 1.4, Color(col, 0.1))
				for i in 5:
					var a := now * 4.0 + i * TAU / 5.0
					draw_arc(c, r * (0.5 + 0.1 * i), a, a + 2.0, 20, Color(col, 0.6), 3.0)
				draw_circle(c, r * 0.45, Color(0, 0, 0))
				draw_arc(c, r * 0.45, 0, TAU, 32, Color(1, 1, 1, 0.8), 2.0)
			"cloud":
				for i in 6:
					var o := Vector2.from_angle(i * 1.1 + now * 0.3) * r * 0.35
					draw_circle(c + o, r * 0.7, Color(col, 0.07))
				draw_arc(c, r, 0, TAU, 40, Color(col, 0.35), 2.0)
			"turret":
				draw_circle(c, 14.0, Color(col, 0.35))
				draw_rect(Rect2(c - Vector2(8, 8), Vector2(16, 16)), col)
				draw_line(c, c + Vector2.from_angle(float(z[7])) * 20.0, Color.WHITE, 3.0)
			"ring":
				draw_arc(c, r, 0, TAU, 64, Color(col, life), 10.0 * life + 2.0)
			"emp":
				draw_arc(c, r, 0, TAU, 64, Color(0.6, 0.9, 1.0, life), 6.0)
				draw_arc(c, r * 0.9, 0, TAU, 64, Color(1, 1, 1, life * 0.5), 2.0)
			"helix":
				pass
			"anomaly":   # gravity anomaly: inward spiralling rings
				for i in 5:
					var rr := r * fposmod(1.0 - now * 0.5 - i * 0.2, 1.0)
					draw_arc(c, rr, now * 2.0 + i, now * 2.0 + i + 4.5, 28, Color(0.6, 0.4, 1.0, 0.55 * (1.0 - rr / r)), 3.0)
				draw_circle(c, 18.0, Color(0.15, 0.05, 0.3))
				draw_arc(c, r, 0, TAU, 48, Color(0.7, 0.5, 1.0, 0.25), 2.0)
			"rift":      # energy rift: crackling gold zone
				draw_circle(c, r, Color(1.0, 0.8, 0.2, 0.08 + 0.04 * sin(now * 8.0)))
				draw_arc(c, r, 0, TAU, 40, Color(1.0, 0.85, 0.3, 0.7), 3.0)
				for i in 6:
					var a0 := now * 3.0 + i * TAU / 6.0
					var p0 := c + Vector2.from_angle(a0) * r * 0.2
					var p1 := c + Vector2.from_angle(a0 + sin(now * 11.0 + i) * 0.4) * r * 0.95
					draw_line(p0, p0.lerp(p1, 0.5) + Vector2(randf_range(-8, 8), randf_range(-8, 8)), Color(1, 0.95, 0.6, 0.8), 2.0)
			"warp":      # space distortion: rippling lens
				for i in 4:
					var rr2 := r * (0.3 + 0.18 * i) + sin(now * 4.0 + i) * 8.0
					draw_arc(c, rr2, 0, TAU, 36, Color(0.3, 0.95, 1.0, 0.35 - i * 0.06), 2.5)
			"pulse":     # energy pulse event: a bright ring running out from the centre
				draw_arc(c, r, 0, TAU, 72, Color(0.5, 0.9, 1.0, 0.85), 8.0)
				draw_arc(c, r - 14.0, 0, TAU, 72, Color(1, 1, 1, 0.4), 3.0)
				draw_circle(c, 22.0 + 6.0 * sin(now * 8.0), Color(0.5, 0.9, 1.0, 0.5))
			"dark":
				if mine:
					draw_arc(c, 40.0 + 10.0 * sin(now * 6.0), 0, TAU, 32, Color(col, 0.5), 2.0)

func _draw_projs(alpha: float) -> void:
	var dt := clampf(now - cur_t, 0.0, 0.1) if interpolate else 0.0
	for id in cur.projs:
		var p: Dictionary = cur.projs[id]
		if not p.pos.is_finite() or not p.vel.is_finite(): continue
		var pos: Vector2 = p.pos + p.vel * dt
		var col: Color = Art.palette(p.col, 0.0).glow
		var r: float = p.r
		var sp: float = p.vel.length()
		var dir: Vector2 = p.vel / sp if sp > 1.0 else Vector2.UP
		var tail := pos - dir * minf(sp * 0.05, 46.0)
		if p.ult: draw_circle(pos, r * 3.0, Color(col, 0.18))
		match p.kind:
			"needle", "laser":
				draw_line(pos - dir * minf(sp * 0.07, 60.0), pos, Color(col, 0.5), r * 1.6)
				draw_line(pos - dir * minf(sp * 0.05, 40.0), pos, Color.WHITE, maxf(1.5, r * 0.6))
			"rail":
				draw_line(pos - dir * 80.0, pos, Color(col, 0.5), r * 2.0)
				draw_line(pos - dir * 70.0, pos, Color.WHITE, r * 0.8)
			"wave":
				var n := dir.orthogonal()
				draw_line(tail, pos, Color(col, 0.25), r * 2.0)
				var arc := PackedVector2Array()
				for i in 9:
					var f := (i / 8.0 - 0.5) * 2.0
					arc.append(pos + n * f * r * 2.2 - dir * f * f * r * 0.9)
				draw_polyline(arc, col, 3.0)
				draw_polyline(arc, Color(1, 1, 1, 0.7), 1.2)
			"missile":
				draw_line(tail - dir * 20.0, pos, Color(0.8, 0.8, 0.9, 0.25), 4.0)
				var n := dir.orthogonal()
				draw_colored_polygon(PackedVector2Array([pos + dir * r * 1.8, pos - dir * r + n * r, pos - dir * r - n * r]), col)
				draw_circle(pos - dir * r * 1.2, r * 0.7, Color(1, 0.8, 0.4))
			"blade":
				var a := now * 18.0 + float(id)
				for i in 3:
					var v := Vector2.from_angle(a + TAU * i / 3.0) * r * 1.6
					draw_colored_polygon(PackedVector2Array([pos + v, pos + v.rotated(2.4) * 0.35, pos + v.rotated(-2.4) * 0.35]), col)
				draw_circle(pos, r * 0.4, Color.WHITE)
			"heavy", "orb":
				draw_line(tail, pos, Color(col, 0.3), r * 1.5)
				draw_circle(pos, r * 1.6, Color(col, 0.3))
				draw_circle(pos, r, col)
				draw_circle(pos, r * 0.5, Color.WHITE)
			"frag":
				draw_rect(Rect2(pos - Vector2(r, r), Vector2(r, r) * 2.0), col)
			"helix":
				draw_colored_polygon(PackedVector2Array([pos + dir * r * 1.6, pos + dir.orthogonal() * r, pos - dir * r * 1.6, pos - dir.orthogonal() * r]), col)
				draw_circle(pos, r * 0.4, Color.WHITE)
			"mine":
				var spin := now * 3.0 + float(id)
				for k in 6:
					var v := Vector2.from_angle(spin + k * TAU / 6.0)
					draw_line(pos + v * r * 0.6, pos + v * r * 1.5, col, 3.0)
				draw_circle(pos, r, Color(0.15, 0.08, 0.2))
				draw_arc(pos, r, 0, TAU, 16, col, 3.0)
				draw_circle(pos, r * 0.35, Color(1, 0.3, 0.3) if int(now * 4.0) % 2 == 0 else Color.WHITE)
			"net":
				for i in 4:
					var a := now * 2.0 + i * PI / 4.0
					draw_line(pos - Vector2.from_angle(a) * r, pos + Vector2.from_angle(a) * r, Color(col, 0.9), 2.0)
				draw_arc(pos, r, 0, TAU, 20, Color(1, 1, 1, 0.8), 2.0)
			"hook":
				draw_line(pos - dir * 70.0, pos, Color(0.8, 0.8, 0.9, 0.6), 2.5)
				var n := dir.orthogonal()
				draw_polyline(PackedVector2Array([pos - dir * r + n * r, pos + dir * r, pos - dir * r - n * r]), Color.WHITE, 3.0)
			"sticky":
				draw_circle(pos, r * 1.3, Color(1, 0.3, 0.2, 0.35))
				draw_circle(pos, r, Color(0.2, 0.1, 0.1))
				draw_arc(pos, r, 0, TAU, 16, Color(1, 0.4, 0.3), 2.5)
				draw_circle(pos, 3.0, Color(1, 0.2, 0.2) if int(now * 8.0) % 2 == 0 else Color.WHITE)
			"jam":
				draw_line(tail, pos, Color(0.9, 0.9, 0.3, 0.4), r * 1.2)
				for i in 3:
					draw_line(pos + Vector2(randf_range(-r, r), randf_range(-r, r)), pos + Vector2(randf_range(-r, r), randf_range(-r, r)), Color(1, 1, 0.5), 1.5)
				draw_circle(pos, r * 0.6, Color.WHITE)
			"invert":
				var n := dir.orthogonal()
				for i in 2:
					var arc := PackedVector2Array()
					for k in 9:
						var f := (k / 8.0 - 0.5) * 2.0
						arc.append(pos + n * f * r * 1.6 + dir * (sin(f * 3.0 + now * 12.0 + i * PI) * 8.0))
					draw_polyline(arc, Color(0.9, 0.4, 1.0, 0.85) if i == 0 else Color(0.4, 1.0, 0.9, 0.85), 3.0)
			"bouncer":
				draw_circle(pos, r * 1.5, Color(col, 0.25))
				draw_circle(pos, r, col)
				draw_arc(pos, r * 0.7, now * 9.0, now * 9.0 + 4.0, 16, Color.WHITE, 3.0)
			"meteor":
				draw_line(pos - dir * 40.0, pos, Color(1, 0.5, 0.1, 0.4), r * 1.4)
				draw_circle(pos, r, Color(0.45, 0.32, 0.22))
				draw_arc(pos, r, 0, TAU, 16, Color(1, 0.6, 0.2), 2.0)
			_:
				draw_line(tail, pos, Color(col, 0.35), r * 1.8)
				draw_line(pos - dir * minf(sp * 0.025, 20.0), pos, col, r * 1.1)
				draw_circle(pos, r * 0.75, Color.WHITE)

func _draw_ships(alpha: float) -> void:
	var bo := blackout()
	for id in cur.ships:
		var s: Dictionary = cur.ships[id]
		if not s.pos.is_finite(): continue
		if not s.alive:
			_draw_wreck(s)
			continue
		var pos: Vector2 = s.pos
		var ang: float = s.ang
		if interpolate and prev.ships.has(id):
			var ps: Dictionary = prev.ships[id]
			if ps.pos.distance_to(pos) < 200.0:
				pos = ps.pos.lerp(s.pos, alpha)
				ang = lerp_angle(ps.ang, s.ang, alpha)
		if override_pos.has(id): pos = override_pos[id]
		var a := 1.0
		if s.decoy >= 0: a *= 0.92
		var sc := 1.0
		if cur.get("cm", "") == "giant" and s.team < 2: sc = 1.6
		var cos: Dictionary = cos_by_ship.get(id, {})
		_trail(id, pos, str(cos.get("trail", "none")), Art.palette(s.idx, s.hue).glow, a)
		if team_rings and s.team < 2 and s.decoy < 0 and a > 0.3:
			var rr: float = Art.def_for(s.idx).stats.radius + 12.0
			var tc: Color = UIK.GOLD if id == my_id else (UIK.CYAN if s.team == viewer_team else Color(1.0, 0.3, 0.38))
			draw_circle(pos, rr, Color(tc, 0.1 * a))
			draw_arc(pos, rr, 0, TAU, 32, Color(tc, 0.75 * a), 2.5)
		if id == spectate_id:
			var rr2: float = Art.def_for(s.idx).stats.radius + 16.0 + 3.0 * sin(now * 5.0)
			draw_arc(pos, rr2, 0, TAU, 32, Color(UIK.GOLD, 0.9), 3.0)
			draw_arc(pos, rr2 + 8.0, now * 2.0, now * 2.0 + 1.2, 12, Color(UIK.GOLD, 0.6), 3.0)
			draw_arc(pos, rr2 + 8.0, now * 2.0 + PI, now * 2.0 + PI + 1.2, 12, Color(UIK.GOLD, 0.6), 3.0)
		if bo and s.team < 2:
			draw_arc(pos, Art.def_for(s.idx).stats.radius + 8.0, 0, TAU, 28, Color(Art.palette(s.idx, s.hue).glow, 0.9), 2.5)
		Art.draw_ship(self, s.idx, s.hue, pos, ang, sc, now + id, s.fl, s.ch, a, 1.0, cos)
		if s.mhp < 5000.0 and a > 0.3:
			_health_bar(id, s, pos)

## a destroyed player ship in team modes: dim wreck with the revive / respawn progress
func _draw_wreck(s: Dictionary) -> void:
	if s.team > 1 or s.decoy >= 0 or s.idx < 0: return
	var md := str(cur.get("md", ""))
	if not md in ["team", "capture"]: return
	var pos: Vector2 = s.pos
	var r: float = Art.def_for(s.idx).stats.radius
	var aux: float = s.get("aux", 0.0)
	Art.draw_ship(self, s.idx, s.hue, pos, s.ang, 0.9, now, 0, 0.0, 0.25)
	if md == "team":
		draw_arc(pos, r + 16.0, 0, TAU, 32, Color(1, 1, 1, 0.25), 2.0)
		if aux > 0.0:
			draw_arc(pos, r + 16.0, -PI / 2.0, -PI / 2.0 + TAU * aux, 32, UIK.GREEN, 4.0)
		elif s.team == viewer_team:
			draw_arc(pos, TeamPlay.REVIVE_RANGE, now, now + 1.5, 20, Color(UIK.GREEN, 0.5), 2.0)   # "come here"
	else:
		var f: Font = UIK.heavy_font
		var txt := "%d" % ceili(aux) if aux > 0.0 else ""
		draw_set_transform(pos, 0.0 if viewer_team != 1 else PI, Vector2.ONE)
		draw_string(f, Vector2(-8, 10), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(1, 1, 1, 0.8))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## cosmetic movement trail (drawn under the ship; low graphics keeps it short)
func _trail(id: int, pos: Vector2, style: String, col: Color, a: float) -> void:
	if style == "none" or a < 0.3: return
	var tr: PackedVector2Array = trails.get(id, PackedVector2Array())
	if tr.is_empty() or tr[tr.size() - 1].distance_to(pos) > 6.0:
		tr.append(pos)
		if tr.size() > (8 if low else 16): tr.remove_at(0)
		trails[id] = tr
	var n := tr.size()
	if n < 2: return
	match style:
		"line":
			for i in range(1, n):
				draw_line(tr[i - 1], tr[i], Color(col, 0.5 * float(i) / n * a), 1.0 + 3.0 * float(i) / n)
		"ribbon":
			for i in range(1, n):
				draw_line(tr[i - 1], tr[i], Color(col.lerp(Color.WHITE, 0.3), 0.35 * float(i) / n * a), 2.0 + 9.0 * float(i) / n)
		"dots":
			for i in n: draw_circle(tr[i], 1.5 + 2.5 * float(i) / n, Color(col, 0.6 * float(i) / n * a))
		"sparks":
			for i in n:
				var j := Vector2(sin(now * 30.0 + i * 1.7), cos(now * 27.0 + i)) * 4.0
				draw_circle(tr[i] + j, 1.2 + 1.5 * float(i) / n, Color(Color.WHITE.lerp(col, 0.5), 0.7 * float(i) / n * a))

## compact bar above every ship: green -> yellow -> red, with a white "ghost" that drains after a hit
func _health_bar(id: int, s: Dictionary, pos: Vector2) -> void:
	var f: float = clampf(s.hp / maxf(1.0, s.mhp), 0.0, 1.0)
	var st: Array = hp_shown.get(id, [f, f])
	st[0] = lerpf(st[0], f, 0.35)
	st[1] = maxf(st[0], st[1] - 0.6 * get_process_delta_time()) if st[1] > st[0] else st[0]
	hp_shown[id] = st
	var r: float = Art.def_for(s.idx).stats.radius
	var w := 46.0 if s.team < 2 else 34.0
	var up := Vector2(0, -1) if viewer_team != 1 else Vector2(0, 1)
	var c := pos + up * (r + 18.0)
	# the client view is rotated 180°, so draw the bar with the same on-screen left-to-right direction
	var left := c + Vector2(-w / 2.0, 0) * (1.0 if viewer_team != 1 else -1.0)
	var dir := Vector2(1, 0) if viewer_team != 1 else Vector2(-1, 0)
	var col := Color(1.0, 0.25, 0.3).lerp(Color(1.0, 0.85, 0.2), clampf(f * 2.0, 0.0, 1.0)) if f < 0.5 else Color(1.0, 0.85, 0.2).lerp(UIK.GREEN, (f - 0.5) * 2.0)
	if f < 0.3 and int(now * 6.0) % 2 == 0: col = col.lightened(0.4)
	draw_line(left - dir * 2, left + dir * (w + 2), Color(0, 0, 0, 0.65), 8.0)
	draw_line(left, left + dir * (w * st[1]), Color(1, 1, 1, 0.75), 5.0)
	draw_line(left, left + dir * (w * st[0]), col, 5.0)

## dark veil with a clear circle around `c` (used by the nebula event)
func _fog(c: Vector2, r: float, alpha: float, big: Rect2) -> void:
	var col := Color(0.12, 0.05, 0.2, alpha)
	draw_rect(Rect2(big.position, Vector2(big.size.x, c.y - r - big.position.y)), col)
	draw_rect(Rect2(Vector2(big.position.x, c.y + r), Vector2(big.size.x, big.end.y - c.y - r)), col)
	draw_rect(Rect2(Vector2(big.position.x, c.y - r), Vector2(c.x - r - big.position.x, r * 2)), col)
	draw_rect(Rect2(Vector2(c.x + r, c.y - r), Vector2(big.end.x - c.x - r, r * 2)), col)
	var ring := PackedVector2Array()
	for k in 33: ring.append(c + Vector2.from_angle(TAU * k / 32.0) * r * 1.42)
	for k in 4:
		draw_polyline(ring, Color(col, alpha * (0.6 + 0.1 * k)), r * 0.85 - k * 16.0)

func _draw_overlays() -> void:
	var me := my_ship()
	var big := Rect2(-2000, -2000, Sim.W + 4000, hh * 2.0 + 4000)
	# dynamic event: warning markers at both mirrored spots, and the nebula fog
	if not cur.is_empty() and str(cur.get("evp", "")) == "warn" and str(cur.get("evk", "")) in ["gravity_anomaly", "energy_rift", "distortion"]:
		var p0 := Vector2(float(cur.evx), float(cur.evy))
		for pp in [p0, Vector2(Sim.W - p0.x, hh * 2.0 - p0.y)]:
			var blink := 0.5 + 0.5 * sin(now * 10.0)
			draw_arc(pp, 120.0 + 20.0 * blink, 0, TAU, 40, Color(1.0, 0.85, 0.2, 0.5 + 0.4 * blink), 4.0)
			draw_string(UIK.heavy_font, pp + Vector2(-10, 18), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 54, Color(1.0, 0.85, 0.2, 0.9))
	if not cur.is_empty() and str(cur.get("evk", "")) == "nebula" and str(cur.get("evp", "")) == "active" and not me.is_empty():
		_fog(me.pos, 250.0, 0.78, big)
	if not me.is_empty() and me.fl & 512:
		# darkness: only a small circle of light around the own ship
		var c: Vector2 = me.pos
		var r := 150.0
		draw_rect(Rect2(big.position, Vector2(big.size.x, c.y - r - big.position.y)), Color(0, 0, 0, 0.94))
		draw_rect(Rect2(Vector2(big.position.x, c.y + r), Vector2(big.size.x, big.end.y - c.y - r)), Color(0, 0, 0, 0.94))
		draw_rect(Rect2(Vector2(big.position.x, c.y - r), Vector2(c.x - r - big.position.x, r * 2)), Color(0, 0, 0, 0.94))
		draw_rect(Rect2(Vector2(c.x + r, c.y - r), Vector2(big.end.x - c.x - r, r * 2)), Color(0, 0, 0, 0.94))
		var ring := PackedVector2Array()
		for k in 33: ring.append(c + Vector2.from_angle(TAU * k / 32.0) * r * 1.42)
		for k in 6:
			draw_polyline(ring, Color(0, 0, 0, 0.94), r * 0.85 - k * 10.0)
	if flash > 0.0:
		draw_rect(big, Color(flash_col, flash * 0.5))
