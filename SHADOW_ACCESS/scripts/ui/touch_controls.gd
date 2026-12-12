class_name TouchControls
extends Control
## Multi-touch phone controls drawn in one Control:
## floating joystick on the left, camera drag on the right, large action button with the
## current prompt, run / crouch toggles, items, objectives and pause buttons.
## Layout follows HUD scale, opacity and the mirrored (left-handed) option.
## Left mouse acts as one extra finger so the same code is testable on desktop.

signal action(name: String)

const JOY_R := 105.0

var player: Player
var camera: FollowCamera
var joy_touch := -1
var joy_center := Vector2.ZERO
var joy_rest := Vector2.ZERO
var joy_vec := Vector2.ZERO
var cam_touch := -1
var pressed_btn: Dictionary = {}     # touch index -> button name
var buttons: Dictionary = {}         # name -> {c: Vector2, r: float, label: String}
var interact_prompt := ""
var interact_detail := ""
var _flash: Dictionary = {}
var _s := 1.0
var _alpha := 0.85
var _mirror := false
var _stick_was_active := false


func _ready() -> void:
	UiTheme.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Events.settings_changed.connect(_layout)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	_s = float(GameState.settings.get("hud_scale", 1.0))
	_alpha = float(GameState.settings.get("hud_opacity", 0.85))
	_mirror = bool(GameState.settings.get("left_handed", false))
	var sz := size if size.x > 10 else get_viewport_rect().size
	var m := maxf(sz.x * 0.03, 24.0)
	var s := _s
	var right := func(x: float) -> float: return (sz.x - x) if not _mirror else x
	buttons = {
		"interact": {"c": Vector2(right.call(m + 95 * s), sz.y - m - 105 * s), "r": 80.0 * s, "label": ""},
		"run": {"c": Vector2(right.call(m + 245 * s), sz.y - m - 55 * s), "r": 50.0 * s, "label": Loc.t("hud_run")},
		"crouch": {"c": Vector2(right.call(m + 70 * s), sz.y - m - 265 * s), "r": 50.0 * s, "label": Loc.t("hud_crouch")},
		"inventory": {"c": Vector2(right.call(m + 135 * s), m + 42 * s), "r": 38.0 * s, "label": Loc.t("hud_inventory")},
		"pause": {"c": Vector2(right.call(m + 42 * s), m + 42 * s), "r": 38.0 * s, "label": "II"},
		"weapon": {"c": Vector2(right.call(m + 330 * s), sz.y - m - 140 * s), "r": 42.0 * s, "label": Loc.t("hud_weapon")},
		"fire": {"c": Vector2(right.call(m + 230 * s), sz.y - m - 210 * s), "r": 60.0 * s, "label": ""},
		"reload": {"c": Vector2(right.call(m + 330 * s), sz.y - m - 270 * s), "r": 34.0 * s, "label": ""},
		"swap": {"c": Vector2(right.call(m + 420 * s), sz.y - m - 205 * s), "r": 30.0 * s, "label": ""},
		"garrote": {"c": Vector2(right.call(m + 215 * s), sz.y - m - 345 * s), "r": 52.0 * s, "label": Loc.t("hud_garrote")},
		"tool": {"c": Vector2(right.call(m + 330 * s), sz.y - m - 270 * s), "r": 36.0 * s, "label": Loc.t("hud_throw")},
	}
	joy_rest = Vector2((m + 330 * s) if not _mirror else sz.x - m - 330 * s, sz.y - m - 140 * s)
	if joy_touch == -1:
		joy_center = joy_rest
	queue_redraw()


func _is_left_zone(p: Vector2) -> bool:
	var sz := size
	if _mirror:
		return p.x > sz.x * 0.55 and p.y > sz.y * 0.22
	return p.x < sz.x * 0.45 and p.y > sz.y * 0.22


## Context buttons are shown (and can be pressed) only when they can do something.
func button_visible(n: String) -> bool:
	match n:
		"fire", "reload":
			return GameState.weapon_drawn
		"swap":
			return GameState.weapon_drawn and GameState.carried_weapons().size() > 1
		"weapon":
			return not GameState.carried_weapons().is_empty()
		"garrote":
			return player != null and player.garrote_target != null and not player.controls_locked
		"tool":
			return not GameState.weapon_drawn and GameState.active_tool == "coin" and GameState.coins > 0
	return true


func _button_at(p: Vector2) -> String:
	for n in buttons.keys():
		var b: Dictionary = buttons[n]
		if n == "interact" and interact_prompt == "":
			continue
		if not button_visible(n):
			continue
		if p.distance_to(b["c"]) <= float(b["r"]) * 1.15:
			return n
	return ""


func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventScreenTouch:
		_touch(e.index, e.position, e.pressed)
	elif e is InputEventScreenDrag:
		_drag(e.index, e.position, e.relative)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_touch(100, e.position, e.pressed)
	elif e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		_drag(100, e.position, e.relative)


