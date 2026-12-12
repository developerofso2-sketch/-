class_name Hud
extends Control
## In-game HUD, laid out after the user's reference: no boxes, white caps with soft
## shadows straight over the picture. Top-left: objectives with small coloured markers
## (tap to cycle main / all / folded). Top-right: mission progress with a thin bar.
## Bottom-left: mini map with the disguise and zone line above it. Top-centre: suspicion
## readout (only while someone notices you) and alarm line. Right: notifications.

var world: Node
var obj_box: VBoxContainer
var obj_list: VBoxContainer
var obj_header: Button
var obj_mode := 0          # 0 main objectives, 1 all, 2 folded
var progress_label: Label
var progress_fill: ColorRect
var progress_track: ColorRect
var minimap: Minimap
var disguise_label: Label
var zone_label: Label
var susp_root: VBoxContainer
var susp_fill: ColorRect
var susp_text: Label
var alarm_label: Label
var toast_box: VBoxContainer
var fps_label: Label
var aim: AimOverlay
var equip_label: Label
var _bottom_left: VBoxContainer
var _tick := 0.0
var _last_zone := ""


func _ready() -> void:
	UiTheme.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UiTheme.get_theme()
	_build()
	Events.message.connect(_on_toast)
	Events.objective_updated.connect(func(_a, _b): _rebuild_objectives())
	Events.outfit_changed.connect(func(_o): _update_status(true))
	Events.item_added.connect(func(_i): _update_status(true))
	Events.language_changed.connect(_on_language)
	Events.settings_changed.connect(_apply_settings)
	Events.alarm_raised.connect(func(_s): _on_toast(Loc.t("msg_alarm"), "danger"))
	Events.alarm_cleared.connect(func(): _on_toast(Loc.t("msg_alarm_clear"), "info"))
	Events.checkpoint_saved.connect(func(): _on_toast(Loc.t("msg_checkpoint"), "save"))
	_apply_settings()


func _build() -> void:
	# --- objectives, top-left
	obj_box = VBoxContainer.new()
	obj_box.position = Vector2(28, 18)
	obj_box.add_theme_constant_override("separation", 4)
	add_child(obj_box)
	obj_header = Button.new()
	obj_header.flat = true
	obj_header.alignment = HORIZONTAL_ALIGNMENT_LEFT
	obj_header.add_theme_font_size_override("font_size", 14)
	obj_header.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	obj_header.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	for st in ["normal", "hover", "pressed", "focus"]:
		obj_header.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	obj_header.custom_minimum_size = Vector2(0, 30)
	obj_header.pressed.connect(toggle_objectives)
	obj_box.add_child(obj_header)
	obj_list = VBoxContainer.new()
	obj_list.add_theme_constant_override("separation", 6)
	obj_box.add_child(obj_list)
	# --- mission progress, top-right (left of the touch buttons)
	var pr := VBoxContainer.new()
	pr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pr.position = Vector2(-560, 20)
	pr.custom_minimum_size = Vector2(320, 0)
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pr)
	progress_label = UiTheme.hud_label("", 16, UiTheme.TEXT, true)
	progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	progress_label.mouse_filter = Control.MOUSE_FILTER_STOP
	progress_label.gui_input.connect(func(e: InputEvent):
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
			if world and world.overlays:
				world.overlays.open_tasks())
	pr.mouse_filter = Control.MOUSE_FILTER_PASS
	pr.add_child(progress_label)
	progress_track = ColorRect.new()
	progress_track.color = Color(1, 1, 1, 0.25)
	progress_track.custom_minimum_size = Vector2(320, 2)
	pr.add_child(progress_track)
	equip_label = UiTheme.hud_label("", 15, UiTheme.TEXT, true)
	equip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pr.add_child(equip_label)
	progress_fill = ColorRect.new()
	progress_fill.color = Color(1, 1, 1, 0.95)
	progress_fill.size = Vector2(0, 2)
	progress_track.add_child(progress_fill)
	# --- suspicion + alarm, top-centre
	var top := VBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_CENTER_TOP)
	# kept clear of the mission/progress block on the right (starts 560 px from the edge)
	top.position = Vector2(-300, 18)
	top.custom_minimum_size = Vector2(460, 0)
	top.add_theme_constant_override("separation", 4)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	susp_root = VBoxContainer.new()
	susp_root.add_theme_constant_override("separation", 4)
	top.add_child(susp_root)
	susp_text = UiTheme.hud_label("", 16, UiTheme.WARN, true)
	susp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	susp_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	susp_text.custom_minimum_size = Vector2(460, 0)
	susp_root.add_child(susp_text)
	var track := ColorRect.new()
	track.color = Color(1, 1, 1, 0.2)
	track.custom_minimum_size = Vector2(0, 3)
	susp_root.add_child(track)
	susp_fill = ColorRect.new()
	susp_fill.color = UiTheme.WARN
	susp_fill.size = Vector2(0, 3)
	track.add_child(susp_fill)
	alarm_label = UiTheme.hud_label("", 18, UiTheme.DANGER, true)
	alarm_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alarm_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	alarm_label.custom_minimum_size = Vector2(460, 0)
	top.add_child(alarm_label)
	# --- bottom-left: disguise / zone + mini map
	_bottom_left = VBoxContainer.new()
	_bottom_left.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_bottom_left.add_theme_constant_override("separation", 3)
	_bottom_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bottom_left)
	disguise_label = UiTheme.hud_label("", 16, UiTheme.TEXT, true)
	_bottom_left.add_child(disguise_label)
	zone_label = UiTheme.hud_label("", 13, UiTheme.MUTED)
	_bottom_left.add_child(zone_label)
	minimap = Minimap.new()
	minimap.world = world
	_bottom_left.add_child(minimap)
	# --- notifications, right
	toast_box = VBoxContainer.new()
	toast_box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	toast_box.position = Vector2(-500, 128)
	toast_box.custom_minimum_size = Vector2(470, 0)
	toast_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	toast_box.add_theme_constant_override("separation", 6)
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toast_box)
	aim = AimOverlay.new()
	add_child(aim)
	fps_label = UiTheme.hud_label("", 13, UiTheme.MUTED)
	fps_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	fps_label.position = Vector2(28, 0)
	add_child(fps_label)
	_on_language()


