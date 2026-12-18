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

var main: Node

func run(_main: Node) -> void:
	main = _main
	var keep: Dictionary = Game.settings.duplicate(true)
	for t in ["test_tilt_controls", "test_tap_and_hold", "test_sensor_detection", "test_sensor_filter"]:
		current = t
		var b0 := failed
		call(t)
		print(("ok   " if failed == b0 else "FAIL ") + t)
	for t in ["test_touch_scroll", "test_text_fit", "test_ship_catalog", "test_languages"]:
		current = t
		var b1 := failed
		await call(t)
		print(("ok   " if failed == b1 else "FAIL ") + t)
	for t in []:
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
	g.settings.tilt_sens = 1.0
	# the same tilt angle toward and away from the player gives the same speed (backward flight was slower)
	var raxis: Vector3 = Tilt._axes(neutral)[0]
	for deg in [8.0, 15.0, 22.0]:
		var fwd_g := neutral.rotated(raxis, deg_to_rad(deg))
		var back_g := neutral.rotated(raxis, -deg_to_rad(deg))
		var f := Tilt.move(fwd_g).y
		var b := Tilt.move(back_g).y
		check(signf(f) != signf(b) and absf(absf(f) - absf(b)) < 0.02, "tilt %d°: forward %.3f vs backward %.3f are equal" % [deg, f, b])
	# diagonal: never faster than straight, both axes respond
	var daxis: Vector3 = Tilt._axes(neutral)[1]
	var diag := neutral.rotated(raxis, deg_to_rad(20.0)).rotated(daxis, deg_to_rad(20.0))
	var dm := Tilt.move(diag)
	check(dm.length() <= 1.0001 and absf(dm.x) > 0.3 and absf(dm.y) > 0.3, "diagonal tilt moves on both axes, clamped (%s)" % dm)
	# old saves without tilt_dirs still work (per-axis map)
	var keep_dirs: Array = g.settings.tilt_dirs
	g.settings.tilt_dirs = []
	check(Tilt.move(right).x > 0.3 and Tilt.move(away).y < -0.3, "old calibration (axis map only) still steers")
	g.settings.tilt_dirs = keep_dirs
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

## swipe a finger up across a screen and check that its ScrollContainer actually scrolls (and nothing got tapped)
func _swipe(from: Vector2, to: Vector2) -> void:
	var vp := get_viewport()
	var down := InputEventScreenTouch.new(); down.index = 0; down.pressed = true; down.position = from
	vp.push_input(down)
	await get_tree().process_frame
	var steps := 12
	for i in steps:
		var d := InputEventScreenDrag.new(); d.index = 0
		d.position = from.lerp(to, float(i + 1) / steps)
		d.relative = (to - from) / steps
		d.velocity = (to - from) * 4.0
		vp.push_input(d)
		await get_tree().process_frame
	var up := InputEventScreenTouch.new(); up.index = 0; up.pressed = false; up.position = to
	vp.push_input(up)
	for i in 3: await get_tree().process_frame

func test_touch_scroll() -> void:
	var keep_ship: int = Game.settings.ship
	for scr in ["shipselect", "rank", "settings", "achievements"]:
		main.go(scr)
		for i in 4: await get_tree().process_frame
		var scs: Array = main.current.find_children("*", "ScrollContainer", true, false)
		var sc: ScrollContainer = null
		for c in scs:
			if c.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED and (sc == null or c.size.y > sc.size.y): sc = c
		check(sc != null, scr + ": has a vertical scroll area")
		if sc == null: continue
		sc.scroll_vertical = 0
		await get_tree().process_frame
		var r := sc.get_global_rect()
		var x := r.position.x + r.size.x * 0.3
		await _swipe(Vector2(x, r.end.y - 40), Vector2(x, r.position.y + 60))
		for i in 30: await get_tree().process_frame
		check(sc.scroll_vertical > 100, "%s: a finger swipe scrolls the list (scroll=%d)" % [scr, sc.scroll_vertical])
		if scr == "shipselect":
			check(int(main.current.sel) == keep_ship, "shipselect: swiping does not select a ship")
			# a plain tap on a visible card still selects it (touch + emulated mouse, like a phone)
			var target_card: Control = null
			for c in main.current.cards:
				if c.idx != keep_ship and sc.get_global_rect().encloses(c.get_global_rect()):
					target_card = c; break
			if target_card:
				var pos := target_card.get_global_rect().get_center()
				var vp := get_viewport()
				var td := InputEventScreenTouch.new(); td.index = 0; td.pressed = true; td.position = pos
				var md := InputEventMouseButton.new(); md.button_index = MOUSE_BUTTON_LEFT; md.pressed = true; md.position = pos; md.global_position = pos
				vp.push_input(td); vp.push_input(md)
				await get_tree().process_frame
				var tu := InputEventScreenTouch.new(); tu.index = 0; tu.pressed = false; tu.position = pos
				var mu := InputEventMouseButton.new(); mu.button_index = MOUSE_BUTTON_LEFT; mu.pressed = false; mu.position = pos; mu.global_position = pos
				vp.push_input(tu); vp.push_input(mu)
				for i in 3: await get_tree().process_frame
				check(int(main.current.sel) == target_card.idx, "shipselect: a tap on a card selects that ship (%d vs %d)" % [main.current.sel, target_card.idx])
	main.go("menu")


