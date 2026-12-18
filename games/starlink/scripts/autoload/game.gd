extends Node
## Global settings, profile and achievements. Persisted through SaveData (JSON in user://).

signal achievement(id: String, title: String)

var SAVE_PATH := "user://starlink_save.json"

var settings: Dictionary = {}     # the whole save dictionary
## what the next match should be: mode, arena, ships, net role
var match_cfg := {}
var rank_view_rating := -1   # which rating the RANK page shows (LAN or online)

const ACHIEVEMENTS := {
	"first_win": ["FIRST LIGHT", "Win your first duel."],
	"flawless": ["UNTOUCHED", "Win a round without taking damage."],
	"ult_master": ["OVERCHARGED", "Fire 25 ultimates."],
	"full_charge": ["PATIENCE", "Release a fully charged ultimate."],
	"wave_5": ["HOLD THE LINE", "Reach wave 5 in Survival."],
	"wave_10": ["LAST STAR", "Reach wave 10 in Survival."],
	"coop_win": ["WINGMATES", "Clear wave 5 together in Co-op."],
	"chaos_win": ["ENTROPY", "Win a Chaos match."],
	"lan_match": ["LINKED", "Finish a match across two phones."],
	"collector": ["FLEET ADMIRAL", "Fly 12 different ships."],
	"all_ships": ["STARLINK", "Fly every ship in the fleet."],
	"painter": ["CUSTOM JOB", "Change a ship's colour in the hangar."],
	"trainee": ["CADET", "Spend 60 seconds in Training."],
	"streak_3": ["ON FIRE", "Win 3 matches in a row."],
}

func _ready() -> void:
	# tests run two game processes on one machine: each gets its own save file
	if OS.get_environment("STARLINK_SAVE") != "": SAVE_PATH = OS.get_environment("STARLINK_SAVE")
	settings = SaveData.read(SAVE_PATH)
	if not settings.has("stats"): settings["stats"] = {}
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().set_auto_accept_quit(false)
	get_tree().set_quit_on_go_back(false)

func save() -> void:
	SaveData.write(SAVE_PATH, settings)

func stat(key: String) -> float:
	return float(settings.stats.get(key, 0.0))

func add_stat(key: String, v := 1.0) -> void:
	settings.stats[key] = stat(key) + v
	save()

func unlock(id: String) -> void:
	if settings.achievements.has(id) or not ACHIEVEMENTS.has(id): return
	settings.achievements[id] = Time.get_unix_time_from_system()
	save()
	achievement.emit(id, ACHIEVEMENTS[id][0])

func mark_played(idx: int) -> void:
	settings.played[str(idx)] = true
	if settings.played.size() >= 12: unlock("collector")
	if settings.played.size() >= ShipDB.count(): unlock("all_ships")
	save()

func hue_for(idx: int) -> float:
	return float(settings.hue[idx]) if idx >= 0 and idx < settings.hue.size() else 0.0

func vibrate(ms: int) -> void:
	if settings.get("vibration", true) and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)

## canvas units per inch, for physical two-phone calibration
func canvas_dpi() -> float:
	var dpi := float(DisplayServer.screen_get_dpi())
	var win := Vector2(DisplayServer.window_get_size())
	var vp := get_viewport().get_visible_rect().size
	if dpi <= 0.0 or win.x <= 0.0: return 0.0
	return dpi * vp.x / win.x

func _process(dt: float) -> void:
	Tilt.update(dt)   # sensor monitor + filter run every frame, from app start
