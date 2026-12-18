extends Control
## CUSTOMIZATION: hull colour, engine colour, trail, hit / spawn / destruction effects, hull decal and
## victory animation, with a live preview. Cosmetic only: stats never change. Saved between launches and
## shown to other players online.

var m: Node
var preview: LivePreview
var cosm := {}
var value_labels := {}
var hue_slider: HSlider
var ship := 0
var fx_box: Control

func setup(main: Node, _data: Dictionary) -> void:
	m = main
	ship = int(Game.settings.ship)
	cosm = Cosmetics.mine()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pg := UIK.page("CUSTOMIZATION", m.back)
	add_child(pg[0])
	var v0: VBoxContainer = pg[1]
	preview = LivePreview.new()
	preview.idx = ship
	preview.hue = Game.hue_for(ship)
	preview.cosm = cosm
	preview.wide_moves = true
	preview.custom_minimum_size = Vector2(0, 380)
	fx_box = Control.new()
	fx_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fx_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.add_child(fx_box)
	v0.add_child(UIK.panel(preview))
	var tests := UIK.hbox(8)
	for pair in [["SPAWN", "spawn"], ["DESTRUCTION", "death"], ["VICTORY", "victory"]]:
		var b := UIK.button(pair[0], func(): _test(pair[1]), 62)
		(b as UIK.ArcadeButton).font_size = 22
		tests.add_child(UIK.expand(b))
	v0.add_child(tests)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var v := UIK.vbox(10)
	UIK.expand(v)
	sc.add_child(v)
	v0.add_child(sc)
	# hull colour (per ship, as before)
	var hr := UIK.hbox(10)
	var hl := UIK.label("HULL COLOUR", 22, UIK.PINK, 0, true)
	hl.custom_minimum_size = Vector2(230, 0)
	hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hr.add_child(hl)
	hue_slider = HSlider.new()
	hue_slider.min_value = -0.5; hue_slider.max_value = 0.5; hue_slider.step = 0.01
	hue_slider.value = Game.hue_for(ship)
	hue_slider.custom_minimum_size = Vector2(0, 56)
	hue_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hue_slider.value_changed.connect(func(x):
		Game.settings.hue[ship] = x
		preview.set_ship(ship, x))
	hue_slider.drag_ended.connect(func(_c): Game.save())
	hr.add_child(hue_slider)
	v.add_child(UIK.panel(hr))
	for k in Cosmetics.ORDER:
		var row := UIK.hbox(10)
		var l := UIK.label(Cosmetics.TITLES[k], 22, UIK.PINK, 0, true)
		l.custom_minimum_size = Vector2(230, 0)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(l)
		var key: String = k
		row.add_child(UIK.button("‹", func(): _step(key, -1), 64))
		var val := UIK.label("", 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		val.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(UIK.expand(val))
		value_labels[k] = val
		row.add_child(UIK.button("›", func(): _step(key, 1), 64))
		v.add_child(UIK.panel(row))
	v.add_child(UIK.label("Cosmetics never change a ship's stats. Other players see them online.", 20, Color(1, 1, 1, 0.45)))
	_refresh()

func _refresh() -> void:
	for k in value_labels:
		value_labels[k].text = Loc.t(str(cosm[k]).capitalize())
	preview.cosm = cosm

func _step(key: String, d: int) -> void:
	var opts: Array = Cosmetics.CATALOG[key]
	var i := posmod(opts.find(cosm[key]) + d, opts.size())
	cosm[key] = opts[i]
	Game.settings.cosmetics = cosm.duplicate()
	Game.save()
	Sfx.ui("select")
	_refresh()
	if key in ["spawn", "death", "victory"]: _test(key)

func _test(kind: String) -> void:
	var view: WorldView = preview.view
	var me := view.my_ship()
	if me.is_empty(): return
	var col = Art.palette(ship, Game.hue_for(ship)).glow
	match kind:
		"spawn":
			view._spawn_fx(me)
			Sfx.play("spawn_warp", 1.0, 0.6)
		"death":
			view._death_fx(me.pos, col, true, str(cosm.death))
			Sfx.play("explode_big", 1.0, 0.6)
		"victory":
			for c in fx_box.get_children(): c.queue_free()
			var vfx := Widgets.VictoryFX.new()
			vfx.style = str(cosm.victory)
			vfx.idx = ship
			vfx.hue = Game.hue_for(ship)
			fx_box.add_child(vfx)
			Sfx.play("victory_fanfare", 1.0, 0.6)
			get_tree().create_timer(3.0).timeout.connect(func(): if is_instance_valid(vfx): vfx.queue_free())
