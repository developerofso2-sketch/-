class_name MainMenu
extends Control
## Main menu: PLAY (training setup + start), SELECT MODE, AGENTS, SETTINGS.

var nav_buttons: Dictionary = {}
var panels: Dictionary = {}
var current := ""
var content: Control
var _side_cards: Dictionary = {}
var _target_value: Label
var _mode_title: Label

func _ready() -> void:
	theme = UITheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(MenuBackground.new())
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for s in ["left", "right"]: margin.add_theme_constant_override("margin_" + s, 90)
	for s in ["top", "bottom"]: margin.add_theme_constant_override("margin_" + s, 60)
	add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 70)
	margin.add_child(row)
	row.add_child(_build_nav())
	content = Control.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(content)
	panels["play"] = _build_play()
	panels["modes"] = _build_modes()
	panels["agents"] = _build_agents()
	panels["settings"] = _build_settings()
	for k in panels:
		var p: Control = panels[k]
		p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		p.visible = false
		content.add_child(p)
	show_panel("play", false)
	_intro()

# ------------------------------------------------------------------ navigation column
func _build_nav() -> Control:
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 560
	v.add_theme_constant_override("separation", 18)
	var title := HBoxContainer.new(); title.name = "Title"
	title.add_theme_constant_override("separation", 0)
	title.add_child(UITheme.label("CROSS", 150, UITheme.TEXT, UITheme.head_font()))
	title.add_child(UITheme.label("FIRE", 150, UITheme.PRIMARY, UITheme.head_font()))
	v.add_child(title)
	var tag := UITheme.label("BRIGHT ARENA SHOOTER", 30, UITheme.ACCENT, UITheme.body_font())
	tag.name = "Tagline"
	v.add_child(tag)
	var gap := Control.new(); gap.custom_minimum_size.y = 30; v.add_child(gap)
	for spec in [["play", "PLAY"], ["modes", "SELECT MODE"], ["agents", "AGENTS"], ["settings", "SETTINGS"]]:
		var b := Button.new()
		b.name = "Nav_" + spec[0]
		b.text = spec[1]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(520, 104)
		b.add_theme_font_size_override("font_size", 50)
		b.pressed.connect(func(): AudioManager.play("ui_click"); show_panel(spec[0]))
		v.add_child(b)
		nav_buttons[spec[0]] = b
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(sp)
	v.add_child(UITheme.label("STAGE 01 · v%s" % ProjectSettings.get_setting("application/config/version"), 22, UITheme.MUTED, UITheme.body_font()))
	return v

func show_panel(id: String, animate := true) -> void:
	if id == current:
		return
	var old: Control = panels.get(current)
	current = id
	for k in nav_buttons:
		var active: bool = k == id
		var b: Button = nav_buttons[k]
		if active:
			b.add_theme_stylebox_override("normal", UITheme.box(UITheme.PRIMARY, 16, 0, Color.TRANSPARENT, 28))
			b.add_theme_stylebox_override("hover", UITheme.box(UITheme.PRIMARY.lightened(0.1), 16, 0, Color.TRANSPARENT, 28))
		else:
			b.remove_theme_stylebox_override("normal")
			b.remove_theme_stylebox_override("hover")
	var p: Control = panels[id]
	if old and animate:
		var t := create_tween().set_parallel()
		t.tween_property(old, "modulate:a", 0.0, 0.14)
		t.tween_property(old, "position:x", -40.0, 0.14)
		await t.finished
		old.visible = false
		old.position.x = 0
	elif old:
		old.visible = false
	p.visible = true
	p.modulate.a = 0.0
	p.position.x = 60.0
	var t2 := create_tween().set_parallel()
	t2.tween_property(p, "modulate:a", 1.0, 0.25)
	t2.tween_property(p, "position:x", 0.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _intro() -> void:
	var i := 0
	for b in nav_buttons.values():
		b.modulate.a = 0.0
		var t := create_tween()
		t.tween_interval(0.08 * i + 0.1)
		t.tween_property(b, "modulate:a", 1.0, 0.25)
		i += 1

# ------------------------------------------------------------------ panels
func _panel_shell(title: String, subtitle: String) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 22)
	v.add_child(UITheme.label(title, 84, UITheme.TEXT, UITheme.head_font()))
	if subtitle != "":
		v.add_child(UITheme.label(subtitle, 28, UITheme.MUTED, UITheme.body_font()))
	return v

