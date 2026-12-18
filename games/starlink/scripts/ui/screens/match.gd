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
var remote_inputs := {}        # team battle: slot -> input
var slot := 0
var team_battle := false
var full_view := true           # one phone shows the whole arena (single phone, online, team modes); false = LAN two-screen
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
	slot = int(cfg.get("slot", team))
	team_battle = str(cfg.get("mode", "")) in ["team", "capture"]
	full_view = role == "local" or bool(cfg.get("online", false)) or team_battle
	if cfg.get("net", false):
		role = Net.role
	strip = Net.CONTROL_H if role != "local" else (120.0 if Game.settings.get("control", "tilt") == "tilt" else 230.0)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sfx.music("battle")
	Art.low_quality = Game.settings.get("quality", "high") == "low"
	var vp := get_viewport_rect().size
	if role == "local":
		hh = (vp.y - TOP_BAR - strip) / 2.0 * Sim.W / vp.x
	else:
		hh = float(cfg.hh)
	if role != "client":
		sim = Sim.new(cfg.mode, int(cfg.arena), hh, int(cfg.seed))
		sim.colors = [float(cfg.hues[0]), float(cfg.hues[1])]
		sim.ai_level = int(cfg.get("ai", 1))
		if team_battle:
			sim.start_team(cfg.ships, cfg.hues, cfg.get("bots", []))
		else:
			sim.start(int(cfg.ships[0]), int(cfg.ships[1]))
		if role == "local" and cfg.mode in ["duel", "chaos", "coop"]:
			var p1 := sim.player(1)
			if p1: p1.ai = "bot"
	view = WorldView.new()
	add_child(view)
	view.setup(team, role == "client", int(cfg.arena), hh)
	if team_battle:
		view.my_id = slot + 1
		view.team_rings = true
	var cl: Array = cfg.get("cos", [])
	for i in cl.size(): view.cos_by_ship[i + 1] = Cosmetics.sanitize(cl[i])
	view.sound.connect(_on_sound)
	view.vibrate.connect(_on_vibrate)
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
	banner.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	banner.offset_top = vp.y * 0.42
	banner.offset_bottom = vp.y * 0.42 + 120.0
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(banner)
	var pause_b := UIK.button("II", _toggle_pause, 64)
	pause_b.custom_minimum_size = Vector2(76, 64)
	pause_b.position = Vector2(vp.x - 96, vp.y - strip - 84) if not full_view else Vector2(vp.x - 92, 14)
	pause_b.size = Vector2(76, 64)
	add_child(pause_b)
	controls.ult_denied.connect(_on_ult_denied)
	controls.switched_to_touch.connect(_on_switched_to_touch)
	if role != "local":
		# bound methods (not lambdas): Godot disconnects them automatically when this screen is freed
		Net.input_received.connect(_on_remote_input)
		Net.input_slot.connect(_on_input_slot)
		Net.squad_event.connect(_on_squad_event)
		Net.snapshot.connect(_on_snapshot)
		Net.events.connect(_on_net_events)
		Net.peer_lost.connect(_on_peer_lost)
		Net.peer_back.connect(_on_peer_back)
		Net.remote_paused.connect(_on_remote_paused)
		Net.rematch_changed.connect(_on_rematch)
		Net.calib_state.connect(_on_calib_state)
		Net.lobby_return.connect(_on_lobby_return)
		Net.rank_applied.connect(_on_rank_applied)
		Net.rank_unconfirmed.connect(_on_rank_unconfirmed)
		if team_battle:
			# four phones, nothing to line up: the host simulates at once, guests start with the first snapshot
			calibrating = role == "client"
			Net.ranked_pids = cfg.get("pids", [])
		elif cfg.get("online", false):
			# players are far apart: nothing to line up; both phones say "ready" at once
			calibrating = true
			my_ready = true
			Net.set_calib_ready.call_deferred(true)
		else:
			_show_calibration()
	if controls.mode == "tilt" and not Game.settings.get("tilt_calibrated", false) and not scripted:
		_open_wizard()
	if role != "client":
		view.push(sim.snapshot())
	if cfg.mode == "training":
		_show_banner("TRAINING", 2.0)

func _on_vibrate(ms: int) -> void:
	Game.vibrate(ms)

func _on_remote_input(inp: Dictionary) -> void:
	remote_input = inp

func _on_input_slot(s_idx: int, inp: Dictionary) -> void:
	remote_inputs[s_idx] = inp

func _on_squad_event(text: String) -> void:
	m.toast(text, UIK.GOLD, 3.0)

func _on_net_events(evs: Array) -> void:
	if not is_instance_valid(view): return
	view.handle_events(evs)
	_track_events(evs)

func _on_remote_paused(p: bool) -> void:
	remote_paused = p
	_show_banner("OPPONENT PAUSED" if p else "", 99.0 if p else 0.0)

