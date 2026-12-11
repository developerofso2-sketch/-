class_name SettingsPanel
extends VBoxContainer
## Settings UI bound to the Settings autoload. Every change is saved at once.

func _ready() -> void:
	add_theme_constant_override("separation", 14)
	_section("AUDIO")
	_slider("MASTER VOLUME", "master_volume", 0.0, 1.0, 0.05, true)
	_slider("EFFECTS", "sfx_volume", 0.0, 1.0, 0.05, true)
	_slider("INTERFACE", "ui_volume", 0.0, 1.0, 0.05, true)
	_section("CONTROLS")
	_slider("LOOK SENSITIVITY", "look_sensitivity", 0.2, 3.0, 0.05, false)
	_slider("AIM SENSITIVITY", "aim_sensitivity", 0.2, 1.5, 0.05, false)
	_toggle("INVERT LOOK Y", "invert_y")
	_section("GRAPHICS")
	_slider("RENDER SCALE", "render_scale", 0.6, 1.0, 0.05, true)
	_toggle("SHOW FPS", "show_fps")
	var reset := Button.new()
	reset.text = "RESET TO DEFAULTS"
	reset.add_theme_font_size_override("font_size", 28)
	reset.pressed.connect(func():
		AudioManager.play("ui_back")
		Settings.reset_to_defaults()
		for c in get_children(): c.queue_free()
		await get_tree().process_frame
		_ready())
	add_child(reset)

func _section(title: String) -> void:
	var l := UITheme.label(title, 26, UITheme.ACCENT, UITheme.head_font())
	add_child(l)

func _slider(title: String, key: String, mn: float, mx: float, step: float, percent: bool) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var top := HBoxContainer.new()
	var l := UITheme.label(title, 26, UITheme.TEXT, UITheme.body_font())
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := UITheme.label("", 26, UITheme.HIGHLIGHT, UITheme.body_font())
	top.add_child(l); top.add_child(v)
	var s := HSlider.new()
	s.name = "Slider_" + key
	s.min_value = mn; s.max_value = mx; s.step = step
	s.custom_minimum_size = Vector2(0, 52)
	s.value = float(Settings.get_value(key))
	var fmt := func(x: float) -> String: return ("%d%%" % roundi(x * 100)) if percent else ("%.2fx" % x)
	v.text = fmt.call(s.value)
	s.value_changed.connect(func(x: float):
		v.text = fmt.call(x)
		Settings.set_value(key, x))
	s.drag_ended.connect(func(_c): AudioManager.play("ui_click", -6.0))
	row.add_child(top); row.add_child(s)
	add_child(row)

func _toggle(title: String, key: String) -> void:
	var c := CheckButton.new()
	c.name = "Toggle_" + key
	c.text = title
	c.button_pressed = bool(Settings.get_value(key))
	c.add_theme_font_override("font", UITheme.body_font())
	c.add_theme_font_size_override("font_size", 26)
	c.toggled.connect(func(on: bool):
		AudioManager.play("ui_toggle")
		Settings.set_value(key, on))
	add_child(c)
