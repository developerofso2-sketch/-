class_name Hud
extends Control
## In-game HUD: objectives (tap to fold), disguise + zone access line, suspicion meter
## with the reason, alarm banner, toasts, checkpoint marker, optional FPS counter.

var world: Node
var obj_panel: PanelContainer
var obj_list: VBoxContainer
var obj_header: Button
var obj_mode := 0          # 0 main objectives, 1 all, 2 folded
var disguise_label: Label
var zone_label: Label
var susp_root: Control
var susp_bar: ColorRect
var susp_fill: ColorRect
var susp_text: Label
var alarm_label: Label
var toast_box: VBoxContainer
var fps_label: Label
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
	# objectives (top-left)
	obj_panel = PanelContainer.new()
	obj_panel.position = Vector2(24, 20)
	obj_panel.add_theme_stylebox_override("panel", UiTheme.box(Color(0.03, 0.035, 0.05, 0.62), 12, UiTheme.LINE, 1, 16))
	add_child(obj_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	obj_panel.add_child(v)
	obj_header = Button.new()
	obj_header.flat = true
	obj_header.alignment = HORIZONTAL_ALIGNMENT_LEFT
	obj_header.add_theme_font_size_override("font_size", 18)
	obj_header.add_theme_color_override("font_color", UiTheme.ACCENT)
	obj_header.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	obj_header.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	obj_header.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	obj_header.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	obj_header.custom_minimum_size = Vector2(0, 40)
	obj_header.pressed.connect(toggle_objectives)
	v.add_child(obj_header)
	obj_list = VBoxContainer.new()
	obj_list.add_theme_constant_override("separation", 4)
	v.add_child(obj_list)
	# status (top centre)
	var top_panel := PanelContainer.new()
	top_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	top_panel.position = Vector2(-270, 12)
	top_panel.custom_minimum_size = Vector2(540, 0)
	top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_panel.add_theme_stylebox_override("panel", UiTheme.box(Color(0.02, 0.025, 0.035, 0.42), 14, Color(0, 0, 0, 0), 0, 10))
	add_child(top_panel)
	var top := VBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_BEGIN
	top.add_theme_constant_override("separation", 2)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_panel.add_child(top)
	disguise_label = UiTheme.label("", 21, UiTheme.TEXT, true)
	disguise_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(disguise_label)
	zone_label = UiTheme.label("", 17, UiTheme.MUTED)
	zone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(zone_label)
	# suspicion meter
	susp_root = Control.new()
	susp_root.custom_minimum_size = Vector2(520, 46)
	susp_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(susp_root)
	susp_bar = ColorRect.new()
	susp_bar.color = Color(1, 1, 1, 0.12)
	susp_bar.position = Vector2(160, 8)
	susp_bar.size = Vector2(200, 6)
	susp_root.add_child(susp_bar)
	susp_fill = ColorRect.new()
	susp_fill.color = UiTheme.WARN
	susp_fill.position = susp_bar.position
	susp_fill.size = Vector2(0, 6)
	susp_root.add_child(susp_fill)
	susp_text = UiTheme.label("", 17, UiTheme.WARN, true)
	susp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	susp_text.position = Vector2(0, 18)
	susp_text.size = Vector2(520, 24)
	susp_root.add_child(susp_text)
	alarm_label = UiTheme.label("", 20, UiTheme.DANGER, true)
	alarm_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(alarm_label)
	# toasts (right, below the top buttons)
	toast_box = VBoxContainer.new()
	toast_box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	toast_box.position = Vector2(-470, 110)
	toast_box.custom_minimum_size = Vector2(440, 0)
	toast_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toast_box)
	fps_label = UiTheme.label("", 15, UiTheme.MUTED)
	fps_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	fps_label.position = Vector2(12, -26)
	add_child(fps_label)
	_on_language()


func _apply_settings() -> void:
	fps_label.visible = bool(GameState.settings.get("show_fps", false))
	var mirror := bool(GameState.settings.get("left_handed", false))
	toast_box.set_anchors_preset(Control.PRESET_TOP_LEFT if mirror else Control.PRESET_TOP_RIGHT)
	toast_box.position = Vector2(24, 330) if mirror else Vector2(-470, 110)


func _on_language() -> void:
	_rebuild_objectives()
	_update_status(true)


func toggle_objectives() -> void:
	obj_mode = (obj_mode + 1) % 3
	Sfx.play_ui("ui_tap", -8.0)
	_rebuild_objectives()


