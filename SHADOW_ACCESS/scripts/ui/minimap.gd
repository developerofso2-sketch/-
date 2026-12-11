class_name Minimap
extends Control
## Radar fed directly by the game systems (no decoration): every frame it reads the real
## positions of the player, NPCs, doors, stairs/elevators, interactables and the mission's
## objective markers and draws them around the player.
## Modes: rotating with the camera (default) or fixed north-up. Settings: on/off, size,
## NPC dots, extra markers. Objective markers on another floor get an up/down arrow; markers
## outside the radius stick to the rim. Nothing is drawn for completed objectives.

const BASE_SIZE := Vector2(196, 176)

var world: Node
var radius_m := 24.0
var _tick := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Events.settings_changed.connect(_apply)
	_apply()


func _apply() -> void:
	var k := float(GameState.settings.get("radar_size", 1.0))
	custom_minimum_size = BASE_SIZE * k
	size = custom_minimum_size
	visible = bool(GameState.settings.get("radar_on", true))


func _process(delta: float) -> void:
	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.066
		queue_redraw()


## World point -> radar pixel. Public so tests can check the mapping.
func world_to_radar(p: Vector3) -> Vector2:
	var c: Vector3 = world.player.global_position
	var scale := minf(size.x, size.y) * 0.5 / radius_m
	var d := Vector2(p.x - c.x, p.z - c.z)
	if rotating():
		# camera forward points up on the radar
		d = d.rotated(-_cam_yaw_screen())
	return size * 0.5 + d * scale


func rotating() -> bool:
	return bool(GameState.settings.get("radar_rotate", true))


func _cam_yaw_screen() -> float:
	# camera forward in world XZ is (-sin y, -cos y); rotate so it maps to (0, -1)
	var yaw: float = world.cam.get_yaw() if world.cam else 0.0
	return -yaw


func _clip_to_rim(p: Vector2, margin: float = 7.0) -> Array:
	var r := Rect2(Vector2(margin, margin), size - Vector2(margin, margin) * 2.0)
	if r.has_point(p):
		return [p, false]
	var c := size * 0.5
	var d := p - c
	var sx := (r.size.x * 0.5) / maxf(absf(d.x), 0.001)
	var sy := (r.size.y * 0.5) / maxf(absf(d.y), 0.001)
	return [c + d * minf(sx, sy), true]


