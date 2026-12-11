class_name MenuBackground
extends Control
## Animated 2D backdrop: navy gradient, drifting diagonal colour bands and a dot grid.

var t := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

func _draw() -> void:
	var s := size
	# vertical gradient
	var steps := 24
	for i in steps:
		var c := Color("15183a").lerp(Color("07081a"), float(i) / steps)
		draw_rect(Rect2(0, s.y * i / steps, s.x, s.y / steps + 1), c)
	# diagonal bands
	var bands := [[UITheme.PRIMARY, 0.62, 180.0, 0.9], [UITheme.ACCENT, 0.74, 70.0, 0.55], [UITheme.HIGHLIGHT, 0.83, 26.0, 0.8]]
	for b in bands:
		var x: float = s.x * b[1] + sin(t * 0.35 + b[1] * 9.0) * 26.0
		var w: float = b[2]
		var col: Color = b[0]; col.a = 0.16 * b[3] + 0.06
		var k := s.y * 0.45
		draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + w, 0), Vector2(x + w - k * 2.2, s.y), Vector2(x - k * 2.2, s.y)]), col)
	# dot grid
	var g := 64.0
	var off := fmod(t * 12.0, g)
	var y := -g
	while y < s.y + g:
		var x2 := -g
		while x2 < s.x + g:
			draw_circle(Vector2(x2 + off, y + off * 0.5), 1.6, Color(1, 1, 1, 0.07))
			x2 += g
		y += g
