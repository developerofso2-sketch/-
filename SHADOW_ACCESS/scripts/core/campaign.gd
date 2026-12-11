extends Node
## Campaign progress across missions: which missions are completed, best ratings and the
## story flags that later missions read (choices and consequences). Stored in
## user://campaign.json, versioned like saves.

const PATH := "user://campaign.json"
const VERSION := 1

var data: Dictionary = {}
var completed: Dictionary = {}     # mission id -> {rank, time, alarms}
var flags: Dictionary = {}


func _ready() -> void:
	data = GameData.load_json("res://data/campaign/campaign.json")
	load_progress()


func load_progress() -> void:
	completed = {}
	flags = {}
	if not FileAccess.file_exists(PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if parsed is Dictionary and int(parsed.get("version", 0)) <= VERSION:
		completed = Dictionary(parsed.get("completed", {}))
		flags = Dictionary(parsed.get("flags", {}))


func save_progress() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"version": VERSION, "completed": completed, "flags": flags}, "\t"))


func reset() -> void:
	completed = {}
	flags = {}
	save_progress()


func missions() -> Array:
	return data.get("missions", [])


func mission_def(id: String) -> Dictionary:
	for m in missions():
		if m["id"] == id:
			return m
	return {}


func is_unlocked(id: String) -> bool:
	var m := mission_def(id)
	if m.is_empty() or not m.get("playable", false):
		return false
	for r in m.get("requires", []):
		if not completed.has(r):
			return false
	return true


func next_after(id: String) -> String:
	var list := missions()
	for i in list.size():
		if list[i]["id"] == id and i + 1 < list.size():
			return list[i + 1]["id"]
	return ""


func flag(name: String, default: Variant = null) -> Variant:
	return flags.get(name, default)


func set_flag(name: String, value: Variant) -> void:
	flags[name] = value
	save_progress()


## Called when a mission ends successfully: stores the result and the consequence flags
## declared in the mission file ("campaign_flags": {flag: "no_alarm" | "flag:<run flag>" | "item:<id>"}).
func record(mission_id: String, mdata: Dictionary, rank: String) -> void:
	var prev: Dictionary = completed.get(mission_id, {})
	completed[mission_id] = {"rank": rank, "time": int(GameState.mission_time), "alarms": int(GameState.stats.get("alarms", 0)),
		"best_rank": _better(str(prev.get("best_rank", "")), rank)}
	for k in mdata.get("campaign_flags", {}).keys():
		var rule := str(mdata["campaign_flags"][k])
		var v := false
		if rule == "no_alarm":
			v = int(GameState.stats.get("alarms", 0)) == 0
		elif rule.begins_with("flag:"):
			v = GameState.has_flag(rule.substr(5))
		elif rule.begins_with("item:"):
			v = GameState.has_item(rule.substr(5))
		flags[k] = v
	save_progress()


static func _better(a: String, b: String) -> String:
	var order := ["rank_rookie", "rank_agent", "rank_pro", "rank_shadow"]
	return a if order.find(a) > order.find(b) else b
