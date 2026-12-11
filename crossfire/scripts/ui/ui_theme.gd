class_name UITheme
## CROSSFIRE look: deep navy, hot pink-red primary, cyan accent, sunny yellow highlight.

const BG := Color("0b0d1f")
const PANEL := Color("161a36")
const PANEL_2 := Color("20264d")
const PRIMARY := Color("ff2e63")
const ACCENT := Color("2de2e6")
const HIGHLIGHT := Color("ffd23f")
const TEXT := Color("f4f6ff")
const MUTED := Color("8d93c4")
const LOCKED := Color("4a4f7a")

static var _font_head: FontFile
static var _font_body: FontFile
static var _font_semi: FontFile
static var _theme: Theme

static func head_font() -> FontFile:
	if _font_head == null: _font_head = load("res://assets/fonts/Oswald-Bold.ttf")
	return _font_head

static func body_font() -> FontFile:
	if _font_body == null: _font_body = load("res://assets/fonts/Montserrat-Bold.ttf")
	return _font_body

static func semi_font() -> FontFile:
	if _font_semi == null: _font_semi = load("res://assets/fonts/Montserrat-SemiBold.ttf")
	return _font_semi

static func box(color: Color, radius := 18, border := 0, border_color := Color.TRANSPARENT, pad := 18) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.set_border_width_all(border)
	s.border_color = border_color
	s.content_margin_left = pad; s.content_margin_right = pad
	s.content_margin_top = pad * 0.6; s.content_margin_bottom = pad * 0.6
	s.anti_aliasing = true
	return s

static func get_theme() -> Theme:
	if _theme: return _theme
	var t := Theme.new()
	t.default_font = semi_font()
	t.default_font_size = 30
	t.set_color("font_color", "Label", TEXT)
	# buttons
	t.set_font("font", "Button", head_font())
	t.set_font_size("font_size", "Button", 40)
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", TEXT)
	t.set_color("font_pressed_color", "Button", BG)
	t.set_color("font_focus_color", "Button", TEXT)
	t.set_color("font_disabled_color", "Button", MUTED)
	t.set_stylebox("normal", "Button", box(PANEL_2, 16, 3, Color(1, 1, 1, 0.08), 28))
	t.set_stylebox("hover", "Button", box(PANEL_2.lightened(0.12), 16, 3, ACCENT, 28))
	t.set_stylebox("pressed", "Button", box(ACCENT, 16, 3, ACCENT, 28))
	t.set_stylebox("focus", "Button", box(Color(0, 0, 0, 0), 16, 3, ACCENT, 28))
	t.set_stylebox("disabled", "Button", box(PANEL.darkened(0.2), 16, 2, Color(1, 1, 1, 0.04), 28))
	# sliders
	var grab := Image.create(44, 44, false, Image.FORMAT_RGBA8)
	grab.fill(Color(0, 0, 0, 0))
	for y in 44:
		for x in 44:
			var d := Vector2(x - 21.5, y - 21.5).length()
			if d < 20: grab.set_pixel(x, y, HIGHLIGHT if d < 16 else TEXT)
	var gt := ImageTexture.create_from_image(grab)
	t.set_icon("grabber", "HSlider", gt)
	t.set_icon("grabber_highlight", "HSlider", gt)
	var sl := box(PANEL, 8, 0, Color.TRANSPARENT, 0); sl.content_margin_top = 6; sl.content_margin_bottom = 6
	t.set_stylebox("slider", "HSlider", sl)
	var fill := box(PRIMARY, 8, 0, Color.TRANSPARENT, 0); fill.content_margin_top = 6; fill.content_margin_bottom = 6
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	# check buttons
	t.set_font("font", "CheckButton", semi_font())
	t.set_font_size("font_size", "CheckButton", 30)
	t.set_color("font_color", "CheckButton", TEXT)
	t.set_color("font_pressed_color", "CheckButton", TEXT)
	t.set_color("font_hover_color", "CheckButton", TEXT)
	t.set_color("font_hover_pressed_color", "CheckButton", TEXT)
	t.set_stylebox("normal", "CheckButton", StyleBoxEmpty.new())
	t.set_stylebox("pressed", "CheckButton", StyleBoxEmpty.new())
	t.set_stylebox("hover", "CheckButton", StyleBoxEmpty.new())
	t.set_stylebox("hover_pressed", "CheckButton", StyleBoxEmpty.new())
	t.set_stylebox("focus", "CheckButton", StyleBoxEmpty.new())
	t.set_icon("checked", "CheckButton", _switch_icon(true))
	t.set_icon("unchecked", "CheckButton", _switch_icon(false))
	t.set_icon("checked_mirrored", "CheckButton", _switch_icon(true))
	t.set_icon("unchecked_mirrored", "CheckButton", _switch_icon(false))
	t.set_stylebox("panel", "PanelContainer", box(PANEL, 24, 0, Color.TRANSPARENT, 28))
	t.set_stylebox("scroll", "VScrollBar", box(Color(1, 1, 1, 0.04), 6, 0, Color.TRANSPARENT, 4))
	t.set_stylebox("grabber", "VScrollBar", box(MUTED, 6, 0, Color.TRANSPARENT, 4))
	_theme = t
	return t

static func _switch_icon(on: bool) -> ImageTexture:
	var w := 92; var h := 48
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var bg := PRIMARY if on else LOCKED
	for y in h:
		for x in w:
			var cx := clampf(x, h * 0.5, w - h * 0.5)
			if Vector2(x - cx, y - h * 0.5 + 0.5).length() < h * 0.5 - 1:
				img.set_pixel(x, y, bg)
	var kx := w - h * 0.5 if on else h * 0.5
	for y in h:
		for x in w:
			if Vector2(x - kx, y - h * 0.5 + 0.5).length() < h * 0.5 - 6:
				img.set_pixel(x, y, TEXT)
	return ImageTexture.create_from_image(img)

static func label(text: String, size := 30, color := TEXT, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if font: l.add_theme_font_override("font", font)
	return l

## Circle texture used by touch buttons and the joystick.
static func circle_texture(radius: int, fill: Color, ring: Color, ring_w := 4.0) -> ImageTexture:
	var s := radius * 2
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in s:
		for x in s:
			var d := Vector2(x - radius + 0.5, y - radius + 0.5).length()
			if d <= radius - 1:
				var c := fill
				if d > radius - 1 - ring_w: c = ring
				var edge := clampf(radius - 1 - d, 0.0, 1.0)
				c.a *= edge
				img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)
