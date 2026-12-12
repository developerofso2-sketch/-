extends Node
## Settings + the state of the current mission run. Settings persist in user://settings.cfg.

const SETTINGS_PATH := "user://settings.cfg"

var settings := {
	"quality": 1,            # 0 low, 1 medium, 2 high
	"render_scale": 0.8,
	"fps_limit": 30,
	"shadows": 1,            # 0 off, 1 low, 2 high
	"view_distance": 60.0,
	"sensitivity": 1.0,
	"invert_y": false,
	"hud_opacity": 0.85,
	"hud_scale": 1.0,
	"left_handed": false,
	"language": "ru",
	"vol_master": 0.9,
	"vol_music": 0.6,
	"vol_sfx": 0.9,
	"vol_ambient": 0.7,
	"debug_npc": false,
	"radar_on": true,
	"radar_size": 1.0,
	"radar_rotate": true,
	"radar_npcs": true,
	"radar_extra": true,
	"npc_markers": 1,          # 0 off, 1 important / talkable / informants, 2 all incl. guards
	"objective_markers": true,
	"hints": true,
	"show_fps": false,
}

# --- run state ---
var mission_id := "closed_reception"
var outfit := "civilian"
var items: Array = []
var flags: Dictionary = {}
var objectives: Dictionary = {}       # id -> state int (see Mission.State)
var compromised: Array = []           # outfit ids recognised during an alarm
var mission_time := 0.0
var stats := {"spotted": 0, "alarms": 0, "outfit_changes": 0, "caught": 0, "items": 0, "kills": 0, "bodies_found": 0, "accidents": 0, "target_kills": 0, "takedowns": 0, "shots": 0, "headshots": 0, "longest_kill": 0}
var alarm_active := false
## Ammo per weapon id: [magazine, reserve]. ammo_mag / ammo_reserve read and write the
## equipped weapon's pair, so older code and tests keep working.
var ammo: Dictionary = {}
var equipped := "pistol_usp"          # active weapon
var active_tool := ""                 # active non-weapon item (fiber_wire, coin) or ""
var coins := 0
var ammo_mag: int:
	get: return int(_ammo_pair(equipped)[0])
	set(v): _ammo_pair(equipped)[0] = v
var ammo_reserve: int:
	get: return int(_ammo_pair(equipped)[1])
	set(v): _ammo_pair(equipped)[1] = v
var weapon_drawn := false


func _ammo_pair(wid: String) -> Array:
	if not ammo.has(wid):
		var d: Dictionary = GameData.weapon(wid)
		ammo[wid] = [int(d.get("mag", 0)), int(d.get("reserve", 0))]
	return ammo[wid]


## Weapons the player carries, in inventory order.
func carried_weapons() -> Array:
	var out: Array = []
	for id in items:
		if GameData.weapons.has(id):
			out.append(id)
	return out
var bodies_found := 0
var world: Node = null                # current Game node while playing
var pending_load: Dictionary = {}     # save to apply when the next Game starts


func _ready() -> void:
	load_settings()
	_setup_input_map()


# ---------------- settings ----------------
func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		for k in settings.keys():
			if cfg.has_section_key("settings", k):
				var v: Variant = cfg.get_value("settings", k)
				if typeof(v) == typeof(settings[k]) or (settings[k] is float and v is int):
					settings[k] = v
	Loc.set_language(str(settings["language"]))
	apply_settings()


func save_settings() -> void:
	var cfg := ConfigFile.new()
	for k in settings.keys():
		cfg.set_value("settings", k, settings[k])
	cfg.save(SETTINGS_PATH)


func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	if key == "language":
		Loc.set_language(str(value))
	apply_settings()
	save_settings()


func apply_settings() -> void:
	Engine.max_fps = int(settings["fps_limit"])
	for bus_pair in [["Master", "vol_master"], ["Music", "vol_music"], ["SFX", "vol_sfx"], ["Ambient", "vol_ambient"]]:
		var idx := AudioServer.get_bus_index(bus_pair[0])
		if idx >= 0:
			var lin: float = clampf(float(settings[bus_pair[1]]), 0.0, 1.0)
			AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(lin, 0.0001)))
			AudioServer.set_bus_mute(idx, lin <= 0.001)
	Events.settings_changed.emit()


func apply_quality_preset(level: int) -> void:
	var presets := [
		{"render_scale": 0.65, "shadows": 0, "view_distance": 40.0, "fps_limit": 30},
		{"render_scale": 0.8, "shadows": 1, "view_distance": 60.0, "fps_limit": 30},
		{"render_scale": 1.0, "shadows": 2, "view_distance": 90.0, "fps_limit": 60},
	]
	var p: Dictionary = presets[clampi(level, 0, 2)]
	settings["quality"] = clampi(level, 0, 2)
	for k in p.keys():
		settings[k] = p[k]
	apply_settings()
	save_settings()


