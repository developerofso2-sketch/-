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
	Events.npc_killed.connect(_on_npc_killed)
	Events.outfit_changed.connect(func(_o):
		for o in objectives:
			if o.get("fail_on_outfit_change", false) and state_of(o["id"]) == State.ACTIVE:
				_set_state(o["id"], State.FAILED))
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


## Mission targets ("targets": [npc ids]) are the job; anyone else is collateral.
func _on_npc_killed(id: String) -> void:
	GameState.set_flag("down_" + id)
	var w0 := GameState.world
	var victim: Node = w0.get_node_or_null(id) if w0 else null
	var collateral: bool = not (data.get("targets", []) as Array).has(id) and not (victim is NPC and (victim as NPC).accident)
	if collateral:
		for o in objectives:
			if o.get("fail_on_collateral", false) and state_of(o["id"]) == State.ACTIVE:
				_set_state(o["id"], State.FAILED)
	if (data.get("targets", []) as Array).has(id):
		var w := GameState.world
		var n: Node = w.get_node_or_null(id) if w else null
		if n is NPC and (n as NPC).accident:
			GameState.set_flag("accident_" + id)
		else:
			# a target killed by the player's hand is the job, not collateral
			GameState.stats["target_kills"] = int(GameState.stats.get("target_kills", 0)) + 1
		Events.toast(Loc.t("msg_target_down", [str((n as NPC).display_name) if n is NPC else id]), "objective")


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
		if c.has("npc_dead") and GameState.has_flag("down_" + str(c["npc_dead"])):
			return true
		if c.has("npc_accident") and GameState.has_flag("accident_" + str(c["npc_accident"])):
			return true
		if c.has("all_flags"):
			var all := true
			for f in c["all_flags"]:
				if not GameState.has_flag(str(f)):
					all = false
			if all:
				return true
	return false


## Generic "listen in" objective helper from the mission file:
## "listen": {"zone": id, "requires_item": id, "seconds": n, "flags": [..], "toast": key, "start_toast": key}
## Progresses while the world reports speech_active (a scripted conversation) and the player is in the zone.
func _speech_listen(dt: float, zone: Dictionary) -> void:
	var w := GameState.world
	var cfg: Dictionary = data.get("listen", {})
	if cfg.is_empty():
		return
	var flags: Array = cfg.get("flags", [])
	if flags.is_empty() or GameState.has_flag(str(flags[0])):
		return
	var need := str(cfg.get("requires_item", ""))
	if need != "" and not GameState.has_item(need):
		return
	if w and bool(w.get("speech_active")) and str(zone.get("id", "")) == str(cfg.get("zone", "")):
		if _listen == 0.0:
			Events.toast(Loc.t(str(cfg.get("start_toast", "msg_listening"))), "info")
		_listen += dt
		if _listen >= float(cfg.get("seconds", 12)):
			for f in flags:
				GameState.set_flag(str(f))
			Events.toast(Loc.t(str(cfg.get("toast", ""))), "objective")
	else:
		_listen = 0.0


## The marker position of an objective (mission file "marker": [x, y, z]), or Vector3.INF.
func marker_for(id: String) -> Vector3:
	var o := objective_def(id)
	var m: Array = o.get("marker", [])
	if m.size() == 3:
		return Vector3(m[0], m[1], m[2])
	return Vector3.INF


## The objective the player should do next: first active main one with a marker, else optional.
func recommended() -> String:
	for want_main in [true, false]:
		for o in objectives:
			if bool(o.get("main", false)) == want_main and state_of(o["id"]) == State.ACTIVE and o.has("marker"):
				if not o.has("marker_after") or state_of(str(o["marker_after"])) == State.COMPLETED:
					return o["id"]
	return ""


func _finish() -> void:
	finished = true
	for o in objectives:
		var c: Dictionary = o.get("complete", {})
		for cc in c.get("any", []):
			if cc.has("mission_end_survived") and state_of(o["id"]) == State.ACTIVE:
				_set_state(o["id"], State.COMPLETED, false)
			if cc.has("mission_end_no_collateral") and state_of(o["id"]) == State.ACTIVE:
				var coll := int(GameState.stats.get("kills", 0)) - int(GameState.stats.get("target_kills", 0))
				_set_state(o["id"], State.COMPLETED if coll <= 0 else State.FAILED, false)
			if cc.has("mission_end_without_alarm") and state_of(o["id"]) == State.ACTIVE:
				_set_state(o["id"], State.COMPLETED if int(GameState.stats.get("alarms", 0)) == 0 else State.FAILED, false)
	Sfx.play_ui("mission_done")
	var oc := optional_counts()
	var rank := rank_for(GameState.stats, oc.x, GameState.mission_time)
	if str(data.get("scoring", "")) == "marksman":
		rank = marksman_rank(GameState.stats)
	GameState.stats["rank_override"] = rank
	Campaign.record(str(data.get("id", GameState.mission_id)), data, rank)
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
	# only collateral counts against the rating; mission targets and accidents are the job
	var kills := maxi(0, int(stats.get("kills", 0)) - int(stats.get("target_kills", 0)))
	# a professional leaves no bodies: every non-essential kill costs rating
	if kills > 3:
		return "rank_rookie"
	if kills > 0:
		return "rank_agent" if alarms <= 1 else "rank_rookie"
	if alarms == 0 and spotted <= 2 and optional_done >= 3:
		return "rank_shadow"
	if alarms == 0 and spotted <= 6:
		return "rank_pro"
	if alarms <= 1:
		return "rank_agent"
	return "rank_rookie"


## Mission 3 scoring: the clean shot. Few shots, a long distance, no alarm, no collateral.
static func marksman_rank(stats: Dictionary) -> String:
	var shots := int(stats.get("shots", 0))
	var dist := int(stats.get("longest_kill", 0))
	var alarms := int(stats.get("alarms", 0))
	var coll := maxi(0, int(stats.get("kills", 0)) - int(stats.get("target_kills", 0)))
	if coll == 0 and alarms == 0 and shots <= 1 and dist >= 20:
		return "rank_shadow"
	if coll == 0 and alarms <= 1 and shots <= 3:
		return "rank_pro"
	if coll <= 1 and alarms <= 2:
		return "rank_agent"
	return "rank_rookie"
