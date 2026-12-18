extends Control
## Online matchmaking: waits in the server queue for a rated opponent (duel) or three other players (2v2),
## then joins the room the server created and the match starts by itself. Cancel works at any time.

var m: Node
var mode := "duel"
var radar: Widgets.Radar
var title_l: Label
var info_l: Label
var status_l: Label
var cancel_b: Button
var retry_b: Button
var t := 0.0
var phase := "search"     # search, connecting, failed

func setup(main: Node, data: Dictionary) -> void:
	m = main
	mode = str(data.get("mode", "duel"))

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pg := UIK.page({"team": "TEAM BATTLE 2v2", "capture": "TERRITORY CONTROL"}.get(mode, "RANKED DUEL 1v1"), _cancel)
	add_child(pg[0])
	var v: VBoxContainer = pg[1]
	v.add_child(UIK.spacer(30))
	radar = Widgets.Radar.new()
	radar.custom_minimum_size = Vector2(0, 420)
	v.add_child(radar)
	title_l = UIK.title(Loc.t("SEARCHING…"), 44)
	v.add_child(title_l)
	info_l = UIK.label("", 24, UIK.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	info_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(info_l)
	status_l = UIK.label("", 24, UIK.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	status_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(status_l)
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	retry_b = UIK.play_button("SEARCH AGAIN", _start, 100)
	retry_b.visible = false
	v.add_child(retry_b)
	cancel_b = UIK.button("CANCEL", _cancel, 90)
	v.add_child(cancel_b)
	Online.mm_status.connect(_on_status)
	Online.mm_matched.connect(_on_matched)
	Online.mm_failed.connect(_on_failed)
	Net.rejected.connect(_on_net_failed)
	Net.status.connect(_on_net_status)
	_start()

func _start() -> void:
	phase = "search"
	t = 0.0
	retry_b.visible = false
	title_l.text = Loc.t("SEARCHING…")
	status_l.text = ""
	info_l.text = Loc.t("Looking for players with a similar rating") + "  ·  %d RP" % int(Game.settings.get("online_rating", Rank.START))
	radar.blips.clear()
	Online.find_match(mode)

func _process(dt: float) -> void:
	t += dt
	if phase == "search":
		title_l.text = Loc.t("SEARCHING…") + "  %d:%02d" % [int(t) / 60, int(t) % 60]

func _on_status(d: Dictionary) -> void:
	if str(d.get("t", "")) != "status": return
	var n := int(d.get("waiting", 1))
	radar.blips.clear()
	for i in mini(n - 1, 5): radar.blips.append(Vector2.from_angle(0.7 + i * 1.9) * (0.4 + 0.1 * i))
	status_l.text = Loc.t("Players searching") + ": %d  ·  ±%d RP" % [n, int(d.get("window", 100))]

func _on_matched(info: Dictionary) -> void:
	phase = "connecting"
	Sfx.play("connect")
	title_l.text = Loc.t("MATCH FOUND!")
	var names: Array = []
	for p in info.get("players", []): names.append(str(p.name))
	info_l.text = "  ·  ".join(names)
	status_l.text = Loc.t("Connecting…")
	cancel_b.disabled = true
	var err := Net.join_matchmade(info)
	if err != "": _on_net_failed(err)

func _on_net_status(s: String) -> void:
	if phase == "connecting": status_l.text = s

func _on_failed(reason: String) -> void:
	phase = "failed"
	cancel_b.disabled = false
	title_l.text = Loc.t("NO MATCH")
	status_l.text = Loc.t({"timeout": "Nobody with a similar rating is searching right now. Try again in a minute.",
		"replaced": "This account started searching on another screen.",
		"lost": "Lost the connection to the server.", "no connection": "Cannot reach the STARLINK online server. Check the internet connection."}.get(reason, reason))
	retry_b.visible = true
	Sfx.ui("error")

func _on_net_failed(r: String) -> void:
	if phase != "connecting": return
	_on_failed(r)

func _cancel() -> void:
	Online.cancel_search()
	if phase == "connecting" and not Net.in_match: Net.stop()
	m.go("online", {}, false)

func on_back() -> bool:
	_cancel()
	return true

func _exit_tree() -> void:
	if phase == "search": Online.cancel_search()