func _rebuild_objectives() -> void:
	if obj_list == null:
		return
	for c in obj_list.get_children():
		c.queue_free()
	obj_list.visible = obj_mode != 2
	var m: Mission = world.mission if world else null
	var extra := ""
	if m:
		var oc := m.optional_counts()
		extra = "  ·  %s %d/%d" % [Loc.t("obj_optional").to_lower(), oc.x, oc.y]
	obj_header.text = ("▾ " if obj_mode != 2 else "▸ ") + Loc.t("hud_objectives").to_upper() + (extra if obj_mode != 1 else "")
	if obj_mode == 2 or m == null:
		return
	for o in m.objectives:
		var st := m.state_of(o["id"])
		if st == Mission.State.LOCKED:
			continue
		var main: bool = o.get("main", false)
		if not main and obj_mode == 0:
			continue
		var mark := "○"
		var col := UiTheme.TEXT if main else UiTheme.MUTED
		if st == Mission.State.COMPLETED:
			mark = "✓"
			col = UiTheme.OK * Color(1, 1, 1, 0.85)
		elif st == Mission.State.FAILED:
			mark = "✕"
			col = UiTheme.DANGER * Color(1, 1, 1, 0.8)
		var txt := "%s  %s" % [mark, Loc.t(o.get("title_key", ""))]
		if not main:
			txt = "%s  %s" % [mark, Loc.t(o.get("title_key", ""))]
		var l := UiTheme.label(txt, 17 if main else 15, col, main)
		l.custom_minimum_size = Vector2(300, 0)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		obj_list.add_child(l)


func _process(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.1
	_update_status(false)
	if fps_label.visible:
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()


func _update_status(force: bool) -> void:
	if world == null or not is_instance_valid(world) or world.player == null:
		return
	var o := GameData.outfit(GameState.outfit)
	disguise_label.text = Loc.t("hud_disguise", [Loc.t(o.get("name_key", ""))])
	var z: Dictionary = world.zones.zone_at(world.player.global_position)
	var zt: String = z["type"]
	var allowed := Access.zone_allowed(GameState.outfit, GameState.items, zt)
	var zkey := str(z["id"])
	if force or zkey + str(allowed) != _last_zone:
		_last_zone = zkey + str(allowed)
		var room := Loc.t("room_" + zkey)
		var access := Loc.t("hud_allowed") if allowed else Loc.t("hud_trespass")
		zone_label.text = "%s · %s — %s" % [room, Loc.t("zone_" + zt.to_lower()), access]
		zone_label.add_theme_color_override("font_color", UiTheme.MUTED if allowed else UiTheme.WARN)
	# suspicion: strongest NPC
	var best := 0.0
	var best_npc: NPC = null
	for n in world.npcs:
		var npc: NPC = n
		if npc.suspicion > best:
			best = npc.suspicion
			best_npc = npc
	if best < Suspicion.T_NOTICED:
		susp_root.visible = false
	else:
		susp_root.visible = true
		var frac := clampf(best / Suspicion.T_ALERT, 0.0, 1.0)
		susp_fill.size.x = susp_bar.size.x * frac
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
		susp_text.text = "%s — %s%s" % [Loc.t(key), best_npc.display_name, (" · " + r) if r != "" else ""]
		susp_text.add_theme_color_override("font_color", col)
	if GameState.alarm_active:
		alarm_label.text = Loc.t("hud_alarm")
	elif GameState.is_compromised():
		alarm_label.text = Loc.t("hud_compromised")
	else:
		alarm_label.text = ""
	alarm_label.visible = alarm_label.text != ""


func _on_toast(text: String, kind: String) -> void:
	var col := UiTheme.TEXT
	match kind:
		"warn":
			col = UiTheme.WARN
		"danger":
			col = UiTheme.DANGER
		"objective":
			col = UiTheme.ACCENT
		"item", "outfit":
			col = UiTheme.OK
		"save":
			col = UiTheme.MUTED
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiTheme.box(Color(0.03, 0.035, 0.05, 0.78), 10, col * Color(1, 1, 1, 0.5), 1, 14))
	var l := UiTheme.label(text, 18, col, kind in ["objective", "danger"])
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(400, 0)
	p.add_child(l)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_box.add_child(p)
	while toast_box.get_child_count() > 4:
		toast_box.get_child(0).queue_free()
		toast_box.remove_child(toast_box.get_child(0))
	var tw := p.create_tween()
	p.modulate.a = 0.0
	tw.tween_property(p, "modulate:a", 1.0, 0.2)
	tw.tween_interval(3.6 if kind != "objective" else 5.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)
