extends Node
## App root: main menu, loading screen, starts / restarts the mission (Game) and
## returns to the menu. Handles Android "back".

const GAME_SCENE := preload("res://scenes/main/game.tscn")

var ui: CanvasLayer
var menu: Control
var loading: Control
var game: Game = null
var _sub: Control = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().set_auto_accept_quit(false)
	ui = CanvasLayer.new()
	ui.layer = 20
	add_child(ui)
	Events.language_changed.connect(func(): if menu and menu.visible: _build_menu())
	var args := OS.get_cmdline_user_args()
	var shots := ""
	var shots_dir := "user://shots"
	for a in args:
		if a.begins_with("--shots="):
			shots = a.substr(8)
		elif a.begins_with("--shots-dir="):
			shots_dir = a.substr(12)
	if shots != "":
		var cap: Node = load("res://scripts/core/debug_capture.gd").new()
		cap.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(cap)
		show_menu()
		cap.call("start", shots, shots_dir, self)
		return
	for a in args:
		if a.begins_with("--mission="):
			GameState.mission_id = a.substr(10)
	if "--autostart" in args:
		start_game.call_deferred({})
	else:
		show_menu()


func show_menu() -> void:
	_loading_busy = false
	_load_token += 1
	get_tree().paused = false
	if game:
		game.queue_free()
		game = null
	Sfx.stop_all_loops()
	Sfx.set_music("music_menu", -10.0)
	_build_menu()


func _clear_ui() -> void:
	for c in ui.get_children():
		c.queue_free()
	menu = null
	_sub = null


func _build_menu() -> void:
	_clear_ui()
	menu = Control.new()
	UiTheme.full_rect(menu)
	menu.theme = UiTheme.get_theme()
	ui.add_child(menu)
	var bg := MenuBackground.new()
	UiTheme.full_rect(bg)
	menu.add_child(bg)
	var margin := MarginContainer.new()
	UiTheme.full_rect(margin)
	margin.add_theme_constant_override("margin_left", 72)
	margin.add_theme_constant_override("margin_top", 44)
	margin.add_theme_constant_override("margin_bottom", 40)
	menu.add_child(margin)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	margin.add_child(v)
	v.add_child(UiTheme.hud_label(Loc.t("menu_subtitle").to_upper(), 16, Color(1, 1, 1, 0.7), true))
	var t := UiTheme.title("SHADOW ACCESS", 64)
	t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	t.add_theme_constant_override("shadow_offset_y", 3)
	v.add_child(t)
	var line := ColorRect.new()
	line.color = Color(1, 1, 1, 0.8)
	line.custom_minimum_size = Vector2(440, 1)
	var hl := HBoxContainer.new()
	hl.add_child(line)
	v.add_child(hl)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 14)
	v.add_child(spacer)
	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 2)
	buttons.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(buttons)
	var has_save := SaveSystem.exists()
	var cont := UiTheme.menu_item(Loc.t("menu_continue"), func(): start_game(SaveSystem.read()), has_save,
		"" if has_save else "· " + Loc.t("menu_no_save"))
	buttons.add_child(cont)
	buttons.add_child(UiTheme.menu_item(Loc.t("menu_new"), func(): start_mission("closed_reception")))
	buttons.add_child(UiTheme.menu_item(Loc.t("menu_campaign"), _open_campaign))
	buttons.add_child(UiTheme.menu_item(Loc.t("menu_settings"), _open_settings))
	buttons.add_child(UiTheme.menu_item(Loc.t("menu_credits"), _open_credits))
	if not OS.has_feature("web"):
		buttons.add_child(UiTheme.menu_item(Loc.t("menu_quit"), func(): get_tree().quit()))
	var ver := UiTheme.hud_label(Loc.t("menu_version", [ProjectSettings.get_setting("application/config/version", "0.1")]), 14, Color(1, 1, 1, 0.55))
	ver.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ver.position = Vector2(-330, -36)
	menu.add_child(ver)
	# entrance animation
	v.modulate.a = 0.0
	menu.create_tween().tween_property(v, "modulate:a", 1.0, 0.5)
	(cont if has_save else buttons.get_child(1)).grab_focus.call_deferred()