## Every visible text on every menu screen stays inside the screen, in English and Russian,
## and a one-line label is never wider than its box. Long pilot names and toasts wrap.
func test_text_fit() -> void:
	var keep_lang: String = Game.settings.get("lang", "")
	var vp := get_viewport().get_visible_rect().size
	for lang in ["en", "ru", "kk", "zh"]:
		Game.settings.lang = lang
		Game.settings.name = "Aleksandr Konstantinopolsky the Third"
		for scr in ["menu", "play", "solo", "shipselect", "rank", "settings", "customize", "online", "lan", "achievements", "credits"]:
			main.go(scr)
			for i in 6: await get_tree().process_frame
			var bad := 0
			for c in main.current.find_children("*", "Control", true, false):
				if not (c is Label or c is Button) or not c.is_visible_in_tree(): continue
				if _in_hscroll(c): continue
				var r: Rect2 = c.get_global_rect()
				if r.size.x <= 1.0: continue
				var clip := _clip_rect(c)
				if clip.size.x > 0.0 and not clip.intersects(r): continue      # scrolled out of view
				if r.position.x < -2.0 or r.end.x > vp.x + 2.0:
					bad += 1
					print("    %s/%s: %s '%s' x=%d..%d" % [lang, scr, c.get_class(), str(c.get("text")).left(30), r.position.x, r.end.x])
				elif c is Label and c.autowrap_mode == TextServer.AUTOWRAP_OFF and c.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING and c.text != "":
					var f: Font = c.get_theme_font("font")
					var w: float = f.get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x
					if w > r.size.x + 4.0:
						bad += 1
						print("    %s/%s: label '%s' text %d > box %d" % [lang, scr, c.text.left(30), w, r.size.x])
			check(bad == 0, "%s/%s: %d texts outside the screen or their box" % [lang, scr, bad])
		# a long toast wraps inside the screen
		main.toast("Aleksandr Konstantinopolsky the Third joined the room and is choosing a ship right now")
		for i in 4: await get_tree().process_frame
		for p in main.toast_box.get_children():
			var r: Rect2 = p.get_global_rect()
			check(r.position.x >= -2.0 and r.end.x <= vp.x + 2.0, "%s: long toast stays on screen (%d..%d)" % [lang, r.position.x, r.end.x])
	Game.settings.lang = keep_lang
	main.go("menu")

func _in_hscroll(c: Node) -> bool:
	var p := c.get_parent()
	while p != null:
		if p is ScrollContainer and p.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED: return true
		p = p.get_parent()
	return false

func _clip_rect(c: Node) -> Rect2:
	var p := c.get_parent()
	while p != null:
		if p is ScrollContainer: return p.get_global_rect()
		p = p.get_parent()
	return Rect2()


## SELECT SHIP: 151 ships, search by name / ultimate, class filter, nothing found message
func test_ship_catalog() -> void:
	main.go("shipselect")
	for i in 4: await get_tree().process_frame
	var scr = main.current
	check(scr.cards.size() == ShipDB.count() and ShipDB.count() >= 150, "catalog shows all %d ships" % ShipDB.count())
	scr.search.text = "reflector"
	scr.search.text_changed.emit("reflector")
	var vis: Array = scr.cards.filter(func(c): return c.visible)
	check(vis.size() == 1 and ShipDB.get_ship(vis[0].idx).name == "REFLECTOR", "search finds REFLECTOR (%d shown)" % vis.size())
	scr.search.text_changed.emit("payback")
	vis = scr.cards.filter(func(c): return c.visible)
	check(vis.size() == 1, "search by ultimate name works")
	scr.search.text_changed.emit("")
	scr._filter(2)
	vis = scr.cards.filter(func(c): return c.visible)
	check(vis.size() > 20 and vis.all(func(c): return int(ShipDB.get_ship(c.idx).cls) == 2), "class filter shows only HEAVY ships (%d)" % vis.size())
	scr.search.text_changed.emit("zzzz")
	for i in 2: await get_tree().process_frame
	check(scr.empty_l.visible, "no results message")
	scr.search.text_changed.emit("")
	scr._filter(-1)
	scr._pick(ShipDB.index_of("reflector"))
	scr._open_details()
	for i in 3: await get_tree().process_frame
	check(is_instance_valid(scr.sheet), "details sheet opens for a new ship")
	scr._close_details()
	main.go("menu")


