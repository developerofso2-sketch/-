class_name MobileControls
extends Node2D
## On-screen touch controls with full multi-touch:
##  left side  -> floating virtual joystick (move)
##  right side -> look drag area
##  buttons    -> FIRE (hold, and drag on it also looks), AIM (toggle), JUMP, CROUCH (toggle), RELOAD
## Buttons press InputMap actions, so the player code is input-agnostic.

signal look(delta: Vector2)

const JOY_RADIUS := 120.0
const JOY_DEADZONE := 0.12
const LOOK_TOUCH_SCALE := 1.0

var player: Player
var blockers: Array[Rect2] = []   ## screen rects owned by HUD buttons (ignored here)
var enabled := true

var _buttons: Array[Dictionary] = []
var _touch_owner: Dictionary = {}   # touch index -> "joy" | "look" | button id
var _joy_center := Vector2.ZERO
var _joy_rest := Vector2.ZERO
var _joy_vec := Vector2.ZERO
var _joy_active := false
var _font: Font
var _tex_cache: Dictionary = {}
var _size := Vector2(1920, 1080)

func _ready() -> void:
	_font = UITheme.head_font()
	_buttons = [
		{"id": "fire", "action": "fire", "label": "ACTION", "sub": "FIRE", "r": 104.0, "color": UITheme.PRIMARY, "look": true},
		{"id": "aim", "action": "aim", "label": "AIM", "r": 64.0, "color": UITheme.ACCENT, "toggle": "aiming"},
		{"id": "jump", "action": "jump", "label": "JUMP", "r": 72.0, "color": UITheme.HIGHLIGHT},
		{"id": "crouch", "action": "crouch", "label": "CROUCH", "r": 60.0, "color": UITheme.ACCENT, "toggle": "crouching"},
		{"id": "reload", "action": "reload", "label": "RELOAD", "r": 56.0, "color": UITheme.TEXT},
		{"id": "swap", "action": "switch_weapon", "label": "SWAP", "r": 54.0, "color": UITheme.HIGHLIGHT},
	]
	for b in _buttons:
		b["pressed"] = false
		b["touch"] = -1
	get_viewport().size_changed.connect(_layout)
	_layout()

func _layout() -> void:
	_size = get_viewport().get_visible_rect().size
	var safe := _safe_margins()
	var W := _size.x - safe.y
	var H := _size.y
	var L := safe.x
	var pos := {
		"fire": Vector2(W - 300, H - 370),
		"aim": Vector2(W - 120, H - 450),
		"jump": Vector2(W - 140, H - 175),
		"crouch": Vector2(W - 310, H - 115),
		"reload": Vector2(W - 470, H - 140),
		"swap": Vector2(W - 120, H - 615),
	}
	for b in _buttons:
		b["pos"] = pos[b.id]
	_joy_rest = Vector2(L + 250, H - 260)
	if not _joy_active:
		_joy_center = _joy_rest
	queue_redraw()

## Left/right insets (display cut-outs, rounded corners) in canvas units.
func _safe_margins() -> Vector2:
	var win := DisplayServer.window_get_size()
	if win.x <= 0:
		return Vector2.ZERO
	var safe := DisplayServer.get_display_safe_area()
	if safe.size.x <= 0:
		return Vector2.ZERO
	var k := _size.x / float(win.x)
	return Vector2(maxf(0.0, safe.position.x) * k, maxf(0.0, win.x - safe.end.x) * k)

func _input(event: InputEvent) -> void:
	if not enabled or not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var pos: Vector2 = event.position
		if event.pressed:
			_on_press(event.index, pos)
		else:
			_on_release(event.index)
	elif event is InputEventScreenDrag:
		var owner_id = _touch_owner.get(event.index)
		if owner_id == null:
			return
		if owner_id == "joy":
			_update_joy(event.position)
		elif owner_id == "look":
			_emit_look(event.relative)
		else:
			var b := _button(owner_id)
			if b.get("look", false):
				_emit_look(event.relative)

func _on_press(index: int, pos: Vector2) -> void:
	if _touch_owner.has(index):  # a lost release for this finger: free it first
		_on_release(index)
	for r in blockers:
		if r.has_point(pos):
			return
	for b in _buttons:
		if pos.distance_to(b.pos) <= b.r * 1.12 and b.touch == -1:
			b.touch = index
			b.pressed = true
			_touch_owner[index] = b.id
			Input.action_press(b.action)
			if b.id != "fire":
				AudioManager.play("ui_click", -10.0)
			queue_redraw()
			return
	if pos.x < _size.x * 0.42 and not _joy_active:
		_joy_active = true
		_joy_center = pos
		_touch_owner[index] = "joy"
		_update_joy(pos)
		return
	if pos.x >= _size.x * 0.3:
		_touch_owner[index] = "look"

