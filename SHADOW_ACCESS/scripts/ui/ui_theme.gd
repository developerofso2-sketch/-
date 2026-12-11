class_name UiTheme
extends RefCounted
## Shared visual language: near-black translucent panels, warm gold accent, Golos Text.

const BG := Color(0.035, 0.04, 0.055, 0.88)
const BG_SOLID := Color(0.035, 0.04, 0.055, 1.0)
const PANEL := Color(0.07, 0.075, 0.09, 0.86)
const LINE := Color(1, 1, 1, 0.08)
const TEXT := Color(0.93, 0.91, 0.87)
const MUTED := Color(0.62, 0.62, 0.64)
const ACCENT := Color(0.86, 0.71, 0.42)
const OK := Color(0.45, 0.82, 0.55)
const WARN := Color(1.0, 0.72, 0.3)
const DANGER := Color(0.95, 0.32, 0.28)

static var _theme: Theme
static var font_regular: FontFile
static var font_bold: FontFile
static var font_title: FontFile


static func load_fonts() -> void:
	if font_regular == null:
		font_regular = load("res://assets/fonts/GolosText-Medium.ttf")
		font_bold = load("res://assets/fonts/GolosText-Bold.ttf")
		font_title = load("res://assets/fonts/Montserrat-ExtraBold.ttf")


