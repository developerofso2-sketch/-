class_name ItemIcon
extends Control
## Flat tactical item icons drawn as vector glyphs (no texture assets): pistol, clothing,
## keycard, key, document/folder, clue note, mission item.

var item_id := ""
var tint := Color(0.92, 0.92, 0.9)


func setup(id: String, px: float = 44.0) -> ItemIcon:
	item_id = id
	custom_minimum_size = Vector2(px, px)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	return self


func _draw() -> void:
	var s := minf(size.x, size.y)
	var c := size * 0.5
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.06))
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.14), false, 1.0)
	var it := GameData.item(item_id)
	var cat := str(it.get("category", ""))
	var k := s * 0.32
	match cat:
		"weapons":
			draw_rect(Rect2(c + Vector2(-k * 1.1, -k * 0.35), Vector2(k * 1.7, k * 0.42)), tint)
			draw_rect(Rect2(c + Vector2(k * 0.55, -k * 0.27), Vector2(k * 0.6, k * 0.26)), tint.darkened(0.3))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-k, 0.05 * k), c + Vector2(-k * 0.5, 0.05 * k), c + Vector2(-k * 0.65, k * 0.9), c + Vector2(-k * 1.1, k * 0.9)]), tint)
		"clothes":
			var col := Humanoid.color_of(GameData.outfit(str(it.get("outfit", ""))).get("colors", {}).get("jacket", "#888888"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-k * 0.45, -k), c + Vector2(-k * 1.1, -k * 0.55), c + Vector2(-k * 0.8, -k * 0.05),
				c + Vector2(-k * 0.55, -k * 0.25), c + Vector2(-k * 0.55, k), c + Vector2(k * 0.55, k), c + Vector2(k * 0.55, -k * 0.25),
				c + Vector2(k * 0.8, -k * 0.05), c + Vector2(k * 1.1, -k * 0.55), c + Vector2(k * 0.45, -k)]), col.lightened(0.15))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-k * 0.3, -k), c + Vector2(0, -k * 0.55), c + Vector2(k * 0.3, -k)]), Color(0.9, 0.9, 0.88))
		"passes":
			draw_rect(Rect2(c - Vector2(k * 1.1, k * 0.7), Vector2(k * 2.2, k * 1.4)), tint)
			draw_rect(Rect2(c - Vector2(k * 0.9, k * 0.45), Vector2(k * 0.6, k * 0.7)), Color(0.85, 0.24, 0.18))
			draw_rect(Rect2(c + Vector2(-k * 0.1, -k * 0.3), Vector2(k * 0.9, k * 0.1)), Color(0.2, 0.2, 0.22))
			draw_rect(Rect2(c + Vector2(-k * 0.1, 0), Vector2(k * 0.7, k * 0.1)), Color(0.2, 0.2, 0.22))
		"keys":
			draw_arc(c + Vector2(-k * 0.5, 0), k * 0.42, 0, TAU, 18, tint, 3.0, true)
			draw_line(c + Vector2(-k * 0.1, 0), c + Vector2(k * 1.0, 0), tint, 3.0)
			draw_line(c + Vector2(k * 0.7, 0), c + Vector2(k * 0.7, k * 0.35), tint, 3.0)
			draw_line(c + Vector2(k * 0.95, 0), c + Vector2(k * 0.95, k * 0.3), tint, 3.0)
		"mission":
			draw_rect(Rect2(c - Vector2(k * 0.85, k), Vector2(k * 1.7, k * 2.0)), Color(0.85, 0.24, 0.18))
			draw_rect(Rect2(c - Vector2(k * 0.55, k * 0.6), Vector2(k * 1.1, k * 0.12)), Color(1, 1, 1, 0.9))
		_:
			draw_rect(Rect2(c - Vector2(k * 0.75, k), Vector2(k * 1.5, k * 2.0)), tint)
			for i in 4:
				draw_line(c + Vector2(-k * 0.5, -k * 0.6 + i * k * 0.4), c + Vector2(k * 0.5, -k * 0.6 + i * k * 0.4), Color(0.3, 0.3, 0.32), 1.5)
