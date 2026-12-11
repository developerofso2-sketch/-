class_name SaveSystem
extends RefCounted
## Versioned, atomic JSON saves. Writes to a temp file then renames, keeps one backup,
## migrates old versions forward and rejects corrupted files instead of crashing.

const SAVE_VERSION := 2
const SAVE_PATH := "user://shadow_access_save.json"
const BACKUP_PATH := "user://shadow_access_save.bak.json"
const TMP_PATH := "user://shadow_access_save.tmp"


static func write(data: Dictionary, path: String = SAVE_PATH) -> bool:
	var payload := data.duplicate(true)
	payload["version"] = SAVE_VERSION
	payload["saved_at"] = Time.get_datetime_string_from_system()
	var text := JSON.stringify(payload, "\t")
	var tmp := path.get_basename() + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("Save: cannot open temp file %s" % tmp)
		return false
	f.store_string(text)
	f.close()
	var dir := DirAccess.open("user://")
	if dir == null:
		return false
	if FileAccess.file_exists(path):
		var bak := path.get_basename() + ".bak.json"
		if FileAccess.file_exists(bak):
			dir.remove(bak.get_file())
		dir.rename(path.get_file(), bak.get_file())
	var err := dir.rename(tmp.get_file(), path.get_file())
	return err == OK


## Returns {} when there is no usable save. Falls back to the backup if the main file is broken.
static func read(path: String = SAVE_PATH) -> Dictionary:
	var data := _read_one(path)
	if data.is_empty():
		var bak := path.get_basename() + ".bak.json"
		data = _read_one(bak)
		if not data.is_empty():
			push_warning("Save: main file unreadable, restored from backup")
	return data


static func exists(path: String = SAVE_PATH) -> bool:
	return not read(path).is_empty()


static func delete(path: String = SAVE_PATH) -> void:
	var dir := DirAccess.open("user://")
	if dir == null:
		return
	for p in [path, path.get_basename() + ".bak.json"]:
		if FileAccess.file_exists(p):
			dir.remove(p.get_file())


static func _read_one(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("Save: corrupted file %s ignored" % path)
		return {}
	return migrate(parsed)


## Brings any older save up to SAVE_VERSION. Unknown future versions are refused.
static func migrate(data: Dictionary) -> Dictionary:
	var v := int(data.get("version", 1))
	if v > SAVE_VERSION:
		push_warning("Save: version %d is newer than this game (%d)" % [v, SAVE_VERSION])
		return {}
	if v < 2:
		# v1 stored items as a comma-separated string and had no stats block.
		if data.get("items") is String:
			var s: String = data["items"]
			data["items"] = Array(s.split(",", false))
		if not data.has("stats"):
			data["stats"] = {}
		data["version"] = 2
	# Required fields with safe defaults.
	if not data.has("mission_id"):
		return {}
	for key in ["items", "objectives", "flags", "stats", "compromised"]:
		if not data.has(key):
			data[key] = [] if key in ["items", "compromised"] else {}
	if not data.has("player"):
		return {}
	return data
