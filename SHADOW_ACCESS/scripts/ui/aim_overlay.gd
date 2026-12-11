class_name AimOverlay
extends Control
## Centre-screen aim feedback: a small crosshair while the pistol is drawn and a quick,
## minimal hit marker — grey X for a hit, red X for a kill — that fades in ~0.35 s.

const MARK_TIME := 0.35

var _mark_t := 0.0
var _mark_kill := false
var last_marker := ""          # "hit" / "kill" (for tests)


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
	if GameState.weapon_drawn:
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
