class_name Emblem
## Rank emblems: one picture per rank family (assets/ranks/<family>.png, cut from the owner's rank artwork),
## a soft glow in the family colour and the division marks I / II / III under the badge.

static var _tex := {}

static func texture(fam: String) -> Texture2D:
	if not _tex.has(fam):
		_tex[fam] = load("res://assets/ranks/%s.png" % fam)
	return _tex[fam]

## draws the emblem of rank `i` centred at c, about 2*s wide; `marks` draws the I/II/III bars under it
static func draw(ci: CanvasItem, c: Vector2, s: float, i: int, t := 0.0, marks := true) -> void:
	var fam := Rank.family(i)
	var col := Rank.color(i)
	var top := Rank.FAMILIES.find(fam) >= 8           # higher tiers pulse a little
	var pulse := 1.0 + (0.05 * sin(t * 2.5) if top else 0.0)
	ci.draw_circle(c, s * 0.95 * pulse, Color(col, 0.10))
	ci.draw_circle(c, s * 0.7, Color(col, 0.10))
	var tex := texture(fam)
	var size := s * 2.0 * (0.86 if marks else 1.0)
	var cc := c - Vector2(0, s * 0.12 if marks else 0.0)
	if tex != null:
		ci.draw_texture_rect(tex, Rect2(cc - Vector2(size, size) / 2.0, Vector2(size, size)), false)
	if not marks: return
	# division bars: the reached ones lit in the family colour, the others dim
	var div := Rank.sublevel(i)
	var bw := maxf(2.0, s * 0.07)
	var gap := s * 0.2
	var y := c.y + s * 0.84
	var h := s * 0.2
	for k in 3:
		var x := c.x + (k - 1) * gap * 1.6
		var lit := k < div
		for b in k + 1:
			var bx := x + (b - k / 2.0) * bw * 1.8
			ci.draw_rect(Rect2(bx - bw / 2.0, y - h / 2.0, bw, h), Color(col, 0.95) if lit else Color(1, 1, 1, 0.18))