# ---------------- run state ----------------
func reset_run() -> void:
	outfit = "civilian"
	items = []
	flags = {}
	objectives = {}
	compromised = []
	mission_time = 0.0
	stats = {"spotted": 0, "alarms": 0, "outfit_changes": 0, "caught": 0, "items": 0, "kills": 0, "bodies_found": 0, "accidents": 0, "target_kills": 0, "takedowns": 0, "shots": 0, "headshots": 0, "longest_kill": 0}
	alarm_active = false
	var mdef: Dictionary = GameData.missions.get(mission_id, {})
	items = Array(mdef.get("loadout", ["pistol_usp", "fiber_wire", "coin"])).duplicate()
	ammo = {}
	equipped = "pistol_usp" if items.has("pistol_usp") else ""
	for id in items:
		if equipped == "" and GameData.weapons.has(id):
			equipped = id
	active_tool = ""
	coins = 5 if items.has("coin") else 0
	weapon_drawn = false


func has_item(id: String) -> bool:
	return items.has(id)


func add_item(id: String) -> void:
	if id == "coin" and items.has(id):
		coins += 1
		Events.item_added.emit(id)
		return
	if items.has(id):
		return
	items.append(id)
	if id == "coin":
		coins = maxi(coins, 1)
	stats["items"] = int(stats.get("items", 0)) + 1
	Events.item_added.emit(id)


func remove_item(id: String) -> void:
	if items.has(id):
		items.erase(id)
		Events.item_removed.emit(id)


func set_flag(flag: String, value: Variant = true) -> void:
	var was: Variant = flags.get(flag, null)
	flags[flag] = value
	if was != value:
		Events.flag_set.emit(flag)


func has_flag(flag: String) -> bool:
	return bool(flags.get(flag, false))


func set_outfit(id: String) -> void:
	if id == outfit or GameData.outfit(id).is_empty():
		return
	outfit = id
	stats["outfit_changes"] = int(stats.get("outfit_changes", 0)) + 1
	Events.outfit_changed.emit(id)


func is_compromised(outfit_id: String = "") -> bool:
	return compromised.has(outfit if outfit_id == "" else outfit_id)


func mark_compromised() -> void:
	if not compromised.has(outfit):
		compromised.append(outfit)


func raise_alarm(source: String) -> void:
	if not alarm_active:
		alarm_active = true
		stats["alarms"] = int(stats.get("alarms", 0)) + 1
		mark_compromised()
		Events.alarm_raised.emit(source)


func clear_alarm() -> void:
	if alarm_active:
		alarm_active = false
		Events.alarm_cleared.emit()


func snapshot(player_pos: Vector3, player_yaw: float) -> Dictionary:
	return {
		"mission_id": mission_id,
		"outfit": outfit,
		"items": items.duplicate(),
		"flags": flags.duplicate(true),
		"objectives": objectives.duplicate(true),
		"compromised": compromised.duplicate(),
		"mission_time": mission_time,
		"stats": stats.duplicate(true),
		"player": {"x": player_pos.x, "y": player_pos.y, "z": player_pos.z, "yaw": player_yaw},
		"ammo": [ammo_mag, ammo_reserve],
		"ammo_all": ammo.duplicate(true),
		"equipped": equipped,
		"coins": coins,
		"dead_npcs": world.dead_npc_ids() if world and world.has_method("dead_npc_ids") else [],
	}


func restore(data: Dictionary) -> void:
	mission_id = str(data.get("mission_id", "closed_reception"))
	outfit = str(data.get("outfit", "civilian"))
	if GameData.outfit(outfit).is_empty():
		outfit = "civilian"
	items = Array(data.get("items", []))
	flags = Dictionary(data.get("flags", {}))
	objectives = {}
	var objs: Dictionary = data.get("objectives", {})
	for k in objs.keys():
		objectives[k] = int(objs[k])
	compromised = Array(data.get("compromised", []))
	mission_time = float(data.get("mission_time", 0.0))
	var st: Dictionary = data.get("stats", {})
	for k in stats.keys():
		stats[k] = int(st.get(k, 0))
	alarm_active = false
	ammo = {}
	var all: Dictionary = data.get("ammo_all", {})
	for k in all.keys():
		ammo[k] = [int(all[k][0]), int(all[k][1])]
	equipped = str(data.get("equipped", "pistol_usp"))
	coins = int(data.get("coins", 0))
	active_tool = ""
	if all.is_empty():
		var am: Array = data.get("ammo", [12, 36])
		ammo_mag = int(am[0])
		ammo_reserve = int(am[1])
	weapon_drawn = false


func save_checkpoint() -> bool:
	if world == null or not world.has_method("get_player_transform"):
		return false
	var tr: Array = world.get_player_transform()
	var ok := SaveSystem.write(snapshot(tr[0], tr[1]))
	if ok:
		Events.checkpoint_saved.emit()
	return ok


# ---------------- input ----------------
func _setup_input_map() -> void:
	var keys := {
		"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"run": [KEY_SHIFT], "crouch": [KEY_C, KEY_CTRL], "interact": [KEY_E, KEY_F],
		"inventory": [KEY_I, KEY_TAB], "pause": [KEY_ESCAPE, KEY_P], "objectives": [KEY_O],
		"debug_toggle": [KEY_F3],
		"weapon": [KEY_Q, KEY_1], "fire": [KEY_SPACE], "reload": [KEY_R], "next_weapon": [KEY_2],
		"garrote": [KEY_G], "use_tool": [KEY_T],
	}
	for action in keys.keys():
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for k in keys[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(action, ev)
