class_name Crosshair
extends Control
## Dynamic crosshair: gap widens with movement/firing, tightens while aiming.

var gap := 10.0
var target_gap := 10.0
var color := Color(1, 1, 1, 0.95)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	gap = lerpf(gap, target_gap, 1.0 - exp(-delta * 16.0))
	queue_redraw()

func _draw() -> void:
	var c := size * 0.5
	var l := 11.0
	for d in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		draw_line(c + d * gap, c + d * (gap + l), Color(0, 0, 0, 0.5), 5.0)
		draw_line(c + d * gap, c + d * (gap + l), color, 2.5)
	draw_circle(c, 2.6, Color(0, 0, 0, 0.5))
	draw_circle(c, 1.6, UITheme.ACCENT)