func _touch(idx: int, pos: Vector2, pressed: bool) -> void:
	if pressed:
		var b := _button_at(pos)
		if b != "":
			pressed_btn[idx] = b
			_flash[b] = 0.18
			action.emit(b)
			get_viewport().set_input_as_handled()
			queue_redraw()
			return
		if joy_touch == -1 and _is_left_zone(pos):
			joy_touch = idx
			joy_center = _clamp_center(pos)
			joy_vec = Vector2.ZERO
			get_viewport().set_input_as_handled()
		elif cam_touch == -1:
			cam_touch = idx
			get_viewport().set_input_as_handled()
	else:
		if pressed_btn.get(idx, "") == "fire":
			action.emit("fire_up")
		if idx == joy_touch:
			joy_touch = -1
			joy_vec = Vector2.ZERO
			joy_center = joy_rest
		if idx == cam_touch:
			cam_touch = -1
		pressed_btn.erase(idx)
	queue_redraw()


func _clamp_center(p: Vector2) -> Vector2:
	var r := JOY_R * _s
	return Vector2(clampf(p.x, r + 8, size.x - r - 8), clampf(p.y, r + 8, size.y - r - 8))


func _drag(idx: int, pos: Vector2, rel: Vector2) -> void:
	if idx == joy_touch:
		var r := JOY_R * _s
		var v := (pos - joy_center) / r
		if v.length() > 1.35:
			# floating stick: drag the base along with the finger
			joy_center = pos - v.normalized() * r * 1.35
			v = v.normalized() * 1.35
		joy_vec = v.limit_length(1.0)
		get_viewport().set_input_as_handled()
		queue_redraw()
	elif idx == cam_touch:
		if camera:
			camera.rotate_by(rel)
		get_viewport().set_input_as_handled()


func release_all() -> void:
	joy_touch = -1
	cam_touch = -1
	joy_vec = Vector2.ZERO
	joy_center = joy_rest
	pressed_btn.clear()
	if player:
		player.input_dir = Vector2.ZERO


func _process(delta: float) -> void:
	if player:
		# deadzone 0.12, rescaled; only touch the player's input while the stick is used
		var active := joy_touch != -1
		if active or _stick_was_active:
			var v := joy_vec
			var l := v.length()
			v = Vector2.ZERO if l < 0.12 else v * ((l - 0.12) / 0.88) / l
			player.input_dir = Vector2(v.x, -v.y)
		_stick_was_active = active
	for k in _flash.keys():
		_flash[k] = float(_flash[k]) - delta
		if _flash[k] <= 0.0:
			_flash.erase(k)
	queue_redraw()