func _modal(width: float) -> VBoxContainer:
	var root := Control.new()
	UiTheme.full_rect(root)
	root.theme = UiTheme.get_theme()
	root.add_child(UiTheme.dim_bg(0.75))
	var c := CenterContainer.new()
	UiTheme.full_rect(c)
	root.add_child(c)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(width, 0)
	p.add_theme_stylebox_override("panel", UiTheme.box(Color(0.045, 0.05, 0.065, 0.97), 16, UiTheme.LINE, 1, 30))
	c.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	ui.add_child(root)
	_sub = root
	return v


func _close_sub() -> void:
	if _sub:
		_sub.queue_free()
		_sub = null
	_build_menu()


func _open_campaign() -> void:
	var v := _modal(980)
	v.add_child(UiTheme.label(Loc.t("campaign_title").to_upper(), 15, UiTheme.ACCENT, true))
	v.add_child(UiTheme.title(Loc.t("menu_campaign"), 32))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(900, 330)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 10)
	scroll.add_child(list)
	v.add_child(scroll)
	for m in Campaign.missions():
		var id: String = m["id"]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(UiTheme.label(Loc.t("campaign_mission_n", [m["number"]]).to_upper() + " · " + Loc.t(str(m["location_key"])), 14, UiTheme.MUTED, true))
		info.add_child(UiTheme.label(Loc.t(str(m["title_key"])), 22, UiTheme.TEXT, true))
		var res: Dictionary = Campaign.completed.get(id, {})
		var status := Loc.t("campaign_done", [Loc.t(str(res.get("best_rank", res.get("rank", ""))))]) if not res.is_empty() else (Loc.t("campaign_available") if Campaign.is_unlocked(id) else Loc.t("campaign_locked"))
		info.add_child(UiTheme.label(status, 15, UiTheme.OK if not res.is_empty() else UiTheme.MUTED))
		row.add_child(info)
		var b := UiTheme.button(Loc.t("campaign_play"), func(): start_mission(id), 220)
		b.disabled = not Campaign.is_unlocked(id)
		row.add_child(b)
		list.add_child(row)
	var planned := UiTheme.label(Loc.t("campaign_planned", [Campaign.data.get("planned", []).size()]), 15, UiTheme.MUTED)
	planned.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	planned.custom_minimum_size = Vector2(880, 0)
	v.add_child(planned)
	v.add_child(UiTheme.button(Loc.t("menu_back"), _close_sub, 260))


func _open_settings() -> void:
	var v := _modal(900)
	v.add_child(UiTheme.title(Loc.t("set_title"), 32))
	v.add_child(SettingsPanel.build())
	v.add_child(UiTheme.button(Loc.t("menu_back"), _close_sub, 260))


func _open_credits() -> void:
	var v := _modal(860)
	v.add_child(UiTheme.title(Loc.t("menu_credits"), 32))
	var l := UiTheme.label(Loc.t("credits_text"), 19)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(780, 0)
	v.add_child(l)
	v.add_child(UiTheme.button(Loc.t("menu_back"), _close_sub, 260))


var _load_token := 0
var _loading_busy := false
var _bar_fill: ColorRect
var _bar_label: Label
var _stage_label: Label


