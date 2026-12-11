extends Node
## Static game data loaded from data/*.json: outfits, items, roles, NPCs, dialogue, missions.

var outfits: Dictionary = {}
var items: Dictionary = {}
var roles: Dictionary = {}
var npcs: Array = []
var dialogues: Dictionary = {}
var missions: Dictionary = {}


func _ready() -> void:
	reload()


func reload() -> void:
	outfits = _load("res://data/outfits/outfits.json")
	items = _load("res://data/items/items.json")
	roles = _load("res://data/npc/roles.json")
	var npc_doc: Dictionary = _load("res://data/npc/npcs.json")
	npcs = npc_doc.get("npcs", [])
	dialogues = _load("res://data/npc/dialogues.json")
	var extra: Dictionary = _load("res://data/npc/dialogues_hotel.json") if FileAccess.file_exists("res://data/npc/dialogues_hotel.json") else {}
	for k in extra.keys():
		dialogues[k] = extra[k]
	for id in ["closed_reception", "north_star"]:
		var path := "res://data/missions/%s.json" % id
		if FileAccess.file_exists(path):
			missions[id] = _load(path)


func load_json(path: String) -> Dictionary:
	return _load(path)


## NPC cast of a mission (mission file "npcs": path); mission 1 uses data/npc/npcs.json.
func npcs_for(mission_id: String) -> Array:
	var m: Dictionary = missions.get(mission_id, {})
	var path := str(m.get("npcs", ""))
	if path == "":
		return npcs
	return _load(path).get("npcs", [])


func _load(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Data file missing: " + path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		return parsed
	push_error("Bad JSON in " + path)
	return {}


func outfit(id: String) -> Dictionary:
	return outfits.get(id, {})


func item(id: String) -> Dictionary:
	return items.get(id, {})


func role(id: String) -> Dictionary:
	return roles.get(id, roles.get("guest", {}))


func npc_def(id: String) -> Dictionary:
	for n in npcs:
		if n.get("id", "") == id:
			return n
	return {}