func _draw() -> void:
	if world == null or not is_instance_valid(world) or world.player == null or world.level == null:
		return
	var sz := size
	var a := clampf(float(GameState.settings.get("hud_opacity", 0.85)) + 0.1, 0.4, 1.0)
	draw_rect(Rect2(Vector2.ZERO, sz), Color(0.86, 0.86, 0.86, 0.72 * a))
	var c: Vector3 = world.player.global_position
	var clip := Rect2(Vector2.ZERO, sz)
	# rooms of the current floor
	for z in world.zones.zones:
		var box: AABB = z["aabb"]
		if not (box.position.y < c.y + 0.5 and box.end.y > c.y + 0.5) or z["outdoor"] or str(z["id"]).begins_with("exit_"):
			continue
		var corners := [Vector3(box.position.x, 0, box.position.z), Vector3(box.end.x, 0, box.position.z),
			Vector3(box.end.x, 0, box.end.z), Vector3(box.position.x, 0, box.end.z)]
		var poly := PackedVector2Array()
		for q in corners:
			poly.append(world_to_radar(q))
		var t: String = z["type"]
		var col := Color(0.25, 0.25, 0.27, 0.92 * a)
		if t in ["SERVICE", "TECH"]:
			col = Color(0.34, 0.31, 0.29, 0.92 * a)
		elif t in ["OFFICE", "SECURE"]:
			col = Color(0.22, 0.24, 0.31, 0.92 * a)
		if _poly_visible(poly, clip):
			draw_colored_polygon(poly, col)
	var extra := bool(GameState.settings.get("radar_extra", true))
	if extra:
		# transitions: doors (small light ticks), stairs / elevators (icons)
		for d in world.level.doors.values():
			var dn: Node3D = d
			if absf(dn.global_position.y - c.y) < 1.5:
				var dp := world_to_radar(dn.global_position)
				if clip.has_point(dp):
					var locked: bool = dn.call("is_locked_for_player")
					draw_rect(Rect2(dp - Vector2(3, 3), Vector2(6, 6)), Color(0.85, 0.35, 0.25, a) if locked else Color(0.95, 0.95, 0.95, a))
		for nv in world.level.nav_points:
			var np: Vector3 = nv["pos"]
			if absf(np.y - c.y) > 4.5:
				continue
			var pp := world_to_radar(np)
			if not clip.has_point(pp):
				continue
			_icon_transition(pp, str(nv["kind"]), a)
		# points of interest: usable objects near the player
		for it in world.level.interactables:
			var itn: Node3D = it
			if not is_instance_valid(itn) or not itn.call("can_interact"):
				continue
			if absf(itn.global_position.y - c.y) > 1.8 or itn.global_position.distance_to(c) > radius_m * 0.8:
				continue
			var ip := world_to_radar(itn.global_position)
			if clip.has_point(ip):
				draw_circle(ip, 2.6, Color(0.95, 0.8, 0.35, a))
	# people
	if bool(GameState.settings.get("radar_npcs", true)):
		for n in world.npcs:
			var npc: NPC = n
			if absf(npc.global_position.y - c.y) > 2.5:
				continue
			var mp := world_to_radar(npc.global_position)
			if not clip.has_point(mp):
				continue
			var cat := npc.category()
			var col2 := Color(0.1, 0.1, 0.11, a)
			var r := 2.6
			match cat:
				"guard":
					col2 = Color(0.12, 0.16, 0.3, a)
					r = 3.4
				"important":
					col2 = Color(0.85, 0.62, 0.15, a)
					r = 4.0
				"informant":
					col2 = Color(0.2, 0.55, 0.55, a)
					r = 3.2
			if npc.state == NPC.S.ALERTED:
				col2 = Color(0.9, 0.15, 0.12, a)
			elif npc.susp_state >= Suspicion.State.SUSPICIOUS:
				col2 = Color(1.0, 0.6, 0.12, a)
			draw_circle(mp, r, col2)
			if cat == "guard":
				var fwd := Vector3(-sin(npc.rotation.y), 0, -cos(npc.rotation.y))
				var tip := world_to_radar(npc.global_position + fwd * 2.0)
				draw_line(mp, tip, Color(col2.r, col2.g, col2.b, 0.6 * a), 1.2, true)
	# objective markers
	for mk in objective_markers():
		var wp: Vector3 = mk["pos"]
		var rp := world_to_radar(wp)
		var res := _clip_to_rim(rp)
		var pos: Vector2 = res[0]
		var col3 := Color(0.85, 0.2, 0.16, a) if mk["main"] else Color(0.15, 0.6, 0.62, a)
		var rr := 6.0 if mk["recommended"] else 4.5
		draw_circle(pos, rr, col3)
		draw_arc(pos, rr + 2.5, 0, TAU, 18, col3, 1.4, true)
		var dy: float = wp.y - c.y
		if absf(dy) > 2.0:
			_floor_arrow(pos + Vector2(rr + 6, 0), dy > 0.0, col3)
	# player: arrow + view wedge
	var pc := sz * 0.5
	var heading: float = 0.0 if rotating() else -_cam_yaw_screen()
	var body_rel: float = world.player.body.rotation.y - (world.cam.get_yaw() if world.cam else 0.0)
	var cone_dir := Vector2(0, -1).rotated(heading)
	var wedge := PackedVector2Array([pc, pc + cone_dir.rotated(-0.55) * 34.0, pc + cone_dir.rotated(0.55) * 34.0])
	draw_colored_polygon(wedge, Color(1, 1, 1, 0.22 * a))
	var fwd2 := Vector2(0, -1).rotated(heading - body_rel)
	var right := Vector2(-fwd2.y, fwd2.x)
	var pts := PackedVector2Array([pc + fwd2 * 9.0, pc - fwd2 * 6.0 + right * 6.0, pc - fwd2 * 3.0, pc - fwd2 * 6.0 - right * 6.0])
	draw_colored_polygon(pts, Color(1, 1, 1, a))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0, 0, 0, 0.85 * a), 1.2, true)
	# north marker
	var north := pc + Vector2(0, -1).rotated(_cam_yaw_screen() if rotating() else 0.0) * (minf(sz.x, sz.y) * 0.5 - 9.0)
	draw_string(UiTheme.font_bold, north + Vector2(-4, 5), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.1, 0.1, 0.1, a))
	draw_rect(Rect2(Vector2.ZERO, sz), Color(1, 1, 1, 0.55 * a), false, 1.0)


func _poly_visible(poly: PackedVector2Array, clip: Rect2) -> bool:
	for p in poly:
		if clip.grow(60).has_point(p):
			return true
	return false


func _icon_transition(p: Vector2, kind: String, a: float) -> void:
	var col := Color(0.05, 0.05, 0.06, a)
	if kind == "elevator":
		draw_rect(Rect2(p - Vector2(5, 5), Vector2(10, 10)), Color(1, 1, 1, a))
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -4), p + Vector2(-3, -1), p + Vector2(3, -1)]), col)
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, 4), p + Vector2(-3, 1), p + Vector2(3, 1)]), col)
	else:
		draw_rect(Rect2(p - Vector2(5, 5), Vector2(10, 10)), Color(1, 1, 1, a))
		for i in 3:
			draw_line(p + Vector2(-4 + i * 3, 4 - i * 3), p + Vector2(-1 + i * 3, 4 - i * 3), col, 1.2)


func _floor_arrow(p: Vector2, up: bool, col: Color) -> void:
	var s := -1.0 if up else 1.0
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, 5 * s), p + Vector2(-4, -2 * s), p + Vector2(4, -2 * s)]), col)


## Active objective markers from the mission data: [{id, pos, main, recommended}].
func objective_markers() -> Array:
	var out: Array = []
	var m: Mission = world.mission if world else null
	if m == null or m.finished:
		return out
	var rec := m.recommended()
	for o in m.objectives:
		var id: String = o["id"]
		if m.state_of(id) != Mission.State.ACTIVE:
			continue
		var p := m.marker_for(id)
		if p == Vector3.INF:
			continue
		var main: bool = o.get("main", false)
		if not main and not bool(GameState.settings.get("radar_extra", true)):
			continue
		out.append({"id": id, "pos": p, "main": main, "recommended": id == rec})
	return out
