extends Control
## SELECT SHIP: scrollable grid of ship cards (picture, name, class, speed / maneuver / hull / damage),
## class filter, details sheet with a live weapon+ultimate preview and colour, CONFIRM returns to the caller
## (menu, start screen or LAN lobby, where the choice is sent to the other phone).

var m: Node
var sel := 0
var grid: GridContainer
var cards: Array = []
var filter := -1
var name_l: Label
var confirm_b: Button
var sheet: Control
var filter_btns: Array = []

const STAT_RANGES := {"speed": [230.0, 480.0], "maneuver": [1300.0, 3800.0], "hull": [65.0, 165.0], "damage": [40.0, 190.0]}

static func stats_of(d: Dictionary) -> Dictionary:
	var w: Dictionary = d.weapon
	var mult := 2.0 if w.kind == "double" else float(w.get("count", 1))
	if w.kind == "burst": mult = float(w.get("burst", 3))
	if w.kind == "twin_alt": mult = 1.0
	var dps: float = float(w.dmg) * float(w.rate) * mult * Balance.WEAPON_DMG
	var out := {"speed": float(d.stats.speed), "maneuver": float(d.stats.accel) * (0.7 + float(d.stats.bank)), "hull": float(d.stats.hp) * Balance.HP, "damage": dps}
	var norm := {}
	for k in out:
		var r: Array = STAT_RANGES[k]
		norm[k] = clampf((out[k] - r[0]) / (r[1] - r[0]), 0.05, 1.0)
	norm.raw = out
	return norm

