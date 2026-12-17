extends Control
## The battle screen. Three roles:
##  local  - this phone runs the Sim and shows the whole arena (vs CPU, training, survival, co-op, chaos)
##  host   - this phone runs the Sim, shows the bottom half, streams snapshots to the client
##  client - this phone sends input and renders the host's snapshots (top half, rotated 180°)

const STEP := 1.0 / 60.0
const TOP_BAR := 96.0

var m: Node
var cfg := {}
var role := "local"
var team := 0
var sim: Sim
var view: WorldView
var controls: TouchControls
var hud: Control
var overlay: Control
var banner: Label
var banner_t := 0.0
var acc := 0.0
var snap_acc := 0
var pending_events: Array = []
var remote_input := {}
var paused := false
var remote_paused := false
var calibrating := false
var ended := false
var result_shown := false
var last_state := ""
var last_snap := {}
var train_t := 0.0
var charging_sfx := false
var hh := 620.0
var strip := 230.0
var lost_label: Label
var lost_box: Control
var calib_box: Control
var calib_status: Label
var my_ready := false
var x_offset := 0.0
var round_dmg_taken := 0.0
var scripted := false          # self-test: drive the ship with a pattern instead of touch

func setup(main: Node, data: Dictionary) -> void:
	m = main
	cfg = data
	team = int(cfg.get("team", 0))
	if cfg.get("net", false):
		role = Net.role
	strip = Net.CONTROL_H

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sfx.music(false)
	var vp := get_viewport_rect().size
	if role == "local":
		hh = (vp.y - TOP_BAR - strip) / 2.0 * Sim.W / vp.x
	else:
		hh = float(cfg.hh)
	if role != "client":
		sim = Sim.new(cfg.mode, int(cfg.arena), hh, int(cfg.seed))
		sim.colors = [float(cfg.hues[0]), float(cfg.hues[1])]
		sim.ai_level = int(cfg.get("ai", 1))
		sim.start(int(cfg.ships[0]), int(cfg.ships[1]))
		if role == "local" and cfg.mode in ["duel", "chaos", "coop"]:
			var p1 := sim.player(1)
			if p1: p1.ai = "bot"
	view = WorldView.new()
	add_child(view)
	view.setup(team, role == "client", int(cfg.arena), hh)
	view.sound.connect(_on_sound)
	view.vibrate.connect(func(ms): Game.vibrate(ms))
	_apply_view()
	hud = HudDraw.new()
	hud.owner_match = self
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud)
	controls = TouchControls.new()
	controls.strip_h = strip
	add_child(controls)
	var my_idx := int(cfg.ships[team])
	controls.glow = Art.palette(my_idx, float(cfg.hues[team])).glow
	Game.mark_played(my_idx)
	banner = UIK.title("", 72, Color.WHITE)
	banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	banner.position = Vector2(0, vp.y * 0.42)
	banner.size = Vector2(vp.x, 120)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(banner)
	var pause_b := UIK.button("II", _toggle_pause, 64)
	pause_b.custom_minimum_size = Vector2(76, 64)
	pause_b.position = Vector2(vp.x - 96, vp.y - strip - 84) if role != "local" else Vector2(vp.x - 92, 14)
	pause_b.size = Vector2(76, 64)
	add_child(pause_b)
	if role != "local":
		Net.input_received.connect(func(inp): remote_input = inp)
		Net.snapshot.connect(_on_snapshot)
		Net.events.connect(func(evs): view.handle_events(evs); _track_events(evs))
		Net.peer_lost.connect(_on_peer_lost)
		Net.peer_back.connect(_on_peer_back)
		Net.remote_paused.connect(func(p): remote_paused = p; _show_banner("OPPONENT PAUSED" if p else "", 99.0 if p else 0.0))
		Net.rematch_changed.connect(_on_rematch)
		Net.calib_state.connect(_on_calib_state)
		Net.lobby_return.connect(func(): m.go("lobby", {}, false))
		_show_calibration()
	if role != "client":
		view.push(sim.snapshot())
	if cfg.mode == "training":
		_show_banner("TRAINING", 2.0)

