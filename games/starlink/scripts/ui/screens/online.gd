extends Control
## ONLINE: create a room (get a 5-letter code) or join a friend's room by code. Works over mobile data or any
## Wi-Fi; the STARLINK server only forwards the match between the two phones.

var m: Node
var code_edit: LineEdit
var status_l: Label
var server_l: Label
var busy := false

func setup(main: Node, _data: Dictionary) -> void:
	m = main

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pg := UIK.page("ONLINE", _leave)
	add_child(pg[0])
	var v: VBoxContainer = pg[1]
	server_l = UIK.label("Checking the server…", 22, UIK.DIM)
	v.add_child(server_l)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var outer := v
	v = UIK.vbox(16)
	UIK.expand(v)
	sc.add_child(v)
	outer.add_child(sc)
	# automatic matchmaking
	for mdef in [["duel", "RANKED DUEL 1v1", "Find a random opponent with a similar rating."],
			["team", "TEAM BATTLE 2v2", "Four real players, two teams. Teams are balanced by rating."],
			["capture", "TERRITORY CONTROL", "2v2 for three points on the centre line. Hold them to score."]]:
		var card := Widgets.Card.new()
		card.title = Loc.t(mdef[1])
		card.subtitle = Loc.t(mdef[2])
		card.icon = "join"
		card.cols = {"duel": [Color("#3ee6ff"), Color("#2a9cf0"), Color("#3c4fd6"), Color("#1c2470")],
			"team": [Color("#ffd23f"), Color("#ff8a3d"), Color("#e8305a"), Color("#4d0a2c")],
			"capture": [Color("#7dff9a"), Color("#2fc48a"), Color("#1d7f8c"), Color("#0b3340")]}[mdef[0]]
		card.custom_minimum_size = Vector2(0, 160)
		var md: String = mdef[0]
		card.pressed.connect(func(): Sfx.ui("select"); m.go("queue", {"mode": md}))
		v.add_child(card)
	v.add_child(UIK.spacer(6))
	v.add_child(UIK.label("PLAY WITH A FRIEND", 26, UIK.PINK, 0, true))
	var host := Widgets.Card.new()
	host.title = Loc.t("CREATE ROOM")
	host.subtitle = Loc.t("You get a code. Send it to your friend — they can be anywhere.")
	host.icon = "host"
	host.custom_minimum_size = Vector2(0, 150)
	host.pressed.connect(_create)
	v.add_child(host)
	var sq := Widgets.Card.new()
	sq.title = Loc.t("FRIENDS' ROOM 2v2")
	sq.subtitle = Loc.t("Team Battle or Territory Control with up to three friends. Bots take the empty seats.")
	sq.icon = "host"
	sq.cols = [Color("#7dff9a"), Color("#2fc48a"), Color("#1d7f8c"), Color("#0b3340")]
	sq.custom_minimum_size = Vector2(0, 150)
	sq.pressed.connect(_create_squad)
	v.add_child(sq)
	v.add_child(UIK.spacer(8))
	v.add_child(UIK.label("JOIN BY CODE", 30, Color.WHITE, 0, true))
	code_edit = LineEdit.new()
	code_edit.placeholder_text = "K7F2P"
	code_edit.max_length = 6
	code_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	code_edit.custom_minimum_size = Vector2(0, 110)
	code_edit.add_theme_font_size_override("font_size", 60)
	code_edit.add_theme_font_override("font", UIK.heavy_font)
	code_edit.text = str(Game.settings.get("last_code", ""))
	code_edit.text_changed.connect(func(t):
		var c := Online.clean_code(t)
		if c != t:
			code_edit.text = c
			code_edit.caret_column = c.length())
	code_edit.text_submitted.connect(func(_t): _join())
	v.add_child(code_edit)
	v.add_child(UIK.play_button("JOIN", _join, 104))
	status_l = UIK.label("", 24, UIK.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(status_l)
	v.add_child(UIK.label("Online works over mobile data or any Wi-Fi. Both phones need the same game version.", 20, Color(1, 1, 1, 0.45)))
	Net.status.connect(_on_status)
	Net.connected.connect(_on_connected)
	Net.squad_changed.connect(_on_squad)
	Net.rejected.connect(_on_rejected)
	Net.lobby_changed.connect(_on_lobby)
	_check()

func _check() -> void:
	var ok: bool = await Online.check_server()
	if not is_inside_tree(): return
	server_l.text = Loc.t("Server: online") if ok else Loc.t("Server unreachable — check the internet connection")
	server_l.add_theme_color_override("font_color", UIK.GREEN if ok else UIK.PINK)
	if ok: Online.register()

func _create() -> void:
	if busy: return
	busy = true
	Sfx.ui("select")
	var err := Net.host_online(Game.settings.name)
	busy = false
	if err != "":
		status_l.text = err; Sfx.ui("error"); return
	m.go("lobby", {}, false)

func _create_squad() -> void:
	if busy: return
	Sfx.ui("select")
	var err := Net.host_squad(Game.settings.name, "team")
	if err != "":
		status_l.text = err; Sfx.ui("error"); return
	m.go("squad", {}, false)

func _join() -> void:
	if busy: return
	var err := Net.join_online(code_edit.text, Game.settings.name)
	if err != "":
		status_l.text = Loc.t(err); Sfx.ui("error"); return
	busy = true
	status_l.text = Loc.t("Joining room") + " " + Net.room_code + "…"

func _on_status(s: String) -> void:
	status_l.text = s

func _on_lobby(_l: Dictionary) -> void:
	pass

func _on_connected() -> void:
	busy = false
	m.go("squad" if not Net.squad_info.is_empty() else "lobby", {}, false)

func _on_squad(_info: Dictionary) -> void:
	busy = false
	m.go("squad", {}, false)

func _on_rejected(r: String) -> void:
	busy = false
	status_l.text = Loc.t(r) if r.find("%") < 0 else r
	Sfx.ui("error")

func _leave() -> void:
	if Net.role != "": Net.stop()
	m.go("play", {}, false)

func on_back() -> bool:
	_leave()
	return true
