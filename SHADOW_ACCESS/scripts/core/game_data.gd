extends Node
## Static game data loaded from data/*.json: outfits, items, roles, NPCs, dialogue, missions.

var outfits: Dictionary = {}
var items: Dictionary = {}
var roles: Dictionary = {}
var npcs: Array = []
var dialogues: Dictionary = {}
var missions: Dictionary = {}
var weapons: Dictionary = {}
var campaign_doc: Dictionary = {}


func _ready() -> void:
	reload()


func reload() -> void:
	outfits = _load("res://data/outfits/outfits.json")
	items = _load("res://data/items/items.json")
	weapons = _load("res://data/items/weapons.json")
	weapons.erase("_comment")
	roles = _load("res://data/npc/roles.json")
	var npc_doc: Dictionary = _load("res://data/npc/npcs.json")
	npcs = npc_doc.get("npcs", [])
	dialogues = _load("res://data/npc/dialogues.json")
	# every dialogues_<map>.json next to the base file belongs to one map
	for f in DirAccess.get_files_at("res://data/npc"):
		var fn := f.trim_suffix(".remap")
		if fn.begins_with("dialogues_") and fn.ends_with(".json"):
			var extra: Dictionary = _load("res://data/npc/" + fn)
			for k in extra.keys():
				dialogues[k] = extra[k]
	campaign_doc = _load("res://data/campaign/campaign.json")
	var ids: Array = []
	for m in campaign_doc.get("missions", []):
		ids.append(str(m.get("id", "")))
	for id in ["closed_reception", "north_star"]:
		if not ids.has(id):
			ids.append(id)
	for id in ids:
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


func weapon(id: String) -> Dictionary:
	return weapons.get(id, {})