var rank_panel: Widgets.RankPanel
var rank_info := {}
var rank_fail := ""

func _on_rank_applied(info: Dictionary) -> void:
	rank_info = info
	if rank_panel and is_instance_valid(rank_panel): rank_panel.show_info(info)

func _on_rank_unconfirmed(reason: String) -> void:
	rank_fail = reason
	if rank_panel and is_instance_valid(rank_panel): rank_panel.fail(reason)

func _on_lobby_return() -> void:
	m.go("lobby", {}, false)

func _on_switched_to_touch() -> void:
	m.toast(Loc.t("No tilt sensor found — touch controls are on."), UIK.PINK, 4.0)
	Diag.event("tilt", "no sensor data -> touch controls")

func _on_ult_denied() -> void:
	ult_denied_t = 0.6
	Sfx.play("fizzle", 1.2, 0.5)

var wizard: CalibWizard
var ult_denied_t := 0.0
var was_ready := false
var neutral_taken := false

func _open_wizard() -> void:
	if wizard != null: return
	if role == "local": paused = true   # a LAN match keeps running for the other phone
	wizard = CalibWizard.new()
	add_child(wizard)
	wizard.finished.connect(_on_wizard_done)

func _on_wizard_done(_ok: bool) -> void:
	if wizard: wizard.queue_free()
	wizard = null
	if role == "local": paused = false
	neutral_taken = true

func _exit_tree() -> void:
	Sfx.engine(false)
	Sfx.charge_stop()

func _apply_view() -> void:
	var vp := get_viewport_rect().size
	if role == "local":
		var s := vp.x / Sim.W
		view.set_view(Transform2D(0.0, Vector2(s, s), 0.0, Vector2(0, TOP_BAR)), vp, false)
	elif full_view:
		view.set_view(Calib.view_split(team, hh, vp, TOP_BAR, strip), vp, false)
	else:
		x_offset = float(Game.settings.get("x_offset", 0.0))
		view.set_view(Calib.view_for(team, hh, vp, x_offset, float(cfg.get("scale", vp.x / Sim.W))), vp, true)

# ---------------------------------------------------------------- loop
func _process(dt: float) -> void:
	_update_controls_display()
	ult_denied_t = maxf(0.0, ult_denied_t - dt)
	Sfx.engine(not paused and not ended and not calibrating, controls.move.length())
	if banner_t > 0.0:
		banner_t -= dt
		if banner_t <= 0.0: banner.text = ""
	var inp := _local_input()
	_charge_sound(inp)
	if role == "client":
		if not calibrating and not paused:
			Net.send_input(inp)
		_predict_own(inp, dt)
		return
	if calibrating or paused or (role == "host" and not team_battle and (Net.remote_lost or remote_paused)) or ended and result_shown and role == "local":
		return
	acc += minf(dt, 0.1)
	var stepped := false
	while acc >= STEP:
		acc -= STEP
		var inputs := {slot: inp}
		if team_battle:
			for k in remote_inputs: inputs[k] = remote_inputs[k]
		elif role == "host": inputs[1] = remote_input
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
		if snap_acc >= (3 if cfg.get("online", false) else 2):     # 20 Hz over the internet, 30 Hz on LAN
			snap_acc = 0
			Net.send_snapshot(snap)
			if pending_events.size() > 0:
				Net.send_events(pending_events)
				pending_events = []
	_on_state(snap)

## Client-side prediction: the own ship moves at once with the input and is pulled softly toward the
## position the host reports, so it feels responsive over the internet without drifting away from the truth.
var pred_pos := Vector2.INF
func _predict_own(inp: Dictionary, dt: float) -> void:
	if not cfg.get("online", false): return
	var me := view.my_ship()
	if me.is_empty() or not me.alive:
		pred_pos = Vector2.INF
		view.override_pos.clear()
		return
	var server_pos: Vector2 = me.pos
	if pred_pos == Vector2.INF or pred_pos.distance_to(server_pos) > 160.0: pred_pos = server_pos
	var d := Art.def_for(int(me.idx))
	var r: float = d.stats.radius + 4.0
	var mv := Vector2(float(inp.get("mx", 0.0)), float(inp.get("my", 0.0))).limit_length(1.0)
	var spd: float = float(d.stats.speed) * (0.55 if float(me.ch) > 0.0 else 1.0)
	pred_pos += mv * spd * dt
	var lead := server_pos + mv * spd * clampf(Net.rtt_ms / 1000.0 * 0.5, 0.0, 0.2)
	pred_pos = pred_pos.lerp(lead, clampf(dt * 6.0, 0.0, 1.0))
	pred_pos.x = clampf(pred_pos.x, r, Sim.W - r)
	pred_pos.y = clampf(pred_pos.y, r, hh - r) if team == 1 else clampf(pred_pos.y, hh + r, hh * 2.0 - r)
	view.override_pos = {int(me.id): pred_pos}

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

