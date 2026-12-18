class_name UIK
## UI toolkit: arcade theme (pink → magenta → purple glossy buttons with depth), labels, layout helpers.
## Every text goes through Loc.t() so the whole UI follows the language setting.

const CYAN := Color("#3ee6ff")
const PINK := Color("#ff2d78")
const MAGENTA := Color("#d81fb0")
const PURPLE := Color("#7a22c9")
const VIOLET := Color("#9b5cff")
const GOLD := Color("#ffd23f")
const GREEN := Color("#3df59b")
const DIM := Color("#b9a8e6")
const BG := Color("#140a2e")
const PANEL := Color(0.13, 0.06, 0.27, 0.88)

static var _theme: Theme
static var title_font: FontFile
static var body_font: FontFile
static var heavy_font: FontFile

static func theme() -> Theme:
	if _theme != null: return _theme
	title_font = load("res://assets/fonts/Oswald-SemiBold.ttf")
	body_font = load("res://assets/fonts/Rubik-Medium.ttf")
	heavy_font = load("res://assets/fonts/Onest-Black.ttf")
	# Chinese glyphs come from Noto Sans CJK SC (OFL), cut down to the characters the game uses
	var cb := "res://assets/fonts/NotoSansSC-Bold-subset.otf"
	var cr := "res://assets/fonts/NotoSansSC-Regular-subset.otf"
	if ResourceLoader.exists(cb) and ResourceLoader.exists(cr):
		var cjk_bold: FontFile = load(cb)
		var cjk_reg: FontFile = load(cr)
		for f in [title_font, heavy_font]: f.fallbacks = [cjk_bold]
		body_font.fallbacks = [cjk_reg]
	var t := Theme.new()
	t.default_font = body_font
	t.default_font_size = 26
	for k in ["Button", "CheckButton", "OptionButton"]:
		t.set_stylebox("normal", k, _box(Color(0.2, 0.08, 0.38, 0.9), VIOLET.darkened(0.2), 2))
		t.set_stylebox("hover", k, _box(Color(0.26, 0.1, 0.46, 0.95), VIOLET, 2))
		t.set_stylebox("pressed", k, _box(Color(0.32, 0.12, 0.55, 1.0), Color.WHITE, 2))
		t.set_stylebox("hover_pressed", k, _box(Color(0.32, 0.12, 0.55, 1.0), Color.WHITE, 2))
		t.set_stylebox("focus", k, StyleBoxEmpty.new())
		t.set_stylebox("disabled", k, _box(Color(0.1, 0.06, 0.15, 0.7), Color(0.3, 0.25, 0.4), 2))
		t.set_font("font", k, title_font)
		t.set_font_size("font_size", k, 28)
		t.set_color("font_color", k, Color.WHITE)
		t.set_color("font_pressed_color", k, Color.WHITE)
		t.set_color("font_hover_color", k, Color.WHITE)
		t.set_color("font_hover_pressed_color", k, Color.WHITE)
	t.set_stylebox("panel", "PanelContainer", _box(PANEL, VIOLET.darkened(0.25), 2))
	var le := _box(Color(0.07, 0.03, 0.15, 1), VIOLET, 2)
	t.set_stylebox("normal", "LineEdit", le)
	t.set_stylebox("focus", "LineEdit", _box(Color(0.07, 0.03, 0.15, 1), PINK, 3))
	t.set_font_size("font_size", "LineEdit", 34)
	t.set_color("font_color", "Label", Color(0.95, 0.92, 1.0))
	t.set_stylebox("slider", "HSlider", _box(Color(0.2, 0.1, 0.35), Color(0, 0, 0, 0), 0, 7))
	t.set_stylebox("grabber_area", "HSlider", _box(MAGENTA, Color(0, 0, 0, 0), 0, 7))
	t.set_stylebox("grabber_area_highlight", "HSlider", _box(PINK, Color(0, 0, 0, 0), 0, 7))
	var img := Image.create(40, 40, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 40:
		for x in 40:
			var d := Vector2(x - 19.5, y - 19.5).length()
			if d < 18: img.set_pixel(x, y, Color.WHITE if d < 14 else PINK)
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
	s.set_corner_radius_all(14)
	s.content_margin_left = pad + 6; s.content_margin_right = pad + 6
	s.content_margin_top = pad; s.content_margin_bottom = pad
	s.shadow_color = Color(border, 0.22) if bw > 0 else Color(0, 0, 0, 0)
	s.shadow_size = 6 if bw > 0 else 0
	return s

## style: "primary" (pink→purple), "secondary" (violet→indigo), "cyan" (teal→blue), "danger"
static func button(text: String, cb: Callable, h := 86, accent := Color(0, 0, 0, 0)) -> Button:
	var b := ArcadeButton.new()
	b.text = Loc.t(text)
	b.custom_minimum_size = Vector2(90 if text.length() <= 2 else 0, h)
	if text.length() <= 2: b.font_size = 44
	if accent == PINK or accent == CYAN: b.style = "primary"
	elif accent == GOLD: b.style = "cyan"
	elif accent.a > 0: b.style = "primary"
	b.pressed.connect(func():
		Sfx.ui("click")
		cb.call())
	return b

## big hero button with the white play triangle
static func play_button(text: String, cb: Callable, h := 120) -> Button:
	var b := button(text, cb, h, PINK) as ArcadeButton
	b.icon_play = true
	b.font_size = 46
	return b

static func label(text: String, size := 26, col := Color(0.95, 0.92, 1.0), align := HORIZONTAL_ALIGNMENT_LEFT, title := false) -> Label:
	var l := Label.new()
	l.text = Loc.t(text)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if title:
		theme()
		l.add_theme_font_override("font", title_font)
	l.horizontal_alignment = align
	# wrap by the length of the text the player actually sees (Russian is often longer than the key)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if (l.text.length() > 22 or text == "") else TextServer.AUTOWRAP_OFF
	return l

static func title(text: String, size := 64, col := Color.WHITE) -> Label:
	var l := label(text, size, col, HORIZONTAL_ALIGNMENT_CENTER, true)
	theme()
	l.add_theme_font_override("font", heavy_font)
	l.add_theme_color_override("font_shadow_color", Color(PINK, 0.65))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 5)
	l.add_theme_constant_override("shadow_outline_size", 6)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	# a title never pushes the layout wider than the screen: it gets smaller to fit its slot
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.custom_minimum_size.x = 0
	l.resized.connect(fit_label.bind(l, size))
	return l

