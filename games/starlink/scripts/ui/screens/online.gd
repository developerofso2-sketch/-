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
	var host := Widgets.Card.new()
	host.title = Loc.t("CREATE ROOM")
	host.subtitle = Loc.t("You get a code. Send it to your friend — they can be anywhere.")
	host.icon = "host"
	host.custom_minimum_size = Vector2(0, 170)
	host.pressed.connect(_create)
	v.add_child(host)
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
	m.go("lobby", {}, false)

func _on_rejected(r: String) -> void:
	busy = false
	status_l.text = Loc.t(r) if r.find("%") < 0 else r
	Sfx.ui("error")

func _leave() -> void:
	if Net.role != "": Net.stop()
	m.go("menu", {}, false)

func on_back() -> bool:
	_leave()
	return true