func _apply_view() -> void:
	var vp := get_viewport_rect().size
	if role == "local":
		var s := vp.x / Sim.W
		view.set_view(Transform2D(0.0, Vector2(s, s), 0.0, Vector2(0, TOP_BAR)), vp, false)
	else:
		x_offset = float(Game.settings.get("x_offset", 0.0))
		view.set_view(Calib.view_for(team, hh, vp, x_offset, float(cfg.get("scale", vp.x / Sim.W))), vp, true)

# ---------------------------------------------------------------- loop
func _process(dt: float) -> void:
	_update_controls_display()
	if banner_t > 0.0:
		banner_t -= dt
		if banner_t <= 0.0: banner.text = ""
	var inp := _local_input()
	_charge_sound(inp)
	if role == "client":
		if not calibrating and not paused:
			Net.send_input(inp)
		return
	if calibrating or paused or (role == "host" and (Net.remote_lost or remote_paused)) or ended and result_shown and role == "local":
		return
	acc += minf(dt, 0.1)
	var stepped := false
	while acc >= STEP:
		acc -= STEP
		var inputs := {team: inp}
		if role == "host": inputs[1] = remote_input
		sim.step(STEP, inputs)
		stepped = true
		if cfg.mode == "training":
			train_t += STEP
			if train_t >= 60.0: Game.unlock("trainee")
	if not stepped: return
	var evs := sim.drain_events()
	var snap := sim.snapshot()
	view.push(snap)
	view.handle_events(evs)
	_track_events(evs)
	if role == "host":
		pending_events.append_array(evs)
		snap_acc += 1
		if snap_acc >= 2:
			snap_acc = 0
			Net.send_snapshot(snap)
			if pending_events.size() > 0:
				Net.send_events(pending_events)
				pending_events = []
	_on_state(snap)

func _local_input() -> Dictionary:
	var mv := controls.move
	if team == 1: mv = -mv   # the client's view is rotated 180°
	var inp := {"mx": mv.x, "my": mv.y, "fire": controls.fire and not controls.ult, "ult": controls.ult}
	if scripted:
		var tt := Time.get_ticks_msec() / 1000.0
		inp = {"mx": sin(tt * 1.3), "my": cos(tt * 0.7) * 0.5, "fire": fmod(tt, 4.0) < 3.0, "ult": fmod(tt, 4.0) >= 3.0}
	if paused or calibrating or ended: inp = {}
	return inp

func _charge_sound(inp: Dictionary) -> void:
	var me := view.my_ship()
	var ch: float = me.get("ch", 0.0)
	if ch > 0.0 and not charging_sfx:
		charging_sfx = true; Sfx.charge_start()
	elif ch <= 0.0 and charging_sfx:
		charging_sfx = false; Sfx.charge_stop()
	if charging_sfx: Sfx.charge_progress(ch)

func _update_controls_display() -> void:
	var me := view.my_ship()
	if me.is_empty(): return
	controls.energy_f = clampf(me.en / maxf(1.0, me.men), 0.0, 1.0)
	controls.charge = me.ch
	var def := Art.def_for(me.idx)
	controls.cd_f = clampf(me.cd / maxf(0.1, float(def.stats.ult_cd)), 0.0, 1.0)
	controls.ult_ready = me.en >= me.men - 0.01 and me.cd <= 0.0

func _on_snapshot(snap: Dictionary) -> void:
	if calibrating:
		calibrating = false
		if calib_box: calib_box.queue_free(); calib_box = null
	view.push(snap)
	_on_state(snap)

