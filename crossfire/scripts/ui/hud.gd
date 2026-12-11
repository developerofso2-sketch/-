class_name HUD
extends CanvasLayer
## Training HUD: mode, side, timer, hits, targets left, accuracy, health, ammo,
## crosshair, white hit marker, red elimination marker, toasts, pause/complete panels.

signal restart_requested
signal menu_requested
signal pause_toggled(paused: bool)

var root: Control
var crosshair: Crosshair
var hit_marker: HitMarker
var elim_marker: HitMarker
var timer_label: Label
var hits_label: Label
var targets_label: Label
var acc_label: Label
var ammo_label: Label
var ammo_max_label: Label
var weapon_label: Label
var health_bar: ProgressBar
var health_label: Label
var side_badge: PanelContainer
var toast: Label
var reload_label: Label
var fps_label: Label
var pause_btn: Button
var restart_btn: Button
var pause_overlay: Control
var complete_overlay: Control
var complete_stats: Label
var _toast_tween: Tween

func _ready() -> void:
	layer = 5
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UITheme.get_theme()
	add_child(root)
	_build_top()
	_build_center()
	_build_bottom()
	_build_pause()
	_build_complete()
	Settings.changed.connect(func(k, v): if k == "show_fps": fps_label.visible = v)

# ------------------------------------------------------------------ layout
func _chip(parent: Control, min_w := 0.0) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UITheme.box(Color(UITheme.BG, 0.72), 14, 0, Color.TRANSPARENT, 18))
	p.custom_minimum_size.x = min_w
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(p)
	return p

func _build_top() -> void:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_TOP_WIDE)
	for s in ["left", "right"]: m.add_theme_constant_override("margin_" + s, 36)
	m.add_theme_constant_override("margin_top", 24)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(m)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 14)
	m.add_child(row)
	# left: mode + side
	var mode := _chip(row)
	var mv := VBoxContainer.new(); mv.add_theme_constant_override("separation", -4); mode.add_child(mv)
	mv.add_child(UITheme.label("MODE", 18, UITheme.MUTED, UITheme.body_font()))
	mv.add_child(UITheme.label("TRAINING", 34, UITheme.TEXT, UITheme.head_font()))
	side_badge = PanelContainer.new()
	side_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(side_badge)
	var sv := VBoxContainer.new(); sv.add_theme_constant_override("separation", -4); side_badge.add_child(sv)
	sv.add_child(UITheme.label("YOUR SIDE", 18, Color(1, 1, 1, 0.8), UITheme.body_font()))
	var side_lbl := UITheme.label("", 34, UITheme.TEXT, UITheme.head_font()); side_lbl.name = "SideLabel"
	sv.add_child(side_lbl)
	# centre: timer
	var sp1 := Control.new(); sp1.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sp1.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(sp1)
	var tchip := _chip(row, 210)
	timer_label = UITheme.label("00:00.0", 50, UITheme.HIGHLIGHT, UITheme.head_font())
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tchip.add_child(timer_label)
	var sp2 := Control.new(); sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sp2.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(sp2)
	# right: stats + buttons
	var stats := _chip(row)
	var sh := HBoxContainer.new(); sh.add_theme_constant_override("separation", 26); stats.add_child(sh)
	hits_label = _stat(sh, "HITS", "0")
	targets_label = _stat(sh, "TARGETS", "0/0")
	acc_label = _stat(sh, "ACCURACY", "—")
	restart_btn = Button.new(); restart_btn.text = "RESTART"
	restart_btn.add_theme_font_size_override("font_size", 28)
	restart_btn.custom_minimum_size = Vector2(150, 84)
	restart_btn.focus_mode = Control.FOCUS_NONE
	restart_btn.pressed.connect(func(): AudioManager.play("ui_click"); restart_requested.emit())
	row.add_child(restart_btn)
	pause_btn = Button.new(); pause_btn.text = "II"
	pause_btn.custom_minimum_size = Vector2(84, 84)
	pause_btn.focus_mode = Control.FOCUS_NONE
	pause_btn.pressed.connect(func(): AudioManager.play("ui_click"); set_paused(true))
	row.add_child(pause_btn)
	fps_label = UITheme.label("", 20, UITheme.MUTED, UITheme.body_font())
	fps_label.position = Vector2(40, 140)
	fps_label.visible = bool(Settings.get_value("show_fps"))
	root.add_child(fps_label)

func _stat(parent: Control, title: String, value: String) -> Label:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", -4)
	v.add_child(UITheme.label(title, 18, UITheme.MUTED, UITheme.body_font()))
	var l := UITheme.label(value, 34, UITheme.TEXT, UITheme.head_font())
	v.add_child(l)
	parent.add_child(v)
	return l

