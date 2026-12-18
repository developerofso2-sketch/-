class_name Emblem
## Original STARLINK rank emblems, drawn with vector shapes: metal shields with chevrons for Bronze/Silver/Gold
## (1–4 chevrons = I–IV), then winged and crowned badges for the elite ranks, and a radiant star for The Legend.

const METAL := {
	"bronze": [Color("#e09a5a"), Color("#a0582a"), Color("#4a2410")],
	"silver": [Color("#eef3fb"), Color("#9aa7bd"), Color("#36405a")],
	"gold": [Color("#ffe27a"), Color("#e0a21a"), Color("#5c3d00")],
	"phoenix": [Color("#ffb04d"), Color("#ff4d2e"), Color("#5c1300")],
	"ranger": [Color("#7af0c0"), Color("#1fa37a"), Color("#08382a")],
	"champion": [Color("#d6a8ff"), Color("#8a3ffc"), Color("#2a0d5c")],
	"master": [Color("#ff9ab0"), Color("#e0284f"), Color("#4d0516")],
	"elite": [Color("#a8f5ff"), Color("#2fb8e0"), Color("#0a3a4d")],
	"legend": [Color("#fff3b0"), Color("#ff5ca8"), Color("#3d0a52")],
}

static func shield(c: Vector2, s: float) -> PackedVector2Array:
	return PackedVector2Array([c + Vector2(0, -1.0) * s, c + Vector2(0.78, -0.62) * s, c + Vector2(0.74, 0.25) * s,
		c + Vector2(0, 1.0) * s, c + Vector2(-0.74, 0.25) * s, c + Vector2(-0.78, -0.62) * s])

static func _poly(ci: CanvasItem, pts: PackedVector2Array, top: Color, bottom: Color) -> void:
	var miny := INF; var maxy := -INF
	for p in pts:
		miny = minf(miny, p.y); maxy = maxf(maxy, p.y)
	var cols := PackedColorArray()
	for p in pts: cols.append(top.lerp(bottom, (p.y - miny) / maxf(1.0, maxy - miny)))
	ci.draw_polygon(pts, cols)

static func _outline(ci: CanvasItem, pts: PackedVector2Array, col: Color, w: float) -> void:
	var c := pts.duplicate(); c.append(pts[0])
	ci.draw_polyline(c, col, w)

static func _wing(ci: CanvasItem, c: Vector2, s: float, side: float, m: Array) -> void:
	for k in 3:
		var y := -0.35 + k * 0.28
		var pts := PackedVector2Array([c + Vector2(side * 0.62, y) * s, c + Vector2(side * (1.25 - k * 0.12), y - 0.32 + k * 0.05) * s,
			c + Vector2(side * (1.05 - k * 0.12), y + 0.08) * s])
		ci.draw_colored_polygon(pts, m[0].lerp(m[1], k / 2.0))

## draws the emblem of rank `i` centred at c, about 2*s wide
static func draw(ci: CanvasItem, c: Vector2, s: float, i: int, t := 0.0) -> void:
	var fam := Rank.family(i)
	var m: Array = METAL[fam]
	# soft glow
	ci.draw_circle(c, s * 1.15, Color(m[1], 0.16))
	if fam in ["phoenix", "elite", "legend"]:
		_wing(ci, c, s, 1.0, m); _wing(ci, c, s, -1.0, m)
	if fam == "legend":
		for k in 12:
			var a := t * 0.4 + k * TAU / 12.0
			ci.draw_line(c + Vector2.from_angle(a) * s * 0.7, c + Vector2.from_angle(a) * s * (1.25 + 0.08 * sin(t * 3.0 + k)), Color(m[0], 0.55), 3.0)
		var star := PackedVector2Array()
		for k in 10:
			var r := s * (1.0 if k % 2 == 0 else 0.45)
			star.append(c + Vector2.from_angle(-PI / 2 + k * PI / 5.0) * r)
		_poly(ci, star, m[0], m[1])
		_outline(ci, star, Color.WHITE, 3.0)
		ci.draw_circle(c, s * 0.28, m[2])
		ci.draw_circle(c, s * 0.18, Color.WHITE)
		return
	var sh := shield(c, s * 0.85)
	ci.draw_colored_polygon(shield(c + Vector2(0, s * 0.06), s * 0.85), Color(0, 0, 0, 0.35))
	_poly(ci, sh, m[0], m[1])
	_poly(ci, shield(c + Vector2(0, s * 0.04), s * 0.62), m[1], m[2])
	_outline(ci, sh, Color(1, 1, 1, 0.9), 3.0)
	match fam:
		"bronze", "silver", "gold":
			var n := Rank.sublevel(i)
			for k in n:
				var y := c.y + s * (0.32 - k * 0.22)
				var w := s * 0.38
				var pts := PackedVector2Array([Vector2(c.x - w, y), Vector2(c.x, y - s * 0.16), Vector2(c.x + w, y), Vector2(c.x + w, y + s * 0.08), Vector2(c.x, y - s * 0.08), Vector2(c.x - w, y + s * 0.08)])
				ci.draw_colored_polygon(pts, m[0])
			ci.draw_circle(c + Vector2(0, -s * 0.48), s * 0.08, Color.WHITE)
		"phoenix":
			var f := PackedVector2Array([c + Vector2(0, -0.45) * s, c + Vector2(0.22, 0.1) * s, c + Vector2(0, 0.42) * s, c + Vector2(-0.22, 0.1) * s])
			_poly(ci, f, Color("#fff1a8"), m[1])
		"ranger":
			for side in [-1.0, 1.0]:
				var a := c + Vector2(-0.38 * side, 0.35) * s
				var b := c + Vector2(0.38 * side, -0.38) * s
				ci.draw_line(a, b, m[0], s * 0.07)
				var d := (b - a).normalized()
				ci.draw_colored_polygon(PackedVector2Array([b + d * s * 0.12, b + d.orthogonal() * s * 0.08, b - d.orthogonal() * s * 0.08]), Color.WHITE)
		"champion":
			var cr := PackedVector2Array([c + Vector2(-0.36, 0.2) * s, c + Vector2(-0.36, -0.2) * s, c + Vector2(-0.18, 0.0) * s, c + Vector2(0, -0.32) * s,
				c + Vector2(0.18, 0.0) * s, c + Vector2(0.36, -0.2) * s, c + Vector2(0.36, 0.2) * s])
			_poly(ci, cr, Color("#fff3b0"), Color("#ffc93d"))
		"master":
			for side in [-1.0, 1.0]:
				for k in 5:
					var a = PI / 2 + side * (0.4 + k * 0.32)
					var p := c + Vector2(cos(a), sin(a) - 0.1) * s * 0.42
					var leaf := PackedVector2Array([p + Vector2(0, -s * 0.07), p + Vector2(s * 0.04, 0), p + Vector2(0, s * 0.07), p + Vector2(-s * 0.04, 0)])
					ci.draw_colored_polygon(leaf, m[0])
			ci.draw_circle(c, s * 0.14, Color.WHITE)
		"elite":
			var dmd := PackedVector2Array([c + Vector2(0, -0.42) * s, c + Vector2(0.3, 0) * s, c + Vector2(0, 0.42) * s, c + Vector2(-0.3, 0) * s])
			_poly(ci, dmd, Color.WHITE, m[0])
