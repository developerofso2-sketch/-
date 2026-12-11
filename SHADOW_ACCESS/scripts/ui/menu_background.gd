class_name MenuBackground
extends Control
## Animated menu backdrop: dark gradient, a slowly drifting architectural grid (the
## building's floor plan, abstracted) and a soft warm glow. Drawn in code, no textures.

var _t := 0.0
var dim := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var sz := size
	draw_rect(Rect2(Vector2.ZERO, sz), Color(0.03, 0.035, 0.05))
	# warm glow on the right
	var gc := Vector2(sz.x * 0.78, sz.y * 0.55)
	for i in 14:
		var r := sz.y * (0.9 - i * 0.055)
		draw_circle(gc, r, Color(0.86, 0.55, 0.3, 0.012))
	# floor-plan lines drifting slowly
	var off := Vector2(sin(_t * 0.05) * 30.0, cos(_t * 0.04) * 20.0)
	var col := Color(0.86, 0.71, 0.42, 0.10)
	var base := Vector2(sz.x * 0.48, sz.y * 0.12) + off
	var s := sz.y / 70.0
	var rects := [
		Rect2(-30, -10, 60, 30), Rect2(-10, 4, 20, 16), Rect2(10, 4, 20, 16), Rect2(-30, 4, 20, 16),
		Rect2(-30, -10, 60, 4), Rect2(16, -6, 14, 10), Rect2(-10, -6, 10, 10), Rect2(0, -6, 10, 10),
		Rect2(-30, -6, 20, 10), Rect2(10, -6, 6, 10), Rect2(10, 20, 20, 10), Rect2(-3, 9, 6, 1),
	]
	for r in rects:
		var rr: Rect2 = r
		draw_rect(Rect2(base + (rr.position + Vector2(30, 10)) * s, rr.size * s), col, false, 1.5)
	# the route: a dotted path through the plan, animated
	var pts := [Vector2(-14, 33), Vector2(0, 22), Vector2(0, 13), Vector2(8, 13), Vector2(8, 9), Vector2(4.6, 2), Vector2(6.5, 4)]
	var prog := fmod(_t * 0.12, 1.0)
	for i in pts.size() - 1:
		var a: Vector2 = base + (pts[i] + Vector2(30, 10)) * s
		var b: Vector2 = base + (pts[i + 1] + Vector2(30, 10)) * s
		var seg := a.distance_to(b)
		var n := int(seg / 10.0)
		for k in n:
			var f := float(k) / maxf(n, 1)
			var alpha := 0.15 + 0.5 * clampf(1.0 - absf(prog * (pts.size() - 1) - (i + f)) * 1.5, 0.0, 1.0)
			draw_circle(a.lerp(b, f), 1.8, Color(0.95, 0.8, 0.5, alpha))
	# vignette
	draw_rect(Rect2(0, 0, sz.x * 0.55, sz.y), Color(0.02, 0.022, 0.03, 0.55))
