class_name Screens
## Simple screens built in code: main menu, play setup, settings, credits, achievements.

static func menu(m: Node) -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := UIK.vbox(16)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 70; v.offset_right = -70; v.offset_top = 150; v.offset_bottom = -60
	root.add_child(v)
	var t := UIK.title("STARLINK", 112)
	v.add_child(t)
	v.add_child(UIK.label("TWO PHONES  ·  ONE BATTLEFIELD", 24, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER, true))
	var prev := ShipPreview.new()
	prev.idx = Game.settings.ship
	prev.hue = Game.hue_for(prev.idx)
	prev.sc = 2.4
	prev.custom_minimum_size = Vector2(0, 190)
	v.add_child(prev)
	v.add_child(UIK.button("START GAME", func(): m.go("play"), 92, UIK.CYAN))
	v.add_child(UIK.button("LOCAL MULTIPLAYER  ·  2 PHONES", func(): m.go("lan"), 92, UIK.PINK))
	var row := UIK.hbox()
	row.add_child(UIK.expand(UIK.button("TRAINING", func(): m.go("match", Screens.local_cfg("training", Game.settings.arena)))))
	row.add_child(UIK.expand(UIK.button("HANGAR", func(): m.go("hangar"))))
	v.add_child(row)
	var row2 := UIK.hbox()
	row2.add_child(UIK.expand(UIK.button("SHIP COLLECTION", func(): m.go("hangar", {"collection": true}))))
	row2.add_child(UIK.expand(UIK.button("ACHIEVEMENTS", func(): m.go("achievements"))))
	v.add_child(row2)
	var row3 := UIK.hbox()
	row3.add_child(UIK.expand(UIK.button("SETTINGS", func(): m.go("settings"))))
	row3.add_child(UIK.expand(UIK.button("CREDITS", func(): m.go("credits"))))
	v.add_child(row3)
	v.add_child(UIK.label("v" + Sim.VERSION, 20, Color(1, 1, 1, 0.3), HORIZONTAL_ALIGNMENT_CENTER))
	return root

static func local_cfg(mode: String, arena: int, ai := 1) -> Dictionary:
	var me: int = Game.settings.ship
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var other := rng.randi() % ShipDB.count()
	if other == me: other = (other + 7) % ShipDB.count()
	if mode == "training": other = 0
	var vp: Vector2 = Engine.get_main_loop().root.get_visible_rect().size
	return {"mode": mode, "arena": arena, "ships": [me, other], "hues": [Game.hue_for(me), 0.0], "hh": Calib.single_half_height(vp),
		"seed": rng.randi() % 100000, "net": false, "team": 0, "ai": ai, "names": [Game.settings.name, "CPU"]}

