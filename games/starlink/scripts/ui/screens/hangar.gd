extends Control
## HANGAR (choose + paint your ship) and SHIP COLLECTION (browse all 24).

var m: Node
var collection := false
var sel := 0
var preview: LivePreview
var name_l: Label
var cls_l: Label
var desc_l: Label
var stats_box: VBoxContainer
var weapon_l: Label
var ult_l: Label
var hue_slider: HSlider
var grid: GridContainer
var icons: Array = []
var select_btn: Button

const WEAPON_NAMES := {"single": "Single cannon", "double": "Twin cannons", "twin_alt": "Alternating guns", "spread": "Spread shot", "scatter": "Scatter gun",
	"burst": "Burst rifle", "heavy": "Heavy shells", "laser": "Laser lance", "needle": "Needle rail", "wave": "Wave emitter", "sine": "Sine bolts",
	"homing": "Seeker darts", "bounce": "Ricochet rounds", "missile": "Mini missiles"}

func setup(main: Node, data: Dictionary) -> void:
	m = main
	collection = data.get("collection", false)
	sel = int(Game.settings.ship)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pg := UIK.page("SHIP COLLECTION" if collection else "HANGAR", m.back)
	add_child(pg[0])
	var v: VBoxContainer = pg[1]
	v.add_theme_constant_override("separation", 10)
	preview = LivePreview.new()
	preview.custom_minimum_size = Vector2(0, 300)
	var pp := UIK.panel(preview)
	pp.add_theme_stylebox_override("panel", UIK._box(Color(0, 0, 0, 0.5), UIK.CYAN.darkened(0.5), 2, 0))
	v.add_child(pp)
	var head := UIK.hbox()
	name_l = UIK.title("", 46, Color.WHITE)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	cls_l = UIK.label("", 22, UIK.GOLD, HORIZONTAL_ALIGNMENT_RIGHT, true)
	cls_l.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.add_child(UIK.expand(name_l))
	head.add_child(cls_l)
	v.add_child(head)
	desc_l = UIK.label("", 22, UIK.DIM)
	v.add_child(desc_l)
	stats_box = UIK.vbox(4)
	v.add_child(stats_box)
	weapon_l = UIK.label("", 22, Color.WHITE)
	ult_l = UIK.label("", 22, Color.WHITE)
	v.add_child(weapon_l)
	v.add_child(ult_l)
	if not collection:
		var hr := UIK.hbox()
		var cl := UIK.label("COLOUR", 22, UIK.CYAN, 0, true)
		cl.autowrap_mode = TextServer.AUTOWRAP_OFF
		hr.add_child(cl)
		hue_slider = HSlider.new()
		hue_slider.min_value = -0.5; hue_slider.max_value = 0.5; hue_slider.step = 0.01
		hue_slider.custom_minimum_size = Vector2(0, 50)
		hue_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hue_slider.value_changed.connect(_on_hue)
		hr.add_child(hue_slider)
		var rb := UIK.button("RESET", func(): hue_slider.value = 0.0, 56)
		rb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hr.add_child(rb)
		v.add_child(hr)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.custom_minimum_size = Vector2(0, 210)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	grid = GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	UIK.expand(grid)
	sc.add_child(grid)
	v.add_child(sc)
	for i in ShipDB.count():
		var ic := ShipIcon.new()
		ic.idx = i
		ic.hue = Game.hue_for(i)
		ic.custom_minimum_size = Vector2(98, 98)
		ic.pressed.connect(func(): _pick(i))
		grid.add_child(ic)
		icons.append(ic)
	if not collection:
		select_btn = UIK.button("SELECT SHIP", _select, 92, UIK.CYAN)
		v.add_child(select_btn)
	_pick(sel)

func _pick(i: int) -> void:
	sel = i
	Sfx.ui("select")
	var d := ShipDB.get_ship(i)
	var h := Game.hue_for(i)
	preview.set_ship(i, h)
	name_l.text = d.name
	cls_l.text = Loc.t(ShipDB.CLASSES[d.cls])
	cls_l.add_theme_color_override("font_color", Art.class_color(d.cls))
	desc_l.text = d.desc
	for c in stats_box.get_children(): c.queue_free()
	var st: Dictionary = d.stats
	var w: Dictionary = d.weapon
	var dps: float = w.dmg * w.rate * (2.0 if w.kind == "double" else 1.0) * float(w.get("count", 1))
	for row in [["HULL", st.hp / 140.0, "%d" % st.hp], ["SPEED", st.speed / 460.0, "%d" % st.speed], ["FIREPOWER", dps / 70.0, "%d dps" % dps],
			["ULT GAIN", st.ult_rate / 14.0, "%.0f/s" % st.ult_rate], ["CHARGE TIME", 1.0 - st.charge / 2.2, "%.1fs" % st.charge]]:
		var r := UIK.hbox(10)
		var l := UIK.label(row[0], 20, UIK.DIM, 0, true)
		l.custom_minimum_size = Vector2(170, 0)
		r.add_child(l)
		var b := UIK.bar(row[1], Art.palette(i, h).glow, 12)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(b)
		var vl := UIK.label(row[2], 20, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
		vl.custom_minimum_size = Vector2(110, 0)
		r.add_child(vl)
		stats_box.add_child(r)
	weapon_l.text = Loc.t("WEAPON") + "  ·  " + WEAPON_NAMES.get(w.kind, w.kind.capitalize())
	ult_l.text = Loc.t("ULTIMATE") + "  ·  %s — %s" % [d.ult.name, d.ult.desc]
	if hue_slider: hue_slider.set_value_no_signal(h)
	for ic in icons: ic.selected = ic.idx == sel
	if select_btn:
		select_btn.text = Loc.t("SELECTED") if sel == int(Game.settings.ship) else Loc.t("SELECT SHIP")

func _on_hue(x: float) -> void:
	Game.settings.hue[sel] = x
	icons[sel].hue = x
	preview.set_ship(sel, x)
	if absf(x) > 0.05: Game.unlock("painter")
	Game.save()

func _select() -> void:
	Game.settings.ship = sel
	Game.save()
	Sfx.ui("ready")
	select_btn.text = Loc.t("SELECTED")
	m.toast(ShipDB.get_ship(sel).name + " ready for launch")

class ShipIcon extends BaseButton:
	var idx := 0
	var hue := 0.0
	var selected := false:
		set(v):
			selected = v
			queue_redraw()
	var t := 0.0
	func _ready() -> void:
		focus_mode = Control.FOCUS_NONE
	func _process(dt: float) -> void:
		if selected:
			t += dt
			queue_redraw()
	func _draw() -> void:
		var col = Art.palette(idx, hue).glow
		draw_rect(Rect2(Vector2.ZERO, size), Color(col, 0.12 if selected else 0.05))
		draw_rect(Rect2(Vector2.ZERO, size), Color(col, 1.0 if selected else 0.25), false, 3.0 if selected else 1.5)
		Art.draw_ship(self, idx, hue, size / 2.0, -PI / 2, minf(size.x, size.y) / 70.0, t, 0, 0.0, 1.0)