func _build_play() -> Control:
	var v := _panel_shell("READY UP", "")
	_mode_title = UITheme.label("MODE · TRAINING", 30, UITheme.HIGHLIGHT, UITheme.body_font())
	v.add_child(_mode_title)
	v.add_child(UITheme.label("CHOOSE YOUR SIDE", 30, UITheme.ACCENT, UITheme.head_font()))
	var sides := HBoxContainer.new(); sides.add_theme_constant_override("separation", 22)
	v.add_child(sides)
	for s in ["T", "CT"]:
		var card := Button.new()
		card.name = "Side_" + s
		card.custom_minimum_size = Vector2(420, 150)
		card.toggle_mode = true
		card.text = "%s  ·  %s" % [s, GameManager.TEAM_NAMES[s]]
		card.add_theme_font_size_override("font_size", 46)
		card.pressed.connect(func(): AudioManager.play("ui_toggle"); _set_side(s))
		sides.add_child(card)
		_side_cards[s] = card
	var hint := UITheme.label("", 26, UITheme.MUTED, UITheme.body_font()); hint.name = "SideHint"
	v.add_child(hint)
	# targets
	var trow := HBoxContainer.new()
	trow.add_child(UITheme.label("TARGETS", 30, UITheme.ACCENT, UITheme.head_font()))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; trow.add_child(sp)
	_target_value = UITheme.label("", 40, UITheme.HIGHLIGHT, UITheme.head_font())
	trow.add_child(_target_value)
	trow.custom_minimum_size.x = 862; trow.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(trow)
	var slider := HSlider.new()
	slider.name = "TargetSlider"
	slider.min_value = GameManager.config.min_targets
	slider.max_value = GameManager.config.max_targets
	slider.step = 1
	slider.custom_minimum_size = Vector2(862, 56)
	slider.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	slider.value = GameManager.target_count()
	_target_value.text = str(int(slider.value))
	slider.value_changed.connect(func(x): _target_value.text = str(int(x)); Settings.set_value("target_count", int(x)))
	slider.drag_ended.connect(func(_c): AudioManager.play("ui_click", -6.0))
	v.add_child(slider)
	var mv := CheckButton.new(); mv.name = "MovingToggle"
	mv.text = "MOVING TARGETS"
	mv.custom_minimum_size.x = 862
	mv.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	mv.button_pressed = bool(Settings.get_value("moving_targets"))
	mv.toggled.connect(func(on): AudioManager.play("ui_toggle"); Settings.set_value("moving_targets", on))
	v.add_child(mv)
	var start := Button.new()
	start.name = "StartButton"
	start.text = "START TRAINING  ▶"
	start.custom_minimum_size = Vector2(862, 130)
	start.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	start.add_theme_font_size_override("font_size", 58)
	start.add_theme_stylebox_override("normal", UITheme.box(UITheme.PRIMARY, 20, 0, Color.TRANSPARENT, 28))
	start.add_theme_stylebox_override("hover", UITheme.box(UITheme.PRIMARY.lightened(0.12), 20, 4, UITheme.TEXT, 28))
	start.pressed.connect(func(): AudioManager.play("ui_toggle"); GameManager.start_mode(GameManager.current_mode))
	v.add_child(start)
	_set_side(GameManager.player_side())
	return v

func _set_side(s: String) -> void:
	Settings.set_value("side", s)
	for k in _side_cards:
		var c: Button = _side_cards[k]
		var col: Color = GameManager.TEAM_COLORS[k]
		var on: bool = k == s
		c.button_pressed = on
		c.add_theme_stylebox_override("normal", UITheme.box(col if on else Color(col, 0.18), 18, 4, col, 28))
		c.add_theme_stylebox_override("hover", UITheme.box(col if on else Color(col, 0.3), 18, 4, col, 28))
		c.add_theme_stylebox_override("pressed", UITheme.box(col, 18, 4, UITheme.TEXT, 28))
		c.add_theme_color_override("font_color", UITheme.TEXT)
		c.add_theme_color_override("font_pressed_color", UITheme.TEXT)
	var hint: Label = panels["play"].find_child("SideHint", true, false) if panels.has("play") else null
	if hint == null and _side_cards.size() > 0:
		hint = _side_cards[s].get_parent().get_parent().find_child("SideHint", true, false)
	if hint:
		var e := GameManager.enemy_team_of(s)
		hint.text = "You play %s — training dummies will be %s (%s)." % [s, e, GameManager.TEAM_NAMES[e]]