## all four languages: every text shown on every screen has a translation, Chinese screens contain no stray
## English words, the language switch applies at once (no restart), and every ship text is translated.
func test_languages() -> void:
	var keep_lang: String = Game.settings.get("lang", "")
	Game.settings.name = "Pilot"
	for lang in ["ru", "kk", "zh"]:
		Game.settings.lang = lang
		Loc.track_misses = true
		Loc.misses.clear()
		var latin := []
		for scr in ["menu", "play", "solo", "shipselect", "rank", "settings", "customize", "online", "lan", "achievements", "credits"]:
			main.go(scr)
			for i in 5: await get_tree().process_frame
			if lang == "zh":
				for c in main.current.find_children("*", "Control", true, false):
					if not (c is Label or c is Button) or not c.is_visible_in_tree(): continue
					var tx: String = str(c.get("text"))
					var words := RegEx.create_from_string("[A-Za-z]{3,}").search_all(tx)
					for w in words:
						var ww: String = w.get_string()
						if not ww in ["STARLINK", "Pilot", "LAN", "ENGLISH", "Wi", "Fi", "Oswald", "Rubik", "Godot", "Engine", "MIT", "SIL", "Open", "Font", "Licence", "Noto", "Sans", "CJK", "claude", "Onest", "YTPO", "PACCBET"]:
							latin.append("%s:%s" % [scr, ww])
		# a "miss" that has no English word in it is a text built from parts that are already translated
		var real_misses: Array = Loc.misses.keys().filter(func(k): return _is_real_miss(k))
		check(real_misses.is_empty(), "%s: every visible text is translated (missing: %s)" % [lang, str(real_misses.slice(0, 6))])
		if lang == "zh": check(latin.is_empty(), "zh: no English words on screen (%s)" % str(latin.slice(0, 8)))
		# every ship / ultimate / trait text
		var miss_ship := 0
		for i in ShipDB.count():
			var d := ShipDB.get_ship(i)
			for en in [d.name, d.desc, ShipText.ULTS[d.ult.id][0], ShipText.ULTS[d.ult.id][1], ShipText.TRAITS[d.trait][0], ShipText.TRAITS[d.trait][1]]:
				if not Loc.table(lang).has(en): miss_ship += 1
		check(miss_ship == 0, "%s: all 151 ships, ultimates and traits translated (%d missing)" % [lang, miss_ship])
	Loc.track_misses = false
	# live switch: the settings screen rebuilds in the new language at once
	Game.settings.lang = "en"
	main.go("settings")
	for i in 3: await get_tree().process_frame
	var title_en := _first_title(main.current)
	Game.settings.lang = "ru"
	main.go("settings", {}, false)
	for i in 3: await get_tree().process_frame
	check(_first_title(main.current) != title_en and _first_title(main.current) == Loc.t("SETTINGS"), "language applies immediately (%s -> %s)" % [title_en, _first_title(main.current)])
	# Chinese glyphs actually render (fallback font present)
	check(UIK.heavy_font.fallbacks.size() > 0 and UIK.heavy_font.fallbacks[0].has_char("战".unicode_at(0)), "Chinese fallback font has the glyphs")
	check(UIK.heavy_font.has_char("Қ".unicode_at(0)) and UIK.body_font.has_char("Ә".unicode_at(0)) and UIK.title_font.has_char("Ұ".unicode_at(0)), "Kazakh letters are in the game fonts")
	Game.settings.lang = keep_lang
	main.go("menu")

func _first_title(n: Node) -> String:
	for c in n.find_children("*", "Label", true, false):
		if c.is_visible_in_tree() and str(c.text) != "": return str(c.text)
	return ""

## a recorded "miss" that is really untranslated English (not a name, a number or a text built from translated parts)
func _is_real_miss(k: String) -> bool:
	if RegEx.create_from_string("[A-Za-z]{2,}").search(k) == null: return false
	for skip in ["·", "Pilot", "vs ", "%", "@", "☆", "★", "dr.claude"]:
		if k.contains(skip): return false
	return RegEx.create_from_string("\\d").search(k) == null
