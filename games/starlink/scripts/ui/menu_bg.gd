class_name MenuBG
extends Control
## Animated menu background: parallax stars, slow nebula, and ships flying past.

var stars: Array = []
var flyers: Array = []
var t := 0.0
var spawn_t := 0.5

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 140:
		stars.append([Vector2(randf() * 720, randf() * 1800), randf_range(0.4, 2.2)])

func _process(dt: float) -> void:
	t += dt
	spawn_t -= dt
	if spawn_t <= 0.0:
		spawn_t = randf_range(1.8, 3.5)
		var left := randf() < 0.5
		flyers.append({"idx": randi() % ShipDB.count(), "pos": Vector2(-80 if left else size.x + 80, randf_range(200, size.y - 200)),
			"vel": Vector2(randf_range(120, 220) * (1 if left else -1), randf_range(-40, 40)), "sc": randf_range(0.8, 1.6)})
	for f in flyers:
		f.pos += f.vel * dt
	flyers = flyers.filter(func(f): return f.pos.x > -150 and f.pos.x < size.x + 150)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UIK.BG)
	for k in 3:
		var c := Vector2(size.x * (0.2 + 0.3 * k), size.y * (0.3 + 0.2 * sin(t * 0.05 + k)))
		draw_circle(c, 260 + 40 * k, Color([UIK.CYAN, UIK.PINK, Color("#7d5fff")][k], 0.035))
	for s in stars:
		var y: float = fposmod(s[0].y + t * 14.0 * s[1], size.y + 20)
		draw_circle(Vector2(s[0].x * size.x / 720.0, y), s[1], Color(1, 1, 1, 0.25 + 0.2 * s[1]))
	for f in flyers:
		Art.draw_ship(self, f.idx, 0.0, f.pos, f.vel.angle(), f.sc, t, 0, 0.0, 0.55)
