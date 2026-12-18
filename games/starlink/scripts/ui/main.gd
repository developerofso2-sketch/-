extends Control
## Screen router. Builds every screen in code. Handles Android back button and app lifecycle.

var bg: MenuBG
var holder: Control
var current: Control
var current_name := ""
var history: Array = []
var toast_box: VBoxContainer

func _ready() -> void:
	theme = UIK.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg = MenuBG.new()
	add_child(bg)
	holder = Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(holder)
	toast_box = UIK.vbox(8)
	toast_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	toast_box.offset_left = 60; toast_box.offset_right = -60; toast_box.offset_top = 110
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toast_box)
	Game.achievement.connect(_on_achievement)
	Net.match_start.connect(_on_net_match_start)
	Engine.max_fps = 60
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--net-test="):
			var tester = load("res://tests/net_selftest.gd").new()
			add_child(tester)
			tester.run(self, a.split("=")[1])
			return
		if a.begins_with("--rank-check="):
			var want := int(a.split("=")[1])
			print("RANK CHECK rating=%d expected=%d" % [Rank.rating(Game.settings), want])
			get_tree().quit(0 if Rank.rating(Game.settings) == want else 1)
			return
		if a == "--ui-tests":
			var ut_s = load("res://tests/ui_tests.gd")
			if ut_s == null or not ut_s.can_instantiate():
				printerr("test script failed to load: ui_tests"); get_tree().quit(2); return
			var ut = ut_s.new()
			add_child(ut)
			ut.run(self)
			return
		if a == "--soak":
			var soak_s = load("res://tests/soak.gd")
			if soak_s == null or not soak_s.can_instantiate():
				printerr("test script failed to load: soak"); get_tree().quit(2); return
			var soak = soak_s.new()
			add_child(soak)
			soak.run(self)
			return
		if a == "--shots":
			var shooter_s = load("res://tests/screenshots.gd")
			if shooter_s == null or not shooter_s.can_instantiate():
				printerr("test script failed to load: screenshots"); get_tree().quit(2); return
			var shooter = shooter_s.new()
			add_child(shooter)
			shooter.run(self)
			return
	go("menu")

func go(name: String, data := {}, remember := true) -> void:
	if current != null:
		if remember and current_name != "" and current_name != name and current_name != "match":
			history.append([current_name, current.get_meta("data", {})])
		current.queue_free()
	current_name = name
	var scr: Control
	match name:
		"menu": scr = Screens.menu(self)
		"play": scr = Screens.hub(self)
		"solo": scr = Screens.play(self)
		"settings": scr = Screens.settings(self)
		"credits": scr = Screens.credits(self)
		"achievements": scr = Screens.achievements(self)
		"diag": scr = Screens.diag_view(self)
		"calibrate": scr = _calibrate_screen()
		"hangar", "shipselect": scr = preload("res://scripts/ui/screens/shipselect.gd").new()
		"rank": scr = preload("res://scripts/ui/screens/rank.gd").new()
		"lan": scr = preload("res://scripts/ui/screens/lan.gd").new()
		"online": scr = preload("res://scripts/ui/screens/online.gd").new()
		"queue": scr = preload("res://scripts/ui/screens/queue.gd").new()
		"squad": scr = preload("res://scripts/ui/screens/squad.gd").new()
		"customize": scr = preload("res://scripts/ui/screens/customize.gd").new()
		"lobby": scr = preload("res://scripts/ui/screens/lobby.gd").new()
		"match": scr = preload("res://scripts/ui/screens/match.gd").new()
		_: scr = Screens.menu(self)
	scr.set_meta("data", data)
	if scr.has_method("setup"): scr.setup(self, data)
	holder.add_child(scr)
	UIK.fix_scroll(scr)
	current = scr
	bg.visible = name != "match"
	Diag.event("ui", "screen " + name)
	if name != "match":
		Sfx.music("menu")
		Sfx.play("ui_whoosh", 1.0, 0.35)
		scr.modulate.a = 0.0
		scr.position.y = 24.0
		var tw := scr.create_tween().set_parallel(true)
		tw.tween_property(scr, "modulate:a", 1.0, 0.18)
		tw.tween_property(scr, "position:y", 0.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func back() -> void:
	if exit_box != null and is_instance_valid(exit_box):
		exit_box.queue_free(); exit_box = null
		return
	if current != null and current.has_method("on_back"):
		if current.on_back(): return
	if history.is_empty():
		if current_name == "menu":
			_confirm_exit()
		else:
			go("menu", {}, false)
		return
	var h: Array = history.pop_back()
	Sfx.ui("back")
	go(h[0], h[1], false)

func _on_achievement(_id: String, title: String) -> void:
	toast(Loc.t("ACHIEVEMENT") + "  ·  " + Loc.t(title), UIK.GOLD)

func _calibrate_screen() -> Control:
	var w := CalibWizard.new()
	w.finished.connect(_on_calibrated)
	return w

func _on_calibrated(_ok: bool) -> void:
	back()

var exit_box: Control
## the Android back gesture on the main menu asks first instead of closing the app
func _confirm_exit() -> void:
	if exit_box != null and is_instance_valid(exit_box):
		quit_game(); return
	exit_box = ColorRect.new()
	exit_box.color = Color(0.04, 0.01, 0.1, 0.8)
	exit_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(exit_box)
	var v := UIK.vbox(20)
	v.position = Vector2(80, get_viewport_rect().size.y * 0.36)
	v.custom_minimum_size = Vector2(get_viewport_rect().size.x - 160, 0)
	exit_box.add_child(v)
	v.add_child(UIK.title("EXIT STARLINK?", 54))
	v.add_child(UIK.button("STAY", func(): exit_box.queue_free(); exit_box = null, 96, UIK.PINK))
	v.add_child(UIK.button("EXIT", quit_game, 86))

func quit_game() -> void:
	Game.save()
	Diag.clean_exit()
	get_tree().quit()

func clear_history() -> void:
	history.clear()

func toast(text: String, col := UIK.CYAN, secs := 2.6) -> void:
	var p := UIK.panel(UIK.label(text, 26, col, HORIZONTAL_ALIGNMENT_CENTER, true))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_box.add_child(p)
	var tw := create_tween()
	tw.tween_interval(secs)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)

func _on_net_match_start(cfg: Dictionary) -> void:
	go("match", cfg, false)

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST, NOTIFICATION_WM_CLOSE_REQUEST:
			if what == NOTIFICATION_WM_CLOSE_REQUEST and not OS.has_feature("mobile"):
				quit_game(); return
			back()
		NOTIFICATION_APPLICATION_PAUSED:
			if current != null and current.has_method("on_app_pause"): current.on_app_pause(true)
			Game.save()
		NOTIFICATION_APPLICATION_RESUMED:
			if current != null and current.has_method("on_app_pause"): current.on_app_pause(false)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		back()