static func play(m: Node) -> Control:
	var pg := UIK.page("START GAME", m.back)
	var root: Control = pg[0]
	var v: VBoxContainer = pg[1]
	var state := {"mode": "duel", "arena": int(Game.settings.arena), "ai": 1}
	var modes := [["duel", "DUEL", "Best of three against the CPU."], ["survival", "SURVIVAL", "Endless drone waves. How far can you go?"],
		["coop", "CO-OP", "You and a CPU wingman hold the middle line."], ["chaos", "CHAOS", "Duel, but the rules change every 12 seconds."]]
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
	for i in 3:
		var b := UIK.button(["EASY", "NORMAL", "HARD"][i], func():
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
	ship_row.add_child(UIK.button("CHANGE SHIP", func(): m.go("hangar"), 76))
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
		desc.text = mode_btns[state.mode][1]
		for i in 3: diff_btns[i].button_pressed = i == state.ai
		var a: Dictionary = ArenaDB.get_arena(state.arena)
		aname.text = a.name
		adesc.text = a.desc
		sl.text = "SHIP:  " + ShipDB.get_ship(Game.settings.ship).name
	state.refresh.call()
	return root

static func settings(m: Node) -> Control:
	var pg := UIK.page("SETTINGS", m.back)
	var v: VBoxContainer = pg[1]
	v.add_child(UIK.label("PILOT NAME", 24, UIK.CYAN, 0, true))
	var name := LineEdit.new()
	name.text = Game.settings.name
	name.max_length = 16
	name.custom_minimum_size = Vector2(0, 80)
	name.text_changed.connect(func(t): Game.settings.name = t if t.strip_edges() != "" else "Pilot"; Game.save())
	v.add_child(name)
	for pair in [["music", "MUSIC"], ["sfx", "SOUND EFFECTS"]]:
		v.add_child(UIK.label(pair[1], 24, UIK.CYAN, 0, true))
		var s := HSlider.new()
		s.min_value = 0; s.max_value = 1; s.step = 0.05
		s.value = Game.settings[pair[0]]
		s.custom_minimum_size = Vector2(0, 56)
		var key: String = pair[0]
		s.value_changed.connect(func(x):
			Game.settings[key] = x
			Sfx.refresh_volume()
			if key == "music" and x > 0: Sfx.music(true)
			Game.save())
		s.drag_ended.connect(func(_c): if key == "sfx": Sfx.play("hit"))
		v.add_child(s)
	for pair in [["vibration", "VIBRATION"], ["shake", "SCREEN SHAKE"], ["autofire", "AUTO FIRE (no need to hold FIRE)"], ["lefty", "LEFT-HANDED CONTROLS"]]:
		var key: String = pair[0]
		var cb := CheckButton.new()
		cb.text = pair[1]
		cb.button_pressed = Game.settings.get(key, false)
		cb.add_theme_font_size_override("font_size", 28)
		cb.custom_minimum_size = Vector2(0, 70)
		cb.toggled.connect(func(on):
			Game.settings[key] = on
			Sfx.ui("click")
			if key == "vibration" and on: Game.vibrate(60)
			Game.save())
		v.add_child(cb)
	v.add_child(UIK.spacer(10))
	v.add_child(UIK.button("ERROR LOG (for bug reports)", func(): m.go("log"), 76))
	return pg[0]

## Shows the end of the previous run's log, so a crash can be screenshotted and reported.
static func log_view(m: Node) -> Control:
	var pg := UIK.page("ERROR LOG", m.back)
	var v: VBoxContainer = pg[1]
	var files: Array = []
	var d := DirAccess.open("user://logs")
	if d:
		for f in d.get_files():
			if f.ends_with(".log"): files.append(f)
	files.sort()
	var text := ""
	# godot.log = this run; the newest other file = the previous run (the one that may have crashed)
	var prev := ""
	for f in files:
		if f != "godot.log": prev = f
	for f in ([prev] if prev != "" else []) + ["godot.log"]:
		var body := FileAccess.get_file_as_string("user://logs/" + f)
		var lines := body.split("\n")
		var keep := []
		for l in lines:
			if l.contains("ERROR") or l.contains("SCRIPT") or l.contains("at:") or l.contains("CrashHandler") or l.contains("signal"):
				keep.append(l)
		text += "== %s (%s) ==\n" % [f, "previous run" if f == prev else "this run"]
		text += "\n".join(keep.slice(maxi(0, keep.size() - 40))) if keep.size() > 0 else "no errors\n"
		text += "\n\n"
	var te := TextEdit.new()
	te.text = text
	te.editable = false
	te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	te.size_flags_vertical = Control.SIZE_EXPAND_FILL
	te.add_theme_font_size_override("font_size", 18)
	v.add_child(UIK.label("Take a screenshot of this screen and send it to the developer.", 22, UIK.DIM))
	v.add_child(te)
	v.add_child(UIK.label("Version " + Sim.VERSION + "  ·  " + OS.get_model_name() + "  ·  Android " + OS.get_version(), 20, UIK.DIM))
	return pg[0]

static func credits(m: Node) -> Control:
	var pg := UIK.page("CREDITS", m.back)
	var v: VBoxContainer = pg[1]
	v.add_child(UIK.spacer(30))
	v.add_child(UIK.title("STARLINK", 80))
	v.add_child(UIK.label("A two-phone space battle", 26, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UIK.spacer(30))
	for line in [["GAME DESIGN & CODE", "dr.claude"], ["PRODUCER", "Курбанов Саян"], ["CONTACT", "@YTPO_PACCBET"],
			["ENGINE", "Godot Engine 4 (MIT licence)"], ["FONTS", "Oswald, Rubik (SIL Open Font Licence)"], ["SOUND & ART", "Generated in code, original"]]:
		v.add_child(UIK.label(line[0], 22, UIK.CYAN, HORIZONTAL_ALIGNMENT_CENTER, true))
		v.add_child(UIK.label(line[1], 32, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
		v.add_child(UIK.spacer(8))
	return pg[0]

static func achievements(m: Node) -> Control:
	var pg := UIK.page("ACHIEVEMENTS", m.back)
	var v: VBoxContainer = pg[1]
	var got: Dictionary = Game.settings.achievements
	v.add_child(UIK.label("%d / %d unlocked" % [got.size(), Game.ACHIEVEMENTS.size()], 26, UIK.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true))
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
		box.add_child(UIK.label(("★  " if on else "☆  ") + a[0], 30, UIK.GOLD if on else Color(1, 1, 1, 0.45), 0, true))
		box.add_child(UIK.label(a[1], 22, UIK.DIM if on else Color(1, 1, 1, 0.3)))
		list.add_child(UIK.panel(box))
	var st := Game.settings
	list.add_child(UIK.label("Wins %d  ·  Losses %d  ·  Best wave %d" % [st.wins, st.losses, st.best_wave], 22, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	return pg[0]