func _on_release(index: int) -> void:
	var owner_id = _touch_owner.get(index)
	_touch_owner.erase(index)
	if owner_id == null:
		return
	if owner_id == "joy":
		_joy_active = false
		_joy_vec = Vector2.ZERO
		_joy_center = _joy_rest
		_apply_joy()
	elif owner_id != "look":
		var b := _button(owner_id)
		b.touch = -1
		b.pressed = false
		Input.action_release(b.action)
	queue_redraw()

func _update_joy(pos: Vector2) -> void:
	var v := (pos - _joy_center) / JOY_RADIUS
	if v.length() > 1.0:
		# drag the base along so the stick never "sticks" at the rim
		_joy_center = pos - v.normalized() * JOY_RADIUS
		v = v.normalized()
	_joy_vec = v
	_apply_joy()
	queue_redraw()

func _apply_joy() -> void:
	var v := _joy_vec
	var l := v.length()
	if l < JOY_DEADZONE:
		v = Vector2.ZERO
	else:
		v = v.normalized() * inverse_lerp(JOY_DEADZONE, 1.0, l)
	_set_axis("move_right", "move_left", v.x)
	_set_axis("move_back", "move_forward", v.y)

func _set_axis(pos_action: String, neg_action: String, value: float) -> void:
	if value > 0.0:
		Input.action_press(pos_action, value); Input.action_release(neg_action)
	elif value < 0.0:
		Input.action_press(neg_action, -value); Input.action_release(pos_action)
	else:
		Input.action_release(pos_action); Input.action_release(neg_action)

func _emit_look(rel: Vector2) -> void:
	look.emit(rel * LOOK_TOUCH_SCALE)
	if player:
		player.add_look(rel * LOOK_TOUCH_SCALE)

func release_all() -> void:
	for idx in _touch_owner.keys():
		_on_release(idx)
	_touch_owner.clear()

func joystick_vector() -> Vector2:
	return _joy_vec

func button_rect(id: String) -> Rect2:
	var b := _button(id)
	return Rect2(b.pos - Vector2.ONE * b.r, Vector2.ONE * b.r * 2)

func _button(id: String) -> Dictionary:
	for b in _buttons:
		if b.id == id:
			return b
	return {}

func _process(_d: float) -> void:
	queue_redraw()  # toggle states (aim/crouch) come from the player

func _tex(r: int, fill: Color, ring: Color) -> Texture2D:
	var key := "%d_%s_%s" % [r, fill.to_html(), ring.to_html()]
	if not _tex_cache.has(key):
		_tex_cache[key] = UITheme.circle_texture(r, fill, ring, 5.0)
	return _tex_cache[key]

func _draw() -> void:
	# joystick
	var base_a := 0.55 if _joy_active else 0.3
	var bt := _tex(int(JOY_RADIUS), Color(0.05, 0.06, 0.14, 0.35 * base_a * 2), Color(1, 1, 1, base_a))
	draw_texture(bt, _joy_center - Vector2.ONE * JOY_RADIUS)
	var knob := _joy_center + _joy_vec * JOY_RADIUS
	var kt := _tex(52, Color(1, 1, 1, 0.75 if _joy_active else 0.4), Color(UITheme.ACCENT, 0.9))
	draw_texture(kt, knob - Vector2.ONE * 52)
	# buttons
	for b in _buttons:
		var toggled := false
		if b.has("toggle") and player:
			toggled = bool(player.get(b.toggle))
		var active: bool = b.pressed or toggled
		var col: Color = b.color
		var fill := Color(col, 0.85) if active else Color(0.05, 0.06, 0.14, 0.45)
		var ring := Color(col, 1.0) if active else Color(col, 0.85)
		var r := int(b.r)
		var t := _tex(r, fill, ring)
		var scale := 0.92 if b.pressed else 1.0
		var rr: float = b.r * scale
		draw_texture_rect(t, Rect2(b.pos - Vector2.ONE * rr, Vector2.ONE * rr * 2), false)
		var fs := 34 if b.id == "fire" else 24
		var txt_col := UITheme.BG if active else UITheme.TEXT
		var tw := _font.get_string_size(b.label, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
		var y_off := -4.0 if b.has("sub") else 9.0
		draw_string(_font, b.pos + Vector2(-tw * 0.5, y_off), b.label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, txt_col)
		if b.has("sub"):
			var sw := _font.get_string_size(b.sub, HORIZONTAL_ALIGNMENT_CENTER, -1, 20).x
			draw_string(_font, b.pos + Vector2(-sw * 0.5, 26), b.sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(txt_col, 0.75))
		if b.id == "swap" and player and player.weapon:
			var nm: String = player.weapon.display_name
			var nw := _font.get_string_size(nm, HORIZONTAL_ALIGNMENT_CENTER, -1, 20).x
			draw_string(_font, b.pos + Vector2(-nw * 0.5 - b.r - 14 - nw * 0.5, 8), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(UITheme.HIGHLIGHT, 0.9))
		if b.id == "reload" and player and player.reloading:
			draw_arc(b.pos, b.r + 8, -PI / 2, -PI / 2 + TAU * 0.999, 48, Color(UITheme.HIGHLIGHT, 0.9), 5.0, true)
