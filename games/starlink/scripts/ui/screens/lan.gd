extends Control
## LOCAL MULTIPLAYER: host a room or join one (auto discovery + manual IP).

var m: Node
var status_l: Label
var list: VBoxContainer
var ip_edit: LineEdit
var name_edit: LineEdit
var searching_l: Label
var t := 0.0

func setup(main: Node, _data: Dictionary) -> void:
	m = main

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pg := UIK.page("2 PHONES", _leave)
	add_child(pg[0])
	var v: VBoxContainer = pg[1]
	v.add_child(UIK.label("Both phones on the same Wi-Fi — or one phone turns on its hotspot and the other connects to it. No internet needed.", 23, UIK.DIM))
	var nr := UIK.hbox()
	var nl := UIK.label("NAME", 24, UIK.CYAN, 0, true)
	nl.autowrap_mode = TextServer.AUTOWRAP_OFF
	nr.add_child(nl)
	name_edit = LineEdit.new()
	name_edit.text = Game.settings.name
	name_edit.max_length = 16
	name_edit.custom_minimum_size = Vector2(0, 76)
	name_edit.text_changed.connect(func(x): Game.settings.name = x if x.strip_edges() != "" else "Pilot")
	nr.add_child(UIK.expand(name_edit))
	v.add_child(nr)
	v.add_child(UIK.button("HOST A GAME", _host, 100, UIK.PINK))
	v.add_child(UIK.spacer(4))
	var jh := UIK.hbox()
	jh.add_child(UIK.expand(UIK.label("JOIN A GAME", 30, UIK.CYAN, 0, true)))
	searching_l = UIK.label("searching", 22, UIK.DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	searching_l.autowrap_mode = TextServer.AUTOWRAP_OFF
	searching_l.custom_minimum_size = Vector2(150, 0)
	jh.add_child(searching_l)
	v.add_child(jh)
	list = UIK.vbox(10)
	var lp := UIK.panel(list)
	lp.custom_minimum_size = Vector2(0, 230)
	v.add_child(lp)
	v.add_child(UIK.label("OR TYPE THE HOST'S IP (shown on the host phone)", 22, UIK.DIM, 0, true))
	var ir := UIK.hbox()
	ip_edit = LineEdit.new()
	ip_edit.placeholder_text = "192.168.1.23"
	ip_edit.text = Game.settings.get("last_ip", "")
	ip_edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER_DECIMAL
	ip_edit.custom_minimum_size = Vector2(0, 80)
	ir.add_child(UIK.expand(ip_edit))
	ir.add_child(UIK.button("CONNECT", func(): _join(ip_edit.text), 80, UIK.CYAN))
	v.add_child(ir)
	status_l = UIK.label("", 24, UIK.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(status_l)
	var help := UIK.label("Can't see the room?  • Keep the host screen open.  • Check both phones are on the same network (not mobile data).  • Some routers block devices from seeing each other (\"guest\" or \"AP isolation\") — use a phone hotspot instead.  • Type the IP by hand.", 20, Color(1, 1, 1, 0.45))
	v.add_child(help)
	Net.status.connect(_on_status)
	Net.hosts_changed.connect(_on_hosts)
	Net.connected.connect(func(): m.go("lobby", {}, false))
	Net.rejected.connect(func(r): status_l.text = r; Sfx.ui("error"))
	Net.start_discovery()
	_on_hosts([])

func _process(dt: float) -> void:
	t += dt
	searching_l.text = "searching" + ".".repeat(int(t * 2.0) % 4)

func _on_status(s: String) -> void:
	status_l.text = s

func _on_hosts(hosts: Array) -> void:
	for c in list.get_children(): c.queue_free()
	if hosts.is_empty():
		list.add_child(UIK.label("No rooms yet. Ask the other player to tap HOST A GAME.", 22, Color(1, 1, 1, 0.4), HORIZONTAL_ALIGNMENT_CENTER))
		return
	for h in hosts:
		var r := UIK.hbox()
		var l := UIK.label("%s\n%s%s" % [h.name, h.ip, "" if h.ok else "  ·  version " + h.v + " (update both!)"], 24, Color.WHITE if h.ok else UIK.PINK)
		r.add_child(UIK.expand(l))
		var b := UIK.button("JOIN", func(): _join(h.ip), 76, UIK.CYAN)
		b.disabled = not h.ok
		r.add_child(b)
		list.add_child(r)

func _host() -> void:
	Net.stop_discovery()
	var err := Net.host(Game.settings.name)
	Game.save()
	if err != "":
		status_l.text = err
		Sfx.ui("error")
		Net.start_discovery()
		return
	m.go("lobby", {}, false)

func _join(ip: String) -> void:
	var err := Net.join(ip, Game.settings.name)
	if err != "":
		status_l.text = err
		Sfx.ui("error")

func _leave() -> void:
	Net.stop()
	m.go("menu", {}, false)

func on_back() -> bool:
	_leave()
	return true

func _exit_tree() -> void:
	if Net.role == "": Net.stop_discovery()
