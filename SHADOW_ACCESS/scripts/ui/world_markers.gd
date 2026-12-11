class_name WorldMarkers
extends Control
## Screen-space navigation markers, projected every frame from real world positions:
## - objective markers (main = red, optional = teal; the recommended one is larger), with
##   distance, an up/down arrow when the target is on another floor, and an edge arrow
##   when it is off screen / behind the camera;
## - small markers over NPC heads by category (important, informant, guard), only within
##   a short range so the screen stays clean.
## Markers vanish as soon as an objective is no longer active or the mission ends.

const NPC_RANGE := 14.0

var world: Node


func _ready() -> void:
	UiTheme.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


## [{id, screen: Vector2, on_screen: bool, dist: float, floor: int}] for the active markers.
func projected_objectives() -> Array:
	var out: Array = []
	if world == null or world.cam == null or world.player == null or world.hud == null:
		return out
	var cam: Camera3D = world.cam.cam
	var c: Vector3 = world.player.global_position
	for mk in world.hud.minimap.objective_markers():
		var wp: Vector3 = mk["pos"] + Vector3(0, 1.2, 0)
		var behind := cam.is_position_behind(wp)
		var sp := cam.unproject_position(wp)
		var r := Rect2(Vector2(40, 40), size - Vector2(80, 80))
		var on := not behind and r.has_point(sp)
		if not on:
			var center := size * 0.5
			var d := sp - center
			if behind:
				d = -d
			if d.length() < 1.0:
				d = Vector2(0, 1)
			var sx := (r.size.x * 0.5) / maxf(absf(d.x), 0.001)
			var sy := (r.size.y * 0.5) / maxf(absf(d.y), 0.001)
			sp = center + d * minf(sx, sy)
		var dy: float = mk["pos"].y - c.y
		out.append({"id": mk["id"], "screen": sp, "on_screen": on, "dist": c.distance_to(mk["pos"]),
			"floor": (1 if dy > 2.0 else (-1 if dy < -2.0 else 0)), "main": mk["main"], "recommended": mk["recommended"]})
	return out


func _draw() -> void:
	if world == null or not is_instance_valid(world) or not world.built:
		return
	var font := UiTheme.font_bold
	if bool(GameState.settings.get("objective_markers", true)):
		for m in projected_objectives():
			# keep the screen clean: optional goals only when close and in view,
			# other main goals only within 35 m; the recommended goal always
			if not m["recommended"]:
				if not m["main"] and (m["dist"] > 18.0 or not m["on_screen"]):
					continue
				if m["main"] and m["dist"] > 35.0:
					continue
			var col := Color(0.88, 0.24, 0.18) if m["main"] else Color(0.18, 0.66, 0.68)
			if not m["recommended"] and m["main"]:
				col.a = 0.75
			var p: Vector2 = m["screen"]
			var s := 11.0 if m["recommended"] else 8.0
			# diamond
			var dia := PackedVector2Array([p + Vector2(0, -s), p + Vector2(s, 0), p + Vector2(0, s), p + Vector2(-s, 0)])
			draw_colored_polygon(dia, col)
			draw_polyline(dia + PackedVector2Array([dia[0]]), Color(0, 0, 0, 0.6), 1.5, true)
			draw_circle(p, 2.5, Color(1, 1, 1, 0.95))
			if not m["on_screen"]:
				var dir: Vector2 = (p - size * 0.5).normalized()
				var tip := p + dir * (s + 10.0)
				draw_colored_polygon(PackedVector2Array([tip, p + dir * (s + 2.0) + dir.orthogonal() * 6.0, p + dir * (s + 2.0) - dir.orthogonal() * 6.0]), col)
			var label := "%d м" % int(m["dist"]) if Loc.lang == "ru" else "%d m" % int(m["dist"])
			if m["floor"] != 0:
				label += "  ▲" if m["floor"] > 0 else "  ▼"
			if m["recommended"] or m["dist"] < 40.0:
				draw_string(font, p + Vector2(-40, s + 18), label, HORIZONTAL_ALIGNMENT_CENTER, 80, 14, Color(0, 0, 0, 0.6))
				draw_string(font, p + Vector2(-41, s + 17), label, HORIZONTAL_ALIGNMENT_CENTER, 80, 14, Color(1, 1, 1, 0.95))
	var mode := int(GameState.settings.get("npc_markers", 1))
	if mode == 0:
		return
	var cam: Camera3D = world.cam.cam
	var pc: Vector3 = world.player.global_position
	for n in world.npcs:
		var npc: NPC = n
		var cat := npc.category()
		if cat == "civilian" or (cat == "guard" and mode < 2):
			continue
		var d := npc.global_position.distance_to(pc)
		if d > NPC_RANGE:
			continue
		var hp := npc.global_position + Vector3(0, 2.05, 0)
		if cam.is_position_behind(hp):
			continue
		var sp := cam.unproject_position(hp)
		if not Rect2(Vector2.ZERO, size).has_point(sp):
			continue
		var a := clampf(1.2 - d / NPC_RANGE, 0.25, 1.0)
		match cat:
			"important":
				var dia := PackedVector2Array([sp + Vector2(0, -7), sp + Vector2(6, 0), sp + Vector2(0, 7), sp + Vector2(-6, 0)])
				draw_colored_polygon(dia, Color(0.95, 0.72, 0.2, a))
			"informant":
				draw_circle(sp, 6.0, Color(0.18, 0.66, 0.68, a))
				for i in 3:
					draw_circle(sp + Vector2(-3 + i * 3, 0), 1.0, Color(1, 1, 1, a))
			"guard":
				draw_colored_polygon(PackedVector2Array([sp + Vector2(0, 6), sp + Vector2(-5, -3), sp + Vector2(5, -3)]), Color(0.35, 0.45, 0.8, a * 0.8))
