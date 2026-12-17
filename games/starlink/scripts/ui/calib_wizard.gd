class_name CalibWizard
extends Control
## Three-step tilt calibration: neutral pose -> tilt right -> tilt top away.
## Waits for real sensor data (button disabled while "checking"), shows a live level bubble and which sensors
## answered, averages readings (no single noisy sample), and offers touch controls only when the phone
## really delivers no tilt data.

signal finished(ok: bool)

var step := 0
var info: Label
var sensors_l: Label
var btn: Button
var test_dot := Vector2.ZERO
var bubble := Vector2.ZERO
var right_g := Vector3.ZERO
var t := 0.0
var last_status := ""

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var v := UIK.vbox(18)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 40; v.offset_right = -40; v.offset_top = 110; v.offset_bottom = -60
	add_child(v)
	v.add_child(UIK.title("CALIBRATION", 56))
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 430)
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sp)
	sensors_l = UIK.label("", 20, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(sensors_l)
	info = UIK.label("Checking sensors…", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(info)
	btn = UIK.button("SET NEUTRAL", _next, 104, UIK.PINK)
	btn.disabled = true
	v.add_child(btn)
	v.add_child(UIK.button("BACK", func(): finished.emit(false), 80))

func _process(dt: float) -> void:
	t += dt
	var st := Tilt.status()
	sensors_l.text = Tilt.describe() if st != "desktop" else ""
	if st != last_status:
		last_status = st
		match st:
			"checking":
				btn.disabled = true
				info.text = Loc.t("Checking sensors…")
			"ok", "desktop":
				btn.disabled = false
				if step == 0: info.text = Loc.t("Sensors work. Hold the phone the way you will play, then tap the button.")
			"absent":
				info.text = Loc.t("This phone has no tilt sensor. Use TOUCH controls.")
				btn.disabled = false
				btn.text = Loc.t("USE TOUCH CONTROLS")
				step = -1
	var g := Tilt.gravity_dir()
	if g != Vector3.ZERO:
		# live level bubble relative to the start pose (or the saved neutral after step 0)
		var raw := Vector2(g.x - Tilt.neutral().x, g.y - Tilt.neutral().y) if step > 0 else Vector2(g.x, g.y)
		bubble = bubble.lerp(raw.limit_length(1.0), clampf(dt * 15.0, 0, 1))
	if step == 3:
		test_dot = test_dot.lerp(Tilt.move(g), clampf(dt * 12.0, 0, 1))
	queue_redraw()

func _sample() -> Vector3:
	var g := Tilt.average(0.4)
	if g == Vector3.ZERO and Tilt.status() == "desktop":
		g = Vector3(0, 0, -1)                       # desktop has no sensors: walk through the steps
	return g

func _next() -> void:
	if step == -1:
		Game.settings.control = "touch"
		Game.save()
		finished.emit(false)
		return
	var g := _sample()
	if g == Vector3.ZERO: return
	var desktop := Tilt.status() == "desktop"
	match step:
		0:
			Tilt.save_neutral(g)
			step = 1
			info.text = Loc.t("Now tilt the phone to the RIGHT and hold.")
			btn.text = "OK"
		1:
			if not desktop and g.distance_to(Tilt.neutral()) < 0.12:
				info.text = Loc.t("Tilt further — the phone barely moved.") + "\n" + Loc.t("Now tilt the phone to the RIGHT and hold.")
				Sfx.ui("error")
				return
			right_g = g
			step = 2
			info.text = Loc.t("Now tilt the TOP of the phone AWAY from you and hold.")
		2:
			if not desktop and g.distance_to(Tilt.neutral()) < 0.12:
				info.text = Loc.t("Tilt further — the phone barely moved.") + "\n" + Loc.t("Now tilt the TOP of the phone AWAY from you and hold.")
				Sfx.ui("error")
				return
			var ok := Tilt.save_axes(right_g, g)
			if not ok and not desktop:
				step = 0
				info.text = Loc.t("Tilt was too small — tilt further and try again.")
				btn.text = Loc.t("SET NEUTRAL")
				Sfx.ui("error")
				return
			if Game.settings.tilt_map.size() != 4:
				Game.settings.tilt_map = [0, 1.0, 1, 1.0]
			Game.settings.tilt_calibrated = true
			Game.settings.control = "tilt"
			Game.save()
			Diag.event("tilt", "calibrated: neutral=%s map=%s" % [Game.settings.tilt_n, Game.settings.tilt_map])
			step = 3
			info.text = Loc.t("Done! Try it: the ship follows your tilt.")
			btn.text = Loc.t("DONE")
			Sfx.ui("ready")
		3:
			finished.emit(true)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.03, 0.16, 0.95))
	var c := Vector2(size.x / 2.0, 400)
	var idx := int(Game.settings.ship)
	var pal := Art.palette(idx, Game.hue_for(idx))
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
		Art.draw_ship(self, idx, Game.hue_for(idx), c + test_dot * 110.0, -PI / 2, 1.6, t)
	else:
		Art.draw_ship(self, idx, Game.hue_for(idx), c, -PI / 2 + tilt, 1.4, t)
		if step == 1:
			draw_string(UIK.heavy_font, c + Vector2(130, 10), "→", HORIZONTAL_ALIGNMENT_LEFT, -1, 70, pal.glow)
		elif step == 2:
			draw_string(UIK.heavy_font, c + Vector2(-20, -190), "↑", HORIZONTAL_ALIGNMENT_LEFT, -1, 70, pal.glow)
	# live level bubble: proves the sensors answer in real time
	var lc := Vector2(size.x - 110, 230)
	draw_circle(lc, 58.0, Color(0, 0, 0, 0.35))
	draw_arc(lc, 58.0, 0, TAU, 40, Color(1, 1, 1, 0.35), 2.0)
	draw_line(lc - Vector2(58, 0), lc + Vector2(58, 0), Color(1, 1, 1, 0.15), 1.0)
	draw_line(lc - Vector2(0, 58), lc + Vector2(0, 58), Color(1, 1, 1, 0.15), 1.0)
	var live := Tilt.status() == "ok"
	draw_circle(lc + bubble * 50.0, 12.0, UIK.GREEN if live else Color(1, 1, 1, 0.2))
	for i in 4:
		draw_circle(Vector2(size.x / 2.0 - 45 + i * 30, 600), 8.0, UIK.PINK if i <= step else Color(1, 1, 1, 0.2))