static func box(bg: Color, radius: int = 10, border: Color = Color(0, 0, 0, 0), bw: int = 0, pad: int = 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.border_color = border
	s.set_border_width_all(bw)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pad * 0.6
	s.content_margin_bottom = pad * 0.6
	s.anti_aliasing = true
	return s


static func get_theme() -> Theme:
	if _theme:
		return _theme
	load_fonts()
	var t := Theme.new()
	t.default_font = font_regular
	t.default_font_size = 22
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", ACCENT)
	t.set_color("font_focus_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color(1, 1, 1, 0.3))
	t.set_font("font", "Button", font_bold)
	t.set_font_size("font_size", "Button", 22)
	t.set_stylebox("normal", "Button", box(Color(1, 1, 1, 0.06), 10, Color(1, 1, 1, 0.1), 1, 18))
	t.set_stylebox("hover", "Button", box(Color(1, 1, 1, 0.12), 10, ACCENT * Color(1, 1, 1, 0.6), 1, 18))
	t.set_stylebox("pressed", "Button", box(Color(0.86, 0.71, 0.42, 0.22), 10, ACCENT, 1, 18))
	t.set_stylebox("focus", "Button", box(Color(0, 0, 0, 0), 10, ACCENT, 2, 18))
	t.set_stylebox("disabled", "Button", box(Color(1, 1, 1, 0.03), 10, Color(1, 1, 1, 0.05), 1, 18))
	t.set_stylebox("panel", "PanelContainer", box(PANEL, 14, LINE, 1, 18))
	t.set_stylebox("panel", "Panel", box(PANEL, 14, LINE, 1, 18))
	# sliders
	var track := box(Color(1, 1, 1, 0.12), 4, Color(0, 0, 0, 0), 0, 0)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	t.set_stylebox("slider", "HSlider", track)
	var fill := box(ACCENT, 4, Color(0, 0, 0, 0), 0, 0)
	fill.content_margin_top = 3
	fill.content_margin_bottom = 3
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	t.set_icon("grabber", "HSlider", _circle_tex(30, Color.WHITE))
	t.set_icon("grabber_highlight", "HSlider", _circle_tex(30, ACCENT))
	t.set_color("font_color", "CheckButton", TEXT)
	t.set_font_size("font_size", "CheckButton", 20)
	t.set_color("font_color", "OptionButton", TEXT)
	t.set_stylebox("normal", "OptionButton", box(Color(1, 1, 1, 0.06), 8, Color(1, 1, 1, 0.1), 1, 14))
	t.set_stylebox("hover", "OptionButton", box(Color(1, 1, 1, 0.12), 8, ACCENT, 1, 14))
	t.set_stylebox("pressed", "OptionButton", box(Color(1, 1, 1, 0.12), 8, ACCENT, 1, 14))
	t.set_stylebox("panel", "PopupMenu", box(BG_SOLID, 8, LINE, 1, 10))
	t.set_font_size("font_size", "PopupMenu", 22)
	t.set_stylebox("panel", "TabContainer", box(Color(0, 0, 0, 0), 0, Color(0, 0, 0, 0), 0, 8))
	t.set_stylebox("tab_selected", "TabContainer", box(Color(0.86, 0.71, 0.42, 0.18), 8, ACCENT, 1, 16))
	t.set_stylebox("tab_unselected", "TabContainer", box(Color(1, 1, 1, 0.04), 8, Color(0, 0, 0, 0), 0, 16))
	t.set_stylebox("tab_hovered", "TabContainer", box(Color(1, 1, 1, 0.1), 8, Color(0, 0, 0, 0), 0, 16))
	t.set_color("font_selected_color", "TabContainer", ACCENT)
	t.set_color("font_unselected_color", "TabContainer", MUTED)
	t.set_font_size("font_size", "TabContainer", 20)
	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	t.set_constant("separation", "VBoxContainer", 10)
	t.set_constant("separation", "HBoxContainer", 10)
	_theme = t
	return t


static func _circle_tex(size: int, col: Color) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var r := size * 0.5
	for y in size:
		for x in size:
			var d := Vector2(x + 0.5 - r, y + 0.5 - r).length()
			var a := clampf(r - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(col.r, col.g, col.b, a * col.a))
	return ImageTexture.create_from_image(img)


static func label(text: String, size: int = 22, col: Color = TEXT, bold: bool = false) -> Label:
	load_fonts()
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if bold:
		l.add_theme_font_override("font", font_bold)
	return l


static func title(text: String, size: int = 44) -> Label:
	load_fonts()
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font_title)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", TEXT)
	return l


static func button(text: String, cb: Callable, min_w: float = 320.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, 64)
	b.pressed.connect(func(): Sfx.play_ui("ui_tap", -6.0))
	b.pressed.connect(cb)
	return b


static func full_rect(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0


static func dim_bg(alpha: float = 0.72) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(0.02, 0.022, 0.03, alpha)
	full_rect(r)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	return r


## HUD-style text: no panel, soft drop shadow for readability over the 3D scene (as in the
## reference: white condensed caps over the picture).
static func hud_label(text: String, size: int = 18, col: Color = TEXT, bold: bool = false) -> Label:
	load_fonts()
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_constant_override("shadow_outline_size", 4)
	if bold:
		l.add_theme_font_override("font", font_bold)
	return l


## Main-menu entry: large white caps over the picture; the selected / pressed entry turns
## into a light bar with dark text. Plays a select sound on hover/focus, confirm on press.
static func menu_item(text: String, cb: Callable, enabled: bool = true, note: String = "") -> Button:
	load_fonts()
	var b := Button.new()
	b.text = text.to_upper() + (("   " + note) if note != "" else "")
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(440, 58)
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", font_bold)
	b.add_theme_font_size_override("font_size", 26)
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", Color(0.06, 0.06, 0.07))
	b.add_theme_color_override("font_focus_color", Color(0.06, 0.06, 0.07))
	b.add_theme_color_override("font_pressed_color", Color(0.06, 0.06, 0.07))
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.32))
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	b.add_theme_constant_override("shadow_offset_y", 2)
	var empty := StyleBoxFlat.new()
	empty.bg_color = Color(0, 0, 0, 0)
	empty.content_margin_left = 18
	empty.content_margin_right = 18
	var lit := StyleBoxFlat.new()
	lit.bg_color = Color(0.95, 0.95, 0.94, 0.94)
	lit.content_margin_left = 18
	lit.content_margin_right = 18
	b.add_theme_stylebox_override("normal", empty)
	b.add_theme_stylebox_override("disabled", empty)
	b.add_theme_stylebox_override("hover", lit)
	b.add_theme_stylebox_override("focus", lit)
	b.add_theme_stylebox_override("pressed", lit)
	b.disabled = not enabled
	b.mouse_entered.connect(func(): if not b.disabled: Sfx.play_ui("ui_switch", -12.0))
	b.focus_entered.connect(func(): Sfx.play_ui("ui_switch", -12.0))
	b.pressed.connect(func(): Sfx.play_ui("ui_confirm", -6.0))
	b.pressed.connect(cb)
	return b
