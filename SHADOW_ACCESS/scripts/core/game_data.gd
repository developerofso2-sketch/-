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
	missions["closed_reception"] = _load("res://data/missions/closed_reception.json")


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
