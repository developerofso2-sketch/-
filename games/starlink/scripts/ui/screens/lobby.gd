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
var ranked_btn: Button
var copy_btn: Button
var was_online := false
const MODES := ["duel", "chaos", "coop"]
const MODE_NAMES := {"duel": "DUEL", "chaos": "CHAOS", "coop": "CO-OP"}

func setup(main: Node, _data: Dictionary) -> void:
	m = main
	was_online = Net.online
	my_ship = int(Game.settings.ship)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if Net.role == "":            # came back from ship select after the connection was closed
		m.go.call_deferred("menu", {}, false)
		return
	var pg := UIK.page("LOBBY", _leave)
	add_child(pg[0])
	var v: VBoxContainer = pg[1]
	var host := Net.role == "host"
	var top := UIK.hbox(10)
	ip_l = UIK.title("", 30, UIK.CYAN)
	top.add_child(UIK.expand(ip_l))
	copy_btn = UIK.button("COPY", func(): DisplayServer.clipboard_set(str(Net.room_code)); m.toast(Loc.t("Copied")), 64)
	copy_btn.custom_minimum_size = Vector2(150, 64)
	copy_btn.visible = false
	top.add_child(copy_btn)
	v.add_child(top)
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
	v.add_child(UIK.button("SELECT SHIP_BIG", _select_ship, 92, UIK.GOLD))
	ranked_btn = UIK.button("RANKED MATCH", _toggle_ranked, 70)
	ranked_btn.toggle_mode = true
	ranked_btn.disabled = not host
	v.add_child(ranked_btn)
	var mr := UIK.hbox(10)
	for md in MODES:
		var b := UIK.button(MODE_NAMES[md], func(): _mode(md), 72)
		b.toggle_mode = true
		b.disabled = not host
		mode_btns[md] = b
		mr.add_child(UIK.expand(b))
	v.add_child(mr)
	if host and not Net.online:
		# 2v2 for up to four phones on this Wi-Fi; empty seats are taken by Normal bots
		var sq := UIK.button("2 VS 2  ·  UP TO 4 PHONES", _to_squad, 72, UIK.PINK)
		v.add_child(sq)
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
	Net.squad_changed.connect(_on_squad)
	Net.peer_lost.connect(_on_lost)
	Net.rejected.connect(_on_lost)
	Net.select(my_ship, Game.hue_for(my_ship), false)
	_refresh(Net.lobby)
	if not Net.squad_info.is_empty() and Net.role == "client":
		_on_squad.call_deferred(Net.squad_info)

func _to_squad() -> void:
	Sfx.ui("select")
	Net.lan_to_squad()
	m.go("squad", {}, false)

## the code belonged to a friends' 2v2 room: show its seats instead
func _on_squad(_info: Dictionary) -> void:
	m.go("squad", {}, false)

func _on_lost(r: String) -> void:
	m.toast(r, UIK.PINK)
	m.go("online" if was_online else "lan", {}, false)

func _refresh(l: Dictionary) -> void:
	if not is_inside_tree(): return
	var host := Net.role == "host"
	if Net.online:
		ip_l.text = Loc.t("ROOM CODE") + ":  " + str(Net.room_code)
		if copy_btn: copy_btn.visible = true
	else:
		ip_l.text = (Loc.t("YOUR IP") + ":  " + Net.my_ip()) if host else ""
	if host and Net.client_id == 0:
		info_l.text = Loc.t("Send this code to your friend: ONLINE → JOIN BY CODE") if Net.online else Loc.t("Waiting for a player…")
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
			c[2].text = Loc.ship_name(ShipDB.get_ship(int(who.ship)))
			c[3].text = Loc.t("READY") if who.ready else Loc.t("not ready")
			c[3].add_theme_color_override("font_color", UIK.GREEN if who.ready else UIK.DIM)
	var md: String = l.get("mode", "duel")
	for k in mode_btns: mode_btns[k].button_pressed = k == md
	arena_l.text = Loc.t(ArenaDB.get_arena(int(l.get("arena", 0))).name)
	if ranked_btn:
		ranked_btn.button_pressed = bool(l.get("ranked", true)) and md == "duel"
		ranked_btn.disabled = Net.role != "host" or md != "duel"
	if start_btn: start_btn.disabled = not Net.both_ready()

func _select_ship() -> void:
	my_ready = false
	Net.select(my_ship, Game.hue_for(my_ship), false)
	m.go("shipselect")

func _toggle_ranked() -> void:
	Net.set_ranked(ranked_btn.button_pressed)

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
	var was_online := Net.online
	Net.stop()
	m.go("online" if was_online else "lan", {}, false)

func on_back() -> bool:
	_leave()
	return true
