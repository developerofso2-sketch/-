extends Control
## Lobby for a two-phone match: both pick ships, host picks mode and arena, both tap READY, host starts.

var m: Node
var cards := []          # [preview, name label, ready label] for host, client
var mode_l: Label
var arena_l: Label
var ready_btn: Button
var start_btn: Button
var info_l: Label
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
	info_l = UIK.label("", 24, UIK.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	v.add_child(info_l)
	var row := UIK.hbox()
	for i in 2:
		var c := UIK.vbox(6)
		var pv := ShipPreview.new()
		pv.custom_minimum_size = Vector2(0, 220)
		pv.sc = 2.2
		var nl := UIK.label("", 28, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		var sl := UIK.label("", 22, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER)
		var rl := UIK.label("", 24, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
		c.add_child(UIK.label("HOST" if i == 0 else "GUEST", 20, UIK.CYAN if i == 0 else UIK.PINK, HORIZONTAL_ALIGNMENT_CENTER, true))
		c.add_child(pv); c.add_child(nl); c.add_child(sl); c.add_child(rl)
		var p := UIK.panel(c)
		row.add_child(UIK.expand(p))
		cards.append([pv, nl, sl, rl])
	v.add_child(row)
	var sr := UIK.hbox()
	sr.add_child(UIK.button("‹", func(): _ship(-1), 80))
	sr.add_child(UIK.expand(UIK.label("YOUR SHIP", 26, UIK.CYAN, HORIZONTAL_ALIGNMENT_CENTER, true)))
	sr.add_child(UIK.button("›", func(): _ship(1), 80))
	v.add_child(sr)
	var mr := UIK.hbox()
	var host := Net.role == "host"
	if host: mr.add_child(UIK.button("‹", func(): _mode(-1), 76))
	mode_l = UIK.label("", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	mr.add_child(UIK.expand(mode_l))
	if host: mr.add_child(UIK.button("›", func(): _mode(1), 76))
	v.add_child(mr)
	var ar := UIK.hbox()
	if host: ar.add_child(UIK.button("‹", func(): _arena(-1), 76))
	arena_l = UIK.label("", 30, UIK.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	ar.add_child(UIK.expand(arena_l))
	if host: ar.add_child(UIK.button("›", func(): _arena(1), 76))
	v.add_child(ar)
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	ready_btn = UIK.button("READY", _toggle_ready, 96, UIK.CYAN)
	v.add_child(ready_btn)
	if host:
		start_btn = UIK.button("START MATCH", _start, 96, UIK.PINK)
		v.add_child(start_btn)
	Net.lobby_changed.connect(_refresh)
	Net.peer_lost.connect(func(r): m.toast(r, UIK.PINK); m.go("lan", {}, false))
	Net.rejected.connect(func(r): m.toast(r, UIK.PINK); m.go("lan", {}, false))
	Net.status.connect(func(s): info_l.text = s if Net.role == "host" and Net.client_id == 0 else info_l.text)
	Net.select(my_ship, Game.hue_for(my_ship), false)
	_refresh(Net.lobby)

func _refresh(l: Dictionary) -> void:
	if not is_inside_tree(): return
	var host := Net.role == "host"
	if host and Net.client_id == 0:
		info_l.text = "Waiting for a player…\nYour IP: %s" % Net.my_ip()
	else:
		info_l.text = "Both tap READY, then the host starts." if host else "Connected. Tap READY."
	for i in 2:
		var who: Dictionary = l.get("host" if i == 0 else "client", {})
		var c: Array = cards[i]
		if who.is_empty():
			c[0].visible = false
			c[1].text = "—"
			c[2].text = "waiting"
			c[3].text = ""
		else:
			c[0].visible = true
			c[0].idx = int(who.ship); c[0].hue = float(who.hue)
			c[1].text = who.name
			c[2].text = ShipDB.get_ship(int(who.ship)).name
			c[3].text = "READY" if who.ready else "not ready"
			c[3].add_theme_color_override("font_color", UIK.CYAN if who.ready else UIK.DIM)
	mode_l.text = "MODE:  " + MODE_NAMES.get(l.get("mode", "duel"), "DUEL")
	arena_l.text = ArenaDB.get_arena(int(l.get("arena", 0))).name
	if start_btn: start_btn.disabled = not Net.both_ready()

func _ship(d: int) -> void:
	my_ship = posmod(my_ship + d, ShipDB.count())
	Game.settings.ship = my_ship
	Game.save()
	Sfx.ui("select")
	my_ready = false
	ready_btn.text = "READY"
	Net.select(my_ship, Game.hue_for(my_ship), false)

func _mode(d: int) -> void:
	var i := MODES.find(Net.lobby.get("mode", "duel"))
	Net.set_mode_arena(MODES[posmod(i + d, MODES.size())], int(Net.lobby.arena))

func _arena(d: int) -> void:
	Net.set_mode_arena(Net.lobby.mode, posmod(int(Net.lobby.arena) + d, ArenaDB.count()))

func _toggle_ready() -> void:
	my_ready = not my_ready
	ready_btn.text = "NOT READY" if my_ready else "READY"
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