# ---------------------------------------------------------------- state changes, banners, results
func _on_state(snap: Dictionary) -> void:
	last_snap = snap
	var st: String = snap.st
	if st == "countdown":
		var n := int(ceil(float(snap.stt)))
		var txt := "ROUND %d" % int(snap.rn) if float(snap.stt) > 2.0 and cfg.mode in ["duel", "chaos"] else str(n)
		if cfg.mode in ["survival", "coop", "training"] and float(snap.stt) > 2.0: txt = "GET READY"
		if banner.text != txt:
			_show_banner(txt, 0.6)
			if txt.is_valid_int(): Sfx.play("count")
	elif st == "play" and last_state == "countdown":
		_show_banner("GO!", 0.7)
	elif st == "round_over" and last_state != "round_over":
		var w := int(snap.w)
		_show_banner("ROUND WON" if w == team else ("DRAW" if w < 0 else "ROUND LOST"), 2.2)
		if w == team and round_dmg_taken <= 0.0: Game.unlock("flawless")
	elif st == "match_over" and not ended:
		ended = true
		get_tree().create_timer(1.4).timeout.connect(_show_results)
	if st == "countdown": round_dmg_taken = 0.0
	last_state = st

func _track_events(evs: Array) -> void:
	var me := view.my_ship()
	for e in evs:
		match e.e:
			"ult":
				if not me.is_empty() and int(e.s) == me.id:
					Game.add_stat("ults")
					if Game.stat("ults") >= 25: Game.unlock("ult_master")
					if float(e.p) >= 0.999: Game.unlock("full_charge")
			"hit":
				if not me.is_empty() and int(e.s) == me.id: round_dmg_taken += float(e.d)
			"wave":
				_show_banner("WAVE %d" % int(e.n), 1.5)
				if cfg.mode == "survival":
					if int(e.n) > int(Game.settings.best_wave): Game.settings.best_wave = int(e.n) - 1
					if int(e.n) >= 6: Game.unlock("wave_5")
					if int(e.n) >= 11: Game.unlock("wave_10")
				if cfg.mode == "coop" and int(e.n) >= 6: Game.unlock("coop_win")
			"chaos":
				var names := {"gravity": "HEAVY GRAVITY", "speed": "OVERDRIVE", "giant": "GIANT SHIPS", "bounce": "RICOCHET", "meteors": "METEOR SHOWER", "slowmo": "SLOW MOTION"}
				_show_banner(names.get(e.mod, str(e.mod).to_upper()), 1.8)