## 0..1 readiness of the ultimate: needs full energy AND cooldown over
func ult_fill(me: Dictionary) -> float:
	if me.is_empty(): return 0.0
	var def := Art.def_for(int(me.idx))
	var e: float = clampf(float(me.en) / maxf(1.0, float(me.men)), 0.0, 1.0)
	var c: float = 1.0 - clampf(float(me.cd) / maxf(0.1, float(def.stats.ult_cd)), 0.0, 1.0)
	return minf(e, c)

func _update_controls_display() -> void:
	var me := view.my_ship()
	if me.is_empty(): return
	controls.charge = me.ch
	var ready: bool = float(me.en) >= float(me.men) - 0.01 and float(me.cd) <= 0.0
	controls.ult_ready = ready
	if ready and not was_ready and last_state == "play":
		Sfx.play("ult_ready", 1.0, 0.7)
		hud.ready_flash = 1.0
	was_ready = ready

func _on_snapshot(snap: Dictionary) -> void:
	if calibrating:
		calibrating = false
		if calib_box: calib_box.queue_free(); calib_box = null
	view.push(snap)
	_on_state(snap)

# ---------------------------------------------------------------- state changes, banners, results
## CO-OP: when your ship is down and your partner still flies, you watch them (two-screen LAN play switches
## this phone to the partner's half; the split view highlights them) until the wave ends or the game is over.
var spectating := false
var spectate_id := -1

func _update_spectate() -> void:
	if cfg.mode != "coop" or view == null or view.cur.is_empty(): return
	var me := view.my_ship()
	var mate := {}
	for sh in view.cur.ships.values():
		if sh.team < 2 and sh.team != team and sh.alive and sh.decoy < 0: mate = sh
	var want: bool = not me.is_empty() and not me.alive and not mate.is_empty()
	if want and not spectating:
		spectating = true
		spectate_id = int(mate.id)
		_show_banner(Loc.t("SPECTATING") + "  ·  " + str(cfg.get("names", ["", ""])[1 - team]), 2.5)
		view.spectate_id = spectate_id
		if not full_view:
			var vp := get_viewport_rect().size
			view.set_view(Calib.view_for(1 - team, hh, vp, x_offset, float(cfg.get("scale", vp.x / Sim.W))), vp, true)
	elif spectating and not want:
		spectating = false
		spectate_id = -1
		view.spectate_id = -1
		_apply_view()

func _on_state(snap: Dictionary) -> void:
	last_snap = snap
	_update_spectate()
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
		if role == "host" and cfg.get("ranked", false):
			if team_battle:
				Net.report_team_result(str(cfg.match_id), int(snap.w))
			else:
				Net.report_result(str(cfg.match_id), int(snap.w))
		get_tree().create_timer(1.4).timeout.connect(_show_results)
	if st == "countdown":
		round_dmg_taken = 0.0
		if last_state != "countdown" and controls.mode == "tilt" and Game.settings.get("tilt_auto", true) and Game.settings.get("tilt_calibrated", false):
			var g := Tilt.average(0.4)
			if g != Vector3.ZERO: Tilt.save_neutral(g)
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
			"event_warn":
				_show_banner(Loc.t(MatchEvents.NAMES.get(str(e.k), str(e.k))), 2.6)
			"chaos":
				_show_banner(CHAOS_NAMES.get(e.mod, str(e.mod).to_upper()), 1.8)

const CHAOS_NAMES := {"gravity": "HEAVY GRAVITY", "speed": "TURBO", "giant": "GIANT SHIPS", "bounce": "RICOCHET", "meteors": "METEOR SHOWER", "slowmo": "SLOW MOTION"}

