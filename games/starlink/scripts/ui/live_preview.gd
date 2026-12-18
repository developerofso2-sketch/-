class_name LivePreview
extends Control
## A tiny running simulation: the chosen ship fires at a target and uses its ultimate every few seconds.

var sim: Sim
var view: WorldView
var idx := 0
var hue := 0.0
var acc := 0.0
var ult_t := 2.0
var holding := 0.0
var sound := true
var cosm := {}           # cosmetics to show (customisation screen)
var wide_moves := false  # fly around more so the trail is visible

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	view = WorldView.new()
	add_child(view)
	view.sound.connect(func(n, p, v): if sound and (n.begins_with("ult_") or n == "charge"): Sfx.play(n, p, v * 0.5))
	resized.connect(_fit)
	set_ship(idx, hue)

func set_ship(i: int, h: float) -> void:
	idx = i; hue = h
	sim = Sim.new("training", 0, 330.0, 7)
	sim.colors = [hue, 0.0]
	sim.start(idx, 9)
	sim.state = "play"
	for s in sim.ships: s.status.clear()
	sim.player(1).ai = "dummy"
	ult_t = 1.2
	holding = 0.0
	if view:
		view.setup(0, false, 0, sim.hh)
		view.particles.clear()
		_fit()

func _fit() -> void:
	if view == null or sim == null: return
	view.set_view(Calib.view_full(sim.hh, size), size, false)

func _process(dt: float) -> void:
	if sim == null or not is_visible_in_tree(): return
	acc += minf(dt, 0.1)
	view.cos_by_ship = {1: cosm} if not cosm.is_empty() else {}
	var inp := {"mx": sin(sim.time * 0.8) * 0.5, "my": 0.0, "fire": true, "ult": false}
	if wide_moves:
		inp.mx = sin(sim.time * 1.1)
		inp.my = cos(sim.time * 0.9) * 0.8
	ult_t -= dt
	if ult_t <= 0.0:
		holding += dt
		inp.ult = holding < ShipDB.get_ship(idx).stats.charge + 0.1
		inp.fire = false
		if not inp.ult:
			ult_t = 4.5; holding = 0.0
	while acc >= 1.0 / 60.0:
		acc -= 1.0 / 60.0
		sim.step(1.0 / 60.0, {0: inp})
		var p1 := sim.player(1)
		if p1: p1.hp = p1.max_hp
		var p0 := sim.player(0)
		if p0: p0.hp = p0.max_hp
	view.push(sim.snapshot())
	view.handle_events(sim.drain_events())
