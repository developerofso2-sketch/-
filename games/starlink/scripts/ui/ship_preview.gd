class_name ShipPreview
extends Control
## Big rotating hologram of one ship (hangar, lobby, collection).

var idx := 0
var hue := 0.0
var t := 0.0
var sc := 3.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(dt: float) -> void:
	t += dt
	queue_redraw()

func _draw() -> void:
	var c := size / 2.0
	var pal := Art.palette(idx, hue)
	for k in 3:
		draw_arc(c + Vector2(0, size.y * 0.32), size.x * (0.18 + k * 0.07), 0, TAU, 48, Color(pal.glow, 0.25 - k * 0.07), 2.0, true)
	var bob := sin(t * 1.6) * 8.0
	var tilt := sin(t * 0.9) * 0.18
	Art.draw_ship(self, idx, hue, c + Vector2(0, bob), -PI / 2 + tilt, sc, t, 0, 0.0, 1.0, 1.0 + 0.3 * sin(t * 3.0))