func _show_banner(t: String, secs: float) -> void:
	var parts := t.split(" ")
	if parts.size() == 2 and parts[1].is_valid_int():
		t = Loc.t(parts[0]) + " " + parts[1]     # "ROUND 2", "WAVE 3"
	else:
		t = Loc.t(t)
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
	if won and not survival:
		var vfx := Widgets.VictoryFX.new()
		vfx.style = str(Cosmetics.mine().victory)
		vfx.idx = int(cfg.ships[slot]) if slot < cfg.ships.size() else 0
		vfx.hue = Game.hue_for(vfx.idx)
		overlay.add_child(vfx)
		if vfx.style != "fireworks": Sfx.play("victory_fanfare", 1.0, 0.6)
	var v := UIK.vbox(16)
	v.custom_minimum_size = Vector2(560, 0)
	v.position = Vector2((get_viewport_rect().size.x - 560) / 2.0, get_viewport_rect().size.y * 0.22)
	overlay.add_child(v)
	v.add_child(UIK.title(title, 96, UIK.CYAN if won else (UIK.GOLD if survival else UIK.PINK)))
	if survival:
		v.add_child(UIK.label(Loc.t("Reached wave %d  ·  %d drones destroyed") % [int(snap.wv), int(snap.k)], 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
		v.add_child(UIK.label(Loc.t("Best wave: %d") % int(Game.settings.best_wave), 26, UIK.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true))
	else:
		var sc: Array = snap.get("sc", [0, 0])
		var me_n: String = cfg.get("names", ["YOU", "CPU"])[team]
		var them_n: String = cfg.get("names", ["YOU", "CPU"])[1 - team]
		if team_battle:
			var nm: Array = cfg.get("names", ["?", "?", "?", "?"])
			var mine := "%s + %s" % [nm[0], nm[1]] if team == 0 else "%s + %s" % [nm[2], nm[3]]
			var theirs := "%s + %s" % [nm[2], nm[3]] if team == 0 else "%s + %s" % [nm[0], nm[1]]
			var tl := UIK.label("%s   %d : %d   %s" % [mine, sc[team], sc[1 - team], theirs], 28, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
			tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(tl)
		else:
			v.add_child(UIK.label("%s  %d  :  %d  %s" % [me_n, sc[team], sc[1 - team], them_n], 34, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true))
	if sim != null:
		var p := sim.player(team)
		if p != null:
			v.add_child(UIK.label(Loc.t("Damage dealt %d  ·  Ultimates %d") % [int(p.damage_dealt), p.ults_used], 24, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER))
	if role != "local" and not survival:
		rank_panel = Widgets.RankPanel.new()
		v.add_child(rank_panel)
		if not cfg.get("ranked", false): rank_panel.state = "unranked"
		elif not rank_info.is_empty(): rank_panel.show_info(rank_info)
		elif rank_fail != "": rank_panel.fail(rank_fail)
	v.add_child(UIK.spacer(20))
	if role == "local":
		v.add_child(UIK.button("PLAY AGAIN", func(): m.go("match", _fresh_cfg(), false), 96, UIK.CYAN))
		v.add_child(UIK.button("CHANGE SHIP", func(): m.go("hangar", {}, false), 86))
		v.add_child(UIK.button("MAIN MENU", _to_menu, 86))
	elif cfg.get("matchmade", false):
		var again_mode := str(cfg.mode) if team_battle else "duel"
		v.add_child(UIK.play_button("FIND NEXT MATCH", func(): Net.leave_match(); Net.stop(); m.go("queue", {"mode": again_mode}, false), 100))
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
	var mine: bool = a if team == 0 else b
	var theirs: bool = b if team == 0 else a
	if calib_status != null and is_instance_valid(calib_status):   # no label online: there is no placement step
		calib_status.text = "Both ready!" if a and b else ("Other phone is ready" if theirs else ("Waiting for the other phone…" if mine else ""))
	if a and b and role == "host" and calibrating:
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
	var arrow_alpha := {}      # ship id -> 0..1 fade

	## Off-screen enemy indicator: an arrow on the nearest screen edge pointing straight at the enemy,
	## with the distance. Fades in/out.
	func _enemy_arrows(mt, view: WorldView, vp: Vector2, dt: float) -> void:
		if view.cur.is_empty(): return
		var me := view.my_ship()
		var top: float = mt.TOP_BAR if mt.full_view else 0.0
		top += 70.0        # keep clear of the enemy cards
		var area := Rect2(0, top, vp.x, vp.y - top - mt.strip - 70.0)
		var inner := area.grow(-46.0)
		var xf: Transform2D = view.transform
		var shown := 0
		var seen := {}
		var cands: Array = []
		for id in view.cur.ships:
			var e: Dictionary = view.cur.ships[id]
			if not e.alive or e.team == mt.team or (mt.cfg.mode in ["coop", "survival"] and e.team < 2): continue
			if not e.pos.is_finite(): continue
			var d: float = e.pos.distance_to(me.pos) if not me.is_empty() else 0.0
			cands.append([d, id, e])
		cands.sort_custom(func(a, b): return a[0] < b[0])
		for c in cands:
			if shown >= 3: break
			var id: int = c[1]
			var e: Dictionary = c[2]
			var sp: Vector2 = xf * e.pos
			var off := not area.grow(-10.0).has_point(sp)
			var target := 1.0 if off else 0.0
			var a: float = move_toward(float(arrow_alpha.get(id, 0.0)), target, dt * 5.0)
			arrow_alpha[id] = a
			seen[id] = true
			if a <= 0.01: continue
			shown += 1
			var c0 := inner.get_center()
			var dir := (sp - c0).normalized()
			if dir == Vector2.ZERO: continue
			# intersection of the ray from the centre with the inner rectangle
			var tx := INF; var ty := INF
			if absf(dir.x) > 0.0001: tx = ((inner.end.x if dir.x > 0 else inner.position.x) - c0.x) / dir.x
			if absf(dir.y) > 0.0001: ty = ((inner.end.y if dir.y > 0 else inner.position.y) - c0.y) / dir.y
			var p := c0 + dir * minf(tx, ty)
			var col = Art.palette(int(e.idx), float(e.hue)).glow
			var charging: bool = (e.fl & 1) != 0
			if charging and int(t * 8.0) % 2 == 0: col = Color(1, 0.3, 0.35)
			var pulse := 1.0 + 0.08 * sin(t * 6.0)
			var R := 26.0 * pulse
			draw_circle(p, R + 8.0, Color(0, 0, 0, 0.35 * a))
			draw_circle(p, R, Color(col, 0.22 * a))
			draw_arc(p, R, 0, TAU, 28, Color(col, 0.9 * a), 2.5)
			var tip := p + dir * (R + 16.0)
			var side := dir.orthogonal()
			draw_colored_polygon(PackedVector2Array([tip, p + dir * (R - 2.0) + side * 12.0, p + dir * (R + 4.0), p + dir * (R - 2.0) - side * 12.0]), Color(col, a))
			Art.draw_ship(self, int(e.idx), float(e.hue), p, dir.angle(), 0.55, t, 0, 0.0, a)
			if not me.is_empty():
				var meters := int(e.pos.distance_to(me.pos) / 10.0)
				var s := "%d m" % meters
				var f: Font = UIK.heavy_font
				var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
				var lp := p - dir * (R + 22.0) + Vector2(-w / 2.0, 6)
				draw_string(f, lp, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, 0.85 * a))
		for id in arrow_alpha.keys():
			if not seen.has(id): arrow_alpha.erase(id)
	var ready_flash := 0.0
	var fill_shown := 0.0
	var hp_shown := {}         # ship id -> [shown fraction, draining ghost]
	var card_box: StyleBoxFlat

	## name of a ship's pilot (2v2: by slot, duel: by team)
	func _name_of(mt, e: Dictionary) -> String:
		var nm: Array = mt.cfg.get("names", [])
		var i: int = int(e.id) - 1 if mt.team_battle else int(e.team)
		if i >= 0 and i < nm.size() and str(nm[i]) != "": return str(nm[i])
		return Loc.ship_name(Art.def_for(int(e.idx)))

	## draw `s` so it fits in `max_w`: shrink to `min_sz`, then cut with an ellipsis (never stretched)
	func _fit(p: Vector2, s: String, max_w: float, sz: int, min_sz: int, col: Color) -> void:
		var f: Font = UIK.heavy_font
		var cur := sz
		while cur > min_sz and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, cur).x > max_w: cur -= 1
		var out := s
		while out.length() > 1 and f.get_string_size(out, HORIZONTAL_ALIGNMENT_LEFT, -1, cur).x > max_w:
			out = out.substr(0, out.length() - 2) + "…"
		draw_string(f, p + Vector2(0, 2), out, HORIZONTAL_ALIGNMENT_LEFT, -1, cur, Color(0, 0, 0, 0.4))
		draw_string(f, p, out, HORIZONTAL_ALIGNMENT_LEFT, -1, cur, col)

	## one pilot card: ship icon, name, HP bar with a draining ghost, ultimate state
	func _card(mt, r: Rect2, e: Dictionary, accent: Color, label: String, facing: float, fade: float) -> void:
		if card_box == null:
			card_box = StyleBoxFlat.new()
			card_box.set_corner_radius_all(14)
			card_box.border_width_left = 4
		var alive: bool = e.alive
		card_box.bg_color = Color(0.05, 0.02, 0.12, 0.72 * fade)
		card_box.border_color = Color(accent, 0.95 * fade)
		draw_style_box(card_box, r)
		var h := r.size.y
		var ic := r.position + Vector2(10 + h * 0.42, h / 2.0)
		draw_circle(ic, h * 0.4, Color(accent, 0.14 * fade))
		Art.draw_ship(self, int(e.idx), float(e.hue), ic, facing, 0.42, t, 0, 0.0, fade * (1.0 if alive else 0.35))
		var x0 := r.position.x + 18 + h * 0.84
		var right := r.end.x - 12
		# ultimate state on the right: ring that fills, "ULT" when ready, red blink while charging
		var uf: float = mt.ult_fill(e)
		var uc := Vector2(right - 15, r.position.y + h / 2.0)
		var charging: bool = (int(e.fl) & 1) != 0
		draw_arc(uc, 14, 0, TAU, 24, Color(1, 1, 1, 0.18 * fade), 4.0)
		if alive:
			var ucol: Color = Color(1, 0.3, 0.35) if charging and int(t * 8.0) % 2 == 0 else (UIK.CYAN if uf >= 0.999 else Color("#2a6cff"))
			draw_arc(uc, 14, -PI / 2.0, -PI / 2.0 + TAU * uf, 24, Color(ucol, fade), 4.0)
			if uf >= 0.999 or charging:
				draw_circle(uc, 7.0 + sin(t * 6.0), Color(ucol, 0.8 * fade))
		var text_w := uc.x - 22 - x0
		var name_col := Color(1, 1, 1, fade)
		_fit(Vector2(x0, r.position.y + 22), label, text_w, 19, 13, name_col)
		# the ship model next to the name, only when there is room for it
		var nw: float = UIK.heavy_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		var rest: float = text_w - nw - 10.0
		if rest > 56.0:
			_fit(Vector2(x0 + nw + 10.0, r.position.y + 21), Loc.ship_name(Art.def_for(int(e.idx))).to_upper(), rest, 13, 11, Color(accent, 0.75 * fade))
		# HP bar
		var f: float = clampf(float(e.hp) / maxf(1.0, float(e.mhp)), 0.0, 1.0) if alive else 0.0
		var id := int(e.id)
		var st: Array = hp_shown.get(id, [f, f])
		st[0] = lerpf(st[0], f, 0.3)
		st[1] = maxf(st[0], st[1] - 0.5 * get_process_delta_time()) if st[1] > st[0] else st[0]
		hp_shown[id] = st
		var br := Rect2(x0, r.position.y + h - 22, text_w, 11)
		draw_rect(br, Color(0, 0, 0, 0.55 * fade))
		draw_rect(Rect2(br.position, Vector2(br.size.x * st[1], br.size.y)), Color(1, 1, 1, 0.7 * fade))
		var hc := Color(1.0, 0.25, 0.3).lerp(Color(1.0, 0.85, 0.2), clampf(f * 2.0, 0.0, 1.0)) if f < 0.5 else Color(1.0, 0.85, 0.2).lerp(UIK.GREEN, (f - 0.5) * 2.0)
		draw_rect(Rect2(br.position, Vector2(br.size.x * st[0], br.size.y)), Color(hc, fade))
		if not alive:
			_fit(Vector2(br.position.x, br.position.y - 3), Loc.t("DOWN"), text_w, 14, 11, Color(1, 0.4, 0.45, fade))

	## cards fade when a ship flies under them so they never hide the fight
	func _card_fade(view: WorldView, r: Rect2) -> float:
		var xf: Transform2D = view.transform
		for s in view.cur.ships.values():
			if s.alive and r.grow(30.0).has_point(xf * s.pos): return 0.35
		return 1.0

	## capture mode scoreboard: both teams' points toward the target, the three points' owners, time left
	## connection quality: green / yellow / red with the round-trip time
	func _ping_chip(p: Vector2) -> void:
		var ms := int(Net.rtt_ms)
		var col := UIK.GREEN if ms < 90 else (UIK.GOLD if ms < 180 else Color(1, 0.3, 0.35))
		for k in 3:
			var on := (k == 0) or (k == 1 and ms < 180) or (k == 2 and ms < 90)
			draw_rect(Rect2(p.x + k * 7, p.y - 6 - k * 5, 5, 6 + k * 5), col if on else Color(1, 1, 1, 0.2))
		draw_string(UIK.body_font, Vector2(p.x + 26, p.y), "%d ms" % ms, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(col, 0.9))

	func _capture_bar(mt, snap: Dictionary, vp: Vector2, y: float) -> void:
		var cs: Array = snap.get("cs", [0, 0])
		var mine := float(cs[mt.team])
		var theirs := float(cs[1 - mt.team])
		var w := minf(520.0, vp.x - 230.0)
		var x0 := (vp.x - w) / 2.0 - 20.0
		var half := w / 2.0 - 40.0
		var my_col := UIK.CYAN
		var en_col := Color(1.0, 0.3, 0.38)
		draw_rect(Rect2(x0, y + 22, half, 14), Color(1, 1, 1, 0.1))
		draw_rect(Rect2(x0 + half - half * clampf(mine / TeamPlay.CAP_TARGET, 0, 1), y + 22, half * clampf(mine / TeamPlay.CAP_TARGET, 0, 1), 14), my_col)
		draw_rect(Rect2(x0 + w - half, y + 22, half, 14), Color(1, 1, 1, 0.1))
		draw_rect(Rect2(x0 + w - half, y + 22, half * clampf(theirs / TeamPlay.CAP_TARGET, 0, 1), 14), en_col)
		_text(Vector2(x0 + half / 2.0, y + 18), "%d" % int(mine), 24, my_col)
		_text(Vector2(x0 + w - half / 2.0, y + 18), "%d" % int(theirs), 24, en_col)
		# the three points as seen from this phone (left to right on screen)
		var cps: Array = snap.get("cp", [])
		for i in cps.size():
			var idx: int = i if mt.team == 0 else cps.size() - 1 - i
			var o: int = int(cps[idx][4])
			var c := Vector2(vp.x / 2.0 + (i - 1) * 26.0, y + 30)
			var col: Color = Color(1, 1, 1, 0.35) if o < 0 else (my_col if o == mt.team else en_col)
			draw_circle(c, 10.0, col)
			draw_string(UIK.heavy_font, c + Vector2(-5, 5), "ABC"[idx], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0, 0, 0, 0.8))
		var rt := int(snap.get("rt", 0.0))
		_text(Vector2(vp.x / 2.0, y + 62), "%d:%02d  ·  %s %d" % [rt / 60, rt % 60, Loc.t("TO WIN"), int(TeamPlay.CAP_TARGET)], 18, Color(1, 1, 1, 0.75))

	func _cards(mt, view: WorldView, vp: Vector2, strip_top: float) -> void:
		if view.cur.is_empty(): return
		var md := String(mt.cfg.get("mode", ""))
		if md in ["survival", "coop"]: return
		var me := view.my_ship()
		var my_id: int = int(me.get("id", -1))
		var foes: Array = []
		var allies: Array = []
		var ids: Array = view.cur.ships.keys()
		ids.sort()
		for id in ids:
			var e: Dictionary = view.cur.ships[id]
			if int(e.team) > 1 or int(e.decoy) >= 0 or int(e.idx) < 0 or float(e.mhp) >= 5000.0: continue
			if id == my_id: continue
			if int(e.team) == mt.team: allies.append(e)
			else: foes.append(e)
		var enemy_col := Color(1.0, 0.3, 0.38)
		var h := 58.0
		# --- top: enemies
		if not foes.is_empty():
			var y0: float = (mt.TOP_BAR + 8.0) if mt.full_view else 12.0
			var w: float = minf(340.0, (vp.x - 24.0 - 10.0 * (foes.size() - 1)) / foes.size())
			var x: float = (vp.x - (w * foes.size() + 10.0 * (foes.size() - 1))) / 2.0
			for e in foes:
				var r := Rect2(x, y0, w, h)
				_card(mt, r, e, enemy_col, _name_of(mt, e), PI / 2.0, _card_fade(view, r))
				x += w + 10.0
		# --- bottom: me (+ ally in 2v2)
		if me.is_empty(): return
		var row: Array = [me] + allies
		var bw: float = minf(330.0, (vp.x - 24.0 - 10.0 * (row.size() - 1)) / row.size())
		var bx := 12.0
		var by := strip_top - h - 10.0
		for i in row.size():
			var e: Dictionary = row[i]
			var r := Rect2(bx, by, bw, h)
			var lbl := _name_of(mt, e)
			var acc: Color = UIK.GOLD if i == 0 else UIK.CYAN
			if i > 0: lbl = Loc.t("ALLY") + " · " + lbl
			_card(mt, r, e, acc, lbl, -PI / 2.0, _card_fade(view, r))
			bx += bw + 10.0

	func _process(dt: float) -> void:
		t += dt
		ready_flash = maxf(0.0, ready_flash - dt * 1.5)
		queue_redraw()
	func _pill(r: Rect2, col: Color) -> void:
		var rad := r.size.y / 2.0
		draw_circle(r.position + Vector2(rad, rad), rad, col)
		draw_circle(r.position + Vector2(r.size.x - rad, rad), rad, col)
		draw_rect(Rect2(r.position + Vector2(rad, 0), Vector2(maxf(0.0, r.size.x - rad * 2.0), r.size.y)), col)
	func _text(p: Vector2, s: String, sz: int, col: Color, center := true) -> void:
		var f: Font = UIK.heavy_font
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		var x := p.x - w / 2.0 if center else p.x
		draw_string(f, Vector2(x, p.y + 2), s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Color(0, 0, 0, 0.35))
		draw_string(f, Vector2(x, p.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)
	func _draw() -> void:
		var mt = owner_match
		if mt == null or not is_instance_valid(mt.view): return
		var vp := size
		var view: WorldView = mt.view
		var me := view.my_ship()
		var snap: Dictionary = mt.last_snap
		var strip_top: float = vp.y - mt.strip
		# bottom strip
		draw_rect(Rect2(0, strip_top, vp.x, mt.strip), Color(0.06, 0.02, 0.14, 0.86))
		draw_line(Vector2(0, strip_top), Vector2(vp.x, strip_top), Color(UIK.VIOLET, 0.6), 2.0)
		if mt.full_view:
			draw_rect(Rect2(0, 0, vp.x, mt.TOP_BAR), Color(0.06, 0.02, 0.14, 0.8))
			draw_line(Vector2(0, mt.TOP_BAR), Vector2(vp.x, mt.TOP_BAR), Color(UIK.PINK, 0.45), 2.0)
		# ---- ultimate cooldown bar (blue), bottom of the screen
		if not me.is_empty():
			var fill: float = mt.ult_fill(me)
			fill_shown = lerpf(fill_shown, fill, 0.2) if fill >= fill_shown else fill
			var ch: float = me.ch
			var ready: bool = mt.controls.ult_ready
			var bar_y: float = vp.y - 62.0 if mt.controls.mode == "tilt" or mt.role != "local" else strip_top + 22.0
			var bar_w: float = vp.x - 60.0 if mt.controls.mode == "tilt" or mt.role != "local" else vp.x - 420.0
			var r := Rect2(30, bar_y, bar_w, 26)
			var shake_x = sin(t * 60.0) * 6.0 * mt.ult_denied_t
			r.position.x += shake_x
			_pill(Rect2(r.position - Vector2(3, 3), r.size + Vector2(6, 6)), Color(0, 0, 0, 0.5))
			_pill(r, Color(0.1, 0.12, 0.3))
			var fw := maxf(r.size.y, r.size.x * fill_shown)
			if fill_shown > 0.01:
				var c0 := Color("#2a6cff"); var c1 := Color("#3ee6ff")
				_pill(Rect2(r.position, Vector2(fw, r.size.y)), c0.lerp(c1, fill_shown))
				draw_rect(Rect2(r.position + Vector2(r.size.y / 2.0, 4), Vector2(maxf(0.0, fw - r.size.y), 5)), Color(1, 1, 1, 0.3))
			if ready:
				var pulse := 0.5 + 0.5 * sin(t * 5.0)
				_pill(Rect2(r.position - Vector2(6, 6), r.size + Vector2(12, 12)), Color(UIK.CYAN, 0.12 + 0.12 * pulse + 0.4 * ready_flash))
			if ch > 0.0:
				_pill(Rect2(r.position, Vector2(maxf(r.size.y, r.size.x * ch), r.size.y)), Color(1, 1, 1, 0.55 + 0.3 * sin(t * 20.0) * (1.0 if ch >= 1.0 else 0.0)))
			if mt.ult_denied_t > 0.0:
				_pill(Rect2(r.position - Vector2(4, 4), r.size + Vector2(8, 8)), Color(1, 0.25, 0.35, mt.ult_denied_t * 0.5))
			var label := Loc.t("CHARGING") if ch > 0.0 else (Loc.t("ULTIMATE READY") + "  ·  " + Loc.t("HOLD TO CHARGE") if ready else Loc.t("RECHARGING") + "  %d%%" % int(fill * 100.0))
			_text(Vector2(r.position.x + r.size.x / 2.0, r.position.y - 12), label, 22, Color.WHITE if ready or ch > 0.0 else Color(1, 1, 1, 0.6))
			var def := Art.def_for(int(me.idx))
			_text(Vector2(r.position.x + 4, r.position.y + r.size.y + 26), Loc.ult_name(def.ult.id).to_upper(), 18, Color(UIK.CYAN, 0.8), false)
		_enemy_arrows(mt, view, vp, get_process_delta_time())
		_cards(mt, view, vp, strip_top)
		if snap.is_empty(): return
		if String(snap.md) == "capture":
			_capture_bar(mt, snap, vp, 14.0 if mt.full_view else strip_top + 14.0)
			return
		var info := ""
		match String(snap.md):
			"survival", "coop": info = "%s %d   ·   %d" % [Loc.t("WAVE"), int(snap.wv), int(snap.k)]
			"training": info = Loc.t("TRAINING")
			_: info = "%d   %d:%02d   %d" % [int(snap.sc[mt.team]), int(snap.rt) / 60, int(snap.rt) % 60, int(snap.sc[1 - mt.team])]
		if String(snap.md) == "chaos" and String(snap.cm) != "": info += "   ·   " + Loc.t(mt.CHAOS_NAMES.get(String(snap.cm), String(snap.cm).to_upper()))
		if mt.full_view:
			_text(Vector2(vp.x / 2.0, 60), info, 32, Color.WHITE)
			if Net.rtt_ms > 0 and mt.role != "local":
				_ping_chip(Vector2(16, 34))
		else:
			_text(Vector2(vp.x / 2.0, strip_top + 38), info, 26, Color.WHITE)
			if Net.rtt_ms > 0:
				_text(Vector2(vp.x - 170, strip_top + 38), "%d ms" % int(Net.rtt_ms), 18, Color(1, 1, 1, 0.45), false)
		if t < 6.0 and mt.controls.mode == "tilt" and not mt.calibrating:
			_text(Vector2(vp.x / 2.0, strip_top - 88), Loc.t("TAP = SHOOT   ·   HOLD = ULTIMATE   ·   TILT = FLY"), 20, Color(1, 1, 1, clampf(6.0 - t, 0.0, 1.0) * 0.8))
		if mt.calibrating:
			var xf: Transform2D = view.transform
			var top := xf * Vector2(Sim.W / 2.0, mt.hh)
			var bottom := xf * Vector2(Sim.W / 2.0, mt.hh + (180.0 if mt.team == 0 else -180.0))
			for i in 10:
				if i % 2 == 0: draw_line(top.lerp(bottom, float(i) / 10.0), top.lerp(bottom, float(i + 1) / 10.0), UIK.GOLD, 6.0)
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
