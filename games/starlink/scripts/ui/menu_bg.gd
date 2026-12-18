class_name MenuBG
extends Control
## Menu background: baked purple sky with nebula glow and planets, floating glowing lights,
## twinkling stars and ships flying past.

var stars: Array = []
var lights: Array = []
var flyers: Array = []
var t := 0.0
var spawn_t := 0.5
var tex: Texture2D

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tex = Backdrop.texture(6, Game.settings.get("quality", "high") != "low")
	for i in 90:
		stars.append([Vector2(randf() * 720, randf() * 1800), randf_range(0.6, 2.0), randf() * TAU])
	var pal := Backdrop.palette(6)
	for i in 14:
		lights.append([Vector2(randf() * 720, randf() * 1700), randf_range(3.0, 8.0), pal[5] if i % 3 else pal[3], randf() * TAU, randf_range(8.0, 22.0)])

func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	t += dt
	spawn_t -= dt
	if spawn_t <= 0.0 and flyers.size() < 4:
		spawn_t = randf_range(2.0, 4.0)
		var left := randf() < 0.5
		flyers.append({"idx": randi() % ShipDB.count(), "pos": Vector2(-80 if left else size.x + 80, randf_range(200, size.y - 200)),
			"vel": Vector2(randf_range(110, 200) * (1 if left else -1), randf_range(-30, 30)), "sc": randf_range(0.9, 1.6)})
	for f in flyers:
		f.pos += f.vel * dt
	flyers = flyers.filter(func(f): return f.pos.x > -150 and f.pos.x < size.x + 150)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Backdrop.palette(6)[1])
	if tex: draw_texture_rect(tex, Rect2(Vector2(-20, -20), size + Vector2(40, 40)), false)
	for s in stars:
		var y: float = fposmod(s[0].y + t * 10.0 * s[1], size.y + 20)
		draw_circle(Vector2(s[0].x * size.x / 720.0, y), s[1], Color(1, 1, 1, 0.25 + 0.25 * sin(t * 2.0 + s[2])))
	for l in lights:
		var p: Vector2 = Vector2(l[0].x * size.x / 720.0 + sin(t * 0.4 + l[3]) * 14.0, fposmod(l[0].y - t * l[4], size.y + 40))
		var a: float = 0.6 + 0.4 * sin(t * 1.5 + l[3])
		draw_circle(p, l[1] * 2.8, Color(l[2], 0.10 * a))
		draw_circle(p, l[1], Color(l[2], 0.7 * a))
		draw_circle(p, l[1] * 0.45, Color(1, 1, 1, 0.8 * a))
	for f in flyers:
		Art.draw_ship(self, f.idx, 0.0, f.pos, f.vel.angle(), f.sc, t, 0, 0.0, 0.5)