func _apply_settings() -> void:
	fps_label.visible = bool(GameState.settings.get("show_fps", false))
	var mirror := bool(GameState.settings.get("left_handed", false))
	var a := float(GameState.settings.get("hud_opacity", 0.85))
	modulate.a = clampf(a + 0.15, 0.4, 1.0)
	_layout_bottom_left(mirror)


func _layout_bottom_left(mirror: bool) -> void:
	var vp := get_viewport_rect().size
	_bottom_left.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT if mirror else Control.PRESET_BOTTOM_LEFT)
	_bottom_left.position = Vector2(vp.x - 220, vp.y - 236) if mirror else Vector2(24, vp.y - 236)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _bottom_left:
		_layout_bottom_left(bool(GameState.settings.get("left_handed", false)))


func _on_language() -> void:
	_rebuild_objectives()
	_update_status(true)


func toggle_objectives() -> void:
	obj_mode = (obj_mode + 1) % 3
	Sfx.play_ui("ui_switch", -8.0)
	_rebuild_objectives()


func _marker(col: Color, done: bool) -> Control:
	var r := ColorRect.new()
	r.custom_minimum_size = Vector2(16, 16)
	r.color = col if not done else Color(col.r, col.g, col.b, 0.35)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var dot := ColorRect.new()
	dot.color = Color(1, 1, 1, 0.9)
	dot.position = Vector2(5, 5)
	dot.size = Vector2(6, 6)
	r.add_child(dot)
	return r


func _rebuild_objectives() -> void:
	if obj_list == null:
		return
	for c in obj_list.get_children():
		c.queue_free()
	obj_list.visible = obj_mode != 2
	var m: Mission = world.mission if world else null
	var hint: String = ["▾", "▾", "▸"][obj_mode]
	obj_header.text = "%s %s" % [hint, Loc.t("hud_objectives").to_upper()]
	_update_progress()
	if obj_mode == 2 or m == null:
		return
	for o in m.objectives:
		var st := m.state_of(o["id"])
		if st == Mission.State.LOCKED:
			continue
		var main: bool = o.get("main", false)
		if not main and obj_mode == 0:
			continue
		var done := st == Mission.State.COMPLETED
		var failed := st == Mission.State.FAILED
		if done and obj_mode == 0:
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var col := Color(0.82, 0.24, 0.16) if main else Color(0.22, 0.62, 0.62)
		row.add_child(_marker(col, done or failed))
		var txt := Loc.t(o.get("title_key", "")).to_upper()
		if o["id"] == m.recommended():
			txt = "› " + txt
		if done:
			txt = "✓ " + txt
		elif failed:
			txt = "✕ " + txt
		var l := UiTheme.hud_label(txt, 16 if main else 14, UiTheme.TEXT if (main and not done) else UiTheme.MUTED, true)
		row.add_child(l)
		obj_list.add_child(row)


func _update_progress() -> void:
	if world == null or world.mission == null or progress_label == null:
		return
	var m: Mission = world.mission
	var done := 0
	var total := 0
	for o in m.objectives:
		total += 1
		if m.state_of(o["id"]) == Mission.State.COMPLETED:
			done += 1
	progress_label.text = "%s   %d/%d  ☰" % [Loc.t(str(m.data.get("title_key", "mission_title"))), done, total]
	progress_fill.size = Vector2(progress_track.custom_minimum_size.x * float(done) / maxf(total, 1), 2)


