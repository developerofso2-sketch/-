class_name MenuBackground
extends Control
## Main-menu backdrop: the project's own render (assets/ui/menu_background.jpg — the server
## room of ALTAIR CENTER) drawn "cover"-style: aspect ratio kept, scaled to fill, centred,
## never stretched. A light left-side gradient keeps the menu readable; a very slow drift
## (Ken Burns) keeps it alive. Falls back to a plain gradient if the image is missing.

const IMAGE := "res://assets/ui/menu_background.jpg"

var dim := 0.0
var _tex: Texture2D
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(IMAGE):
		_tex = load(IMAGE)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var sz := size
	draw_rect(Rect2(Vector2.ZERO, sz), Color(0.03, 0.02, 0.025))
	if _tex:
		var ts := _tex.get_size()
		var zoom := 1.04 + 0.02 * sin(_t * 0.05)
		var s := maxf(sz.x / ts.x, sz.y / ts.y) * zoom
		var d := ts * s
		var off := (sz - d) * 0.5 + Vector2(sin(_t * 0.03) * 10.0, 0)
		draw_texture_rect(_tex, Rect2(off, d), false)
	# readability: gradient from the left edge, plus optional overall dim
	var steps := 24
	for i in steps:
		var x0 := sz.x * 0.62 * float(i) / steps
		var w := sz.x * 0.62 / steps + 1.0
		var a := 0.72 * pow(1.0 - float(i) / steps, 1.4)
		draw_rect(Rect2(x0, 0, w, sz.y), Color(0, 0, 0, a))
	draw_rect(Rect2(0, sz.y * 0.8, sz.x, sz.y * 0.2), Color(0, 0, 0, 0.25))
	if dim > 0.0:
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0, 0, 0, dim))
