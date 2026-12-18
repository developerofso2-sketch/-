class_name Screens
## Simple screens built in code: main menu, play setup, settings, credits, achievements.

static func menu(m: Node) -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := UIK.vbox(18)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 54; v.offset_right = -54; v.offset_top = 90; v.offset_bottom = -40
	root.add_child(v)
	var logo := Logo.new()
	logo.custom_minimum_size = Vector2(0, 150)
	v.add_child(logo)
	v.add_child(UIK.label("TWO PHONES  ·  ONE BATTLEFIELD", 24, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER, true))
	var prev := ShipPreview.new()
	prev.idx = Game.settings.ship
	prev.hue = Game.hue_for(prev.idx)
	prev.sc = 2.6
	prev.custom_minimum_size = Vector2(0, 170)
	v.add_child(prev)
	v.add_child(UIK.play_button("PLAY", func(): m.go("play"), 128))
	var row := UIK.hbox(16)
	row.add_child(UIK.expand(UIK.button("SELECT SHIP_BIG", func(): m.go("shipselect"), 92)))
	row.add_child(UIK.expand(UIK.button("RANK", func(): m.go("rank"), 92, UIK.GOLD)))
	v.add_child(row)
	var row2 := UIK.hbox(16)
	row2.add_child(UIK.expand(UIK.button("TRAINING", func(): m.go("match", Screens.local_cfg("training", Game.settings.arena)), 84)))
	row2.add_child(UIK.expand(UIK.button("SETTINGS", func(): m.go("settings"), 84)))
	v.add_child(row2)
	var row3 := UIK.hbox(16)
	for pair in [["CUSTOMIZATION", "customize"], ["ACHIEVEMENTS", "achievements"], ["CREDITS", "credits"]]:
		var b := UIK.button(pair[0], func(): m.go(pair[1]), 64)
		(b as UIK.ArcadeButton).font_size = 20
		row3.add_child(UIK.expand(b))
	v.add_child(row3)
	var rk := RankChip.new()
	rk.custom_minimum_size = Vector2(0, 70)
	v.add_child(rk)
	return root

## current rank under the menu buttons
class RankChip extends Control:
	var t := 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var r := Rank.rating(Game.settings)
		var i := Rank.index_for(r)
		var s := "%s  ·  %d RP" % [Loc.rank_name(i).to_upper(), r]
		var f: Font = UIK.heavy_font
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		var x := (size.x - w - 70.0) / 2.0
		Emblem.draw(self, Vector2(x + 25, size.y / 2.0), 26.0, i, t)
		draw_string(f, Vector2(x + 66, size.y / 2.0 + 9), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)

## STARLINK logotype: heavy letters with a pink->violet gradient stripe and glow
class Logo extends Control:
	var t := 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		UIK.theme()
		var f: Font = UIK.heavy_font
		var s := "STARLINK"
		var sz := 104
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		while w > size.x - 10 and sz > 40:
			sz -= 4
			w = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		var p := Vector2((size.x - w) / 2.0, size.y * 0.72)
		for k in 3:
			draw_string(f, p + Vector2(0, 10 - k * 3), s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, [Color("#2a0b52"), Color("#45106e"), Color("#7a22c9")][k])
		draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Color.WHITE)
		# moving shine across the letters
		var sx := fposmod(t * 160.0, size.x + 300.0) - 150.0
		draw_rect(Rect2(sx, p.y - sz * 0.8, 26, sz), Color(1, 1, 1, 0.0))
		var y := p.y + 22
		draw_rect(Rect2(p.x, y, w * 0.5, 8), UIK.PINK)
		draw_rect(Rect2(p.x + w * 0.5, y, w * 0.5, 8), UIK.VIOLET)
		draw_circle(Vector2(p.x + w * fposmod(t * 0.25, 1.0), y + 4), 7.0, Color.WHITE)

