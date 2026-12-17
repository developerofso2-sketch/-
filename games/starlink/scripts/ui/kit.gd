class_name UIK
## Small UI toolkit: neon theme, buttons, labels, layout helpers. Everything is built in code.

const CYAN := Color("#46e0ff")
const PINK := Color("#ff4d8d")
const GOLD := Color("#ffd23f")
const DIM := Color("#8aa0b8")
const BG := Color("#05070f")
const PANEL := Color(0.04, 0.07, 0.13, 0.86)

static var _theme: Theme
static var title_font: FontFile
static var body_font: FontFile

static func theme() -> Theme:
	if _theme != null: return _theme
	title_font = load("res://assets/fonts/Oswald-SemiBold.ttf")
	body_font = load("res://assets/fonts/Rubik-Medium.ttf")
	var t := Theme.new()
	t.default_font = body_font
	t.default_font_size = 26
	var normal := _box(Color(0.05, 0.1, 0.18, 0.92), CYAN.darkened(0.35), 2)
	var hover := _box(Color(0.07, 0.16, 0.27, 0.95), CYAN, 2)
	var pressed := _box(Color(0.12, 0.3, 0.45, 1.0), Color.WHITE, 3)
	var disabled := _box(Color(0.05, 0.06, 0.08, 0.7), Color(0.25, 0.3, 0.35), 2)
	for k in ["Button", "OptionButton"]:
		t.set_stylebox("normal", k, normal)
		t.set_stylebox("hover", k, hover)
		t.set_stylebox("pressed", k, pressed)
		t.set_stylebox("focus", k, hover)
		t.set_stylebox("disabled", k, disabled)
		t.set_font("font", k, title_font)
		t.set_font_size("font_size", k, 30)
		t.set_color("font_color", k, Color(0.88, 0.96, 1.0))
		t.set_color("font_hover_color", k, Color.WHITE)
		t.set_color("font_pressed_color", k, Color.WHITE)
		t.set_color("font_disabled_color", k, Color(0.4, 0.45, 0.5))
	t.set_stylebox("panel", "PanelContainer", _box(PANEL, CYAN.darkened(0.5), 2))
	var le := _box(Color(0.02, 0.04, 0.08, 1), CYAN.darkened(0.2), 2)
	t.set_stylebox("normal", "LineEdit", le)
	t.set_stylebox("focus", "LineEdit", _box(Color(0.02, 0.04, 0.08, 1), CYAN, 3))
	t.set_font_size("font_size", "LineEdit", 34)
	t.set_color("font_color", "Label", Color(0.85, 0.93, 1.0))
	var grab := StyleBoxFlat.new(); grab.bg_color = CYAN; grab.set_corner_radius_all(14)
	t.set_stylebox("slider", "HSlider", _box(Color(0.1, 0.15, 0.22), Color(0, 0, 0, 0), 0, 6))
	t.set_stylebox("grabber_area", "HSlider", _box(CYAN.darkened(0.3), Color(0, 0, 0, 0), 0, 6))
	t.set_stylebox("grabber_area_highlight", "HSlider", _box(CYAN, Color(0, 0, 0, 0), 0, 6))
	var img := Image.create(36, 36, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 36:
		for x in 36:
			var d := Vector2(x - 17.5, y - 17.5).length()
			if d < 16: img.set_pixel(x, y, Color.WHITE if d < 13 else CYAN)
	var gt := ImageTexture.create_from_image(img)
	t.set_icon("grabber", "HSlider", gt)
	t.set_icon("grabber_highlight", "HSlider", gt)
	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	t.set_constant("separation", "VBoxContainer", 14)
	t.set_constant("separation", "HBoxContainer", 14)
	_theme = t
	return t

static func _box(bg: Color, border: Color, bw: int, pad := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(10)
	s.content_margin_left = pad + 6; s.content_margin_right = pad + 6
	s.content_margin_top = pad; s.content_margin_bottom = pad
	s.shadow_color = Color(border, 0.25) if bw > 0 else Color(0, 0, 0, 0)
	s.shadow_size = 8 if bw > 0 else 0
	s.anti_aliasing = true
	return s

static func button(text: String, cb: Callable, h := 86, accent := Color(0, 0, 0, 0)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, h)
	b.focus_mode = Control.FOCUS_NONE
	if accent.a > 0:
		b.add_theme_stylebox_override("normal", _box(Color(accent.darkened(0.75), 0.92), accent, 2))
		b.add_theme_stylebox_override("hover", _box(Color(accent.darkened(0.6), 0.95), accent.lightened(0.3), 3))
		b.add_theme_stylebox_override("pressed", _box(Color(accent.darkened(0.3), 1.0), Color.WHITE, 3))
	b.pressed.connect(func():
		Sfx.ui("click")
		cb.call())
	return b

static func label(text: String, size := 26, col := Color(0.85, 0.93, 1.0), align := HORIZONTAL_ALIGNMENT_LEFT, title := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if title:
		theme()
		l.add_theme_font_override("font", title_font)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

static func title(text: String, size := 64, col := CYAN) -> Label:
	var l := label(text, size, col, HORIZONTAL_ALIGNMENT_CENTER, true)
	l.add_theme_color_override("font_shadow_color", Color(col, 0.5))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 0)
	l.add_theme_constant_override("shadow_outline_size", 18)
	return l

static func vbox(sep := 14) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

static func hbox(sep := 14) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

static func spacer(h := 20) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c

static func expand(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c

static func panel(child: Control) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_child(child)
	return p

## full-screen page: safe margins + vertical box; returns [root, box]
static func page(title_text: String, back: Callable = Callable()) -> Array:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var safe := DisplayServer.get_display_safe_area()
	var top := 40
	if safe.position.y > 0:
		top = maxi(40, int(safe.position.y * 720.0 / maxf(1.0, DisplayServer.window_get_size().x)) + 10)
	m.add_theme_constant_override("margin_left", 34)
	m.add_theme_constant_override("margin_right", 34)
	m.add_theme_constant_override("margin_top", top)
	m.add_theme_constant_override("margin_bottom", 40)
	root.add_child(m)
	var v := vbox(16)
	m.add_child(v)
	var head := hbox()
	if back.is_valid():
		var b := button("‹", back, 72)
		b.custom_minimum_size = Vector2(84, 72)
		head.add_child(b)
	var t := title(title_text, 50)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if back.is_valid() else HORIZONTAL_ALIGNMENT_CENTER
	expand(t)
	head.add_child(t)
	v.add_child(head)
	return [root, v]

static func bar(value: float, col: Color, h := 14) -> Control:
	var c := Bar.new()
	c.value = value
	c.col = col
	c.custom_minimum_size = Vector2(0, h)
	return c

class Bar extends Control:
	var value := 0.5
	var col := Color.WHITE
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.08))
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * clampf(value, 0, 1), size.y)), col)
