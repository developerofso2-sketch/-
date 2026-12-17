extends Node
## In-game unit tests for parts that need the autoloads (tilt steering, tap/hold input).
## Run: godot --headless -- --ui-tests   (exit code 0 = pass)
var passed := 0
var failed := 0
var current := ""

func check(cond: bool, msg: String) -> void:
	if cond: passed += 1
	else:
		failed += 1
		print("  FAIL [%s] %s" % [current, msg])

func run(_main: Node) -> void:
	var keep: Dictionary = Game.settings.duplicate(true)
	for t in ["test_tilt_controls", "test_tap_and_hold", "test_sensor_detection", "test_sensor_filter"]:
		current = t
		var before := failed
		call(t)
		print(("ok   " if failed == before else "FAIL ") + t)
	Game.settings = keep
	print("UI TESTS: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)

func test_tilt_controls() -> void:
	var g = get_tree().root.get_node_or_null("Game")
	check(g != null, "Game autoload available in tests")
	if g == null: return
	g.settings = SaveData.defaults()
	# phone held at ~35° toward the player; this phone reports "right" on -x and "top away" on +y
	var neutral := Vector3(0, -0.57, -0.82).normalized()
	Tilt.save_neutral(neutral)
	var right := (neutral + Vector3(-0.3, 0, 0)).normalized()
	var away := (neutral + Vector3(0, 0.3, 0)).normalized()
	check(Tilt.save_axes(right, away), "axes measured from the two calibration tilts")
	check(Tilt.move(right).x > 0.3, "tilting right moves right (%s)" % Tilt.move(right))
	check(Tilt.move(away).y < -0.3, "tilting the top away moves up the screen (%s)" % Tilt.move(away))
	check(Tilt.move(neutral).length() < 0.01, "neutral pose = no movement")
	var tiny := (neutral + Vector3(-0.02, 0.01, 0)).normalized()
	check(Tilt.move(tiny).length() < 0.01, "dead zone ignores a tiny wobble")
	check(Tilt.move((neutral + Vector3(-2, 0, 0)).normalized()).length() <= 1.0001, "movement is clamped to 1")
	g.settings.invert_x = true
	check(Tilt.move(right).x < -0.3, "invert left/right")
	g.settings.invert_x = false
	g.settings.tilt_sens = 2.0
	var half := (neutral + Vector3(-0.12, 0, 0)).normalized()
	var hi := Tilt.move(half).x
	g.settings.tilt_sens = 0.5
	check(hi > Tilt.move(half).x, "higher sensitivity = more movement for the same tilt")
	check(not Tilt.save_axes(neutral, neutral), "a calibration without tilting is rejected")
	check(Tilt.move(Vector3.ZERO) == Vector2.ZERO, "no sensor = no movement, no crash")

func test_tap_and_hold() -> void:
	var g = get_tree().root.get_node_or_null("Game")
	if g == null: return
	g.settings = SaveData.defaults()
	var tc := TouchControls.new()
	tc.size = Vector2(720, 1280)
	tc.mode = "tilt"
	tc.ult_ready = true
	var down := InputEventScreenTouch.new(); down.index = 0; down.pressed = true; down.position = Vector2(300, 600)
	var up := InputEventScreenTouch.new(); up.index = 0; up.pressed = false; up.position = Vector2(300, 600)
	tc._tilt_input(down)
	tc._process(0.05)
	check(tc.fire and not tc.ult, "touch-down shoots at once")
	tc._tilt_input(up)
	for i in 10: tc._process(0.05)
	check(not tc.fire and not tc.ult, "a short tap does not trigger the ultimate")
	tc._tilt_input(down)
	for i in 8: tc._process(0.05)     # 0.4 s > HOLD_TIME
	check(tc.ult and not tc.fire, "a long press charges the ultimate and stops normal fire")
	tc._tilt_input(up)
	tc._process(0.02)
	check(not tc.ult, "releasing the long press releases the ultimate")
	tc.ult_ready = false
	tc._tilt_input(down)
	for i in 8: tc._process(0.05)
	check(not tc.ult and tc.denied > 0.0, "holding while the ultimate recharges does nothing but shows feedback")
	tc.free()

func test_sensor_detection() -> void:
	Tilt.reset_monitor()
	Tilt.assume_mobile = true
	Tilt.update(0.5)
	check(Tilt.status() == "checking", "no readings yet -> still checking, not 'absent' (%s)" % Tilt.status())
	check(Tilt.gravity_dir() == Vector3.ZERO, "no fake direction before data arrives")
	for i in 150: Tilt.update(1.0 / 60.0)   # 2.5 s more of zeros
	check(Tilt.status() == "absent", "after the detection window with no data -> absent")
	Tilt.inject(Vector3(0, -6, -7))
	check(Tilt.status() == "ok", "a real reading makes the sensor available")
	check(Tilt.gravity_dir() != Vector3.ZERO, "direction available once data arrives")
	Tilt.reset_monitor()
	Tilt.assume_mobile = false
	check(Tilt.status() == "desktop", "desktop without sensors is not reported as a broken phone")

func test_sensor_filter() -> void:
	Tilt.reset_monitor()
	var base := Vector3(0, -0.57, -0.82).normalized()
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	for i in 120: Tilt.inject(base)
	var max_in := 0.0
	var max_out := 0.0
	for i in 240:   # hand tremor: ±0.03 noise every frame
		var noisy := (base + Vector3(rng.randf_range(-0.03, 0.03), rng.randf_range(-0.03, 0.03), 0)).normalized()
		Tilt.inject(noisy)
		max_in = maxf(max_in, noisy.distance_to(base))
		max_out = maxf(max_out, Tilt.gravity_dir().distance_to(base))
	check(max_out < max_in * 0.5, "filter halves hand tremor (in %.3f -> out %.3f)" % [max_in, max_out])
	var target := (base + Vector3(-0.35, 0, 0)).normalized()
	var frames := 0
	while Tilt.gravity_dir().distance_to(target) > 0.1 * base.distance_to(target) and frames < 120:
		Tilt.inject(target, 1.5)
		frames += 1
	check(frames <= 18, "a quick tilt is followed within 0.3 s (%d frames)" % frames)
	for i in 40: Tilt.inject(target)    # the player holds the pose, as in the wizard
	var avg := Tilt.average(0.4)
	check(avg.distance_to(Tilt.gravity_dir()) < 0.1, "calibration average follows the held pose")
	Tilt.reset_monitor()