static func local_cfg(mode: String, arena: int, ai := 1) -> Dictionary:
	var me: int = Game.settings.ship
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var other := rng.randi() % ShipDB.count()
	if other == me: other = (other + 7) % ShipDB.count()
	if mode == "training": other = 0
	var vp: Vector2 = Engine.get_main_loop().root.get_visible_rect().size
	if mode in ["team", "capture"]:
		# single phone 2v2: you + a CPU wingman against two CPU ships
		var ships := [me]
		while ships.size() < 4:
			var k := rng.randi() % ShipDB.count()
			if not k in ships: ships.append(k)
		return {"mode": mode, "arena": arena, "ships": ships, "hues": [Game.hue_for(me), 0.0, 0.0, 0.0], "hh": Calib.single_half_height(vp),
			"seed": rng.randi() % 100000, "net": false, "team": 0, "slot": 0, "ai": ai, "bots": [1, 2, 3],
			"names": [Game.settings.name, Loc.t("CPU WINGMAN"), Loc.t("CPU"), Loc.t("CPU")],
			"cos": [Cosmetics.mine(), Cosmetics.defaults(), Cosmetics.defaults(), Cosmetics.defaults()]}
	return {"mode": mode, "arena": arena, "ships": [me, other], "hues": [Game.hue_for(me), 0.0], "hh": Calib.single_half_height(vp),
		"seed": rng.randi() % 100000, "net": false, "team": 0, "ai": ai, "names": [Game.settings.name, Loc.t("CPU")],
		"cos": [Cosmetics.mine(), Cosmetics.defaults()]}

## PLAY: where to play — online, two phones side by side, or against the computer on this phone
static func hub(m: Node) -> Control:
	var pg := UIK.page("PLAY", m.back)
	var root: Control = pg[0]
	var v: VBoxContainer = pg[1]
	v.add_theme_constant_override("separation", 18)
	var cards := [
		["ONLINE", "1v1, 2v2 and Territory Control against players anywhere. Or a private room for friends.", "join", "online",
			[Color("#3ee6ff"), Color("#2a9cf0"), Color("#3c4fd6"), Color("#1c2470")]],
		["2 PHONES", "Two phones on one Wi-Fi or hotspot, lying top to top. No internet needed.", "wifi", "lan",
			[Color("#ff2d78"), Color("#d81fb0"), Color("#7a22c9"), Color("#45106e")]],
		["VS BOTS", "Duel, 2v2, Territory Control, survival and more against the computer on this phone.", "host", "solo",
			[Color("#ffd23f"), Color("#ff8a3d"), Color("#e8305a"), Color("#4d0a2c")]],
	]
	for c in cards:
		var card := Widgets.Card.new()
		card.title = Loc.t(c[0])
		card.subtitle = Loc.t(c[1])
		card.icon = c[2]
		card.cols = c[4]
		card.custom_minimum_size = Vector2(0, 190)
		var route: String = c[3]
		card.pressed.connect(func(): Sfx.ui("select"); m.go(route))
		v.add_child(card)
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	v.add_child(UIK.button("BACK", m.back, 90))
	return root