func _build_modes() -> Control:
	var v := _panel_shell("SELECT MODE", "More modes unlock in later stages of development.")
	(v.get_child(1) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var grid := GridContainer.new(); grid.columns = 2
	grid.add_theme_constant_override("h_separation", 22); grid.add_theme_constant_override("v_separation", 22)
	v.add_child(grid)
	for m in GameManager.MODES:
		var card := Button.new()
		card.name = "Mode_" + m.id
		card.custom_minimum_size = Vector2(520, 230)
		card.clip_text = false
		var unlocked: bool = m.unlocked
		card.text = ""
		var inner := VBoxContainer.new()
		inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inner.offset_left = 30; inner.offset_top = 22; inner.offset_right = -30; inner.offset_bottom = -22
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(inner)
		var tl := UITheme.label(m.title, 54, UITheme.TEXT if unlocked else UITheme.MUTED, UITheme.head_font())
		inner.add_child(tl)
		var badge := UITheme.label("AVAILABLE" if unlocked else "LOCKED · " + str(m.get("stage", "")), 20, UITheme.BG if unlocked else UITheme.MUTED, UITheme.body_font())
		var bp := PanelContainer.new(); bp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bp.add_theme_stylebox_override("panel", UITheme.box(UITheme.HIGHLIGHT if unlocked else Color(1, 1, 1, 0.07), 10, 0, Color.TRANSPARENT, 12))
		bp.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		bp.add_child(badge); inner.add_child(bp)
		var dl := UITheme.label(m.desc, 26, UITheme.MUTED, UITheme.body_font())
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		inner.add_child(dl)
		if unlocked:
			card.add_theme_stylebox_override("normal", UITheme.box(UITheme.PANEL_2, 20, 4, UITheme.ACCENT, 28))
			card.pressed.connect(func():
				AudioManager.play("ui_toggle")
				GameManager.current_mode = m.id
				_mode_title.text = "MODE · " + m.title
				show_panel("play"))
		else:
			card.add_theme_stylebox_override("normal", UITheme.box(Color(UITheme.PANEL, 0.7), 20, 2, Color(1, 1, 1, 0.05), 28))
			card.add_theme_stylebox_override("hover", UITheme.box(Color(UITheme.PANEL, 0.8), 20, 2, Color(1, 1, 1, 0.1), 28))
			card.add_theme_stylebox_override("pressed", UITheme.box(Color(UITheme.PANEL, 0.8), 20, 2, Color(1, 1, 1, 0.1), 28))
			card.pressed.connect(func():
				AudioManager.play("ui_locked")
				var tw := card.create_tween()
				tw.tween_property(card, "position:x", card.position.x + 10, 0.04)
				tw.tween_property(card, "position:x", card.position.x - 10, 0.06)
				tw.tween_property(card, "position:x", card.position.x, 0.04))
		grid.add_child(card)
	return v

func _build_agents() -> Control:
	var v := _panel_shell("AGENTS", "")
	var note := UITheme.label("Placeholder low-poly agents. Final character models replace them without code changes.", 26, UITheme.MUTED, UITheme.body_font())
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(note)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 30)
	v.add_child(h)
	var prev := AgentPreview.new()
	prev.custom_minimum_size = Vector2(460, 560)
	prev.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(prev)
	var info := VBoxContainer.new(); info.add_theme_constant_override("separation", 20)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.custom_minimum_size.x = 380
	h.add_child(info)
	for s in ["T", "CT"]:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UITheme.box(Color(GameManager.TEAM_COLORS[s], 0.16), 18, 3, GameManager.TEAM_COLORS[s], 26))
		var pv := VBoxContainer.new(); p.add_child(pv)
		pv.add_child(UITheme.label("%s · %s" % [s, GameManager.TEAM_NAMES[s]], 46, GameManager.TEAM_COLORS[s].lightened(0.25), UITheme.head_font()))
		var d := UITheme.label("Attackers. Orange kit, headband." if s == "T" else "Defenders. Blue kit, helmet.", 26, UITheme.TEXT, UITheme.body_font())
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size.x = 340
		pv.add_child(d)
		var b := Button.new(); b.text = "PLAY AS " + s; b.name = "AgentPick_" + s
		b.custom_minimum_size = Vector2(0, 84)
		b.pressed.connect(func(): AudioManager.play("ui_toggle"); _set_side(s); show_panel("play"))
		pv.add_child(b)
		info.add_child(p)
	return v

func _build_settings() -> Control:
	var v := _panel_shell("SETTINGS", "")
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var inner := VBoxContainer.new(); inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 24)
	sc.add_child(inner)
	var panel := PanelContainer.new(); inner.add_child(panel)
	var sp := SettingsPanel.new(); panel.add_child(sp)
	var cr := UITheme.label("CREDITS (all models CC BY 4.0, Sketchfab)\nTraining map: “Polygon” by frostychaos144 — material and collision fixes at load time.\nFPS arms: “fps arms” by DJMaesen.  M4A1 by TORI106.  AK-47 Kalashnikov by Jeyhun1985 (mesh simplified for mobile).\nGlock-17 by 5Nikitos5.  M9 Bayonet by Kirill Filantyev.\nFonts: Oswald, Montserrat (SIL Open Font License).\nTraining agents, props, sounds: original, made for CROSSFIRE.", 22, UITheme.MUTED, UITheme.body_font())
	cr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inner.add_child(cr)
	return v
