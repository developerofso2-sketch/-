class_name Widgets
## Bigger decorative widgets: tappable gradient cards with icons, an animated radar, the VS badge.

## Big tappable card: gradient body with depth, an animated icon on the left, title + subtitle.
class Card extends BaseButton:
	var title := ""
	var subtitle := ""
	var icon := "host"          # host, join, wifi
	var cols := [Color("#ff2d78"), Color("#d81fb0"), Color("#7a22c9"), Color("#45106e")]
	var t := 0.0
	var _press := 0.0

	func _ready() -> void:
		focus_mode = Control.FOCUS_NONE
		button_down.connect(func(): _press = 1.0)
		button_up.connect(func(): _press = 0.0)

	func _process(dt: float) -> void:
		t += dt
		queue_redraw()

	func _draw() -> void:
		var depth := 10.0
		var off := depth * _press
		var body := Rect2(0, off, size.x, size.y - depth)
		var base := Rect2(0, depth, size.x, size.y - depth)
		draw_colored_polygon(UIK.ArcadeButton._round(Rect2(base.position + Vector2(0, 5), base.size), 22), Color(0, 0, 0, 0.3))
		draw_colored_polygon(UIK.ArcadeButton._round(base, 22), cols[3])
		var pts := UIK.ArcadeButton._round(body, 22)
		var cs := PackedColorArray()
		for p in pts:
			var f := clampf((p.y - body.position.y) / body.size.y, 0, 1)
			cs.append(cols[0].lerp(cols[1], f * 2.0) if f < 0.5 else cols[1].lerp(cols[2], (f - 0.5) * 2.0))
		draw_polygon(pts, cs)
		draw_colored_polygon(UIK.ArcadeButton._round(Rect2(body.position + Vector2(6, 6), Vector2(body.size.x - 12, body.size.y * 0.4)), 16), Color(1, 1, 1, 0.08))
		var ic := body.position + Vector2(body.size.y * 0.55, body.size.y / 2.0)
		var R := body.size.y * 0.3
		draw_circle(ic, R * 1.25, Color(1, 1, 1, 0.14))
		match icon:
			"host":
				for k in 3:
					var f := fposmod(t * 0.6 + k / 3.0, 1.0)
					draw_arc(ic, R * (0.3 + f * 1.1), -PI * 0.85, -PI * 0.15, 16, Color(1, 1, 1, 1.0 - f), 4.0)
				draw_circle(ic + Vector2(0, R * 0.15), R * 0.2, Color.WHITE)
				draw_line(ic + Vector2(0, R * 0.2), ic + Vector2(0, R * 0.9), Color.WHITE, 5.0)
			"join":
				draw_arc(ic, R, 0, TAU, 32, Color.WHITE, 4.0)
				var a := t * 2.5
				draw_line(ic, ic + Vector2.from_angle(a) * R, Color.WHITE, 4.0)
				draw_circle(ic + Vector2.from_angle(a + 2.0) * R * 0.6, 5.0, Color.WHITE)
		var f: Font = UIK.heavy_font
		var tx := body.position.x + body.size.y * 1.05
		var fs := 40
		while f.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x - tx - 20 and fs > 20: fs -= 2
		draw_string(f, Vector2(tx, body.position.y + body.size.y * 0.46 + 3), title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.3))
		draw_string(f, Vector2(tx, body.position.y + body.size.y * 0.46), title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
		# subtitle: as large as fits in the space under the title (long translations get a smaller size, never cut)
		var sy := body.position.y + body.size.y * 0.46 + 34
		var room := body.end.y - sy + 8.0
		var sw := size.x - tx - 24
		var ss := 20
		while ss > 13 and UIK.body_font.get_multiline_string_size(subtitle, HORIZONTAL_ALIGNMENT_LEFT, sw, ss).y > room: ss -= 1
		draw_multiline_string(UIK.body_font, Vector2(tx, sy), subtitle, HORIZONTAL_ALIGNMENT_LEFT, sw, ss, 4, Color(1, 1, 1, 0.85))

## radar sweep shown while searching for rooms
class Radar extends Control:
	var t := 0.0
	var blips: Array = []        # normalized positions of found rooms
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var c := size / 2.0
		var R := minf(size.x, size.y) / 2.0 - 4.0
		draw_circle(c, R, Color(0.08, 0.04, 0.2, 0.85))
		for k in 3: draw_arc(c, R * (k + 1) / 3.0, 0, TAU, 40, Color(UIK.CYAN, 0.25), 2.0)
		draw_line(c - Vector2(R, 0), c + Vector2(R, 0), Color(UIK.CYAN, 0.15), 1.0)
		draw_line(c - Vector2(0, R), c + Vector2(0, R), Color(UIK.CYAN, 0.15), 1.0)
		var a := t * 2.2
		for k in 10:
			draw_line(c, c + Vector2.from_angle(a - k * 0.06) * R, Color(UIK.CYAN, 0.45 - k * 0.045), 4.0)
		for b in blips:
			var p: Vector2 = c + b * R * 0.75
			draw_circle(p, 10.0 + 4.0 * sin(t * 6.0), Color(UIK.PINK, 0.4))
			draw_circle(p, 6.0, Color.WHITE)

## animated "VS" badge
class VsBadge extends Control:
	var t := 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var c := size / 2.0
		var R := 44.0 + 3.0 * sin(t * 4.0)
		var pts := PackedVector2Array()
		for k in 6: pts.append(c + Vector2.from_angle(k * TAU / 6.0 + t * 0.3) * R)
		draw_colored_polygon(pts, UIK.PINK)
		var cl := pts.duplicate(); cl.append(pts[0])
		draw_polyline(cl, Color.WHITE, 4.0)
		var f: Font = UIK.heavy_font
		var w := f.get_string_size("VS", HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
		draw_string(f, c + Vector2(-w / 2.0, 14), "VS", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color.WHITE)

## Rating change after a ranked match: emblem, count-up of points, progress bar, +25 / −15, RANK UP flash.
class RankPanel extends Control:
	var state := "pending"       # pending, applied, failed, unranked
	var info := {}
	var msg := ""
	var t := 0.0
	var anim := 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(0, 190)
	func show_info(i: Dictionary) -> void:
		info = i; state = "applied"; anim = 0.0
		if int(i.rank_after) > int(i.rank_before): Sfx.play("victory", 1.2, 0.6)
	func fail(m: String) -> void:
		if state == "applied": return
		state = "failed"; msg = m
	func _process(dt: float) -> void:
		t += dt
		if state == "applied": anim = minf(1.0, anim + dt / 1.6)
		queue_redraw()
	func _txt(p: Vector2, s: String, sz: int, col: Color) -> void:
		var f: Font = UIK.heavy_font
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		draw_string(f, p - Vector2(w / 2.0, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)
	func _draw() -> void:
		draw_colored_polygon(UIK.ArcadeButton._round(Rect2(Vector2.ZERO, size), 18), Color(0.1, 0.04, 0.22, 0.9))
		var cx := size.x / 2.0
		match state:
			"pending":
				_txt(Vector2(cx, 80), Loc.t("Confirming the result with the other phone…"), 22, UIK.DIM)
				for k in 3:
					draw_circle(Vector2(cx - 24 + k * 24, 120), 6.0 + 3.0 * sin(t * 6.0 - k), UIK.PINK)
			"failed":
				_txt(Vector2(cx, 80), Loc.t("Result not confirmed — rating unchanged"), 22, UIK.PINK)
				_txt(Vector2(cx, 116), msg, 18, UIK.DIM)
			"unranked":
				_txt(Vector2(cx, 95), Loc.t("Unranked match"), 24, UIK.DIM)
			"applied":
				var e := anim * anim * (3.0 - 2.0 * anim)
				var pts := int(round(lerpf(float(info.before), float(info.after), e)))
				var ri := Rank.index_for(pts)
				Emblem.draw(self, Vector2(95, size.y / 2.0), 58.0 * (1.0 + 0.12 * maxf(0.0, sin(anim * PI)) * (1.0 if info.rank_after != info.rank_before else 0.0)), ri, t)
				var x0 := 180.0
				draw_string(UIK.heavy_font, Vector2(x0, 58), Loc.rank_name(ri).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color.WHITE)
				var d := int(info.delta)
				var dc := UIK.GREEN if d > 0 else (UIK.PINK if d < 0 else UIK.DIM)
				draw_string(UIK.heavy_font, Vector2(x0, 104), "%d RP" % pts, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color.WHITE)
				draw_string(UIK.heavy_font, Vector2(x0 + 170, 104), ("%+d" % d), HORIZONTAL_ALIGNMENT_LEFT, -1, 34 + int(6.0 * sin(minf(anim * 2.0, 1.0) * PI)), dc)
				var pr := Rank.progress(pts)
				var bw := size.x - x0 - 30.0
				draw_rect(Rect2(x0, 128, bw, 14), Color(1, 1, 1, 0.12))
				draw_rect(Rect2(x0, 128, bw * float(pr[2]), 14), Color("#3ee6ff"))
				if int(pr[1]) > 0:
					draw_string(UIK.body_font, Vector2(x0, 170), "%s: %d RP" % [Loc.rank_name(ri + 1), int(pr[1]) - pts], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UIK.DIM)
				if info.rank_after != info.rank_before and anim >= 1.0:
					var up: bool = int(info.rank_after) > int(info.rank_before)
					_txt(Vector2(size.x - 110, 40), Loc.t("RANK UP!") if up else Loc.t("RANK DOWN"), 26, UIK.GOLD if up else UIK.PINK)

## Victory animation shown behind the results (cosmetic: fireworks, confetti or halo)
class VictoryFX extends Control:
	var style := "fireworks"
	var idx := 0
	var hue := 0.0
	var t := 0.0
	var bits: Array = []
	var next := 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if style == "confetti":
			for i in 90:
				bits.append([Vector2(randf() * 720.0, randf_range(-1600.0, 0.0)), randf_range(80.0, 220.0), randf() * TAU,
					[UIK.PINK, UIK.CYAN, UIK.GOLD, UIK.GREEN, UIK.VIOLET][i % 5]])
	func _process(dt: float) -> void:
		t += dt
		if style == "fireworks":
			next -= dt
			if next <= 0.0:
				next = randf_range(0.35, 0.7)
				var c := Vector2(randf_range(80, size.x - 80), randf_range(120, size.y * 0.45))
				var col: Color = [UIK.PINK, UIK.CYAN, UIK.GOLD, UIK.GREEN][randi() % 4]
				for k in 26: bits.append([c, Vector2.from_angle(k * TAU / 26.0) * randf_range(150, 260), 1.2, col])
				Sfx.play("explode", 1.6, 0.25)
			for b in bits:
				b[0] += b[1] * dt
				b[1] = b[1] * 0.96 + Vector2(0, 160) * dt
				b[2] -= dt
			bits = bits.filter(func(b): return b[2] > 0.0)
		elif style == "confetti":
			for b in bits:
				b[0].y += b[1] * dt
				b[0].x += sin(t * 2.0 + b[2]) * 30.0 * dt
				if b[0].y > size.y + 20: b[0].y = -20.0
		queue_redraw()
	func _draw() -> void:
		match style:
			"fireworks":
				for b in bits: draw_circle(b[0], 3.0, Color(b[3], clampf(b[2], 0.0, 1.0)))
			"confetti":
				for b in bits:
					var r := Rect2(b[0], Vector2(10, 5))
					draw_set_transform(b[0], t * 3.0 + b[2], Vector2.ONE)
					draw_rect(Rect2(Vector2(-5, -2.5), Vector2(10, 5)), b[3])
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			"halo":
				var c := Vector2(size.x / 2.0, size.y * 0.16)
				for k in 16:
					var a := t * 0.5 + k * TAU / 16.0
					draw_line(c, c + Vector2.from_angle(a) * size.x, Color(UIK.GOLD, 0.06), 30.0)
				draw_arc(c, 90.0 + 6.0 * sin(t * 3.0), 0, TAU, 48, Color(UIK.GOLD, 0.7), 5.0)
				Art.draw_ship(self, idx, hue, c, -PI / 2, 2.6, t)
