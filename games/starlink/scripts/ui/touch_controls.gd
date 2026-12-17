class_name TouchControls
extends Control
## Multi-touch controls: floating joystick (left half), FIRE (hold) and ULT (hold to charge, release to fire)
## on the right. Keyboard works too for desktop testing (WASD/arrows, Space = fire, K/Shift = ultimate).

var stick_id := -1
var stick_origin := Vector2.ZERO
var stick_pos := Vector2.ZERO
var fire_id := -1
var ult_id := -1
var move := Vector2.ZERO          # screen space, -1..1
var fire := false
var ult := false
var lefty := false
var autofire := false
var strip_h := 230.0
# display values from the HUD owner
var energy_f := 0.0
var charge := 0.0
var ult_ready := false
var cd_f := 0.0
var glow := UIK.CYAN
var t := 0.0

const STICK_R := 92.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	lefty = Game.settings.get("lefty", false)
	autofire = Game.settings.get("autofire", false)

func fire_center() -> Vector2:
	var x := size.x - 112.0 if not lefty else 112.0
	return Vector2(x, size.y - 112.0)

func ult_center() -> Vector2:
	var x := size.x - 286.0 if not lefty else 286.0
	return Vector2(x, size.y - 92.0)

func _on_stick_side(p: Vector2) -> bool:
	return p.x > size.x * 0.5 if lefty else p.x < size.x * 0.5

func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			if e.position.distance_to(ult_center()) < 84.0:
				ult_id = e.index
			elif e.position.distance_to(fire_center()) < 100.0:
				fire_id = e.index
			elif _on_stick_side(e.position) and stick_id == -1:
				stick_id = e.index
				stick_origin = e.position
				stick_pos = e.position
		else:
			if e.index == stick_id: stick_id = -1
			if e.index == fire_id: fire_id = -1
			if e.index == ult_id: ult_id = -1
		accept_event()
	elif e is InputEventScreenDrag:
		if e.index == stick_id:
			stick_pos = e.position
			var d := stick_pos - stick_origin
			if d.length() > STICK_R * 1.4:   # let the stick follow the thumb
				stick_origin = stick_pos - d.normalized() * STICK_R * 1.4
		accept_event()

func _process(dt: float) -> void:
	t += dt
	var m := Vector2.ZERO
	if stick_id != -1:
		m = (stick_pos - stick_origin) / STICK_R
		if m.length() > 1.0: m = m.normalized()
		if m.length() < 0.12: m = Vector2.ZERO
	var k := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_physical_key_pressed(KEY_A): k.x -= 1
	if Input.is_physical_key_pressed(KEY_D): k.x += 1
	if Input.is_physical_key_pressed(KEY_W): k.y -= 1
	if Input.is_physical_key_pressed(KEY_S): k.y += 1
	if k.length() > 0.1: m = k.limit_length(1.0)
	move = m
	ult = ult_id != -1 or Input.is_physical_key_pressed(KEY_K) or Input.is_physical_key_pressed(KEY_SHIFT)
	fire = fire_id != -1 or Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_J)
	if autofire and not ult: fire = true
	queue_redraw()

func release_all() -> void:
	stick_id = -1; fire_id = -1; ult_id = -1

func _draw() -> void:
	# stick
	if stick_id != -1:
		draw_circle(stick_origin, STICK_R, Color(1, 1, 1, 0.06))
		draw_arc(stick_origin, STICK_R, 0, TAU, 48, Color(glow, 0.5), 3.0, true)
		var knob := stick_origin + move * STICK_R
		draw_circle(knob, 44.0, Color(glow, 0.35))
		draw_circle(knob, 30.0, Color(1, 1, 1, 0.5))
	else:
		var hint := Vector2(150 if not lefty else size.x - 150, size.y - 120)
		draw_arc(hint, 64.0, 0, TAU, 40, Color(1, 1, 1, 0.12), 2.0, true)
		draw_circle(hint, 22.0, Color(1, 1, 1, 0.08))
	# fire
	var fc := fire_center()
	var fon := fire
	draw_circle(fc, 86.0, Color(glow, 0.28 if fon else 0.12))
	draw_arc(fc, 86.0, 0, TAU, 48, Color(glow, 0.9 if fon else 0.5), 4.0, true)
	_draw_text(fc, "AUTO" if autofire else "FIRE", 30)
	# ultimate: outer ring = energy, inner = charge
	var uc := ult_center()
	var ready := ult_ready
	var pulse := 0.5 + 0.5 * sin(t * 6.0)
	draw_circle(uc, 70.0, Color(UIK.GOLD if ready else Color(0.3, 0.35, 0.4), (0.18 + 0.12 * pulse) if ready else 0.1))
	draw_arc(uc, 70.0, 0, TAU, 48, Color(1, 1, 1, 0.15), 6.0, true)
	draw_arc(uc, 70.0, -PI / 2, -PI / 2 + TAU * energy_f, 48, UIK.GOLD if ready else Color(UIK.GOLD, 0.55), 6.0, true)
	if cd_f > 0.0:
		draw_arc(uc, 58.0, -PI / 2, -PI / 2 + TAU * cd_f, 40, Color(1, 0.3, 0.3, 0.7), 4.0, true)
	if charge > 0.0:
		draw_circle(uc, 58.0 * charge, Color(1, 1, 1, 0.25))
		draw_arc(uc, 58.0, -PI / 2, -PI / 2 + TAU * charge, 40, Color.WHITE if charge >= 1.0 and int(t * 12) % 2 == 0 else glow, 6.0, true)
	_draw_text(uc, "ULT", 30, Color.WHITE if ready else Color(1, 1, 1, 0.4))

func _draw_text(c: Vector2, s: String, sz: int, col := Color.WHITE) -> void:
	var f := UIK.title_font
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	draw_string(f, c + Vector2(-w / 2.0, sz * 0.36), s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)