func _draw() -> void:
	var a := _alpha
	var font := UiTheme.font_bold
	if font == null:
		UiTheme.load_fonts()
		font = UiTheme.font_bold
	# joystick
	var r := JOY_R * _s
	draw_circle(joy_center, r, Color(0, 0, 0, 0.22 * a))
	draw_arc(joy_center, r, 0, TAU, 48, Color(1, 1, 1, 0.28 * a), 2.0, true)
	var knob := joy_center + joy_vec * r
	draw_circle(knob, r * 0.42, Color(1, 1, 1, 0.32 * a))
	draw_arc(knob, r * 0.42, 0, TAU, 32, Color(1, 1, 1, 0.55 * a), 2.0, true)
	# buttons
	for n in buttons.keys():
		var b: Dictionary = buttons[n]
		var c: Vector2 = b["c"]
		var br: float = b["r"]
		var active := false
		if n == "run" and player:
			active = player.run_toggle
		if n == "crouch" and player:
			active = player.crouch_toggle
		if not button_visible(n):
			continue
		if n == "weapon":
			active = GameState.weapon_drawn
		if n == "garrote":
			active = true
		if n == "interact":
			if interact_prompt == "":
				draw_arc(c, br * 0.55, 0, TAU, 32, Color(1, 1, 1, 0.12 * a), 2.0, true)
				continue
			active = true
		var fill := Color(0.86, 0.71, 0.42, 0.85 * a) if active else Color(0.05, 0.055, 0.07, 0.55 * a)
		if _flash.has(n):
			fill = fill.lightened(0.35)
		draw_circle(c, br, fill)
		draw_arc(c, br, 0, TAU, 48, Color(1, 1, 1, 0.35 * a), 2.0, true)
		var col := Color(0.06, 0.06, 0.07, a) if active else Color(1, 1, 1, 0.92 * a)
		match n:
			"interact":
				_draw_hand(c, br * 0.5, col)
			"run":
				_draw_chevrons(c, br * 0.38, col)
			"crouch":
				_draw_crouch(c, br * 0.4, col)
			"pause":
				draw_rect(Rect2(c + Vector2(-br * 0.28, -br * 0.32), Vector2(br * 0.18, br * 0.64)), col)
				draw_rect(Rect2(c + Vector2(br * 0.1, -br * 0.32), Vector2(br * 0.18, br * 0.64)), col)
			"weapon":
				_draw_gun(c, br * 0.55, col)
			"fire":
				draw_arc(c, br * 0.42, 0, TAU, 28, col, 3.0, true)
				for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
					draw_line(c + d * br * 0.18, c + d * br * 0.62, col, 3.0, true)
			"swap":
				draw_arc(c, br * 0.5, 0.3, PI - 0.3, 16, col, 2.5, true)
				draw_arc(c, br * 0.5, PI + 0.3, TAU - 0.3, 16, col, 2.5, true)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-br * 0.62, br * 0.05), c + Vector2(-br * 0.3, br * 0.05), c + Vector2(-br * 0.46, br * 0.32)]), col)
				draw_colored_polygon(PackedVector2Array([c + Vector2(br * 0.62, -br * 0.05), c + Vector2(br * 0.3, -br * 0.05), c + Vector2(br * 0.46, -br * 0.32)]), col)
			"garrote":
				ItemIcon.draw_wire(self, c, br * 0.55, col)
			"tool":
				draw_circle(c, br * 0.3, col)
				draw_arc(c, br * 0.42, -1.2, 0.2, 10, col, 2.5, true)
			"reload":
				draw_arc(c, br * 0.45, 0.4, TAU - 0.3, 24, col, 3.0, true)
				draw_colored_polygon(PackedVector2Array([c + Vector2(br * 0.45, -br * 0.05), c + Vector2(br * 0.25, -br * 0.32), c + Vector2(br * 0.62, -br * 0.3)]), col)
			"inventory":
				draw_rect(Rect2(c + Vector2(-br * 0.36, -br * 0.22), Vector2(br * 0.72, br * 0.5)), col, false, 2.5)
				draw_rect(Rect2(c + Vector2(-br * 0.16, -br * 0.38), Vector2(br * 0.32, br * 0.16)), col, false, 2.5)
		if n in ["run", "crouch", "weapon", "garrote", "tool"]:
			var fs := int(15 * _s)
			draw_string(font, c + Vector2(-br, br + fs + 4), str(b["label"]), HORIZONTAL_ALIGNMENT_CENTER, br * 2, fs, Color(1, 1, 1, 0.8 * a))
	# interaction prompt pill
	if interact_prompt != "":
		var b2: Dictionary = buttons["interact"]
		var c2: Vector2 = b2["c"]
		var fs2 := int(21 * _s)
		var fs3 := int(16 * _s)
		var w := maxf(font.get_string_size(interact_prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x, font.get_string_size(interact_detail, HORIZONTAL_ALIGNMENT_LEFT, -1, fs3).x) + 36
		var h := 44.0 * _s + (22.0 * _s if interact_detail != "" else 0.0)
		var px := size.x * 0.5 - w * 0.5
		px = clampf(px, 10, size.x - w - 10)
		var rect := Rect2(Vector2(px, size.y - h - maxf(size.x * 0.03, 24.0) - 18 * _s), Vector2(w, h))
		draw_style_box(UiTheme.box(Color(0.04, 0.045, 0.06, 0.9), 12, UiTheme.ACCENT * Color(1, 1, 1, 0.7), 1), rect)
		draw_string(font, rect.position + Vector2(18, 30 * _s), interact_prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, UiTheme.TEXT)
		if interact_detail != "":
			draw_string(UiTheme.font_regular, rect.position + Vector2(18, 56 * _s), interact_detail, HORIZONTAL_ALIGNMENT_LEFT, -1, fs3, UiTheme.MUTED)


func _draw_gun(c: Vector2, s: float, col: Color) -> void:
	# side view of a silenced pistol
	draw_rect(Rect2(c + Vector2(-s, -s * 0.35), Vector2(s * 1.6, s * 0.4)), col)
	draw_rect(Rect2(c + Vector2(s * 0.6, -s * 0.28), Vector2(s * 0.6, s * 0.26)), col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.9, 0.05 * s), c + Vector2(-s * 0.45, 0.05 * s), c + Vector2(-s * 0.6, s * 0.85), c + Vector2(-s * 1.0, s * 0.85)]), col)


func _draw_hand(c: Vector2, s: float, col: Color) -> void:
	# a simple "use" glyph: ring with a dot
	draw_arc(c, s, 0, TAU, 32, col, 3.0, true)
	draw_circle(c, s * 0.35, col)


func _draw_chevrons(c: Vector2, s: float, col: Color) -> void:
	for k in 2:
		var o := Vector2(-s * 0.45 + k * s * 0.7, 0)
		draw_polyline(PackedVector2Array([c + o + Vector2(-s * 0.35, -s * 0.6), c + o + Vector2(s * 0.25, 0), c + o + Vector2(-s * 0.35, s * 0.6)]), col, 3.5, true)


func _draw_crouch(c: Vector2, s: float, col: Color) -> void:
	draw_polyline(PackedVector2Array([c + Vector2(-s * 0.7, -s * 0.35), c + Vector2(0, s * 0.35), c + Vector2(s * 0.7, -s * 0.35)]), col, 3.5, true)
	draw_line(c + Vector2(-s * 0.7, s * 0.75), c + Vector2(s * 0.7, s * 0.75), col, 3.5, true)