static func play(m: Node) -> Control:
	var pg := UIK.page("VS BOTS", m.back)
	var root: Control = pg[0]
	var v: VBoxContainer = pg[1]
	var state := {"mode": "duel", "arena": int(Game.settings.arena), "ai": 1}
	var modes := [["duel", "DUEL", "Best of three against the CPU."], ["survival", "SURVIVAL", "Endless drone waves. How far can you go?"],
		["coop", "CO-OP", "You and a CPU wingman hold the middle line."], ["chaos", "CHAOS", "Duel, but the rules change every 12 seconds."],
		["team", "2 VS 2", "You and a CPU wingman against two CPU ships. Revive your ally by hovering over its wreck."],
		["capture", "CAPTURE", "2 vs 2 for three points on the centre line. Hold them to score; first to 100 wins."]]
	var mode_btns := {}
	var desc := UIK.label("", 24, UIK.DIM)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	v.add_child(UIK.label("MODE", 24, UIK.CYAN, 0, true))
	v.add_child(grid)
	v.add_child(desc)
	for md in modes:
		var b := UIK.button(md[1], func():
			state.mode = md[0]
			state.refresh.call(), 90)
		UIK.expand(b)
		b.toggle_mode = true
		grid.add_child(b)
		mode_btns[md[0]] = [b, md[2]]
	v.add_child(UIK.label("DIFFICULTY", 24, UIK.CYAN, 0, true))
	var diff := UIK.hbox()
	var diff_btns := []
	for i in AIBrain.level_count():
		var b := UIK.button(["EASY", "NORMAL", "HARD", "EXPERT"][i], func():
			state.ai = i
			state.refresh.call(), 76)
		b.toggle_mode = true
		diff.add_child(UIK.expand(b))
		diff_btns.append(b)
	v.add_child(diff)
	v.add_child(UIK.label("ARENA", 24, UIK.CYAN, 0, true))
	var arow := UIK.hbox()
	var aname := UIK.title("", 38, UIK.GOLD)
	UIK.expand(aname)
	var adesc := UIK.label("", 22, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	arow.add_child(UIK.button("‹", func():
		state.arena = posmod(state.arena - 1, ArenaDB.count())
		state.refresh.call(), 76))
	arow.add_child(aname)
	arow.add_child(UIK.button("›", func():
		state.arena = posmod(state.arena + 1, ArenaDB.count())
		state.refresh.call(), 76))
	v.add_child(arow)
	v.add_child(adesc)
	var ship_row := UIK.hbox()
	var sl := UIK.label("", 26, Color.WHITE, 0, true)
	UIK.expand(sl)
	ship_row.add_child(sl)
	ship_row.add_child(UIK.button("SELECT SHIP_BIG", func(): m.go("shipselect"), 76))
	v.add_child(UIK.spacer(6))
	v.add_child(ship_row)
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	v.add_child(UIK.button("LAUNCH", func():
		Game.settings.arena = state.arena
		Game.save()
		m.go("match", Screens.local_cfg(state.mode, state.arena, state.ai)), 104, UIK.CYAN))
	state.refresh = func():
		for k in mode_btns: mode_btns[k][0].button_pressed = k == state.mode
		desc.text = Loc.t(mode_btns[state.mode][1])
		for i in diff_btns.size(): diff_btns[i].button_pressed = i == state.ai
		var a: Dictionary = ArenaDB.get_arena(state.arena)
		aname.text = Loc.t(a.name)
		adesc.text = Loc.t(a.desc)
		sl.text = Loc.t("SHIP") + ":  " + Loc.ship_name(ShipDB.get_ship(Game.settings.ship))
	state.refresh.call()
	return root

static func settings(m: Node) -> Control:
	var pg := UIK.page("SETTINGS", m.back)
	var v0: VBoxContainer = pg[1]
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var v := UIK.vbox(14)
	UIK.expand(v)
	sc.add_child(v)
	v0.add_child(sc)
	# --- controls
	v.add_child(_section("CONTROLS"))
	var crow := UIK.hbox(12)
	var tilt_b := UIK.button("TILT (gyroscope)", func(): pass, 80)
	var touch_b := UIK.button("TOUCH (joystick)", func(): pass, 80)
	tilt_b.toggle_mode = true; touch_b.toggle_mode = true
	tilt_b.button_pressed = Game.settings.control == "tilt"
	touch_b.button_pressed = Game.settings.control == "touch"
	tilt_b.pressed.connect(func(): Game.settings.control = "tilt"; tilt_b.button_pressed = true; touch_b.button_pressed = false; Game.save())
	touch_b.pressed.connect(func(): Game.settings.control = "touch"; tilt_b.button_pressed = false; touch_b.button_pressed = true; Game.save())
	crow.add_child(UIK.expand(tilt_b)); crow.add_child(UIK.expand(touch_b))
	v.add_child(crow)
	var sens_l := UIK.label(Loc.t("SENSORS") + ":  " + Tilt.describe(), 20, UIK.DIM)
	sens_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(sens_l)
	if Tilt.status() == "absent":
		v.add_child(UIK.label("This phone has no tilt sensor. Use TOUCH controls.", 22, UIK.PINK))
	v.add_child(UIK.button("CALIBRATE TILT", func(): m.go("calibrate"), 84, UIK.PINK))
	v.add_child(_slider("TILT SENSITIVITY", "tilt_sens", 0.4, 2.5, 0.05))
	v.add_child(_check("INVERT LEFT/RIGHT", "invert_x"))
	v.add_child(_check("INVERT UP/DOWN", "invert_y"))
	v.add_child(_check("AUTO FIRE (touch mode)", "autofire"))
	v.add_child(_check("LEFT-HANDED (touch mode)", "lefty"))
	# --- sound
	v.add_child(_section("SOUND EFFECTS"))
	v.add_child(_slider("MUSIC", "music", 0.0, 1.0, 0.05))
	v.add_child(_slider("SOUND EFFECTS", "sfx", 0.0, 1.0, 0.05))
	v.add_child(_check("MUTE ALL SOUND", "mute"))
	v.add_child(_check("VIBRATION", "vibration"))
	# --- graphics / language
	v.add_child(_section("GRAPHICS"))
	v.add_child(_choice([["HIGH", "high"], ["LOW", "low"]], "quality"))
	v.add_child(_check("SCREEN SHAKE", "shake"))
	v.add_child(_section("LANGUAGE"))
	v.add_child(_choice([["LANGUAGE_AUTO", ""], ["РУССКИЙ", "ru"], ["ENGLISH", "en"], ["ҚАЗАҚША", "kk"], ["中文", "zh"]], "lang", func(): m.go("settings", {}, false)))
	v.add_child(_section("PILOT NAME"))
	var name := LineEdit.new()
	name.text = Game.settings.name
	name.max_length = 16
	name.custom_minimum_size = Vector2(0, 80)
	name.text_changed.connect(func(t): Game.settings.name = t if t.strip_edges() != "" else "Pilot"; Game.save())
	v.add_child(name)
	v.add_child(UIK.spacer(10))
	v.add_child(UIK.button("RESET SETTINGS", func():
		var d := SaveData.defaults()
		for k in ["control", "tilt_sens", "tilt_dead", "invert_x", "invert_y", "music", "sfx", "mute", "vibration", "quality", "shake", "autofire", "lefty", "lang", "x_offset"]:
			Game.settings[k] = d[k]
		Game.save()
		Sfx.refresh_volume()
		m.toast(Loc.t("Settings reset"))
		m.go("settings", {}, false), 80))
	var ver := UIK.label("STARLINK v" + Sim.VERSION, 20, Color(1, 1, 1, 0.3), HORIZONTAL_ALIGNMENT_CENTER)
	ver.mouse_filter = Control.MOUSE_FILTER_STOP
	var taps := {"n": 0}
	ver.gui_input.connect(func(e):   # hidden: tap the version 5 times for diagnostics
		if e is InputEventScreenTouch and e.pressed or e is InputEventMouseButton and e.pressed:
			taps.n += 1
			if taps.n >= 5: m.go("diag"))
	v.add_child(ver)
	return pg[0]

static func _section(t: String) -> Control:
	var l := UIK.label(t, 26, UIK.PINK, HORIZONTAL_ALIGNMENT_LEFT, true)
	l.custom_minimum_size = Vector2(0, 44)
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	return l

static func _slider(t: String, key: String, lo: float, hi: float, step: float) -> Control:
	var box := UIK.vbox(4)
	box.add_child(UIK.label(t, 22, UIK.DIM, 0, true))
	var s := HSlider.new()
	s.min_value = lo; s.max_value = hi; s.step = step
	s.value = float(Game.settings.get(key, lo))
	s.custom_minimum_size = Vector2(0, 56)
	s.value_changed.connect(func(x):
		Game.settings[key] = x
		if key in ["music", "sfx"]: Sfx.refresh_volume()
		if key == "music" and x > 0.0: Sfx.music("menu"))
	s.drag_ended.connect(func(_c):
		Game.save()
		if key == "sfx": Sfx.play("hit"))
	box.add_child(s)
	return box

static func _check(t: String, key: String) -> Control:
	var cb := CheckButton.new()
	cb.text = Loc.t(t)
	cb.button_pressed = bool(Game.settings.get(key, false))
	cb.add_theme_font_size_override("font_size", 26)
	cb.custom_minimum_size = Vector2(0, 70)
	cb.toggled.connect(func(on):
		Game.settings[key] = on
		Sfx.ui("click")
		if key == "vibration" and on: Game.vibrate(60)
		if key == "mute": Sfx.refresh_volume(); Sfx.music("" if on else "menu")
		Game.save())
	return cb

static func _choice(opts: Array, key: String, after: Callable = Callable()) -> Control:
	var row: Container = UIK.hbox(12)
	if opts.size() > 4:           # many options (languages): a 3-column grid instead of one cramped row
		var g := GridContainer.new()
		g.columns = 3
		g.add_theme_constant_override("h_separation", 12)
		g.add_theme_constant_override("v_separation", 12)
		row = g
	var btns := []
	for o in opts:
		var b := UIK.button(o[0], func(): pass, 76)
		b.toggle_mode = true
		b.button_pressed = str(Game.settings.get(key, "")) == o[1]
		btns.append(b)
		row.add_child(UIK.expand(b))
	for i in btns.size():
		var val: String = opts[i][1]
		btns[i].pressed.connect(func():
			Game.settings[key] = val
			for j in btns.size(): btns[j].button_pressed = j == i
			Game.save()
			if after.is_valid(): after.call())
	return row

## hidden diagnostics: previous-run crash log + recent errors, copyable as text
static func diag_view(m: Node) -> Control:
	var pg := UIK.page("DIAGNOSTICS", m.back)
	var v: VBoxContainer = pg[1]
	var te := TextEdit.new()
	te.text = Diag.report_text()
	te.editable = false
	te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	te.size_flags_vertical = Control.SIZE_EXPAND_FILL
	te.add_theme_font_size_override("font_size", 17)
	v.add_child(te)
	v.add_child(UIK.button("COPY REPORT", func():
		DisplayServer.clipboard_set(Diag.report_text())
		m.toast(Loc.t("Copied")), 84, UIK.PINK))
	return pg[0]

static func credits(m: Node) -> Control:
	var pg := UIK.page("CREDITS", m.back)
	var v: VBoxContainer = pg[1]
	v.add_child(UIK.spacer(30))
	v.add_child(UIK.title("STARLINK", 80))
	v.add_child(UIK.label("A two-phone space battle", 26, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UIK.spacer(30))
	for line in [["GAME DESIGN & CODE", "dr.claude"], ["PRODUCER", "Курбанов Саян"], ["CONTACT", "@YTPO_PACCBET"],
			["ENGINE", "Godot Engine 4 (MIT licence)"], ["FONTS", "Oswald, Rubik, Onest, Noto Sans CJK (SIL Open Font Licence)"], ["SOUND & ART", "Generated in code, original"]]:
		v.add_child(UIK.label(line[0], 22, UIK.CYAN, HORIZONTAL_ALIGNMENT_CENTER, true))
		v.add_child(UIK.label(line[1], 32, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
		v.add_child(UIK.spacer(8))
	return pg[0]

static func achievements(m: Node) -> Control:
	var pg := UIK.page("ACHIEVEMENTS", m.back)
	var v: VBoxContainer = pg[1]
	var got: Dictionary = Game.settings.achievements
	v.add_child(UIK.label(Loc.t("%d / %d unlocked") % [got.size(), Game.ACHIEVEMENTS.size()], 26, UIK.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true))
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := UIK.vbox(10)
	UIK.expand(list)
	sc.add_child(list)
	v.add_child(sc)
	for id in Game.ACHIEVEMENTS:
		var a: Array = Game.ACHIEVEMENTS[id]
		var on := got.has(id)
		var box := UIK.vbox(4)
		box.add_child(UIK.label(("★  " if on else "☆  ") + Loc.t(a[0]), 30, UIK.GOLD if on else Color(1, 1, 1, 0.45), 0, true))
		box.add_child(UIK.label(a[1], 22, UIK.DIM if on else Color(1, 1, 1, 0.3)))
		list.add_child(UIK.panel(box))
	var st := Game.settings
	list.add_child(UIK.label(Loc.t("Wins %d  ·  Losses %d  ·  Best wave %d") % [st.wins, st.losses, st.best_wave], 22, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	return pg[0]
