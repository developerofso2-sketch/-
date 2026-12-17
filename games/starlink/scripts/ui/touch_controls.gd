class_name TouchControls
extends Control
## Player input for a match.
##  TILT mode (default): steer by tilting the phone; TAP anywhere = shoot; HOLD anywhere = charge the
##  ultimate, release to fire it. No on-screen sticks or buttons.
##  TOUCH mode (alternative, for phones without sensors or playing flat on a table): floating joystick on the
##  left, FIRE and ULT buttons on the right.
## Keyboard for desktop testing: WASD/arrows, Space = fire, K/Shift = ultimate.

const HOLD_TIME := 0.28        # a press longer than this is a long press (ultimate), shorter is a tap (shot)
const TAP_PULSE := 0.22        # how long one tap keeps the trigger down (enough for 1-2 shots)
const STICK_R := 92.0

var mode := "tilt"
var strip_h := 120.0
var move := Vector2.ZERO          # screen space, -1..1
var fire := false
var ult := false
var lefty := false
# tilt mode state
var press_id := -1
var press_t := 0.0
var press_pos := Vector2.ZERO
var long_press := false
var pulse := 0.0
var ripples: Array = []           # [pos, age]
var denied := 0.0                 # flash when the ultimate is not ready
var tilt_ok := true
var smooth := Vector2.ZERO
# touch mode state
var stick_id := -1
var stick_origin := Vector2.ZERO
var stick_pos := Vector2.ZERO
var fire_id := -1
var ult_id := -1
var autofire := false
# display values set by the match
var ult_ready := false
var charge := 0.0
var glow := UIK.CYAN
var t := 0.0

signal ult_denied()
signal switched_to_touch()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mode = Game.settings.get("control", "tilt")
	lefty = Game.settings.get("lefty", false)
	autofire = Game.settings.get("autofire", false)
	tilt_ok = Tilt.status() != "absent"

func fire_center() -> Vector2:
	return Vector2(size.x - 112.0 if not lefty else 112.0, size.y - 112.0)

func ult_center() -> Vector2:
	return Vector2(size.x - 286.0 if not lefty else 286.0, size.y - 92.0)

func _gui_input(e: InputEvent) -> void:
	if mode == "tilt":
		_tilt_input(e)
	else:
		_touch_input(e)

func _tilt_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed and press_id == -1:
			press_id = e.index
			press_t = 0.0
			press_pos = e.position
			long_press = false
			pulse = TAP_PULSE          # shoot on touch-down for instant response
			ripples.append([e.position, 0.0])
		elif not e.pressed and e.index == press_id:
			press_id = -1
			long_press = false
		elif e.pressed:
			pulse = TAP_PULSE          # second finger tap while holding = shot
			ripples.append([e.position, 0.0])
		accept_event()
	elif e is InputEventScreenDrag and e.index == press_id:
		press_pos = e.position
		accept_event()

func _touch_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			if e.position.distance_to(ult_center()) < 84.0:
				ult_id = e.index
			elif e.position.distance_to(fire_center()) < 100.0:
				fire_id = e.index
			elif (e.position.x > size.x * 0.5 if lefty else e.position.x < size.x * 0.5) and stick_id == -1:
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
			if d.length() > STICK_R * 1.4:
				stick_origin = stick_pos - d.normalized() * STICK_R * 1.4
		accept_event()

func _process(dt: float) -> void:
	t += dt
	var m := Vector2.ZERO
	var kfire := Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_J)
	var kult := Input.is_physical_key_pressed(KEY_K) or Input.is_physical_key_pressed(KEY_SHIFT)
	if mode == "tilt" and Tilt.status() == "absent":
		# the phone delivered no tilt data in the detection window: offer touch controls automatically
		mode = "touch"
		tilt_ok = false
		Game.settings.control = "touch"
		Game.save()
		switched_to_touch.emit()
	if mode == "tilt":
		var target := Tilt.move(Tilt.gravity_dir())   # already One-Euro filtered
		smooth = smooth.lerp(target, clampf(dt * 25.0, 0.0, 1.0))
		m = smooth
		pulse = maxf(0.0, pulse - dt)
		if press_id != -1:
			press_t += dt
			if press_t >= HOLD_TIME and not long_press:
				long_press = true
				if not ult_ready:
					denied = 0.6
					ult_denied.emit()
		fire = pulse > 0.0 and not long_press
		ult = long_press and press_id != -1 and (ult_ready or charge > 0.0)
		for r in ripples: r[1] += dt
		ripples = ripples.filter(func(r): return r[1] < 0.45)
	else:
		if stick_id != -1:
			m = (stick_pos - stick_origin) / STICK_R
			if m.length() > 1.0: m = m.normalized()
			if m.length() < 0.12: m = Vector2.ZERO
		ult = ult_id != -1
		fire = fire_id != -1 or (autofire and not ult)
	denied = maxf(0.0, denied - dt)
	var k := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT): k.x -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT): k.x += 1
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP): k.y -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN): k.y += 1
	if k.length() > 0.1: m = k.limit_length(1.0)
	move = m
	fire = fire or kfire
	ult = ult or kult
	queue_redraw()