func _process(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.1
	_update_status(false)
	if equip_label and world and world.player and world.player.weapon:
		var w: Weapon = world.player.weapon
		var wname := Loc.t(str(GameData.item(w.wid).get("name_key", "item_pistol"))).to_upper()
		if GameState.weapon_drawn:
			equip_label.text = "%s   %s%s" % [wname, w.ammo_text(), ("  · " + Loc.t("hud_reloading")) if w.reloading else ("  · " + Loc.t("hud_switching") if w.switching else "")]
		elif GameState.active_tool == "coin" and GameState.coins > 0:
			equip_label.text = "%s × %d" % [Loc.t("item_coin").to_upper(), GameState.coins]
		elif not GameState.carried_weapons().is_empty():
			equip_label.text = Loc.t("hud_hands").to_upper()
		else:
			equip_label.text = ""
	if fps_label.visible:
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()


func _update_status(force: bool) -> void:
	if world == null or not is_instance_valid(world) or world.player == null:
		return
	if minimap.world == null:
		minimap.world = world
	var o := GameData.outfit(GameState.outfit)
	disguise_label.text = Loc.t(o.get("name_key", "")).to_upper()
	var z: Dictionary = world.zones.zone_at(world.player.global_position)
	var zt: String = z["type"]
	var allowed := Access.zone_allowed(GameState.outfit, GameState.items, zt)
	var zkey := str(z["id"])
	if force or zkey + str(allowed) != _last_zone:
		_last_zone = zkey + str(allowed)
		var room := Loc.t("room_" + zkey)
		var access := Loc.t("hud_allowed") if allowed else Loc.t("hud_trespass")
		zone_label.text = "%s · %s" % [room, access]
		zone_label.add_theme_color_override("font_color", UiTheme.MUTED if allowed else UiTheme.WARN)
		disguise_label.add_theme_color_override("font_color", UiTheme.TEXT if allowed else UiTheme.WARN)
	# suspicion: strongest NPC
	var best := 0.0
	var best_npc: NPC = null
	for n in world.npcs:
		var npc: NPC = n
		if npc.suspicion > best:
			best = npc.suspicion
			best_npc = npc
	if best < Suspicion.T_NOTICED or best_npc == null:
		susp_root.visible = false
	else:
		susp_root.visible = true
		var frac := clampf(best / Suspicion.T_ALERT, 0.0, 1.0)
		susp_fill.size = Vector2(480.0 * frac, 3)
		var st := Suspicion.state_for(best, best_npc.is_guard)
		var key := "susp_noticed"
		var col := UiTheme.WARN
		match st:
			Suspicion.State.SUSPICIOUS:
				key = "susp_suspicious"
			Suspicion.State.INVESTIGATING:
				key = "susp_investigating"
				col = Color(1.0, 0.55, 0.25)
			Suspicion.State.ALERT:
				key = "susp_alert"
				col = UiTheme.DANGER
		if best_npc.state == NPC.S.ALERTED:
			key = "susp_alert"
			col = UiTheme.DANGER
		susp_fill.color = col
		var r := Loc.t(best_npc.reason) if best_npc.reason != "" else ""
		susp_text.text = ("%s — %s%s" % [Loc.t(key), best_npc.display_name, (" · " + r) if r != "" else ""]).to_upper()
		susp_text.add_theme_color_override("font_color", col)
	if GameState.alarm_active:
		alarm_label.text = Loc.t("hud_alarm").to_upper()
	elif GameState.is_compromised():
		alarm_label.text = Loc.t("hud_compromised").to_upper()
	else:
		alarm_label.text = ""
	alarm_label.visible = alarm_label.text != ""


func _on_toast(text: String, kind: String) -> void:
	var col := UiTheme.TEXT
	var marker := Color(1, 1, 1, 0.8)
	match kind:
		"warn":
			col = UiTheme.WARN
			marker = UiTheme.WARN
		"danger":
			col = UiTheme.DANGER
			marker = UiTheme.DANGER
		"objective":
			marker = Color(0.82, 0.24, 0.16)
		"item", "outfit":
			marker = Color(0.22, 0.62, 0.62)
		"save":
			col = UiTheme.MUTED
			marker = Color(1, 1, 1, 0.4)
	if kind in ["objective", "item", "outfit", "warn"]:
		Sfx.play_ui("ui_notify", -10.0)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := UiTheme.hud_label(text, 16, col, kind in ["objective", "danger"])
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.custom_minimum_size = Vector2(430, 0)
	row.add_child(l)
	var bar := ColorRect.new()
	bar.color = marker
	bar.custom_minimum_size = Vector2(3, 22)
	row.add_child(bar)
	toast_box.add_child(row)
	while toast_box.get_child_count() > 4:
		var old := toast_box.get_child(0)
		toast_box.remove_child(old)
		old.queue_free()
	var tw := row.create_tween()
	row.modulate.a = 0.0
	tw.tween_property(row, "modulate:a", 1.0, 0.2)
	tw.tween_interval(3.6 if kind != "objective" else 5.0)
	tw.tween_property(row, "modulate:a", 0.0, 0.5)
	tw.tween_callback(row.queue_free)