func _show_loading() -> void:
	_clear_ui()
	loading = Control.new()
	loading.process_mode = Node.PROCESS_MODE_ALWAYS
	UiTheme.full_rect(loading)
	loading.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(loading)
	var bg := MenuBackground.new()
	bg.dim = 0.55
	UiTheme.full_rect(bg)
	loading.add_child(bg)
	var m := MarginContainer.new()
	UiTheme.full_rect(m)
	m.add_theme_constant_override("margin_left", 80)
	m.add_theme_constant_override("margin_right", 80)
	m.add_theme_constant_override("margin_bottom", 70)
	loading.add_child(m)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_END
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)
	v.add_child(UiTheme.hud_label(Loc.t("loading").to_upper(), 16, UiTheme.MUTED))
	v.add_child(UiTheme.hud_label(Loc.t("mission_title").to_upper(), 40, UiTheme.TEXT, true))
	var tip := UiTheme.hud_label(Loc.t("loading_tip_%d" % (randi() % 5)), 18, UiTheme.MUTED)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.custom_minimum_size = Vector2(760, 0)
	v.add_child(tip)
	var bar := ColorRect.new()
	bar.color = Color(1, 1, 1, 0.15)
	bar.custom_minimum_size = Vector2(0, 4)
	v.add_child(bar)
	_bar_fill = ColorRect.new()
	_bar_fill.color = Color(1, 1, 1, 0.95)
	_bar_fill.size = Vector2(0, 4)
	bar.add_child(_bar_fill)
	var row := HBoxContainer.new()
	v.add_child(row)
	_stage_label = UiTheme.hud_label("", 15, UiTheme.MUTED)
	_stage_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_stage_label)
	_bar_label = UiTheme.hud_label("0%", 15, UiTheme.TEXT, true)
	row.add_child(_bar_label)


func _on_load_progress(frac: float, stage_key: String) -> void:
	if _bar_fill == null or not is_instance_valid(_bar_fill):
		return
	var parent := _bar_fill.get_parent() as Control
	_bar_fill.size = Vector2(parent.size.x * clampf(frac, 0.0, 1.0), 4)
	_bar_label.text = "%d%%" % int(round(frac * 100.0))
	_stage_label.text = Loc.t(stage_key)


func _hide_loading() -> void:
	if loading and is_instance_valid(loading):
		var l := loading
		loading = null
		# the loading node processes while the tree is paused, so this always finishes
		var tw := l.create_tween()
		tw.tween_property(l, "modulate:a", 0.0, 0.35)
		tw.tween_callback(l.queue_free)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _show_load_error(reason: String) -> void:
	_loading_busy = false
	get_tree().paused = false
	if game and is_instance_valid(game):
		game.queue_free()
	game = null
	_clear_ui()
	var v := _modal(760)
	v.add_child(UiTheme.title(Loc.t("load_error_title"), 32))
	var l := UiTheme.label(Loc.t("load_error_body", [reason]), 19)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(680, 0)
	v.add_child(l)
	v.add_child(UiTheme.button(Loc.t("load_retry"), func(): start_game(SaveSystem.read()), 360))
	v.add_child(UiTheme.button(Loc.t("menu_back"), show_menu, 360))
	push_error("Mission failed to load: " + reason)


func start_mission(mission_id: String) -> void:
	SaveSystem.delete()
	GameState.mission_id = mission_id
	start_game({})


func start_game(save: Dictionary) -> void:
	if _loading_busy:
		return
	if not save.is_empty():
		GameState.mission_id = str(save.get("mission_id", "closed_reception"))
	elif not GameData.missions.has(GameState.mission_id):
		GameState.mission_id = "closed_reception"
	_loading_busy = true
	_load_token += 1
	var token := _load_token
	get_tree().paused = false
	if game and is_instance_valid(game):
		game.queue_free()
		game = null
		await get_tree().process_frame
	Sfx.stop_all_loops()
	_show_loading()
	_on_load_progress(0.0, "load_stage_start")
	await get_tree().process_frame
	# watchdog: never leave the player on an endless loading screen
	var dog := get_tree().create_timer(90.0, true, false, true)
	dog.timeout.connect(func():
		if _loading_busy and token == _load_token:
			_show_load_error("timeout"))
	if GAME_SCENE == null:
		_show_load_error("scene")
		return
	var g: Game = GAME_SCENE.instantiate()
	if g == null:
		_show_load_error("scene")
		return
	g.setup(save, self)
	g.process_mode = Node.PROCESS_MODE_PAUSABLE
	game = g
	add_child(g)
	var ok: bool = await g.build_async(_on_load_progress)
	if token != _load_token or not is_instance_valid(g):
		return
	if not ok:
		_show_load_error(g.build_error)
		return
	_loading_busy = false
	_hide_loading()
	g.begin()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if game and game.mission and not game.mission.finished:
			GameState.save_checkpoint()
		get_tree().quit()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and game == null:
		if _sub:
			_close_sub()
		else:
			get_tree().quit()