func setup(main: Node, _data: Dictionary) -> void:
	m = main
	sel = int(Game.settings.ship)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pg := UIK.page("SELECT SHIP_BIG", m.back)
	add_child(pg[0])
	var v: VBoxContainer = pg[1]
	v.add_theme_constant_override("separation", 12)
	var fs := ScrollContainer.new()
	fs.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	fs.custom_minimum_size = Vector2(0, 74)
	var fr := UIK.hbox(10)
	fs.add_child(fr)
	v.add_child(fs)
	var labels := ["ALL"] + Array(ShipDB.CLASSES)
	for i in labels.size():
		var b := UIK.button(labels[i], func(): _filter(i - 1), 62)
		b.custom_minimum_size = Vector2(150 if i > 0 else 100, 62)
		(b as UIK.ArcadeButton).font_size = 22
		b.toggle_mode = true
		b.button_pressed = i == 0
		fr.add_child(b)
		filter_btns.append(b)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	UIK.expand(grid)
	sc.add_child(grid)
	v.add_child(sc)
	for i in ShipDB.count():
		var c := ShipCard.new()
		c.idx = i
		c.custom_minimum_size = Vector2(0, 300)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.pressed.connect(_pick.bind(i))
		grid.add_child(c)
		cards.append(c)
	var bar := UIK.hbox(12)
	name_l = UIK.label("", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
	name_l.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_l.clip_text = true
	bar.add_child(UIK.expand(name_l))
	var db := UIK.button("DETAILS", _open_details, 84)
	db.custom_minimum_size = Vector2(190, 84)
	bar.add_child(db)
	v.add_child(bar)
	confirm_b = UIK.play_button("CONFIRM", _confirm, 104)
	v.add_child(confirm_b)
	_pick(sel, true)
	# scroll so the current ship is visible
	await get_tree().process_frame
	if is_instance_valid(sc) and sel < cards.size():
		sc.scroll_vertical = int(cards[sel].position.y) - 20

func _filter(cls: int) -> void:
	filter = cls
	for i in filter_btns.size(): filter_btns[i].button_pressed = (i - 1) == cls
	for c in cards:
		c.visible = cls < 0 or int(ShipDB.get_ship(c.idx).cls) == cls

func _pick(i: int, silent := false) -> void:
	sel = i
	if not silent: Sfx.ui("select")
	for c in cards: c.selected = c.idx == sel
	var d := ShipDB.get_ship(i)
	name_l.text = "%d · %s" % [i + 1, d.name]

func _confirm() -> void:
	Game.settings.ship = sel
	Game.mark_played(sel)
	Game.save()
	Sfx.ui("ready")
	Diag.event("ui", "ship selected %d %s" % [sel, ShipDB.get_ship(sel).id])
	m.back()

func _open_details() -> void:
	if sheet != null and is_instance_valid(sheet): return
	sheet = ColorRect.new()
	(sheet as ColorRect).color = Color(0.07, 0.03, 0.16, 1.0)
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(sheet)
	var v := UIK.vbox(12)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 30; v.offset_right = -30; v.offset_top = 50; v.offset_bottom = -36
	sheet.add_child(v)
	var d := ShipDB.get_ship(sel)
	var head := UIK.hbox()
	var back := UIK.button("‹", _close_details, 76)
	head.add_child(back)
	var t := UIK.title(d.name, 52)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.add_child(UIK.expand(t))
	var cl := UIK.label(Loc.t(ShipDB.CLASSES[d.cls]), 22, Art.class_color(d.cls), HORIZONTAL_ALIGNMENT_RIGHT, true)
	head.add_child(cl)
	v.add_child(head)
	var lp := LivePreview.new()
	lp.idx = sel
	lp.hue = Game.hue_for(sel)
	lp.custom_minimum_size = Vector2(0, 380)
	v.add_child(UIK.panel(lp))
	v.add_child(UIK.label(d.desc, 22, UIK.DIM))
	var st := stats_of(d)
	for row in [["SPEED", "speed", "%d"], ["MANEUVER", "maneuver", "%d"], ["HULL", "hull", "%d"], ["DAMAGE", "damage", "%d dps"]]:
		var r := UIK.hbox(10)
		var l := UIK.label(row[0], 20, UIK.DIM, 0, true)
		l.custom_minimum_size = Vector2(170, 0)
		r.add_child(l)
		var b := UIK.bar(st[row[1]], Art.palette(sel, Game.hue_for(sel)).glow, 12)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(b)
		var vl := UIK.label(row[2] % int(st.raw[row[1]]) if row[1] != "maneuver" else "%d%%" % int(st[row[1]] * 100.0), 20, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
		vl.custom_minimum_size = Vector2(110, 0)
		r.add_child(vl)
		v.add_child(r)
	var wl := UIK.label(Loc.t("WEAPON") + "  ·  " + str(d.weapon.kind).capitalize().replace("_", " "), 22, Color.WHITE)
	v.add_child(wl)
	var ul := UIK.label(Loc.t("ULTIMATE") + "  ·  %s — %s" % [d.ult.name, d.ult.desc], 22, Color.WHITE)
	ul.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(ul)
	var hr := UIK.hbox()
	var cll := UIK.label("COLOUR", 22, UIK.PINK, 0, true)
	cll.autowrap_mode = TextServer.AUTOWRAP_OFF
	hr.add_child(cll)
	var hs := HSlider.new()
	hs.min_value = -0.5; hs.max_value = 0.5; hs.step = 0.01
	hs.value = Game.hue_for(sel)
	hs.custom_minimum_size = Vector2(0, 54)
	hs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hs.value_changed.connect(func(x):
		Game.settings.hue[sel] = x
		lp.set_ship(sel, x)
		cards[sel].queue_redraw()
		if absf(x) > 0.05: Game.unlock("painter"))
	hs.drag_ended.connect(func(_c): Game.save())
	hr.add_child(hs)
	v.add_child(hr)
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	v.add_child(UIK.play_button("CONFIRM", _confirm, 104))

func _close_details() -> void:
	if sheet: sheet.queue_free()
	sheet = null

func on_back() -> bool:
	if sheet != null and is_instance_valid(sheet):
		_close_details()
		return true
	return false

## one card in the grid (static drawing, redrawn only when the selection changes)
class ShipCard extends BaseButton:
	var idx := 0
	var selected := false:
		set(v):
			if v != selected:
				selected = v
				queue_redraw()
	func _ready() -> void:
		focus_mode = Control.FOCUS_NONE
	func _draw() -> void:
		var d := ShipDB.get_ship(idx)
		var hue := Game.hue_for(idx)
		var pal := Art.palette(idx, hue)
		var r := Rect2(Vector2.ZERO, size)
		var pts := UIK.ArcadeButton._round(r, 18)
		var cols := PackedColorArray()
		for p in pts:
			cols.append(Color("#2a1660").lerp(Color("#140a33"), p.y / maxf(1.0, size.y)))
		draw_polygon(pts, cols)
		draw_circle(Vector2(size.x / 2.0, 104), 70.0, Color(pal.glow, 0.10))
		Art.draw_ship(self, idx, hue, Vector2(size.x / 2.0, 104), -PI / 2, 2.4, 0.0)
		var f: Font = UIK.heavy_font
		draw_string(f, Vector2(14, 34), "%02d" % (idx + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 0.45))
		var cl := Loc.t(ShipDB.CLASSES[d.cls])
		var cw := UIK.body_font.get_string_size(cl, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		draw_string(UIK.body_font, Vector2(size.x - cw - 14, 32), cl, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Art.class_color(d.cls))
		var fs := 28
		while f.get_string_size(d.name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x - 24 and fs > 16: fs -= 2
		draw_string(f, Vector2(14, 200), d.name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
		var st: Dictionary = preload("res://scripts/ui/screens/shipselect.gd").stats_of(d)
		var y := 218.0
		for k in [["SPD", "speed"], ["MAN", "maneuver"], ["HP", "hull"], ["DMG", "damage"]]:
			draw_string(UIK.body_font, Vector2(14, y + 12), k[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UIK.DIM)
			var bw := size.x - 76.0
			draw_rect(Rect2(60, y + 2, bw, 9), Color(1, 1, 1, 0.1))
			draw_rect(Rect2(60, y + 2, bw * float(st[k[1]]), 9), pal.glow)
			y += 18.0
		var outline := pts.duplicate(); outline.append(pts[0])
		if selected:
			draw_polyline(outline, UIK.PINK, 5.0)
			draw_circle(Vector2(size.x - 26, 58), 15.0, UIK.PINK)
			draw_polyline(PackedVector2Array([Vector2(size.x - 33, 58), Vector2(size.x - 27, 64), Vector2(size.x - 18, 51)]), Color.WHITE, 3.5)
		else:
			draw_polyline(outline, Color(1, 1, 1, 0.12), 2.0)
