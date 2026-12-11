class_name Hints
extends Node
## Unobtrusive guidance: one hint the first time the player enters each kind of restricted
## zone, one when an important object is first noticed, and a nudge toward the recommended
## objective if nothing has progressed for a while. Each hint is shown once per run
## (the "stuck" nudge at most every STUCK_SECONDS). Can be switched off in the settings.

const STUCK_SECONDS := 150.0

var world: Node
var _seen_zone_types: Dictionary = {}
var _seen_objects: Dictionary = {}
var _since_progress := 0.0
var _tick := 0.0
var shown: Array = []          # keys of hints shown (for tests)


func _ready() -> void:
	Events.objective_updated.connect(func(_id, st): if st == Mission.State.COMPLETED: _since_progress = 0.0)


func _enabled() -> bool:
	return bool(GameState.settings.get("hints", true))


func _process(delta: float) -> void:
	if world == null or not world.built or get_tree().paused:
		return
	_since_progress += delta
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.5
	if not _enabled():
		return
	var z: Dictionary = world.zones.zone_at(world.player.global_position)
	var t := str(z["type"])
	if t != "PUBLIC" and not _seen_zone_types.has(t):
		_seen_zone_types[t] = true
		_show("hint_zone_" + t.to_lower(), "info")
	var f: Node = world.player.focused
	if f and is_instance_valid(f) and (f is Pickup or f is Locker or f is Terminal or f is Keypad):
		var id := str(f.get("interact_id"))
		if not _seen_objects.has(id):
			_seen_objects[id] = true
			_show_text(Loc.t("hint_found", [str(f.call("get_prompt"))]), "item")
	if _since_progress > STUCK_SECONDS:
		_since_progress = 0.0
		var rec: String = world.mission.recommended()
		if rec != "":
			var o: Dictionary = world.mission.objective_def(rec)
			var key := str(o.get("hint_key", ""))
			var txt := Loc.t(key) if key != "" else Loc.t("hint_follow_marker", [Loc.t(o.get("title_key", ""))])
			_show_text(txt, "objective")


func _show(key: String, kind: String) -> void:
	shown.append(key)
	Events.toast(Loc.t(key), kind)


func _show_text(text: String, kind: String) -> void:
	shown.append(text)
	Events.toast(text, kind)
