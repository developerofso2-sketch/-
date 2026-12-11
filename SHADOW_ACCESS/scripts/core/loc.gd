extends Node
## Centralised strings. All UI and game text comes from data/localization/<lang>.json.

const LANGS := ["ru", "en"]
var lang := "ru"
var _tables: Dictionary = {}


func _ready() -> void:
	for code in LANGS:
		_tables[code] = _load_table(code)


func _load_table(code: String) -> Dictionary:
	var path := "res://data/localization/%s.json" % code
	if not FileAccess.file_exists(path):
		push_error("Localization file missing: " + path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		return parsed
	push_error("Localization file is not a JSON object: " + path)
	return {}


func set_language(code: String) -> void:
	if code in LANGS and code != lang:
		lang = code
		Events.language_changed.emit()


func has_key(key: String) -> bool:
	return _tables.get(lang, {}).has(key)


## Returns the string for key in the current language, formatted with args ("{0}", "{1}").
func t(key: String, args: Array = []) -> String:
	var table: Dictionary = _tables.get(lang, {})
	var s: String
	if table.has(key):
		s = str(table[key])
	elif _tables.get("en", {}).has(key):
		s = str(_tables["en"][key])
	else:
		s = key
	for i in args.size():
		s = s.replace("{%d}" % i, str(args[i]))
	return s


func missing_keys(code: String) -> Array:
	## Keys present in the other language but absent in `code` (used by tests).
	var out: Array = []
	for other in LANGS:
		if other == code:
			continue
		for k in _tables.get(other, {}).keys():
			if not _tables.get(code, {}).has(k):
				out.append(k)
	return out
