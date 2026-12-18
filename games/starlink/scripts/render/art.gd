class_name Art
## Vector neon art: ships from ShipDB parts, palettes with hue customisation, glow helpers.

static var _cache := {}   # ship id -> Array of prepared parts
static var low_quality := false

static func shift(c: Color, hue: float) -> Color:
	if absf(hue) < 0.001: return c
	return Color.from_hsv(fposmod(c.h + hue, 1.0), c.s, c.v, c.a)

static func palette(idx: int, hue := 0.0) -> Dictionary:
	var d: Dictionary = ShipDB.get_ship(idx) if idx >= 0 else ShipDB.drone(-idx - 1)
	var c: Dictionary = d.col
	return {"body": shift(c.body, hue), "accent": shift(c.accent, hue), "dark": shift(c.dark, hue), "glow": shift(c.glow, hue)}

static func def_for(idx: int) -> Dictionary:
	return ShipDB.get_ship(idx) if idx >= 0 else ShipDB.drone(-idx - 1)

static func _prepare(def: Dictionary) -> Array:
	if _cache.has(def.id): return _cache[def.id]
	var out := []
	for part in def.parts:
		var e := {"c": part.c}
		var off := Vector2.ZERO
		if part.has("off"): off = Vector2(part.off[0], part.off[1])
		if part.has("ring"):
			e.ring = [Vector2(part.ring[0], part.ring[1]) + off, float(part.ring[2]), float(part.ring[3])]
		else:
			var pts := PackedVector2Array()
			var raw: Array = part.pts
			for i in range(0, raw.size() - 1, 2):
				var v := Vector2(raw[i], raw[i + 1]) + off
				if pts.is_empty() or pts[pts.size() - 1].distance_to(v) > 0.01: pts.append(v)
			if pts.size() > 2 and pts[0].distance_to(pts[pts.size() - 1]) < 0.01: pts.remove_at(pts.size() - 1)
			e.pts = pts
			e.ok = pts.size() >= 3 and not Geometry2D.triangulate_polygon(pts).is_empty()
			var closed := pts.duplicate(); if pts.size() > 0: closed.append(pts[0])
			e.outline = closed
		out.append(e)
	_cache[def.id] = out
	return out

