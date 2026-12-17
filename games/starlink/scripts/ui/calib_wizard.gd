class_name CalibWizard
extends Control
## Three-step tilt calibration: neutral pose -> tilt right -> tilt top away. Measures which sensor axis is
## which and its sign, so steering feels right on every phone. Ends with a live test (a dot follows the tilt).

signal finished(ok: bool)

var step := 0
var info: Label
var btn: Button
var test_dot := Vector2.ZERO
var samples: Array = []
var right_g := Vector3.ZERO
var t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var v := UIK.vbox(22)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 40; v.offset_right = -40; v.offset_top = 120; v.offset_bottom = -80
	add_child(v)
	v.add_child(UIK.title("CALIBRATION", 56))
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 420)
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sp)
	info = UIK.label("Hold the phone the way you will play, then tap the button.", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(info)
	btn = UIK.button("SET NEUTRAL", _next, 104, UIK.PINK)
	v.add_child(btn)
	v.add_child(UIK.button("BACK", func(): finished.emit(false), 80))
	if not Tilt.has_sensor() and OS.has_feature("mobile"):
		info.text = Loc.t("This phone has no tilt sensor. Use TOUCH controls.")
		btn.disabled = true

func _avg() -> Vector3:
	var g := Tilt.gravity_dir()
	return g

func _next() -> void:
	var g := _avg()
	if g == Vector3.ZERO and OS.has_feature("mobile"):
		info.text = Loc.t("This phone has no tilt sensor. Use TOUCH controls.")
		return
	if g == Vector3.ZERO: g = Vector3(0, 0, -1)   # desktop test: pretend
	match step:
		0:
			Tilt.save_neutral(g)
			step = 1
			info.text = Loc.t("Now tilt the phone to the RIGHT and hold.")
			btn.text = "OK"
		1:
			right_g = g
			step = 2
			info.text = Loc.t("Now tilt the TOP of the phone AWAY from you and hold.")
		2:
			var ok := Tilt.save_axes(right_g, g) or not OS.has_feature("mobile")
			if not ok:
				step = 0
				info.text = Loc.t("Tilt was too small — tilt further and try again.")
				btn.text = Loc.t("SET NEUTRAL")
				Sfx.ui("error")
				return
			if not Game.settings.has("tilt_map") or Game.settings.tilt_map.is_empty():
				Game.settings.tilt_map = [0, 1.0, 1, 1.0]
			Game.settings.tilt_calibrated = true
			Game.save()
			step = 3
			info.text = Loc.t("Done! Try it: the ship follows your tilt.")
			btn.text = Loc.t("DONE")
			Sfx.ui("ready")
		3:
			finished.emit(true)

func _process(dt: float) -> void:
	t += dt
	if step == 3:
		var mv := Tilt.move(Tilt.gravity_dir())
		test_dot = test_dot.lerp(mv, clampf(dt * 12.0, 0, 1))
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.03, 0.16, 0.94))
	var c := Vector2(size.x / 2.0, 400)
	var pal := Art.palette(int(Game.settings.ship), Game.hue_for(int(Game.settings.ship)))
	# phone illustration
	var tilt := 0.0
	var lean := 0.0
	if step == 1: tilt = sin(t * 2.0) * 0.12 + 0.25
	if step == 2: lean = sin(t * 2.0) * 0.08 + 0.18
	var w := 170.0
	var h := 300.0 * (1.0 - lean)
	var pts := PackedVector2Array([Vector2(-w / 2 * (1.0 - lean * 0.5), -h / 2), Vector2(w / 2 * (1.0 - lean * 0.5), -h / 2), Vector2(w / 2, h / 2), Vector2(-w / 2, h / 2)])
	var xf := Transform2D(tilt, c)
	var body := PackedVector2Array()
	for p in pts: body.append(xf * p)
	draw_colored_polygon(body, Color("#3a1f80"))
	var cl := body.duplicate(); cl.append(body[0])
	draw_polyline(cl, UIK.PINK, 5.0)
	if step == 3:
		draw_arc(c, 120.0, 0, TAU, 48, Color(1, 1, 1, 0.2), 2.0)
		Art.draw_ship(self, int(Game.settings.ship), Game.hue_for(int(Game.settings.ship)), c + test_dot * 110.0, -PI / 2, 1.6, t)
	else:
		Art.draw_ship(self, int(Game.settings.ship), Game.hue_for(int(Game.settings.ship)), c, -PI / 2 + tilt, 1.4, t)
		if step == 1:
			draw_string(UIK.heavy_font, c + Vector2(130, 10), "→", HORIZONTAL_ALIGNMENT_LEFT, -1, 70, pal.glow)
		elif step == 2:
			draw_string(UIK.heavy_font, c + Vector2(-20, -190), "↑", HORIZONTAL_ALIGNMENT_LEFT, -1, 70, pal.glow)
	var dots := 4
	for i in dots:
		draw_circle(Vector2(size.x / 2.0 - 45 + i * 30, 600), 8.0, UIK.PINK if i <= step else Color(1, 1, 1, 0.2))
