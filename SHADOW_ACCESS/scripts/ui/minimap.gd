class_name Minimap
extends Control
## Bottom-left mini map in the style of the reference HUD: a light translucent plan of the
## current floor around the player (north up), the player arrow, people as dots (guards
## darker, anyone suspicious amber, alerted red) and the current mission target.

var world: Node
var radius_m := 26.0
var _tick := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(190, 170)


func _process(delta: float) -> void:
	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.1
		queue_redraw()


func _to_map(p: Vector3, center: Vector3, scale: float) -> Vector2:
	return size * 0.5 + Vector2(p.x - center.x, p.z - center.z) * scale


func _draw() -> void:
	if world == null or not is_instance_valid(world) or world.player == null:
		return
	var sz := size
	var a := float(GameState.settings.get("hud_opacity", 0.85))
	draw_rect(Rect2(Vector2.ZERO, sz), Color(0.86, 0.86, 0.86, 0.72 * a))
	var c: Vector3 = world.player.global_position
	var upper := c.y > 3.0
	var scale := minf(sz.x, sz.y) * 0.5 / radius_m
	var clip := Rect2(Vector2.ZERO, sz)
	for z in world.zones.zones:
		var box: AABB = z["aabb"]
		var on_floor := box.position.y < c.y + 0.5 and box.end.y > c.y + 0.5
		if not on_floor or z["outdoor"] or str(z["id"]).begins_with("exit_"):
			continue
		var r := Rect2(_to_map(box.position, c, scale), Vector2(box.size.x, box.size.z) * scale)
		r = r.intersection(clip)
		if r.size.x <= 0 or r.size.y <= 0:
			continue
		var t: String = z["type"]
		var col := Color(0.25, 0.25, 0.27, 0.9 * a)
		if t in ["SERVICE", "TECH"]:
			col = Color(0.33, 0.31, 0.3, 0.9 * a)
		elif t in ["OFFICE", "SECURE"]:
			col = Color(0.22, 0.24, 0.3, 0.9 * a)
		draw_rect(r.grow(-0.5), col)
	# target marker
	var target := _target_point()
	if target != Vector3.INF and absf(target.y - c.y) < 3.0:
		var tp := _to_map(target, c, scale)
		tp = Vector2(clampf(tp.x, 6, sz.x - 6), clampf(tp.y, 6, sz.y - 6))
		draw_circle(tp, 5.0, Color(0.85, 0.2, 0.18, a))
		draw_arc(tp, 8.0, 0, TAU, 16, Color(0.85, 0.2, 0.18, a), 1.5, true)
	# people
	for n in world.npcs:
		var npc: NPC = n
		if absf(npc.global_position.y - c.y) > 2.5:
			continue
		var mp := _to_map(npc.global_position, c, scale)
		if not clip.has_point(mp):
			continue
		var col2 := Color(0.08, 0.08, 0.09, a)
		if npc.state == NPC.S.ALERTED:
			col2 = Color(0.9, 0.15, 0.12, a)
		elif npc.susp_state >= Suspicion.State.SUSPICIOUS:
			col2 = Color(1.0, 0.65, 0.15, a)
		draw_circle(mp, 3.6 if npc.is_guard else 2.6, col2)
	# player arrow (camera-relative heading)
	var yaw: float = world.player.body.rotation.y
	var fwd := Vector2(-sin(yaw), -cos(yaw))
	var right := Vector2(-fwd.y, fwd.x)
	var pc := sz * 0.5
	var pts := PackedVector2Array([pc + fwd * 9.0, pc - fwd * 6.0 + right * 6.0, pc - fwd * 3.0, pc - fwd * 6.0 - right * 6.0])
	draw_colored_polygon(pts, Color(1, 1, 1, a))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0, 0, 0, 0.8 * a), 1.2, true)
	# north
	draw_string(UiTheme.font_bold, Vector2(sz.x - 16, sz.y - 6), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.1, 0.1, 0.1, a))
	draw_rect(Rect2(Vector2.ZERO, sz), Color(1, 1, 1, 0.5 * a), false, 1.0)


func _target_point() -> Vector3:
	var m: Mission = world.mission
	if m == null:
		return Vector3.INF
	if m.state_of("escape") == Mission.State.ACTIVE:
		return Vector3(35.5, 0, -11.2) if world.player.global_position.x > 15.0 else Vector3(-10, 0, 40)
	if m.state_of("confirm_info") == Mission.State.ACTIVE:
		return Vector3(1.6, ComplexLevel.UP_Y, -1.7)
	if m.state_of("find_document") == Mission.State.ACTIVE and GameState.mission_time > 0.0:
		if m.state_of("office_access") == Mission.State.COMPLETED:
			return Vector3(9.55, ComplexLevel.UP_Y, 4.1)
	return Vector3.INF
