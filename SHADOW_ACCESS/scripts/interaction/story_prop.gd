class_name StoryProp
extends Interactable
## A mission-specific interactive object, defined in the mission file ("props"). It turns
## the map into a set of opportunities: sabotage that sets up an accident, a call that lures
## someone away, a document, a switch, a valve. Definition:
##   {"id", "pos": [x,y,z], "visual": "box|panel|valve|crate|phone|bottle|laptop|lever",
##    "prompt_key", "detail_key", "restricted": bool, "radius": m, "sound": name,
##    "needs": {"item": id} | {"outfit": [ids]} | {"flag": name},  "need_key": loc key,
##    "once": true, "effects": [ ... ]}
## Effects (in order):
##   {"flag": name}                        set a flag (objectives read flags)
##   {"item": id}                          add an item
##   {"toast": key}                        a message
##   {"read": [title_key, body_key]}       open the reader
##   {"unlock": door_id}                   unlock a door for good
##   {"lure": {"npc": id, "at": waypoint, "wait": s, "do": "work"}}   send someone there
##   {"trap": {"id": name, "at": [x,y,z], "radius": m, "npc": id or "", "toast": key, "sound": name}}
##        arm an accident: the first (listed) person who walks into it dies as an accident
##   {"noise": radius}                     people within radius come to look
##   {"hide": node_name}                   remove a named level part (blinds, barrier)

var def: Dictionary = {}
var used := false
var _vis: Node3D


func setup(d: Dictionary, vis: Node3D) -> void:
	def = d
	interact_id = "prop_" + str(d.get("id", ""))
	restricted = bool(d.get("restricted", false))
	radius = float(d.get("radius", 1.6))
	if vis:
		_vis = vis
		add_child(vis)


func marker_offset() -> Vector3:
	return Vector3(0, float(def.get("marker_y", 1.1)), 0)


func get_prompt() -> String:
	return Loc.t(str(def.get("prompt_key", "act_use")))


func get_detail() -> String:
	if not _needs_met():
		return Loc.t(str(def.get("need_key", "detail_cannot")))
	return Loc.t(str(def.get("detail_key", ""))) if def.has("detail_key") else ""


func can_interact() -> bool:
	if not enabled:
		return false
	if used and bool(def.get("once", true)):
		return false
	var hide_flag := str(def.get("hide_if_flag", ""))
	if hide_flag != "" and GameState.has_flag(hide_flag):
		return false
	return true


func _needs_met() -> bool:
	var n: Dictionary = def.get("needs", {})
	if n.has("item") and not GameState.has_item(str(n["item"])):
		return false
	if n.has("outfit") and not (n["outfit"] as Array).has(GameState.outfit):
		return false
	if n.has("flag") and not GameState.has_flag(str(n["flag"])):
		return false
	return true


func interact(player: Node) -> void:
	if not _needs_met():
		Sfx.play_ui("door_locked", -6.0)
		Events.toast(get_detail(), "warn")
		return
	announce_use()
	used = true
	var snd := str(def.get("sound", "typing"))
	if player and player.has_method("play_change") and bool(def.get("animate", true)):
		player.action_anim = "change"
		Sfx.play_at(snd, global_position + Vector3.UP, -3.0)
		await get_tree().create_timer(0.9).timeout
		player.action_anim = ""
	else:
		Sfx.play_at(snd, global_position + Vector3.UP, -3.0)
	apply_effects(def.get("effects", []))


func apply_effects(effects: Array) -> void:
	var w := GameState.world
	for e in effects:
		var ef: Dictionary = e
		if ef.has("flag"):
			GameState.set_flag(str(ef["flag"]))
		if ef.has("item"):
			GameState.add_item(str(ef["item"]))
		if ef.has("toast"):
			Events.toast(Loc.t(str(ef["toast"])), "info")
		if ef.has("read"):
			var r: Array = ef["read"]
			Events.document_read.emit(Loc.t(str(r[0])), Loc.t(str(r[1])))
		if ef.has("unlock") and w and w.level.doors.has(str(ef["unlock"])):
			w.level.doors[str(ef["unlock"])].unlocked_by_code = true
		if ef.has("lure") and w:
			var l: Dictionary = ef["lure"]
			var n: Node = w.get_node_or_null(str(l.get("npc", "")))
			if n is NPC:
				(n as NPC).lure(str(l.get("at", "")), float(l.get("wait", 30.0)), str(l.get("do", "work")))
		if ef.has("trap") and w and w.has_method("arm_trap"):
			w.arm_trap(ef["trap"])
		if ef.has("hide") and w:
			# remove a named part of the level (blinds, a barrier): visual and collision
			var node: Node = w.level.root.find_child(str(ef["hide"]), true, false)
			if node:
				node.queue_free()
		if ef.has("noise") and w:
			for n in w.npcs:
				var npc: NPC = n
				if not npc.is_dead() and npc.global_position.distance_to(global_position) < float(ef["noise"]):
					npc.hear_distraction(global_position)
	if _vis and def.get("visual", "") == "lever":
		_vis.rotation.z = -0.6
