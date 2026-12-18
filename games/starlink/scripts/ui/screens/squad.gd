extends Control
## FRIENDS' ROOM for 2v2 and Territory Control: the host shares a code, up to three friends join from anywhere,
## empty seats are filled by bots. Team A = seats 1–2 (the host and the first friend), team B = seats 3–4.
## The host picks the mode and the bots' level and starts; guests see the seats and wait.

var m: Node
var seats_box: VBoxContainer
var code_l: Label
var info_l: Label
var start_b: Button
var mode_btns := {}
var ai_btns: Array = []

func setup(main: Node, _data: Dictionary) -> void:
	m = main

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pg := UIK.page("FRIENDS' ROOM" if Net.online else "2 VS 2  ·  LAN", _leave)
	add_child(pg[0])
	var v: VBoxContainer = pg[1]
	v.add_theme_constant_override("separation", 14)
	code_l = UIK.title("", 52, UIK.CYAN)
	v.add_child(code_l)
	var hint := UIK.label("Send the code to your friends: ONLINE → JOIN BY CODE. Empty seats are played by bots." if Net.online else "Other phones on this Wi-Fi: 2 PHONES → JOIN A GAME. Empty seats are played by Normal bots.", 22, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(hint)
	var host := Net.role == "host"
	if host:
		var mr := UIK.hbox(12)
		for md in [["team", "TEAM BATTLE 2v2"], ["capture", "TERRITORY CONTROL"]]:
			var b := UIK.button(md[1], func(): Net.set_squad_mode(md[0], int(Net.mm.get("ai", 1))), 80)
			b.toggle_mode = true
			mr.add_child(UIK.expand(b))
			mode_btns[md[0]] = b
		v.add_child(mr)
		var ar := UIK.hbox(10)
		for i in AIBrain.level_count():
			var b2 := UIK.button(["EASY", "NORMAL", "HARD", "EXPERT"][i], func(): Net.set_squad_mode(str(Net.mm.get("mode", "team")), i), 66)
			b2.toggle_mode = true
			ar.add_child(UIK.expand(b2))
			ai_btns.append(b2)
		v.add_child(UIK.label("BOTS", 22, UIK.CYAN, 0, true))
		v.add_child(ar)
	seats_box = UIK.vbox(10)
	v.add_child(seats_box)
	info_l = UIK.label("", 22, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	info_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(info_l)
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	if host:
		start_b = UIK.play_button("START", func(): Net.start_squad(), 104)
		v.add_child(start_b)
	else:
		v.add_child(UIK.label("The host starts the battle.", 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true))
	Net.squad_changed.connect(_refresh)
	Net.squad_event.connect(_on_event)
	Net.rejected.connect(_on_rejected)
	_refresh(Net.squad_info)

func _refresh(info: Dictionary) -> void:
	if not is_instance_valid(seats_box): return
	if Net.online:
		code_l.text = "%s:  %s" % [Loc.t("ROOM CODE"), Net.room_code]
	else:
		code_l.text = "%s:  %s" % [Loc.t("YOUR IP"), Net.my_ip() if Net.role == "host" else "LAN"]
	var mode := str(info.get("mode", "team"))
	for k in mode_btns: mode_btns[k].button_pressed = k == mode
	for i in ai_btns.size(): ai_btns[i].button_pressed = i == int(info.get("ai", 1))
	for c in seats_box.get_children(): c.queue_free()
	var seats: Array = info.get("seats", [{}, {}, {}, {}])
	var humans := 0
	for i in 4:
		if i == 0 or i == 2:
			seats_box.add_child(UIK.label(Loc.t("TEAM A") if i == 0 else Loc.t("TEAM B"), 22, UIK.CYAN if i == 0 else UIK.PINK, 0, true))
		var st: Dictionary = seats[i] if i < seats.size() else {}
		var row := UIK.hbox(12)
		var nm := UIK.label(str(st.name) if not st.is_empty() else Loc.t("CPU (bot)"), 26, Color.WHITE if not st.is_empty() else UIK.DIM, 0, true)
		nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		nm.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(UIK.expand(nm))
		if not st.is_empty():
			humans += 1
			var sl := UIK.label(Loc.ship_name(ShipDB.get_ship(int(st.ship))), 22, UIK.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
			sl.autowrap_mode = TextServer.AUTOWRAP_OFF
			row.add_child(sl)
		seats_box.add_child(UIK.panel(row))
	info_l.text = Loc.t("Friends' rooms are not ranked.") + "  " + (Loc.t("Players: %d / 4") % humans)

func _on_event(text: String) -> void:
	m.toast(text, UIK.GOLD, 2.5)

func _on_rejected(reason: String) -> void:
	m.toast(Loc.t(reason), UIK.PINK, 3.5)
	m.go("online" if Net.online else "lan", {}, false)

func _leave() -> void:
	var was_online := Net.online
	Net.stop()
	m.go("online" if was_online else "lan", {}, false)

func on_back() -> bool:
	_leave()
	return true