## shrink a one-line label's font (down to 60 %) until its text fits the width it was given
static func fit_label(l: Label, base: int) -> void:
	if not is_instance_valid(l) or l.size.x < 8.0: return
	var f: Font = l.get_theme_font("font")
	var fs := base
	var mn := maxi(14, int(base * 0.6))
	while fs > mn and f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > l.size.x: fs -= 2
	if l.get_theme_font_size("font_size") != fs: l.add_theme_font_size_override("font_size", fs)

## Touch scrolling: a ScrollContainer only gets the finger if nothing under it swallows the touch.
## Every control inside a scroll area lets touches pass up (buttons still work: a press is cancelled
## automatically when the list starts scrolling). Sliders and text fields keep their own touches.
static func fix_scroll(root: Node) -> void:
	for sc in root.find_children("*", "ScrollContainer", true, false):
		_pass_through(sc)

static func _pass_through(n: Node) -> void:
	for c in n.get_children():
		if c is Control and not (c is Slider or c is LineEdit or c is TextEdit or c is ScrollBar):
			if (c as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
				(c as Control).mouse_filter = Control.MOUSE_FILTER_PASS
		_pass_through(c)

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
	var top := 40
	var safe := DisplayServer.get_display_safe_area()
	var win := DisplayServer.window_get_size()
	if safe.position.y > 0 and win.x > 0:
		top = maxi(40, int(safe.position.y * 720.0 / float(win.x)) + 10)
	m.add_theme_constant_override("margin_left", 30)
	m.add_theme_constant_override("margin_right", 30)
	m.add_theme_constant_override("margin_top", top)
	m.add_theme_constant_override("margin_bottom", 36)
	root.add_child(m)
	var v := vbox(16)
	m.add_child(v)
	var head := hbox()
	if back.is_valid():
		var b := button("‹", back, 76)
		b.custom_minimum_size = Vector2(90, 76)
		(b as ArcadeButton).font_size = 44
		head.add_child(b)
	var t := title(title_text, 52)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if back.is_valid() else HORIZONTAL_ALIGNMENT_CENTER
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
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
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.1))
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * clampf(value, 0, 1), size.y)), col)

