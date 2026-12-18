class_name SaveData
## Settings and progress, JSON in user://. Corrupt or missing files fall back to defaults.

const VERSION := 2

static func defaults() -> Dictionary:
	var hue := []
	for i in ShipDB.count(): hue.append(0.0)
	return {"v": VERSION, "name": "Pilot", "ship": 0, "arena": 0, "hue": hue, "music": 0.7, "sfx": 0.9, "vibration": true,
		"x_offset": 0.0, "last_ip": "", "wins": 0, "losses": 0, "best_wave": 0, "achievements": {}, "played": {}, "lefty": false, "stats": {}, "shake": true, "autofire": false, "streak": 0, "lang": "",
		"control": "tilt", "tilt_sens": 1.0, "tilt_dead": 0.05, "tilt_n": [], "tilt_map": [], "tilt_dirs": [], "tilt_calibrated": false, "tilt_auto": true,
		"invert_x": false, "invert_y": false, "mute": false, "quality": "high",
		"rating": 100, "rank_history": [], "match_ids": [],
		"online_id": "", "online_secret": "", "online_rating": 100, "online_history": [], "online_server": "", "last_code": "", "cosmetics": {}}

static func read(path: String) -> Dictionary:
	var d := defaults()
	if not FileAccess.file_exists(path): return d
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null: return d
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY: return d
	for k in d.keys():
		if not parsed.has(k): continue
		var a := typeof(d[k]); var b := typeof(parsed[k])
		if a == b: d[k] = parsed[k]
		elif a == TYPE_INT and b == TYPE_FLOAT: d[k] = int(parsed[k])
		elif a == TYPE_FLOAT and b == TYPE_INT: d[k] = float(parsed[k])
	if int(parsed.get("v", 1)) < 2:
		d.lang = ""          # v1 stored "en" without asking; v2 follows the phone language by default
	d.v = VERSION
	d.ship = clampi(int(d.ship), 0, ShipDB.count() - 1)
	while d.hue.size() < ShipDB.count(): d.hue.append(0.0)
	return d

static func write(path: String, d: Dictionary) -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	f.store_string(JSON.stringify(d))
	f.close()
	var g_tmp := ProjectSettings.globalize_path(tmp)
	var g_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path): DirAccess.remove_absolute(g_path)
	return DirAccess.rename_absolute(g_tmp, g_path) == OK