func _show_banner(t: String, secs: float) -> void:
	banner.text = t
	banner_t = secs
	banner.pivot_offset = banner.size / 2.0
	banner.scale = Vector2(1.3, 1.3)
	create_tween().tween_property(banner, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _show_results() -> void:
	if result_shown: return
	result_shown = true
	controls.release_all()
	Sfx.charge_stop()
	var snap := last_snap
	var w := int(snap.get("w", -2))
	var survival = cfg.mode in ["survival", "coop"]
	var won := w == team
	var title := "VICTORY" if won else ("DRAW" if w < 0 else "DEFEAT")
	if survival:
		title = "GAME OVER"
		var reached := maxi(0, int(snap.get("wv", 0)) - 1)
		if reached > int(Game.settings.best_wave): Game.settings.best_wave = reached
		Game.save()
	else:
		if won:
			Game.settings.wins += 1
			Game.settings.streak = int(Game.settings.get("streak", 0)) + 1
			Game.unlock("first_win")
			if cfg.mode == "chaos": Game.unlock("chaos_win")
			if Game.settings.streak >= 3: Game.unlock("streak_3")
		elif w >= 0:
			Game.settings.losses += 1
			Game.settings.streak = 0
		if role != "local": Game.unlock("lan_match")
		Game.save()
	Sfx.play("victory" if won or survival and int(snap.get("wv", 0)) > 5 else "defeat")
	overlay = _dim()
	var v := UIK.vbox(16)
	v.custom_minimum_size = Vector2(560, 0)
	v.position = Vector2((get_viewport_rect().size.x - 560) / 2.0, get_viewport_rect().size.y * 0.22)
	overlay.add_child(v)
	v.add_child(UIK.title(title, 96, UIK.CYAN if won else (UIK.GOLD if survival else UIK.PINK)))
	if survival:
		v.add_child(UIK.label("Reached wave %d  ·  %d drones destroyed" % [int(snap.wv), int(snap.k)], 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
		v.add_child(UIK.label("Best wave: %d" % int(Game.settings.best_wave), 26, UIK.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true))
	else:
		var sc: Array = snap.get("sc", [0, 0])
		var me_n: String = cfg.get("names", ["YOU", "CPU"])[team]
		var them_n: String = cfg.get("names", ["YOU", "CPU"])[1 - team]
		v.add_child(UIK.label("%s  %d  :  %d  %s" % [me_n, sc[team], sc[1 - team], them_n], 34, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true))
	if sim != null:
		var p := sim.player(team)
		if p != null:
			v.add_child(UIK.label("Damage dealt %d  ·  Ultimates %d" % [int(p.damage_dealt), p.ults_used], 24, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UIK.spacer(20))
	if role == "local":
		v.add_child(UIK.button("PLAY AGAIN", func(): m.go("match", _fresh_cfg(), false), 96, UIK.CYAN))
		v.add_child(UIK.button("CHANGE SHIP", func(): m.go("hangar", {}, false), 86))
		v.add_child(UIK.button("MAIN MENU", _to_menu, 86))
	else:
		var rb := UIK.button("REMATCH", func(): Net.want_rematch(), 96, UIK.CYAN)
		rb.name = "Rematch"
		v.add_child(rb)
		if role == "host":
			v.add_child(UIK.button("BACK TO LOBBY", func(): Net.back_to_lobby(); m.go("lobby", {}, false), 86))
		v.add_child(UIK.button("LEAVE", _to_menu, 86))
		var rl := UIK.label("", 24, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER)
		rl.name = "RematchLabel"
		v.add_child(rl)
	overlay.set_meta("box", v)

func _fresh_cfg() -> Dictionary:
	var c := cfg.duplicate(true)
	c.seed = randi() % 100000
	c.ships[0] = int(Game.settings.ship)
	c.hues[0] = Game.hue_for(c.ships[0])
	return c

func _on_rematch(a: bool, b: bool) -> void:
	if overlay == null: return
	var l: Label = overlay.find_child("RematchLabel", true, false)
	if l:
		var mine: bool = a if team == 0 else b
		var theirs: bool = b if team == 0 else a
		l.text = "Waiting for the other player…" if mine and not theirs else ("The other player wants a rematch!" if theirs and not mine else "")
	if a and b and role == "host":
		Net.lobby.host.ready = true
		Net.start_match(get_viewport_rect().size, Game.canvas_dpi())

func _to_menu() -> void:
	if role != "local":
		Net.leave_match()
		Net.stop()
	Sfx.charge_stop()
	Sfx.music(true)
	m.clear_history()
	m.go("menu", {}, false)

func _dim() -> Control:
	var o := ColorRect.new()
	o.color = Color(0, 0, 0, 0.72)
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(o)
	return o

# ---------------------------------------------------------------- pause / back / lifecycle
func _toggle_pause() -> void:
	if result_shown: return
	if role != "local":
		_net_menu(); return
	paused = not paused
	if paused:
		controls.release_all()
		Sfx.charge_stop()
		overlay = _dim()
		var v := UIK.vbox(18)
		v.position = Vector2((get_viewport_rect().size.x - 520) / 2.0, get_viewport_rect().size.y * 0.3)
		v.custom_minimum_size = Vector2(520, 0)
		overlay.add_child(v)
		v.add_child(UIK.title("PAUSED", 80))
		v.add_child(UIK.button("RESUME", _toggle_pause, 96, UIK.CYAN))
		v.add_child(UIK.button("RESTART", func(): m.go("match", _fresh_cfg(), false), 86))
		v.add_child(UIK.button("MAIN MENU", _to_menu, 86))
	else:
		if overlay: overlay.queue_free(); overlay = null

func _net_menu() -> void:
	if overlay != null: return
	overlay = _dim()
	var v := UIK.vbox(18)
	v.position = Vector2((get_viewport_rect().size.x - 520) / 2.0, get_viewport_rect().size.y * 0.3)
	v.custom_minimum_size = Vector2(520, 0)
	overlay.add_child(v)
	v.add_child(UIK.title("MATCH", 70))
	v.add_child(UIK.label("A LAN match cannot be paused.", 24, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UIK.button("CONTINUE", func(): overlay.queue_free(); overlay = null, 96, UIK.CYAN))
	v.add_child(UIK.button("RECALIBRATE", func(): overlay.queue_free(); overlay = null; _show_offset_tool(), 86))
	v.add_child(UIK.button("LEAVE MATCH", _to_menu, 86))

func on_back() -> bool:
	if result_shown:
		_to_menu(); return true
	if overlay != null and role != "local":
		overlay.queue_free(); overlay = null; return true
	_toggle_pause()
	return true

func on_app_pause(p: bool) -> void:
	if role == "local":
		if p and not paused and not result_shown: _toggle_pause()
	else:
		Net.send_pause(p)
	if p:
		controls.release_all()
		Sfx.charge_stop()

# ---------------------------------------------------------------- network: loss, calibration
func _on_peer_lost(reason: String) -> void:
	if result_shown and not Net.in_match:
		var l: Label = overlay.find_child("RematchLabel", true, false) if overlay else null
		if l: l.text = reason
		var rb: Button = overlay.find_child("Rematch", true, false) if overlay else null
		if rb: rb.disabled = true
		return
	if lost_box != null: return
	lost_box = _dim()
	var v := UIK.vbox(18)
	v.position = Vector2(60, get_viewport_rect().size.y * 0.3)
	v.custom_minimum_size = Vector2(get_viewport_rect().size.x - 120, 0)
	lost_box.add_child(v)
	v.add_child(UIK.title("CONNECTION LOST", 60, UIK.PINK))
	lost_label = UIK.label(reason, 26, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(lost_label)
	v.add_child(UIK.button("LEAVE", _to_menu, 86))
	if not Net.in_match:
		lost_label.text = reason
	else:
		var tw := create_tween().set_loops(int(Net.RECONNECT_WINDOW))
		tw.tween_interval(1.0)
		tw.tween_callback(func():
			if lost_label and is_instance_valid(lost_label):
				var left := int(Net.RECONNECT_WINDOW - Net.lost_t)
				lost_label.text = reason + "\n%ds left" % maxi(0, left) if left > 0 else "The other phone did not come back."
		)

func _on_peer_back() -> void:
	if lost_box: lost_box.queue_free(); lost_box = null
	_show_banner("RECONNECTED", 1.2)

func _show_calibration() -> void:
	calibrating = true
	calib_box = Control.new()
	calib_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(calib_box)
	var bgc := ColorRect.new(); bgc.color = Color(0, 0, 0, 0.55); bgc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bgc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	calib_box.add_child(bgc)
	var diagram := PhoneDiagram.new()
	diagram.position = Vector2(110, 140)
	diagram.size = Vector2(500, 330)
	calib_box.add_child(diagram)
	var v := UIK.vbox(14)
	var vp := get_viewport_rect().size
	v.position = Vector2(50, 500)
	v.custom_minimum_size = Vector2(vp.x - 100, 0)
	calib_box.add_child(v)
	v.add_child(UIK.title("PLACE THE PHONES", 50))
	v.add_child(UIK.label("Lay both phones flat, screens up, TOP EDGES TOUCHING, facing each other. Shots fly across the top edge into the other phone.", 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UIK.label("Slide until the dashed line meets the line on the other phone:", 22, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	var s := HSlider.new()
	s.min_value = -120; s.max_value = 120; s.step = 1
	s.value = float(Game.settings.get("x_offset", 0.0))
	s.custom_minimum_size = Vector2(0, 60)
	s.value_changed.connect(func(x):
		Game.settings.x_offset = x
		_apply_view())
	v.add_child(s)
	var rb := UIK.button("READY", func(): pass, 100, UIK.CYAN)
	rb.pressed.connect(func():
		my_ready = not my_ready
		rb.text = "WAITING… (tap to cancel)" if my_ready else "READY"
		Game.save()
		Net.set_calib_ready(my_ready))
	v.add_child(rb)
	calib_status = UIK.label("", 24, UIK.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	v.add_child(calib_status)
	v.add_child(UIK.button("LEAVE", _to_menu, 76))
	hud.queue_redraw()

func _show_offset_tool() -> void:
	var box := _dim()
	box.color = Color(0, 0, 0, 0.3)
	var v := UIK.vbox(14)
	var vp := get_viewport_rect().size
	v.position = Vector2(50, vp.y * 0.45)
	v.custom_minimum_size = Vector2(vp.x - 100, 0)
	box.add_child(v)
	v.add_child(UIK.label("Move the arena sideways to line up with the other phone", 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	var s := HSlider.new()
	s.min_value = -120; s.max_value = 120; s.step = 1
	s.value = float(Game.settings.get("x_offset", 0.0))
	s.custom_minimum_size = Vector2(0, 60)
	s.value_changed.connect(func(x): Game.settings.x_offset = x; _apply_view())
	v.add_child(s)
	v.add_child(UIK.button("DONE", func(): Game.save(); box.queue_free(), 90, UIK.CYAN))

func _on_calib_state(a: bool, b: bool) -> void:
	if calib_status == null or not is_instance_valid(calib_status): return
	var mine: bool = a if team == 0 else b
	var theirs: bool = b if team == 0 else a
	calib_status.text = "Both ready!" if a and b else ("Other phone is ready" if theirs else ("Waiting for the other phone…" if mine else ""))
	if a and b and role == "host":
		calibrating = false
		if calib_box: calib_box.queue_free(); calib_box = null
		Net.send_snapshot(sim.snapshot())

func calib_line_visible() -> bool:
	return calibrating

func _on_sound(name: String, pitch: float, vol: float) -> void:
	Sfx.play(name, pitch, vol)

# ---------------------------------------------------------------- HUD drawing
class HudDraw extends Control:
	var owner_match
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var mt = owner_match
		var vp := size
		var view: WorldView = mt.view
		var me := view.my_ship()
		var snap: Dictionary = mt.last_snap
		var f := UIK.title_font
		var strip_top: float = vp.y - mt.strip
		# bottom strip background
		draw_rect(Rect2(0, strip_top, vp.x, mt.strip), Color(0.01, 0.02, 0.05, 0.82 if mt.role != "local" else 0.55))
		draw_line(Vector2(0, strip_top), Vector2(vp.x, strip_top), Color(UIK.CYAN, 0.35), 2.0)
		if mt.role == "local":
			draw_rect(Rect2(0, 0, vp.x, mt.TOP_BAR), Color(0.01, 0.02, 0.05, 0.75))
			draw_line(Vector2(0, mt.TOP_BAR), Vector2(vp.x, mt.TOP_BAR), Color(UIK.PINK, 0.3), 2.0)
		if not me.is_empty():
			var col = Art.palette(me.idx, me.hue).glow
			var hp_f: float = clampf(me.hp / maxf(1.0, me.mhp), 0.0, 1.0)
			var y := strip_top + 14.0
			draw_rect(Rect2(20, y, 300, 16), Color(1, 1, 1, 0.1))
			draw_rect(Rect2(20, y, 300 * hp_f, 16), col if hp_f > 0.3 else UIK.PINK)
			draw_string(f, Vector2(20, y + 42), "%d HP" % maxi(0, int(me.hp)) if me.mhp < 5000 else "∞", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
			var en_f: float = clampf(me.en / maxf(1.0, me.men), 0.0, 1.0)
			draw_rect(Rect2(20, y + 52, 300, 8), Color(1, 1, 1, 0.1))
			draw_rect(Rect2(20, y + 52, 300 * en_f, 8), UIK.GOLD)
		if snap.is_empty(): return
		# timer / score / wave
		var info := ""
		match String(snap.md):
			"survival", "coop": info = "WAVE %d   ·   %d KILLS" % [int(snap.wv), int(snap.k)]
			"training": info = "TRAINING"
			_: info = "%d   ·   %d:%02d   ·   %d" % [int(snap.sc[mt.team]), int(snap.rt) / 60, int(snap.rt) % 60, int(snap.sc[1 - mt.team])]
		if String(snap.md) == "chaos" and String(snap.cm) != "": info += "   ·   " + String(snap.cm).to_upper()
		var ty: float = 58.0 if mt.role == "local" else strip_top + 40.0
		var tx: float = vp.x / 2.0 + (0.0 if mt.role == "local" else 80.0)
		var w := f.get_string_size(info, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		draw_string(f, Vector2(tx - w / 2.0, ty), info, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color.WHITE)
		if mt.role == "local":
			var en := view.enemy_ship()
			if not en.is_empty() and en.mhp < 5000:
				var ef: float = clampf(en.hp / maxf(1.0, en.mhp), 0.0, 1.0)
				draw_rect(Rect2(20, 74, vp.x - 140, 8), Color(1, 1, 1, 0.1))
				draw_rect(Rect2(20, 74, (vp.x - 140) * ef, 8), Art.palette(en.idx, en.hue).glow)
		else:
			var ping := "PING %d ms" % int(Net.rtt_ms) if Net.rtt_ms > 0 else ""
			draw_string(f, Vector2(vp.x - 230, strip_top + 40), ping, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 0.45))
		if mt.calibrating:
			var xf: Transform2D = view.transform
			var top := xf * Vector2(Sim.W / 2.0, mt.hh)
			var bottom := xf * Vector2(Sim.W / 2.0, mt.hh + (180.0 if mt.team == 0 else -180.0))
			var n := 10
			for i in n:
				if i % 2 == 0: draw_line(top.lerp(bottom, float(i) / n), top.lerp(bottom, float(i + 1) / n), UIK.GOLD, 6.0)
			draw_line(xf * Vector2(0, mt.hh), xf * Vector2(Sim.W, mt.hh), Color(UIK.GOLD, 0.8), 4.0)
			var arrow := top + Vector2(0, 8)
			draw_colored_polygon(PackedVector2Array([arrow, arrow + Vector2(-18, 30), arrow + Vector2(18, 30)]), UIK.GOLD)

class PhoneDiagram extends Control:
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var c := size / 2.0
		var pw := 150.0
		var ph := 150.0
		var a := Rect2(c.x - pw / 2.0, c.y - ph - 4, pw, ph)
		var b := Rect2(c.x - pw / 2.0, c.y + 4, pw, ph)
		for r in [a, b]:
			draw_rect(r, Color(0.06, 0.1, 0.16))
			draw_rect(r, UIK.CYAN, false, 3.0)
		draw_string(UIK.title_font, a.position + Vector2(18, 40), "PHONE 2", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UIK.DIM)
		draw_string(UIK.title_font, b.position + Vector2(18, ph - 18), "PHONE 1", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UIK.DIM)
		draw_line(Vector2(c.x - pw / 2.0 - 30, c.y), Vector2(c.x + pw / 2.0 + 30, c.y), UIK.GOLD, 3.0)
		draw_string(UIK.title_font, Vector2(c.x + pw / 2.0 + 36, c.y + 8), "TOP EDGES", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UIK.GOLD)
		var y := fposmod(t * 160.0, ph * 2.0)
		var p := Vector2(c.x, b.end.y - 10 - y)
		draw_circle(p, 6.0, UIK.PINK)
		draw_line(p, p + Vector2(0, 26), Color(UIK.PINK, 0.4), 4.0)
