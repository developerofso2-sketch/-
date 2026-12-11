class_name SettingsPanel
extends RefCounted
## Builds the tabbed settings UI (graphics, controls, audio, other). Every change is
## applied and saved immediately through GameState.set_setting().


static func build() -> Control:
	var tabs := TabContainer.new()
	tabs.custom_minimum_size = Vector2(820, 380)
	tabs.add_child(_graphics())
	tabs.add_child(_controls())
	tabs.add_child(_audio())
	tabs.add_child(_navigation())
	tabs.add_child(_other())
	tabs.set_tab_title(0, Loc.t("set_tab_graphics"))
	tabs.set_tab_title(1, Loc.t("set_tab_controls"))
	tabs.set_tab_title(2, Loc.t("set_tab_audio"))
	tabs.set_tab_title(3, Loc.t("set_tab_nav"))
	tabs.set_tab_title(4, Loc.t("set_tab_other"))
	return tabs


static func _page() -> Array:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(v)
	return [scroll, v]


static func _row(v: VBoxContainer, title_key: String, ctrl: Control) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	var l := UiTheme.label(Loc.t(title_key), 20)
	l.custom_minimum_size = Vector2(330, 52)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(l)
	ctrl.custom_minimum_size = Vector2(400, 52)
	ctrl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ctrl)
	v.add_child(h)


static func _slider(key: String, lo: float, hi: float, step: float, fmt: String = "%d%%", mul: float = 100.0) -> Control:
	var h := HBoxContainer.new()
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = float(GameState.settings[key])
	s.custom_minimum_size = Vector2(300, 40)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var val := UiTheme.label(fmt % (s.value * mul), 18, UiTheme.MUTED)
	val.custom_minimum_size = Vector2(80, 0)
	s.value_changed.connect(func(x: float):
		val.text = fmt % (x * mul)
		GameState.set_setting(key, x))
	h.add_child(s)
	h.add_child(val)
	return h


static func _options(key: String, labels: Array, values: Array, on_pick: Callable = Callable()) -> OptionButton:
	var o := OptionButton.new()
	for i in labels.size():
		o.add_item(Loc.t(labels[i]) if Loc.has_key(labels[i]) else str(labels[i]), i)
	var cur: Variant = GameState.settings[key]
	var idx := values.find(cur)
	o.selected = maxi(idx, 0)
	o.item_selected.connect(func(i: int):
		Sfx.play_ui("ui_tap", -8.0)
		if on_pick.is_valid():
			on_pick.call(values[i])
		else:
			GameState.set_setting(key, values[i]))
	return o


static func _check(key: String) -> CheckButton:
	var c := CheckButton.new()
	c.button_pressed = bool(GameState.settings[key])
	c.text = ""
	c.toggled.connect(func(on: bool):
		Sfx.play_ui("ui_tap", -8.0)
		GameState.set_setting(key, on))
	return c


static func _graphics() -> Control:
	var p := _page()
	var v: VBoxContainer = p[1]
	_row(v, "set_quality", _options("quality", ["q_low", "q_med", "q_high"], [0, 1, 2], func(x): GameState.apply_quality_preset(int(x))))
	_row(v, "set_render_scale", _slider("render_scale", 0.5, 1.0, 0.05))
	_row(v, "set_fps", _options("fps_limit", ["30", "45", "60"], [30, 45, 60]))
	_row(v, "set_shadows", _options("shadows", ["sh_off", "sh_low", "sh_high"], [0, 1, 2]))
	_row(v, "set_view", _slider("view_distance", 30.0, 120.0, 5.0, "%d m", 1.0))
	var note := UiTheme.label(Loc.t("set_restart_note"), 15, UiTheme.MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(760, 0)
	v.add_child(note)
	return p[0]


static func _controls() -> Control:
	var p := _page()
	var v: VBoxContainer = p[1]
	_row(v, "set_sens", _slider("sensitivity", 0.3, 2.5, 0.05))
	_row(v, "set_invert", _check("invert_y"))
	_row(v, "set_hud_opacity", _slider("hud_opacity", 0.3, 1.0, 0.05))
	_row(v, "set_hud_scale", _slider("hud_scale", 0.8, 1.4, 0.05))
	_row(v, "set_left", _check("left_handed"))
	return p[0]


static func _audio() -> Control:
	var p := _page()
	var v: VBoxContainer = p[1]
	_row(v, "set_master", _slider("vol_master", 0.0, 1.0, 0.05))
	_row(v, "set_music", _slider("vol_music", 0.0, 1.0, 0.05))
	_row(v, "set_sfx", _slider("vol_sfx", 0.0, 1.0, 0.05))
	_row(v, "set_ambient", _slider("vol_ambient", 0.0, 1.0, 0.05))
	return p[0]


static func _navigation() -> Control:
	var p := _page()
	var v: VBoxContainer = p[1]
	_row(v, "set_radar_on", _check("radar_on"))
	_row(v, "set_radar_size", _slider("radar_size", 0.7, 1.4, 0.05))
	_row(v, "set_radar_rotate", _check("radar_rotate"))
	_row(v, "set_radar_npcs", _check("radar_npcs"))
	_row(v, "set_radar_extra", _check("radar_extra"))
	_row(v, "set_npc_markers", _options("npc_markers", ["nm_off", "nm_important", "nm_all"], [0, 1, 2]))
	_row(v, "set_obj_markers", _check("objective_markers"))
	_row(v, "set_hints", _check("hints"))
	return p[0]


static func _other() -> Control:
	var p := _page()
	var v: VBoxContainer = p[1]
	_row(v, "set_lang", _options("language", ["Русский", "English"], ["ru", "en"]))
	_row(v, "set_fps_show", _check("show_fps"))
	_row(v, "set_debug", _check("debug_npc"))
	return p[0]
