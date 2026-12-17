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
	Game.achievement.connect(func(_id, title): toast("ACHIEVEMENT  ·  " + title, UIK.GOLD))
	Net.match_start.connect(_on_net_match_start)
	Engine.max_fps = 60
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--net-test="):
			var tester = load("res://tests/net_selftest.gd").new()
			add_child(tester)
			tester.run(self, a.split("=")[1])
			return
		if a == "--soak":
			var soak = load("res://tests/soak.gd").new()
			add_child(soak)
			soak.run(self)
			return
		if a == "--shots":
			var shooter = load("res://tests/screenshots.gd").new()
			add_child(shooter)
			shooter.run(self)
			return
	go("menu")
	Sfx.music(true)

func go(name: String, data := {}, remember := true) -> void:
	if current != null:
		if remember and current_name != "" and current_name != name and current_name != "match":
			history.append([current_name, current.get_meta("data", {})])
		current.queue_free()
	current_name = name
	var scr: Control
	match name:
		"menu": scr = Screens.menu(self)
		"play": scr = Screens.play(self)
		"settings": scr = Screens.settings(self)
		"credits": scr = Screens.credits(self)
		"achievements": scr = Screens.achievements(self)
		"log": scr = Screens.log_view(self)
		"hangar": scr = preload("res://scripts/ui/screens/hangar.gd").new()
		"lan": scr = preload("res://scripts/ui/screens/lan.gd").new()
		"lobby": scr = preload("res://scripts/ui/screens/lobby.gd").new()
		"match": scr = preload("res://scripts/ui/screens/match.gd").new()
		_: scr = Screens.menu(self)
	scr.set_meta("data", data)
	if scr.has_method("setup"): scr.setup(self, data)
	holder.add_child(scr)
	current = scr
	bg.visible = name != "match"

func back() -> void:
	if current != null and current.has_method("on_back"):
		if current.on_back(): return
	if history.is_empty():
		if current_name == "menu":
			get_tree().quit()
		else:
			go("menu", {}, false)
		return
	var h: Array = history.pop_back()
	Sfx.ui("back")
	go(h[0], h[1], false)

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
				get_tree().quit(); return
			back()
		NOTIFICATION_APPLICATION_PAUSED:
			if current != null and current.has_method("on_app_pause"): current.on_app_pause(true)
			Game.save()
		NOTIFICATION_APPLICATION_RESUMED:
			if current != null and current.has_method("on_app_pause"): current.on_app_pause(false)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		back()