func _build_center() -> void:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_CENTER)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(c)
	crosshair = Crosshair.new(); crosshair.size = Vector2(120, 120); crosshair.position = -crosshair.size * 0.5
	c.add_child(crosshair)
	hit_marker = HitMarker.new()
	hit_marker.name = "WhiteHitmarker"
	hit_marker.color = Color.WHITE; hit_marker.inner = 13; hit_marker.length = 14; hit_marker.thickness = 4
	hit_marker.size = Vector2(120, 120); hit_marker.position = -hit_marker.size * 0.5
	hit_marker.duration = GameManager.config.hitmarker_duration
	c.add_child(hit_marker)
	elim_marker = HitMarker.new()
	elim_marker.name = "RedEliminationMarker"
	elim_marker.color = Color("ff2340"); elim_marker.inner = 16; elim_marker.length = 22; elim_marker.thickness = 6
	elim_marker.size = Vector2(160, 160); elim_marker.position = -elim_marker.size * 0.5
	elim_marker.duration = GameManager.config.elimination_marker_duration
	c.add_child(elim_marker)
	reload_label = UITheme.label("RELOADING", 24, UITheme.HIGHLIGHT, UITheme.head_font())
	reload_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reload_label.size = Vector2(300, 40); reload_label.position = Vector2(-150, 70)
	reload_label.visible = false
	c.add_child(reload_label)
	# toast sits high above the crosshair so it never covers the target
	toast = UITheme.label("", 40, UITheme.TEXT, UITheme.head_font())
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.size = Vector2(800, 60); toast.position = Vector2(-400, -330)
	toast.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	toast.add_theme_constant_override("outline_size", 8)
	toast.modulate.a = 0.0
	c.add_child(toast)

func _build_bottom() -> void:
	# health bottom-left, above the joystick zone
	var hp := _chip(root)
	hp.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hp.position = Vector2(36, -0)
	hp.anchor_top = 1.0; hp.anchor_bottom = 1.0
	hp.offset_top = -560; hp.offset_bottom = -470; hp.offset_left = 36; hp.offset_right = 420
	var hh := HBoxContainer.new(); hh.add_theme_constant_override("separation", 14); hp.add_child(hh)
	health_label = UITheme.label("100", 40, UITheme.TEXT, UITheme.head_font())
	health_label.custom_minimum_size.x = 76
	hh.add_child(UITheme.label("+", 44, Color("3cff8f"), UITheme.head_font()))
	hh.add_child(health_label)
	health_bar = ProgressBar.new()
	health_bar.show_percentage = false
	health_bar.custom_minimum_size = Vector2(200, 18)
	health_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	health_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	health_bar.add_theme_stylebox_override("background", UITheme.box(Color(1, 1, 1, 0.12), 9, 0, Color.TRANSPARENT, 0))
	health_bar.add_theme_stylebox_override("fill", UITheme.box(Color("3cff8f"), 9, 0, Color.TRANSPARENT, 0))
	health_bar.value = 100
	hh.add_child(health_bar)
	# ammo bottom-centre
	var am := _chip(root)
	am.anchor_left = 0.5; am.anchor_right = 0.5; am.anchor_top = 1.0; am.anchor_bottom = 1.0
	am.offset_left = -170; am.offset_right = 170; am.offset_top = -150; am.offset_bottom = -30
	var av := VBoxContainer.new(); av.add_theme_constant_override("separation", -6); am.add_child(av)
	weapon_label = UITheme.label("", 22, UITheme.ACCENT, UITheme.body_font())
	weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	av.add_child(weapon_label)
	var ah := HBoxContainer.new(); ah.alignment = BoxContainer.ALIGNMENT_CENTER; ah.add_theme_constant_override("separation", 8)
	av.add_child(ah)
	ammo_label = UITheme.label("30", 54, UITheme.TEXT, UITheme.head_font())
	ammo_max_label = UITheme.label("/ 30", 30, UITheme.MUTED, UITheme.head_font())
	ammo_max_label.size_flags_vertical = Control.SIZE_SHRINK_END
	ah.add_child(ammo_label); ah.add_child(ammo_max_label)

func _overlay() -> Control:
	var o := ColorRect.new()
	o.color = Color(UITheme.BG, 0.82)
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.mouse_filter = Control.MOUSE_FILTER_STOP
	o.visible = false
	root.add_child(o)
	return o

func _build_pause() -> void:
	pause_overlay = _overlay()
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	var h := HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.add_theme_constant_override("separation", 60)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	pause_overlay.add_child(h)
	var left := VBoxContainer.new(); left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_theme_constant_override("separation", 18)
	left.custom_minimum_size.x = 440
	h.add_child(left)
	left.add_child(UITheme.label("PAUSED", 96, UITheme.TEXT, UITheme.head_font()))
	for spec in [["RESUME", func(): set_paused(false)], ["RESTART", func(): set_paused(false); restart_requested.emit()], ["EXIT TO MENU", func(): menu_requested.emit()]]:
		var b := Button.new(); b.text = spec[0]; b.custom_minimum_size = Vector2(440, 96)
		b.pressed.connect(func(): AudioManager.play("ui_click"); spec[1].call())
		left.add_child(b)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(640, 860)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var panel := PanelContainer.new(); panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(panel)
	var sp := SettingsPanel.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(sp)
	h.add_child(sc)

