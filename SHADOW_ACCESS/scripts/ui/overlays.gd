class_name Overlays
extends Control
## Modal screens drawn over the game: dialogue, document reader, inventory, pause,
## settings, intro brief, caught and mission-complete screens. While one is open the
## game tree is paused (this node keeps processing).

signal closed

var world: Node
var _stack: Array[Control] = []
var _dialog_npc: Node = null
var _dialog_def: Dictionary = {}


func _ready() -> void:
	UiTheme.full_rect(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UiTheme.get_theme()
	Events.dialogue_requested.connect(open_dialogue)
	Events.document_read.connect(open_reader)


func is_open() -> bool:
	return not _stack.is_empty()


func _push(c: Control) -> void:
	_stack.append(c)
	add_child(c)
	get_tree().paused = true
	Sfx.play_ui("ui_open", -10.0)
	if world and world.touch:
		world.touch.release_all()


func pop() -> void:
	if _stack.is_empty():
		return
	var c: Control = _stack.pop_back()
	c.queue_free()
	if _stack.is_empty():
		get_tree().paused = false
		Sfx.play_ui("ui_close", -12.0)
		closed.emit()


func close_all() -> void:
	while not _stack.is_empty():
		var c: Control = _stack.pop_back()
		c.queue_free()
	get_tree().paused = false


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause") and is_open():
		if _dialog_npc == null:
			pop()
			get_viewport().set_input_as_handled()


# --------------------------------------------------------------- helpers
func _screen(width: float = 760.0, dim: float = 0.7) -> Array:
	var root := Control.new()
	UiTheme.full_rect(root)
	root.add_child(UiTheme.dim_bg(dim))
	var center := CenterContainer.new()
	UiTheme.full_rect(center)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(width, 0)
	panel.add_theme_stylebox_override("panel", UiTheme.box(Color(0.045, 0.05, 0.065, 0.97), 16, UiTheme.LINE, 1, 30))
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	return [root, v]


func _accent_line(v: Container) -> void:
	var r := ColorRect.new()
	r.color = UiTheme.ACCENT
	r.custom_minimum_size = Vector2(56, 3)
	var h := HBoxContainer.new()
	h.add_child(r)
	v.add_child(h)


func _body(text: String, size: int = 21, col: Color = UiTheme.TEXT) -> Label:
	var l := UiTheme.label(text, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(600, 0)
	return l


# --------------------------------------------------------------- reader
func open_reader(title_text: String, body_text: String) -> void:
	var s := _screen(780)
	var v: VBoxContainer = s[1]
	v.add_child(UiTheme.title(title_text, 30))
	_accent_line(v)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(700, 260)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var l := _body(body_text, 21)
	l.custom_minimum_size = Vector2(680, 0)
	scroll.add_child(l)
	v.add_child(scroll)
	v.add_child(UiTheme.button(Loc.t("inv_close"), pop, 260))
	_push(s[0])


# --------------------------------------------------------------- dialogue
func open_dialogue(npc: Node, dialog_id: String) -> void:
	_dialog_npc = npc
	_dialog_def = GameData.dialogues.get(dialog_id, {})
	var start := str(_dialog_def.get("start", "a"))
	for cond in _dialog_def.get("start_if", []):
		if cond.has("if_outfit") and GameState.outfit == cond["if_outfit"]:
			start = str(cond["node"])
			break
	var root := Control.new()
	UiTheme.full_rect(root)
	var dim := UiTheme.dim_bg(0.25)
	root.add_child(dim)
	_push(root)
	_show_dialog_node(root, start)


func _show_dialog_node(root: Control, node_id: String) -> void:
	for c in root.get_children():
		if c is PanelContainer:
			c.queue_free()
	if node_id == "" or not _dialog_def.get("nodes", {}).has(node_id):
		_end_dialogue()
		return
	var node: Dictionary = _dialog_def["nodes"][node_id]
	for eff in node.get("effects", []):
		_apply_effect(eff)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel.custom_minimum_size = Vector2(900, 0)
	panel.position = Vector2(-450, -40)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.add_theme_stylebox_override("panel", UiTheme.box(Color(0.04, 0.045, 0.06, 0.95), 16, UiTheme.LINE, 1, 26))
	root.add_child(panel)
	var v := VBoxContainer.new()
	panel.add_child(v)
	var npc_name: String = _dialog_npc.get("display_name") if _dialog_npc else ""
	var role_key := "role_" + str(_dialog_npc.get("role_id")) if _dialog_npc else ""
	var head := UiTheme.label("%s  ·  %s" % [npc_name, Loc.t(role_key)], 18, UiTheme.ACCENT, true)
	v.add_child(head)
	var text := _body(Loc.t(str(node.get("text", ""))), 23)
	text.custom_minimum_size = Vector2(840, 0)
	v.add_child(text)
	var choices := HBoxContainer.new()
	choices.alignment = BoxContainer.ALIGNMENT_END
	choices.add_theme_constant_override("separation", 12)
	var vchoices := VBoxContainer.new()
	vchoices.add_theme_constant_override("separation", 8)
	v.add_child(vchoices)
	for ch in node.get("choices", []):
		if ch.has("if_item") and not GameState.has_item(ch["if_item"]):
			continue
		if ch.has("if_not_item") and GameState.has_item(ch["if_not_item"]):
			continue
		if ch.has("if_flag") and not GameState.has_flag(str(ch["if_flag"])):
			continue
		var nxt := str(ch.get("next", ""))
		var b := UiTheme.button("›  " + Loc.t(str(ch.get("text", ""))), func(): _show_dialog_node(root, nxt), 840)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(840, 58)
		vchoices.add_child(b)


func _apply_effect(eff: Dictionary) -> void:
	if eff.has("flag"):
		GameState.set_flag(str(eff["flag"]))
	if eff.has("item") and not GameState.has_item(str(eff["item"])):
		GameState.add_item(str(eff["item"]))
		Sfx.play_ui("pickup")
		Events.toast(Loc.t("msg_got_item", [Loc.t(GameData.item(str(eff["item"])).get("name_key", ""))]), "item")
	if eff.has("walk_away") and _dialog_npc and _dialog_npc is NPC:
		# the person leaves through the given waypoint and stays there
		(_dialog_npc as NPC).routine = [{"at": str(eff["walk_away"]), "do": "idle", "wait": 9999.0}]
		(_dialog_npc as NPC).step_i = 0
		(_dialog_npc as NPC).call_deferred("_go_to_step")
	if eff.has("suspicion") and _dialog_npc and _dialog_npc is NPC:
		var n: NPC = _dialog_npc
		n.suspicion = minf(n.suspicion + float(eff["suspicion"]), 2.4)
		n.reason = Suspicion.R_ENFORCER
		n.last_known = world.player.global_position if world else n.global_position


func _end_dialogue() -> void:
	var n := _dialog_npc
	_dialog_npc = null
	pop()
	if n and is_instance_valid(n) and n.has_method("end_dialog"):
		n.end_dialog()
		if n is NPC:
			(n as NPC)._on_suspicion_changed()


# --------------------------------------------------------------- inventory
func open_inventory() -> void:
	var s := _screen(980)
	var v: VBoxContainer = s[1]
	v.add_child(UiTheme.title(Loc.t("inv_title"), 30))
	_accent_line(v)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 22)
	v.add_child(hb)
	var list_scroll := ScrollContainer.new()
	list_scroll.custom_minimum_size = Vector2(400, 340)
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hb.add_child(list_scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	list_scroll.add_child(list)
	var detail := VBoxContainer.new()
	detail.custom_minimum_size = Vector2(500, 340)
	detail.add_theme_constant_override("separation", 10)
	hb.add_child(detail)
	var show_item := func(id: String) -> void:
		for c in detail.get_children():
			c.queue_free()
		var it := GameData.item(id)
		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 14)
		head.add_child(ItemIcon.new().setup(id, 72))
		var tv := VBoxContainer.new()
		tv.add_child(UiTheme.label(Loc.t("inv_cat_" + str(it.get("category", "clues"))).to_upper(), 13, UiTheme.MUTED, true))
		tv.add_child(UiTheme.label(Loc.t(it.get("name_key", id)), 24, UiTheme.TEXT, true))
		head.add_child(tv)
		detail.add_child(head)
		var d := _body(Loc.t(it.get("desc_key", "")), 17, UiTheme.MUTED)
		d.custom_minimum_size = Vector2(480, 0)
		detail.add_child(d)
		if it.has("outfit"):
			var od := GameData.outfit(str(it["outfit"]))
			var zn: Array = []
			for z in od.get("zones", []):
				zn.append(Loc.t("zone_" + str(z).to_lower()))
			detail.add_child(UiTheme.label(Loc.t("detail_access", [", ".join(zn)]), 16, UiTheme.OK))
		var opens: Array = it.get("opens", [])
		if not opens.is_empty():
			var names: Array = []
			for o in opens:
				names.append(Loc.t("lock_" + str(o)))
			detail.add_child(UiTheme.label(Loc.t("inv_opens", [", ".join(names)]), 16, UiTheme.OK))
		var grants: Array = it.get("grants_zones", [])
		if not grants.is_empty():
			var gn: Array = []
			for g in grants:
				gn.append(Loc.t("zone_" + str(g).to_lower()))
			detail.add_child(UiTheme.label(Loc.t("inv_grants", [", ".join(gn)]), 16, UiTheme.OK))
		var actions := HBoxContainer.new()
		detail.add_child(actions)
		if str(it.get("category", "")) == "weapons" and GameData.weapons.has(id):
			var wd: Dictionary = GameData.weapon(id)
			var pair: Array = GameState._ammo_pair(id)
			detail.add_child(UiTheme.label(Loc.t("inv_ammo", ["%d / %d" % [pair[0], pair[1]]]), 16, UiTheme.TEXT))
			var rpm := int(round(60.0 / maxf(float(wd.get("interval", 0.3)), 0.01)))
			detail.add_child(UiTheme.label(Loc.t("inv_stats", [int(wd.get("damage", 0)) * int(wd.get("pellets", 1)), rpm, int(wd.get("range", 0)), int(wd.get("noise", 0))]), 15, UiTheme.MUTED))
			var tags: Array = []
			if bool(wd.get("suppressor", false)):
				tags.append(Loc.t("inv_tag_silenced"))
			if bool(wd.get("auto", false)):
				tags.append(Loc.t("inv_tag_auto"))
			if bool(wd.get("scope", false)):
				tags.append(Loc.t("inv_tag_scope"))
			if int(wd.get("pellets", 1)) > 1:
				tags.append(Loc.t("inv_tag_spread"))
			if not tags.is_empty():
				detail.add_child(UiTheme.label(" · ".join(tags), 15, UiTheme.ACCENT, true))
			if world and world.player:
				var is_current: bool = world.player.weapon.wid == id
				if is_current and GameState.weapon_drawn:
					actions.add_child(UiTheme.button(Loc.t("inv_holster"), func():
						close_all()
						world.player.toggle_weapon(), 260))
				else:
					actions.add_child(UiTheme.button(Loc.t("inv_equip"), func():
						close_all()
						world.player.select_weapon(id)
						if not GameState.weapon_drawn:
							world.player.toggle_weapon(), 260))
				if is_current:
					actions.add_child(UiTheme.label("  " + Loc.t("inv_active"), 16, UiTheme.ACCENT, true))
		if str(it.get("category", "")) == "tools":
			if id == "coin":
				detail.add_child(UiTheme.label(Loc.t("inv_count", [GameState.coins]), 16, UiTheme.TEXT))
				if GameState.active_tool == "coin":
					actions.add_child(UiTheme.label(Loc.t("inv_active"), 16, UiTheme.ACCENT, true))
				else:
					actions.add_child(UiTheme.button(Loc.t("inv_select_tool"), func():
						GameState.active_tool = "coin"
						if world and world.player and world.player.weapon:
							world.player.weapon.holster()
						close_all(), 260))
			elif id == "fiber_wire":
				detail.add_child(UiTheme.label(Loc.t("inv_wire_how"), 15, UiTheme.OK))
		if it.has("outfit"):
			var oid := str(it["outfit"])
			if GameState.outfit != oid:
				actions.add_child(UiTheme.button(Loc.t("inv_wear"), func():
					close_all()
					world.player.wear_outfit(oid), 260))
			else:
				actions.add_child(UiTheme.label(Loc.t("inv_worn"), 16, UiTheme.ACCENT, true))
		if it.has("read_key"):
			var rk := str(it["read_key"])
			var title_t := Loc.t(it.get("name_key", id))
			actions.add_child(UiTheme.button(Loc.t("inv_read"), func(): open_reader(title_t, Loc.t(rk)), 220))
	# current disguise
	var o := GameData.outfit(GameState.outfit)
	list.add_child(UiTheme.label(Loc.t("hud_disguise", [Loc.t(o.get("name_key", ""))]), 17, UiTheme.ACCENT, true))
	var first := ""
	if GameState.items.is_empty():
		list.add_child(UiTheme.label(Loc.t("inv_empty"), 18, UiTheme.MUTED))
	for cat in ["weapons", "tools", "clothes", "mission", "passes", "keys", "documents", "clues"]:
		var ids: Array = []
		for id in GameState.items:
			if GameData.item(str(id)).get("category", "") == cat:
				ids.append(str(id))
		if ids.is_empty():
			continue
		list.add_child(UiTheme.label(Loc.t("inv_cat_" + cat).to_upper(), 13, UiTheme.MUTED, true))
		for id in ids:
			if first == "":
				first = id
			var row := HBoxContainer.new()
			row.add_child(ItemIcon.new().setup(id, 40))
			var b := UiTheme.button(Loc.t(GameData.item(id).get("name_key", id)), func(): show_item.call(id), 330)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.custom_minimum_size = Vector2(330, 46)
			row.add_child(b)
			list.add_child(row)
	if first != "":
		show_item.call(first)
	v.add_child(UiTheme.button(Loc.t("inv_close"), pop, 260))
	_push(s[0])


# --------------------------------------------------------------- tasks
func open_tasks() -> void:
	if world == null or world.mission == null:
		return
	var m: Mission = world.mission
	var s := _screen(900)
	var v: VBoxContainer = s[1]
	v.add_child(UiTheme.label(Loc.t(str(m.data.get("location_key", "loc_m1"))).to_upper(), 15, UiTheme.ACCENT, true))
	v.add_child(UiTheme.title(Loc.t(str(m.data.get("title_key", "mission_title"))), 32))
	_accent_line(v)
	var rec := m.recommended()
	if rec != "":
		var ro := m.objective_def(rec)
		v.add_child(UiTheme.label(Loc.t("tasks_next", [Loc.t(ro.get("title_key", ""))]), 19, UiTheme.TEXT, true))
		v.add_child(_body(Loc.t(ro.get("desc_key", "")), 16, UiTheme.MUTED))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(820, 250)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	v.add_child(scroll)
	for section in [["tasks_main", true], ["tasks_optional", false]]:
		list.add_child(UiTheme.label(Loc.t(section[0]).to_upper(), 14, UiTheme.MUTED, true))
		for o in m.objectives:
			if bool(o.get("main", false)) != section[1]:
				continue
			var st := m.state_of(o["id"])
			var mark := "○"
			var col := UiTheme.TEXT
			match st:
				Mission.State.COMPLETED:
					mark = "✓"
					col = UiTheme.OK
				Mission.State.FAILED:
					mark = "✕"
					col = UiTheme.DANGER
				Mission.State.LOCKED:
					mark = "·"
					col = UiTheme.MUTED
			var l := UiTheme.label("%s  %s" % [mark, Loc.t(o.get("title_key", ""))], 18, col, st == Mission.State.ACTIVE)
			list.add_child(l)
			if st == Mission.State.ACTIVE:
				var d := _body(Loc.t(o.get("desc_key", "")), 15, UiTheme.MUTED)
				d.custom_minimum_size = Vector2(760, 0)
				list.add_child(d)
	v.add_child(UiTheme.button(Loc.t("inv_close"), pop, 260))
	_push(s[0])


# --------------------------------------------------------------- pause
func open_pause() -> void:
	var s := _screen(520)
	var v: VBoxContainer = s[1]
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(UiTheme.title(Loc.t("pause_title"), 34))
	_accent_line(v)
	var m: Mission = world.mission if world else null
	if m:
		v.add_child(UiTheme.label(Loc.t(str(m.data.get("title_key", "mission_title"))) + " · " + Loc.t("hud_time", ["%d:%02d" % [int(GameState.mission_time) / 60, int(GameState.mission_time) % 60]]), 18, UiTheme.MUTED))
	v.add_child(UiTheme.button(Loc.t("pause_resume"), pop, 440))
	v.add_child(UiTheme.button(Loc.t("tasks_title"), open_tasks, 440))
	v.add_child(UiTheme.button(Loc.t("pause_checkpoint"), func(): close_all(); world.load_checkpoint(), 440))
	v.add_child(UiTheme.button(Loc.t("pause_restart"), func(): close_all(); world.restart_mission(), 440))
	v.add_child(UiTheme.button(Loc.t("pause_settings"), open_settings, 440))
	v.add_child(UiTheme.button(Loc.t("pause_quit"), func(): close_all(); world.quit_to_menu(), 440))
	_push(s[0])


# --------------------------------------------------------------- settings
func open_settings() -> void:
	var s := _screen(900, 0.8)
	var v: VBoxContainer = s[1]
	v.add_child(UiTheme.title(Loc.t("set_title"), 32))
	_accent_line(v)
	v.add_child(SettingsPanel.build())
	v.add_child(UiTheme.button(Loc.t("menu_back"), pop, 260))
	_push(s[0])


# --------------------------------------------------------------- intro / caught / end
func open_intro() -> void:
	var s := _screen(860, 0.85)
	var v: VBoxContainer = s[1]
	var md: Dictionary = world.mission.data if world and world.mission else {}
	var num := int(Campaign.mission_def(str(md.get("id", ""))).get("number", 1))
	v.add_child(UiTheme.label(Loc.t("campaign_mission_n", [num]).to_upper() + " · " + Loc.t(str(md.get("location_key", "loc_m1"))), 16, UiTheme.ACCENT, true))
	v.add_child(UiTheme.title(Loc.t(str(md.get("intro_title_key", "intro_title"))), 40))
	_accent_line(v)
	var body := Loc.t(str(md.get("intro_body_key", "intro_body")))
	# consequences of earlier missions change the brief
	for variant in md.get("intro_variants", []):
		var ok := true
		for k in variant.get("if_campaign", {}).keys():
			if Campaign.flag(k, null) != variant["if_campaign"][k]:
				ok = false
		if ok:
			body += "\n\n" + Loc.t(str(variant["key"]))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(800, 230)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var bl := _body(body, 20)
	bl.custom_minimum_size = Vector2(780, 0)
	sc.add_child(bl)
	v.add_child(sc)
	v.add_child(_body(Loc.t("intro_controls"), 17, UiTheme.MUTED))
	v.add_child(UiTheme.button(Loc.t("intro_start"), pop, 340))
	_push(s[0])


func open_caught(by_name: String) -> void:
	close_all()
	var s := _screen(640, 0.8)
	var v: VBoxContainer = s[1]
	v.add_child(UiTheme.title(Loc.t("caught_title"), 38))
	var line := ColorRect.new()
	line.color = UiTheme.DANGER
	line.custom_minimum_size = Vector2(56, 3)
	var hl := HBoxContainer.new()
	hl.add_child(line)
	v.add_child(hl)
	v.add_child(_body(Loc.t("caught_body", [by_name]), 21))
	v.add_child(UiTheme.button(Loc.t("caught_load"), func(): close_all(); world.load_checkpoint(), 420))
	v.add_child(UiTheme.button(Loc.t("caught_restart"), func(): close_all(); world.restart_mission(), 420))
	v.add_child(UiTheme.button(Loc.t("pause_quit"), func(): close_all(); world.quit_to_menu(), 420))
	_push(s[0])


func open_end() -> void:
	close_all()
	var m: Mission = world.mission
	var s := _screen(760, 0.85)
	var v: VBoxContainer = s[1]
	v.add_child(UiTheme.label(Loc.t(str(m.data.get("title_key", "mission_title"))).to_upper(), 16, UiTheme.ACCENT, true))
	v.add_child(UiTheme.title(Loc.t("end_title_ok"), 40))
	_accent_line(v)
	var oc := m.optional_counts()
	var rank := str(GameState.stats.get("rank_override", "")) if GameState.stats.has("rank_override") else Mission.rank_for(GameState.stats, oc.x, GameState.mission_time)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 40)
	grid.add_theme_constant_override("v_separation", 8)
	v.add_child(grid)
	var rows := [
		["end_time", "%d:%02d" % [int(GameState.mission_time) / 60, int(GameState.mission_time) % 60]],
		["end_spotted", str(GameState.stats.get("spotted", 0))],
		["end_alarms", str(GameState.stats.get("alarms", 0))],
		["end_targets", str(GameState.stats.get("target_kills", 0) + GameState.stats.get("accidents", 0))],
		["end_collateral", str(maxi(0, int(GameState.stats.get("kills", 0)) - int(GameState.stats.get("target_kills", 0))))],
		["end_accidents", str(GameState.stats.get("accidents", 0))],
		["end_takedowns", str(GameState.stats.get("takedowns", 0))],
		["end_shots", "%d · %d %s" % [int(GameState.stats.get("shots", 0)), int(GameState.stats.get("headshots", 0)), Loc.t("end_heads")]],
		["end_longest", Loc.t("end_metres", [int(GameState.stats.get("longest_kill", 0))])],
		["end_outfits", str(GameState.stats.get("outfit_changes", 0))],
		["end_optional", "%d / %d" % [oc.x, oc.y]],
		["end_exit", Loc.t("room_" + m.exit_used) if m.exit_used != "" else "—"],
	]
	for r in rows:
		grid.add_child(UiTheme.label(Loc.t(r[0]), 19, UiTheme.MUTED))
		grid.add_child(UiTheme.label(r[1], 19, UiTheme.TEXT, true))
	var rk := HBoxContainer.new()
	rk.add_child(UiTheme.label(Loc.t("end_rank") + ":", 22, UiTheme.MUTED))
	var rl := UiTheme.title(Loc.t(rank), 34)
	rl.add_theme_color_override("font_color", UiTheme.ACCENT)
	rk.add_child(rl)
	v.add_child(rk)
	var deb: Dictionary = m.data.get("debrief", {})
	var hb := HBoxContainer.new()
	var next_id := Campaign.next_after(str(m.data.get("id", "")))
	var add_buttons := func() -> void:
		hb.add_child(UiTheme.button(Loc.t("end_retry"), func(): close_all(); world.restart_mission(), 240))
		if next_id != "" and Campaign.is_unlocked(next_id):
			hb.add_child(UiTheme.button(Loc.t("end_next"), func(): close_all(); world.start_next(next_id), 280))
		hb.add_child(UiTheme.button(Loc.t("end_menu"), func(): close_all(); world.quit_to_menu(), 240))
	if not deb.is_empty():
		v.add_child(UiTheme.label(Loc.t(str(deb.get("title_key", ""))).to_upper(), 16, UiTheme.ACCENT, true))
		v.add_child(_body(Loc.t(str(deb.get("body_key", ""))), 17))
	var choice: Dictionary = deb.get("choice", {})
	if not choice.is_empty() and Campaign.flag(str(choice["flag"]), null) == null:
		var cv := VBoxContainer.new()
		v.add_child(cv)
		for opt in choice.get("options", []):
			var val: String = opt["value"]
			var b := UiTheme.button(Loc.t(str(opt["text_key"])), func():
				Campaign.set_flag(str(choice["flag"]), val)
				for c in cv.get_children():
					c.queue_free()
				cv.add_child(_body(Loc.t(str(opt.get("desc_key", ""))), 16, UiTheme.MUTED))
				add_buttons.call(), 700)
			cv.add_child(b)
	else:
		add_buttons.call()
	v.add_child(hb)
	_push(s[0])
