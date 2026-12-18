extends Control
## LOCAL MULTIPLAYER: big HOST / JOIN cards, animated radar with found rooms, manual IP fallback.

var m: Node
var status_l: Label
var list: VBoxContainer
var ip_edit: LineEdit
var radar: Widgets.Radar

func setup(main: Node, _data: Dictionary) -> void:
	m = main

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pg := UIK.page("2 PHONES", _leave)
	add_child(pg[0])
	var v: VBoxContainer = pg[1]
	v.add_child(UIK.label("Both phones on the same Wi-Fi — or one phone turns on its hotspot and the other connects to it. No internet needed.", 22, UIK.DIM))
	var host := Widgets.Card.new()
	host.title = Loc.t("HOST A GAME")
	host.subtitle = Loc.t("Create a room. The other phone will find it.")
	host.icon = "host"
	host.custom_minimum_size = Vector2(0, 170)
	host.pressed.connect(_host)
	v.add_child(host)
	var jr := UIK.hbox(18)
	radar = Widgets.Radar.new()
	radar.custom_minimum_size = Vector2(190, 190)
	jr.add_child(radar)
	var jv := UIK.vbox(10)
	UIK.expand(jv)
	jv.add_child(UIK.label("JOIN A GAME", 32, Color.WHITE, 0, true))
	list = UIK.vbox(10)
	jv.add_child(list)
	jr.add_child(jv)
	v.add_child(UIK.panel(jr))
	v.add_child(UIK.label("OR TYPE THE HOST'S IP", 22, UIK.DIM, 0, true))
	var ir := UIK.hbox()
	ip_edit = LineEdit.new()
	ip_edit.placeholder_text = "192.168.1.23"
	ip_edit.text = Game.settings.get("last_ip", "")
	ip_edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER_DECIMAL
	ip_edit.custom_minimum_size = Vector2(0, 84)
	ir.add_child(UIK.expand(ip_edit))
	var cb := UIK.button("CONNECT", _manual, 84, UIK.GOLD)
	cb.custom_minimum_size = Vector2(230, 84)
	ir.add_child(cb)
	v.add_child(ir)
	status_l = UIK.label("", 24, UIK.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(status_l)
	Net.status.connect(_on_status)
	Net.hosts_changed.connect(_on_hosts)
	Net.connected.connect(_on_connected)
	Net.rejected.connect(_on_rejected)
	Net.start_discovery()
	_on_hosts([])

func _on_status(s: String) -> void:
	status_l.text = s

func _on_connected() -> void:
	m.go("lobby", {}, false)

func _on_rejected(r: String) -> void:
	status_l.text = r
	Sfx.ui("error")

func _on_hosts(hosts: Array) -> void:
	for c in list.get_children(): c.queue_free()
	radar.blips.clear()
	if hosts.is_empty():
		list.add_child(UIK.label("No rooms yet. Ask the other player to tap HOST A GAME.", 21, Color(1, 1, 1, 0.55)))
		return
	var i := 0
	for h in hosts:
		radar.blips.append(Vector2.from_angle(1.3 + i * 2.1))
		i += 1
		var r := UIK.hbox(10)
		var l := UIK.label("%s\n%s" % [h.name, h.ip if h.ok else "v" + h.v + " ≠ v" + Sim.VERSION], 22, Color.WHITE if h.ok else UIK.PINK)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		r.add_child(UIK.expand(l))
		var ip: String = h.ip
		var b := UIK.button("JOIN", func(): _join(ip), 74, UIK.PINK)
		b.custom_minimum_size = Vector2(150, 74)
		b.disabled = not h.ok
		r.add_child(b)
		list.add_child(r)

func _host() -> void:
	Sfx.ui("select")
	Net.stop_discovery()
	var err := Net.host(Game.settings.name)
	Game.save()
	if err != "":
		status_l.text = err
		Sfx.ui("error")
		Net.start_discovery()
		return
	m.go("lobby", {}, false)

func _manual() -> void:
	_join(ip_edit.text)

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
