class_name Mission
extends Node
## Objective graph from data/missions/<id>.json. Each objective has an id, title,
## description, requirements (other objectives), completion conditions and a state.
## Conditions: {"zone_type": T}, {"zone": room_id}, {"item": id}, {"flag": name},
## {"mission_end_without_alarm": true}. Several routes satisfy the same objective.

enum State { LOCKED, ACTIVE, COMPLETED, FAILED }

var data: Dictionary = {}
var objectives: Array = []
var _tick := 0.0
var _listen := 0.0
var finished := false
var exit_used := ""


func setup(mission_id: String) -> void:
	data = GameData.missions.get(mission_id, {})
	objectives = data.get("objectives", [])
	for o in objectives:
		var id: String = o["id"]
		if not GameState.objectives.has(id):
			GameState.objectives[id] = State.ACTIVE if o.get("requires", []).is_empty() else State.LOCKED
	Events.alarm_raised.connect(_on_alarm)
	_refresh_locks(false)


func objective_def(id: String) -> Dictionary:
	for o in objectives:
		if o["id"] == id:
			return o
	return {}


func state_of(id: String) -> int:
	return int(GameState.objectives.get(id, State.LOCKED))


func _set_state(id: String, s: int, announce: bool = true) -> void:
	if state_of(id) == s:
		return
	GameState.objectives[id] = s
	Events.objective_updated.emit(id, s)
	if not announce:
		return
	var o := objective_def(id)
	match s:
		State.COMPLETED:
			Sfx.play_ui("objective")
			Events.toast(Loc.t("obj_done") + ": " + Loc.t(o.get("title_key", id)), "objective")
			if o.get("main", false):
				GameState.save_checkpoint()
		State.FAILED:
			Events.toast(Loc.t("obj_failed") + ": " + Loc.t(o.get("title_key", id)), "warn")
		State.ACTIVE:
			Events.toast(Loc.t("obj_new") + ": " + Loc.t(o.get("title_key", id)), "objective")


func _refresh_locks(announce: bool = true) -> void:
	for o in objectives:
		var id: String = o["id"]
		if state_of(id) != State.LOCKED:
			continue
		var ok := true
		for r in o.get("requires", []):
			if state_of(r) != State.COMPLETED:
				ok = false
		if ok:
			_set_state(id, State.ACTIVE, announce)


func _on_alarm(_src: String) -> void:
	for o in objectives:
		if o.get("fail_on_alarm", false) and state_of(o["id"]) == State.ACTIVE:
			_set_state(o["id"], State.FAILED)


func _process(delta: float) -> void:
	if finished or GameState.world == null:
		return
	GameState.mission_time += delta
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.25
	evaluate(0.25)


## Checks all active objectives against the current world state.
func evaluate(dt: float = 0.25) -> void:
	var w := GameState.world
	var p: Vector3 = w.get_player_position() if w else Vector3.ZERO
	var zone: Dictionary = w.zones.zone_at(p) if w else {}
	_speech_listen(dt, zone)
	for o in objectives:
		var id: String = o["id"]
		if state_of(id) != State.ACTIVE:
			continue
		if _met(o.get("complete", {}), zone):
			if id == "escape":
				exit_used = str(zone.get("id", ""))
			_set_state(id, State.COMPLETED)
			_refresh_locks()
	if state_of("escape") == State.COMPLETED and not finished:
		_finish()


func _met(cond: Dictionary, zone: Dictionary) -> bool:
	for c in cond.get("any", []):
		if c.has("zone_type") and str(zone.get("type", "")) == c["zone_type"]:
			if not c.get("allowed", false) or Access.zone_allowed(GameState.outfit, GameState.items, c["zone_type"]):
				return true
		if c.has("zone") and str(zone.get("id", "")) == c["zone"]:
			return true
		if c.has("item") and GameState.has_item(c["item"]):
			return true
		if c.has("flag") and GameState.has_flag(c["flag"]):
			return true
	return false


func _speech_listen(dt: float, zone: Dictionary) -> void:
	var w := GameState.world
	if GameState.has_flag("info_confirmed") or not GameState.has_item("document"):
		return
	if w and bool(w.get("speech_active")) and str(zone.get("id", "")) == "conference":
		if _listen == 0.0:
			Events.toast(Loc.t("msg_listening"), "info")
		_listen += dt
		if _listen >= float(data.get("speech_listen_seconds", 12)):
			GameState.set_flag("info_confirmed")
			GameState.set_flag("confirmed_by_speech")
			Events.toast(Loc.t("msg_confirm_speech"), "objective")
	else:
		_listen = 0.0


func _finish() -> void:
	finished = true
	for o in objectives:
		var c: Dictionary = o.get("complete", {})
		for cc in c.get("any", []):
			if cc.has("mission_end_without_alarm") and state_of(o["id"]) == State.ACTIVE:
				_set_state(o["id"], State.COMPLETED if int(GameState.stats.get("alarms", 0)) == 0 else State.FAILED, false)
	Sfx.play_ui("mission_done")
	Events.mission_completed.emit()


func optional_counts() -> Vector2i:
	var done := 0
	var total := 0
	for o in objectives:
		if not o.get("main", false):
			total += 1
			if state_of(o["id"]) == State.COMPLETED:
				done += 1
	return Vector2i(done, total)


## Rank from stealth performance.
static func rank_for(stats: Dictionary, optional_done: int, time_s: float) -> String:
	var alarms := int(stats.get("alarms", 0))
	var spotted := int(stats.get("spotted", 0))
	if alarms == 0 and spotted <= 2 and optional_done >= 3:
		return "rank_shadow"
	if alarms == 0 and spotted <= 6:
		return "rank_pro"
	if alarms <= 1:
		return "rank_agent"
	return "rank_rookie"
