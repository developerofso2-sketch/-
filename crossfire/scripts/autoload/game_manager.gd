extends Node
## Global game state + scene flow with a fade transition.
## Modes are data so later stages add entries instead of rewriting menus.

signal scene_changing(path: String)

const SCENE_MENU := "res://scenes/menu/main_menu.tscn"
const SCENE_TRAINING := "res://scenes/training/training.tscn"

const MODES := [
	{"id": "training", "title": "TRAINING", "desc": "Polygon range. Warm up on dummies.", "scene": SCENE_TRAINING, "unlocked": true},
	{"id": "deathmatch", "title": "DEATHMATCH", "desc": "Free-for-all arena.", "scene": "", "unlocked": false, "stage": "STAGE 04"},
	{"id": "team_arena", "title": "TEAM ARENA", "desc": "T vs CT rounds.", "scene": "", "unlocked": false, "stage": "STAGE 06"},
	{"id": "ranked", "title": "RANKED", "desc": "Competitive ladder.", "scene": "", "unlocked": false, "stage": "STAGE 09"},
]

const TEAM_T := "T"
const TEAM_CT := "CT"
const TEAM_COLORS := {"T": Color("ff8a1f"), "CT": Color("2f7bff")}
const TEAM_NAMES := {"T": "STRIKERS", "CT": "GUARDIANS"}

var current_mode: String = "training"
var config: TrainingConfig = preload("res://data/training_config.tres")

var _fade_layer: CanvasLayer
var _fade_rect: ColorRect
var _busy := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	add_child(_fade_layer)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color("0b0d1f")
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.modulate.a = 0.0
	_fade_layer.add_child(_fade_rect)

func player_side() -> String:
	return Settings.get_value("side")

## T player trains against CT dummies and vice versa.
static func enemy_team_of(side: String) -> String:
	return TEAM_T if side == TEAM_CT else TEAM_CT

func enemy_team() -> String:
	return enemy_team_of(player_side())

func target_count() -> int:
	return clampi(int(Settings.get_value("target_count")), config.min_targets, config.max_targets)

func mode_info(id: String) -> Dictionary:
	for m in MODES:
		if m.id == id:
			return m
	return {}

func start_mode(id: String) -> void:
	var m := mode_info(id)
	if m.is_empty() or not m.unlocked:
		return
	current_mode = id
	change_scene(m.scene)

func go_to_menu() -> void:
	change_scene(SCENE_MENU)

func change_scene(path: String) -> void:
	if _busy:
		return
	_busy = true
	scene_changing.emit(path)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(_fade_rect, "modulate:a", 1.0, 0.22)
	await t.finished
	get_tree().paused = false
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("Scene change failed: %s (%d)" % [path, err])
	await get_tree().process_frame
	await get_tree().process_frame
	var t2 := create_tween()
	t2.tween_property(_fade_rect, "modulate:a", 0.0, 0.3)
	await t2.finished
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
