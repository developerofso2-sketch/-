extends Control
## Lobby: two pilots face each other (VS), each picks a ship, host picks mode and arena, both READY.

var m: Node
var cards := []          # [preview, name, ship, ready badge] for host, client
var mode_btns := {}
var arena_l: Label
var ready_btn: Button
var start_btn: Button
var info_l: Label
var ip_l: Label
var my_ship := 0
var my_ready := false
const MODES := ["duel", "chaos", "coop"]
const MODE_NAMES := {"duel": "DUEL", "chaos": "CHAOS", "coop": "CO-OP"}

func setup(main: Node, _data: Dictionary) -> void:
	m = main
	my_ship = int(Game.settings.ship)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pg := UIK.page("LOBBY", _leave)
	add_child(pg[0])
	var v: VBoxContainer = pg[1]
	var host := Net.role == "host"
	ip_l = UIK.title("", 30, UIK.CYAN)
	v.add_child(ip_l)
	info_l = UIK.label("", 22, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	info_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(info_l)
	# VS row: guest on top (their ship points down at us), host below — like the real table layout
	var stage := Control.new()
	stage.custom_minimum_size = Vector2(0, 370)
	v.add_child(stage)
	var row := UIK.hbox(44)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.add_child(row)
	for i in 2:
		var c := UIK.vbox(2)
		var pv := ShipPreview.new()
		pv.custom_minimum_size = Vector2(0, 170)
		pv.sc = 2.1
		var nl := UIK.label("?", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		var sl := UIK.label("-", 22, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER)
		var rl := UIK.label("-", 24, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
		for l in [nl, sl, rl]: l.autowrap_mode = TextServer.AUTOWRAP_OFF; l.clip_text = true
		c.add_child(UIK.label("HOST" if i == 0 else "GUEST", 22, UIK.PINK if i == 0 else UIK.CYAN, HORIZONTAL_ALIGNMENT_CENTER, true))
		c.add_child(pv); c.add_child(nl); c.add_child(sl); c.add_child(rl)
		var p := UIK.panel(c)
		UIK.expand(p)
		p.size_flags_vertical = Control.SIZE_EXPAND_FILL
		row.add_child(p)
		cards.append([pv, nl, sl, rl])
	var vs := Widgets.VsBadge.new()
	vs.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	vs.offset_left = -60; vs.offset_right = 60; vs.offset_top = -60; vs.offset_bottom = 60
	stage.add_child(vs)
	var sr := UIK.hbox()
	sr.add_child(UIK.button("‹", func(): _ship(-1), 80))
	sr.add_child(UIK.expand(UIK.label("YOUR SHIP", 28, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)))
	sr.add_child(UIK.button("›", func(): _ship(1), 80))
	v.add_child(sr)
	var mr := UIK.hbox(10)
	for md in MODES:
		var b := UIK.button(MODE_NAMES[md], func(): _mode(md), 72)
		b.toggle_mode = true
		b.disabled = not host
		mode_btns[md] = b
		mr.add_child(UIK.expand(b))
	v.add_child(mr)
	var ar := UIK.hbox()
	if host: ar.add_child(UIK.button("‹", func(): _arena(-1), 72))
	arena_l = UIK.label("", 30, UIK.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	arena_l.autowrap_mode = TextServer.AUTOWRAP_OFF
	ar.add_child(UIK.expand(arena_l))
	if host: ar.add_child(UIK.button("›", func(): _arena(1), 72))
	v.add_child(ar)
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	var br := UIK.hbox(14)
	ready_btn = UIK.button("READY", _toggle_ready, 100, UIK.GOLD)
	br.add_child(UIK.expand(ready_btn))
	if host:
		start_btn = UIK.play_button("START MATCH", _start, 100)
		(start_btn as UIK.ArcadeButton).font_size = 32
		br.add_child(UIK.expand(start_btn))
	v.add_child(br)
	Net.lobby_changed.connect(_refresh)
	Net.peer_lost.connect(_on_lost)
	Net.rejected.connect(_on_lost)
	Net.select(my_ship, Game.hue_for(my_ship), false)
	_refresh(Net.lobby)

func _on_lost(r: String) -> void:
	m.toast(r, UIK.PINK)
	m.go("lan", {}, false)

func _refresh(l: Dictionary) -> void:
	if not is_inside_tree(): return
	var host := Net.role == "host"
	ip_l.text = (Loc.t("YOUR IP") + ":  " + Net.my_ip()) if host else ""
	if host and Net.client_id == 0:
		info_l.text = Loc.t("Waiting for a player…")
	else:
		info_l.text = Loc.t("Both tap READY, then the host starts.") if host else Loc.t("Connected. Tap READY.")
	for i in 2:
		var who: Dictionary = l.get("host" if i == 0 else "client", {})
		var c: Array = cards[i]
		if who.is_empty():
			c[0].visible = false
			c[1].text = "?"
			c[2].text = Loc.t("waiting")
			c[3].text = ""
		else:
			c[0].visible = true
			c[0].idx = int(who.ship); c[0].hue = float(who.hue)
			c[1].text = who.name
			c[2].text = ShipDB.get_ship(int(who.ship)).name
			c[3].text = Loc.t("READY") if who.ready else Loc.t("not ready")
			c[3].add_theme_color_override("font_color", UIK.GREEN if who.ready else UIK.DIM)
	var md: String = l.get("mode", "duel")
	for k in mode_btns: mode_btns[k].button_pressed = k == md
	arena_l.text = ArenaDB.get_arena(int(l.get("arena", 0))).name
	if start_btn: start_btn.disabled = not Net.both_ready()

func _ship(d: int) -> void:
	my_ship = posmod(my_ship + d, ShipDB.count())
	Game.settings.ship = my_ship
	Game.save()
	Sfx.ui("select")
	my_ready = false
	ready_btn.text = Loc.t("READY")
	Net.select(my_ship, Game.hue_for(my_ship), false)

func _mode(md: String) -> void:
	if Net.role != "host": return
	Net.set_mode_arena(md, int(Net.lobby.arena))

func _arena(d: int) -> void:
	Net.set_mode_arena(Net.lobby.mode, posmod(int(Net.lobby.arena) + d, ArenaDB.count()))

func _toggle_ready() -> void:
	my_ready = not my_ready
	ready_btn.text = Loc.t("NOT READY") if my_ready else Loc.t("READY")
	if my_ready: Sfx.ui("ready")
	Net.select(my_ship, Game.hue_for(my_ship), my_ready)

func _start() -> void:
	if not Net.both_ready(): return
	Net.start_match(get_viewport_rect().size, Game.canvas_dpi())

func _leave() -> void:
	Net.stop()
	m.go("lan", {}, false)

func on_back() -> bool:
	_leave()
	return true