## Glossy arcade button: vertical gradient body, darker extruded base, soft gloss, press animation.
class ArcadeButton extends Button:
	var style := "secondary"
	var icon_play := false
	var font_size := 32
	var depth := 9.0
	var _press := 0.0          # 0 = up, 1 = fully pressed
	var _tw: Tween

	const STYLES := {
		"primary": [Color("#ff2d78"), Color("#d81fb0"), Color("#7a22c9"), Color("#45106e")],
		"secondary": [Color("#9b5cff"), Color("#6a35e0"), Color("#3c1f9e"), Color("#1f0f57")],
		"cyan": [Color("#3ee6ff"), Color("#2a9cf0"), Color("#3c4fd6"), Color("#1c2470")],
		"danger": [Color("#ff6a4d"), Color("#e8305a"), Color("#a8175e"), Color("#4d0a2c")],
	}

	func _ready() -> void:
		focus_mode = Control.FOCUS_NONE
		for k in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			add_theme_stylebox_override(k, StyleBoxEmpty.new())
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_disabled_color", "font_focus_color"]:
			add_theme_color_override(k, Color(0, 0, 0, 0))
		button_down.connect(_down)
		button_up.connect(_up)
		toggled.connect(func(_on): queue_redraw())

	func _down() -> void:
		_anim(1.0, 0.06)

	func _up() -> void:
		_anim(0.0, 0.14)

	func _anim(to: float, secs: float) -> void:
		if _tw != null and _tw.is_valid(): _tw.kill()
		_tw = create_tween()
		_tw.tween_method(func(v: float): _press = v; queue_redraw(), _press, to, secs)

	func _draw() -> void:
		var cols: Array = STYLES.get(style, STYLES.secondary)
		var on := toggle_mode and button_pressed
		if on: cols = STYLES.primary
		if toggle_mode and not on:
			cols = [Color("#3a2470"), Color("#2c1a5c"), Color("#21134a"), Color("#120a2c")]
		if disabled:
			cols = [Color("#4a4458"), Color("#3a3548"), Color("#2c2838"), Color("#15121c")]
		var off := depth * _press
		var body := Rect2(0, off, size.x, size.y - depth)
		var base := Rect2(0, depth, size.x, size.y - depth)
		var r := minf(16.0, body.size.y * 0.3)
		# drop shadow + extruded base
		draw_colored_polygon(_round(Rect2(base.position + Vector2(0, 4), base.size), r), Color(0, 0, 0, 0.25))
		draw_colored_polygon(_round(base, r), cols[3])
		# gradient body (two bands so the middle stays magenta)
		var top := _round(body, r)
		var colors := PackedColorArray()
		for p in top:
			var f := clampf((p.y - body.position.y) / maxf(1.0, body.size.y), 0.0, 1.0)
			colors.append(cols[0].lerp(cols[1], f * 2.0) if f < 0.5 else cols[1].lerp(cols[2], (f - 0.5) * 2.0))
		draw_polygon(top, colors)
		# top highlight line and gloss
		var hl := Rect2(body.position + Vector2(r * 0.6, 3), Vector2(body.size.x - r * 1.2, 3))
		draw_rect(hl, Color(1, 1, 1, 0.35))
		draw_colored_polygon(_round(Rect2(body.position + Vector2(5, 6), Vector2(body.size.x - 10, body.size.y * 0.42)), r * 0.7), Color(1, 1, 1, 0.09 + 0.05 * (1.0 - _press)))
		if on:
			draw_polyline(_closed(top), Color(1, 1, 1, 0.95), 3.0)
		# text (white, heavy, soft shadow) and optional play triangle
		var f: Font = UIK.heavy_font if UIK.heavy_font else get_theme_font("font")
		var fs := font_size
		var tw := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var room := size.x - (130 if icon_play else 30)
		while tw > room and fs > 16:
			fs -= 2
			tw = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var cy := body.position.y + body.size.y / 2.0 + fs * 0.36
		# still too long: two lines, split at the space nearest the middle
		var lines: Array = [text]
		if tw > room and text.contains(" "):
			var best := -1
			for i in text.length():
				if text[i] == " " and (best < 0 or absi(i - text.length() / 2) < absi(best - text.length() / 2)): best = i
			lines = [text.substr(0, best), text.substr(best + 1)]
			fs = font_size
			while fs > 12 and maxf(f.get_string_size(lines[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, f.get_string_size(lines[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) > room: fs -= 1
			fs = mini(fs, int(body.size.y * 0.4))
			tw = maxf(f.get_string_size(lines[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, f.get_string_size(lines[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
			cy = body.position.y + body.size.y / 2.0 - fs * 0.18
		var tx := (size.x - tw) / 2.0
		if icon_play:
			tx = 34.0
			var ih := body.size.y * 0.42
			var ix := size.x - 46.0 - ih * 0.8
			var ic := Vector2(ix, body.position.y + body.size.y / 2.0)
			draw_rect(Rect2(ix - ih * 0.75, ic.y - ih * 0.6, 5, ih * 1.2), Color(1, 1, 1, 0.22))
			var tri := PackedVector2Array([ic + Vector2(-ih * 0.35, -ih * 0.55), ic + Vector2(ih * 0.65, 0), ic + Vector2(-ih * 0.35, ih * 0.55)])
			draw_colored_polygon(PackedVector2Array([tri[0] + Vector2(0, 3), tri[1] + Vector2(0, 3), tri[2] + Vector2(0, 3)]), Color(0, 0, 0, 0.25))
			draw_colored_polygon(tri, Color.WHITE)
		var tc := Color(1, 1, 1, 0.45) if disabled or (toggle_mode and not on) else Color.WHITE
		for li in lines.size():
			var ln: String = lines[li]
			var lx := tx if icon_play else (size.x - f.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) / 2.0
			var ly := cy + li * fs * 1.05
			draw_string(f, Vector2(lx, ly + 3), ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.28))
			draw_string(f, Vector2(lx, ly), ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tc)

	static func _round(r: Rect2, rad: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		rad = minf(rad, minf(r.size.x, r.size.y) / 2.0)
		var cs := [r.position + Vector2(r.size.x - rad, rad), r.position + Vector2(r.size.x - rad, r.size.y - rad),
			r.position + Vector2(rad, r.size.y - rad), r.position + Vector2(rad, rad)]
		var starts := [-PI / 2, 0.0, PI / 2, PI]
		for i in 4:
			for k in 5:
				var p: Vector2 = cs[i] + Vector2.from_angle(starts[i] + PI / 2 * k / 4.0) * rad
				if pts.is_empty() or pts[pts.size() - 1].distance_to(p) > 0.5:
					pts.append(p)
		if pts.size() > 2 and pts[0].distance_to(pts[pts.size() - 1]) <= 0.5: pts.remove_at(pts.size() - 1)
		return pts

	static func _closed(p: PackedVector2Array) -> PackedVector2Array:
		var c := p.duplicate()
		if p.size() > 0: c.append(p[0])
		return c