func release_all() -> void:
	stick_id = -1; fire_id = -1; ult_id = -1
	press_id = -1; long_press = false; pulse = 0.0

func _draw() -> void:
	if mode == "tilt":
		for r in ripples:
			var f: float = r[1] / 0.45
			draw_arc(r[0], 20.0 + 50.0 * f, 0, TAU, 32, Color(glow, 0.7 * (1.0 - f)), 4.0)
		if press_id != -1:
			var hold_f := clampf(press_t / HOLD_TIME, 0.0, 1.0)
			if not long_press:
				draw_arc(press_pos, 46.0, -PI / 2, -PI / 2 + TAU * hold_f, 36, Color(1, 1, 1, 0.35), 4.0)
			elif charge > 0.0:
				var full := charge >= 0.999
				draw_circle(press_pos, 30.0 + 26.0 * charge, Color(glow, 0.12 + 0.1 * charge))
				draw_arc(press_pos, 64.0, -PI / 2, -PI / 2 + TAU * charge, 48, Color.WHITE if full and int(t * 12) % 2 == 0 else glow, 6.0)
			elif denied > 0.0:
				draw_arc(press_pos, 50.0, 0, TAU, 32, Color(1, 0.3, 0.35, denied), 4.0)
		if not tilt_ok:
			var f := UIK.title_font
			var s := "NO TILT SENSOR — switch to TOUCH controls in Settings"
			draw_string(f, Vector2(20, size.y - strip_h - 20), s, HORIZONTAL_ALIGNMENT_LEFT, size.x - 40, 22, UIK.PINK)
		return
	# touch mode: stick + buttons
	if stick_id != -1:
		draw_circle(stick_origin, STICK_R, Color(1, 1, 1, 0.06))
		draw_arc(stick_origin, STICK_R, 0, TAU, 48, Color(glow, 0.5), 3.0)
		var knob := stick_origin + move * STICK_R
		draw_circle(knob, 44.0, Color(glow, 0.35))
		draw_circle(knob, 30.0, Color(1, 1, 1, 0.5))
	else:
		var hint := Vector2(150 if not lefty else size.x - 150, size.y - 120)
		draw_arc(hint, 64.0, 0, TAU, 40, Color(1, 1, 1, 0.12), 2.0)
	var fc := fire_center()
	draw_circle(fc, 86.0, Color(glow, 0.28 if fire else 0.12))
	draw_arc(fc, 86.0, 0, TAU, 48, Color(glow, 0.9 if fire else 0.5), 4.0)
	_text(fc, "AUTO" if autofire else Loc.t("FIRE"), 30)
	var uc := ult_center()
	draw_circle(uc, 70.0, Color(UIK.GOLD if ult_ready else Color(0.3, 0.35, 0.4), 0.22 if ult_ready else 0.1))
	draw_arc(uc, 70.0, 0, TAU, 48, Color(1, 1, 1, 0.25), 4.0)
	if charge > 0.0:
		draw_arc(uc, 58.0, -PI / 2, -PI / 2 + TAU * charge, 40, glow, 6.0)
	_text(uc, "ULT", 30, Color.WHITE if ult_ready else Color(1, 1, 1, 0.4))

func _text(c: Vector2, s: String, sz: int, col := Color.WHITE) -> void:
	var f := UIK.title_font
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	draw_string(f, c + Vector2(-w / 2.0, sz * 0.36), s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)