func _build_complete() -> void:
	complete_overlay = _overlay()
	complete_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH; v.grow_vertical = Control.GROW_DIRECTION_BOTH
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 20)
	complete_overlay.add_child(v)
	var t := UITheme.label("TRAINING COMPLETE", 104, UITheme.HIGHLIGHT, UITheme.head_font())
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	complete_stats = UITheme.label("", 38, UITheme.TEXT, UITheme.body_font())
	complete_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(complete_stats)
	var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 24)
	v.add_child(row)
	var again := Button.new(); again.text = "TRAIN AGAIN"; again.custom_minimum_size = Vector2(360, 100)
	again.add_theme_stylebox_override("normal", UITheme.box(UITheme.PRIMARY, 16, 0, Color.TRANSPARENT, 28))
	again.pressed.connect(func(): AudioManager.play("ui_click"); restart_requested.emit())
	var menu := Button.new(); menu.text = "MAIN MENU"; menu.custom_minimum_size = Vector2(360, 100)
	menu.pressed.connect(func(): AudioManager.play("ui_back"); menu_requested.emit())
	row.add_child(again); row.add_child(menu)

# ------------------------------------------------------------------ API
func touch_blockers() -> Array[Rect2]:
	return [restart_btn.get_global_rect().grow(8), pause_btn.get_global_rect().grow(8)]

func set_side(side: String) -> void:
	var col: Color = GameManager.TEAM_COLORS[side]
	side_badge.add_theme_stylebox_override("panel", UITheme.box(Color(col, 0.9), 14, 0, Color.TRANSPARENT, 18))
	var l: Label = side_badge.find_child("SideLabel", true, false)
	l.text = "%s · %s" % [side, GameManager.TEAM_NAMES[side]]

func set_time(seconds: float) -> void:
	var m := int(seconds) / 60
	timer_label.text = "%02d:%04.1f" % [m, fmod(seconds, 60.0)]

func set_stats(hits: int, shots: int, left: int, total: int) -> void:
	hits_label.text = str(hits)
	targets_label.text = "%d/%d" % [left, total]
	targets_label.add_theme_color_override("font_color", UITheme.HIGHLIGHT if left <= 1 and total > 1 else UITheme.TEXT)
	acc_label.text = "—" if shots == 0 else "%d%%" % roundi(100.0 * hits / shots)

func set_weapon(w: WeaponData) -> void:
	weapon_label.text = w.display_name

func set_ammo(v: int, mx: int) -> void:
	if mx <= 0:  # melee
		ammo_label.text = "—"
		ammo_max_label.text = ""
		ammo_label.add_theme_color_override("font_color", UITheme.TEXT)
		return
	ammo_label.text = str(v)
	ammo_max_label.text = "/ %d" % mx
	ammo_label.add_theme_color_override("font_color", UITheme.PRIMARY if v <= mx / 5 else UITheme.TEXT)

func set_health(v: float, mx: float) -> void:
	health_bar.max_value = mx
	health_bar.value = v
	health_label.text = str(roundi(v))

func set_reloading(on: bool) -> void:
	reload_label.visible = on

func set_aiming(on: bool) -> void:
	crosshair.target_gap = 4.0 if on else 10.0

func show_hit(info: HitInfo) -> void:
	if info.eliminated:
		elim_marker.pop(1.0)
		hit_marker.modulate.a = 0.0
		show_toast("HEADSHOT ELIMINATION" if info.zone == "head" else "ELIMINATED", Color("ff2340"))
	else:
		hit_marker.pop(0.6 if info.zone != "head" else 1.0)

func show_toast(text: String, color := UITheme.TEXT) -> void:
	toast.text = text
	toast.add_theme_color_override("font_color", color)
	if _toast_tween: _toast_tween.kill()
	toast.modulate.a = 1.0
	toast.scale = Vector2.ONE
	_toast_tween = create_tween()
	_toast_tween.tween_interval(0.7)
	_toast_tween.tween_property(toast, "modulate:a", 0.0, 0.35)

func set_paused(p: bool) -> void:
	if complete_overlay.visible:
		return
	pause_overlay.visible = p
	get_tree().paused = p
	pause_toggled.emit(p)

func show_complete(time_s: float, hits: int, shots: int, heads: int, targets: int) -> void:
	var acc := 0 if shots == 0 else roundi(100.0 * hits / shots)
	var m := int(time_s) / 60
	complete_stats.text = "TIME  %02d:%04.1f     TARGETS  %d     HITS  %d     ACCURACY  %d%%     HEADSHOTS  %d" % [m, fmod(time_s, 60.0), targets, hits, acc, heads]
	complete_overlay.visible = true
	complete_overlay.modulate.a = 0.0
	create_tween().tween_property(complete_overlay, "modulate:a", 1.0, 0.35)

func hide_complete() -> void:
	complete_overlay.visible = false

func _process(_d: float) -> void:
	if fps_label.visible:
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()
