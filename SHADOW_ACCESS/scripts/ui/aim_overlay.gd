class_name AimOverlay
extends Control
## Centre-screen aim feedback: a small crosshair while the pistol is drawn and a quick,
## minimal hit marker — grey X for a hit, red X for a kill — that fades in ~0.35 s.

const MARK_TIME := 0.35

var _mark_t := 0.0
var _mark_kill := false
var last_marker := ""          # "hit" / "kill" (for tests)
var scoped := false


func _ready() -> void:
	UiTheme.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Events.hit_marker.connect(func(killed: bool):
		_mark_t = MARK_TIME
		_mark_kill = killed
		last_marker = "kill" if killed else "hit"
		Sfx.play_ui("hit_kill" if killed else "hit_tick", -10.0))


func _process(delta: float) -> void:
	if _mark_t > 0.0:
		_mark_t = maxf(0.0, _mark_t - delta)
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var w: Weapon = null
	if GameState.world and GameState.world.get("player") and GameState.world.player:
		w = GameState.world.player.weapon
	scoped = GameState.weapon_drawn and w != null and w.has_scope() and not w.switching
	if scoped:
		# sniper scope: black surround, thin reticle with mil dots
		var r := minf(size.x, size.y) * 0.44
		var black := Color(0, 0, 0, 0.94)
		draw_rect(Rect2(0, 0, c.x - r, size.y), black)
		draw_rect(Rect2(c.x + r, 0, size.x - c.x - r, size.y), black)
		var ring := PackedVector2Array()
		for i in 49:
			var a := TAU * i / 48.0
			ring.append(c + Vector2(cos(a), sin(a)) * r)
		for q in 4:
			var pts := PackedVector2Array()
			var a0 := q * PI * 0.5
			var corner := c + Vector2(cos(a0 + PI * 0.25), sin(a0 + PI * 0.25)) * r * 1.6
			pts.append(corner)
			for i in 13:
				var a := a0 + PI * 0.5 * i / 12.0
				pts.append(c + Vector2(cos(a), sin(a)) * r)
			draw_colored_polygon(pts, black)
		draw_polyline(ring, Color(0, 0, 0, 1), 6.0, true)
		var rc := Color(0.05, 0.05, 0.05, 0.9)
		draw_line(c + Vector2(-r, 0), c + Vector2(-10, 0), rc, 1.6)
		draw_line(c + Vector2(10, 0), c + Vector2(r, 0), rc, 1.6)
		draw_line(c + Vector2(0, -r), c + Vector2(0, -10), rc, 1.6)
		draw_line(c + Vector2(0, 10), c + Vector2(0, r), rc, 1.6)
		for i in range(1, 5):
			draw_circle(c + Vector2(i * r * 0.12, 0), 2.2, rc)
			draw_circle(c - Vector2(i * r * 0.12, 0), 2.2, rc)
			draw_circle(c + Vector2(0, i * r * 0.12), 2.2, rc)
		draw_circle(c, 1.6, Color(0.9, 0.15, 0.1))
	elif GameState.weapon_drawn:
		var col := Color(1, 1, 1, 0.85)
		draw_circle(c, 1.8, col)
		for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			draw_line(c + d * 7.0, c + d * 15.0, Color(0, 0, 0, 0.5), 3.0)
			draw_line(c + d * 7.0, c + d * 15.0, col, 1.6)
	if _mark_t > 0.0:
		var k := _mark_t / MARK_TIME
		var col2 := Color(0.88, 0.16, 0.14, k) if _mark_kill else Color(0.78, 0.78, 0.8, k)
		var r := 9.0 + (1.0 - k) * 4.0
		for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			var dn: Vector2 = d.normalized()
			draw_line(c + dn * r * 0.45, c + dn * r * 1.25, Color(0, 0, 0, 0.45 * k), 4.0)
			draw_line(c + dn * r * 0.45, c + dn * r * 1.25, col2, 2.4)
