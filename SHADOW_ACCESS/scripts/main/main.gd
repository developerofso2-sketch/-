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
	if "--autostart" in args:
		start_game.call_deferred({})
	else:
		show_menu()


func show_menu() -> void:
	get_tree().paused = false
	if game:
		game.queue_free()
		game = null
	Sfx.stop_all_loops()
	Sfx.set_music("music_lounge", -16.0)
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
	margin.add_theme_constant_override("margin_left", 90)
	margin.add_theme_constant_override("margin_top", 60)
	margin.add_theme_constant_override("margin_bottom", 50)
	menu.add_child(margin)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	margin.add_child(v)
	var kicker := UiTheme.label(Loc.t("menu_subtitle").to_upper(), 18, UiTheme.ACCENT, true)
	v.add_child(kicker)
	var t := UiTheme.title("SHADOW ACCESS", 76)
	v.add_child(t)
	var line := ColorRect.new()
	line.color = UiTheme.ACCENT
	line.custom_minimum_size = Vector2(80, 3)
	var hl := HBoxContainer.new()
	hl.add_child(line)
	v.add_child(hl)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 18)
	v.add_child(spacer)
	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	buttons.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(buttons)
	var has_save := SaveSystem.exists()
	if has_save:
		buttons.add_child(UiTheme.button(Loc.t("menu_continue"), func(): start_game(SaveSystem.read()), 380))
	buttons.add_child(UiTheme.button(Loc.t("menu_new"), func(): SaveSystem.delete(); start_game({}), 380))
	buttons.add_child(UiTheme.button(Loc.t("menu_settings"), _open_settings, 380))
	buttons.add_child(UiTheme.button(Loc.t("menu_credits"), _open_credits, 380))
	if not OS.has_feature("web"):
		buttons.add_child(UiTheme.button(Loc.t("menu_quit"), func(): get_tree().quit(), 380))
	var ver := UiTheme.label(Loc.t("menu_version", [ProjectSettings.get_setting("application/config/version", "0.1")]), 15, UiTheme.MUTED)
	ver.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ver.position = Vector2(-330, -40)
	menu.add_child(ver)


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


func _show_loading() -> void:
	_clear_ui()
	loading = Control.new()
	UiTheme.full_rect(loading)
	ui.add_child(loading)
	var bg := ColorRect.new()
	bg.color = UiTheme.BG_SOLID
	UiTheme.full_rect(bg)
	loading.add_child(bg)
	var c := CenterContainer.new()
	UiTheme.full_rect(c)
	loading.add_child(c)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(v)
	var t := UiTheme.title(Loc.t("mission_title").to_upper(), 40)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var l := UiTheme.label(Loc.t("loading"), 20, UiTheme.ACCENT, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var tip := UiTheme.label(Loc.t("loading_tip_%d" % (randi() % 5)), 18, UiTheme.MUTED)
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.custom_minimum_size = Vector2(700, 0)
	v.add_child(tip)


func start_game(save: Dictionary) -> void:
	get_tree().paused = false
	if game:
		game.queue_free()
		game = null
	Sfx.stop_all_loops()
	_show_loading()
	# let the loading screen draw before the heavy build
	await get_tree().process_frame
	await get_tree().process_frame
	if game:
		return
	var g: Game = GAME_SCENE.instantiate()
	g.setup(save, self)
	game = g
	add_child(g)
	await get_tree().process_frame
	if loading and is_instance_valid(loading):
		var tw := create_tween()
		tw.tween_property(loading, "modulate:a", 0.0, 0.4)
		tw.tween_callback(func(): if is_instance_valid(loading): loading.queue_free())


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
