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
		draw_multiline_string(UIK.body_font, Vector2(tx, body.position.y + body.size.y * 0.46 + 34), subtitle, HORIZONTAL_ALIGNMENT_LEFT, size.x - tx - 24, 20, 2, Color(1, 1, 1, 0.85))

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
