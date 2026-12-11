class_name HitMarker
extends Control
## Centre-screen X marker. White = hit, red = elimination.
## Diagonal strokes leave the very centre open so the target stays visible.

@export var color := Color.WHITE
@export var inner := 14.0      ## gap from centre, px
@export var length := 16.0
@export var thickness := 4.0
@export var duration := 0.22

var _tween: Tween

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate.a = 0.0
	pivot_offset = size * 0.5

func _draw() -> void:
	var c := size * 0.5
	for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var dir: Vector2 = d.normalized()
		# dark outline for readability on bright walls, then the colour stroke
		draw_line(c + dir * (inner - 1), c + dir * (inner + length + 1), Color(0, 0, 0, 0.55), thickness + 3.0, true)
		draw_line(c + dir * inner, c + dir * (inner + length), color, thickness, true)

func pop(strength := 1.0) -> void:
	if _tween: _tween.kill()
	pivot_offset = size * 0.5
	scale = Vector2.ONE * (1.0 + 0.45 * strength)
	modulate.a = 1.0
	_tween = create_tween().set_parallel()
	_tween.tween_property(self, "scale", Vector2.ONE, duration * 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "modulate:a", 0.0, duration * 0.6).set_delay(duration * 0.4)

func is_showing() -> bool:
	return modulate.a > 0.01