## Draws a ship at pos facing `ang` (radians, world). flags = ShipState.flags() bitmask.
static func draw_ship(ci: CanvasItem, idx: int, hue: float, pos: Vector2, ang: float, sc: float, t: float, flags := 0, charge := 0.0, alpha := 1.0, thrust := 1.0, cos := {}) -> void:
	var def := def_for(idx)
	var pal := palette(idx, hue)
	var r: float = def.stats.radius
	if flags & 64 and int(t * 12.0) % 2 == 0: alpha *= 0.55        # spawn invulnerability blink
	ci.draw_set_transform(pos, ang + PI / 2.0, Vector2(sc, sc))
	var glow: Color = pal.glow
	# soft halo (one cheap disc; skipped on LOW graphics)
	if not low_quality:
		ci.draw_circle(Vector2.ZERO, r * 1.55, Color(glow, 0.10 * alpha))
	# engines
	for e in def.engines:
		var p := Vector2(e[0], e[1])
		var len := (10.0 + 7.0 * sin(t * 40.0 + p.x)) * clampf(thrust, 0.4, 1.6)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-3.5, 0), p + Vector2(3.5, 0), p + Vector2(0, len)]), Color(Cosmetics.engine_color(cos, glow), 0.65 * alpha))
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-1.6, 0), p + Vector2(1.6, 0), p + Vector2(0, len * 0.6)]), Color(1, 1, 1, 0.8 * alpha))
	# body parts
	var hit := (flags & 256) != 0
	for e in _prepare(def):
		var c: Color = pal[e.c] if pal.has(e.c) else pal.body
		if hit: c = c.lerp(Color.WHITE, 0.7)
		c.a *= alpha
		if e.has("ring"):
			ci.draw_arc(e.ring[0], e.ring[1], 0, TAU, 28, c, e.ring[2])
		else:
			if e.ok: ci.draw_colored_polygon(e.pts, c)
			# bold flat shapes with a clean light outline (readable against any background)
			ci.draw_polyline(e.outline, Color(1, 1, 1, 0.92 * alpha), 2.2 if e.c == "body" else 1.4)
	# cosmetic hull decal (visual only)
	_decal(ci, str(cos.get("decal", "none")), r, Color(pal.accent, 0.85 * alpha), t)
	if flags & 16:   # EMP: sparks
		for k in 4:
			var a := t * 20.0 + k * 1.7
			ci.draw_line(Vector2.from_angle(a) * r * 0.6, Vector2.from_angle(a + 0.4) * r * 1.2, Color(0.6, 0.9, 1, 0.8 * alpha), 1.5)
	if flags & 4:    # caught in a snare net
		for k in 4:
			var a := k * PI / 4.0
			ci.draw_line(Vector2.from_angle(a) * (r + 8.0), -Vector2.from_angle(a) * (r + 8.0), Color(1, 1, 1, 0.55 * alpha), 1.5)
		ci.draw_arc(Vector2.ZERO, r + 8.0, 0, TAU, 20, Color(1, 1, 1, 0.7 * alpha), 2.0)
	if flags & 8:    # stunned by a hook: circling stars
		for k in 3:
			var p := Vector2.from_angle(t * 6.0 + k * TAU / 3.0) * (r + 6.0)
			ci.draw_circle(p, 3.5, Color(1, 0.95, 0.4, alpha))
	if flags & 1024: # guns jammed
		ci.draw_line(Vector2(-r * 0.5, -r - 6.0), Vector2(r * 0.5, -r - 16.0), Color(1, 0.9, 0.3, alpha), 3.0)
		ci.draw_line(Vector2(-r * 0.5, -r - 16.0), Vector2(r * 0.5, -r - 6.0), Color(1, 0.9, 0.3, alpha), 3.0)
	if flags & 2048: # sticky bomb attached: ticking light
		ci.draw_circle(Vector2(r * 0.6, r * 0.2), 6.0, Color(0.2, 0.1, 0.1, alpha))
		ci.draw_circle(Vector2(r * 0.6, r * 0.2), 3.5, Color(1, 0.2, 0.2, alpha) if int(t * 10.0) % 2 == 0 else Color(1, 1, 1, alpha))
	if flags & 4096: # controls inverted: two swirling arcs
		ci.draw_arc(Vector2.ZERO, r + 10.0, t * 5.0, t * 5.0 + 2.0, 14, Color(0.9, 0.4, 1.0, 0.8 * alpha), 2.5)
		ci.draw_arc(Vector2.ZERO, r + 10.0, t * 5.0 + PI, t * 5.0 + PI + 2.0, 14, Color(0.4, 1.0, 0.9, 0.8 * alpha), 2.5)
	if flags & 8192: # splinter rounds loaded
		ci.draw_arc(Vector2.ZERO, r + 7.0, 0, TAU, 20, Color(1.0, 0.6, 0.2, 0.7 * alpha), 3.0)
	if flags & 32:   # slowed
		ci.draw_arc(Vector2.ZERO, r + 5.0, 0, TAU, 20, Color(0.6, 0.4, 1.0, 0.5 * alpha), 2.0)
	# ultimate charge ring
	if charge > 0.0:
		var full := charge >= 0.999
		var cc := Color.WHITE if full and int(t * 14.0) % 2 == 0 else glow
		ci.draw_arc(Vector2.ZERO, r + 14.0, -PI / 2, -PI / 2 + TAU * charge, 40, Color(cc, 0.95 * alpha), 4.0)
		ci.draw_circle(Vector2(0, -r - 4), 3.0 + 9.0 * charge, Color(glow, 0.35 * alpha))
		ci.draw_circle(Vector2(0, -r - 4), 1.5 + 4.0 * charge, Color(1, 1, 1, 0.9 * alpha))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## a small ship emblem for buttons (class glyph)
static func class_color(cls: int) -> Color:
	return [Color("#46e0ff"), Color("#ffe066"), Color("#ff7a90"), Color("#b3a6ff"), Color("#8ff0a0"), Color("#ffb347")][cls % 6]

static func _decal(ci: CanvasItem, kind: String, r: float, col: Color, t: float) -> void:
	match kind:
		"stripes":
			ci.draw_line(Vector2(-r * 0.18, -r * 0.55), Vector2(-r * 0.18, r * 0.35), col, 2.0)
			ci.draw_line(Vector2(r * 0.18, -r * 0.55), Vector2(r * 0.18, r * 0.35), col, 2.0)
		"stars":
			for p in [Vector2(-r * 0.3, 0.0), Vector2(r * 0.3, 0.0), Vector2(0.0, -r * 0.35)]:
				ci.draw_line(p - Vector2(3, 0), p + Vector2(3, 0), col, 1.5)
				ci.draw_line(p - Vector2(0, 3), p + Vector2(0, 3), col, 1.5)
		"chevron":
			ci.draw_polyline(PackedVector2Array([Vector2(-r * 0.35, r * 0.1), Vector2(0, -r * 0.2), Vector2(r * 0.35, r * 0.1)]), col, 2.5)
		"dots":
			for k in 3:
				ci.draw_circle(Vector2(0, -r * 0.35 + k * r * 0.25), 2.2, Color(col, col.a * (0.6 + 0.4 * sin(t * 4.0 + k))))
