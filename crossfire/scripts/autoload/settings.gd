extends Node
## Persistent player settings (user://settings.cfg). Every change is saved immediately
## and broadcast through `changed` so live systems (audio, camera) update at once.

signal changed(key: String, value: Variant)

const PATH := "user://settings.cfg"
const DEFAULTS := {
	"master_volume": 0.8,     # 0..1
	"sfx_volume": 0.9,        # 0..1
	"ui_volume": 0.8,         # 0..1
	"look_sensitivity": 1.0,  # 0.2..3.0 multiplier
	"aim_sensitivity": 0.6,   # multiplier applied while aiming
	"invert_y": false,
	"show_fps": false,
	"render_scale": 1.0,      # 0.6..1.0 (lower = faster on weak GPUs)
	"side": "CT",             # player side in training: "T" or "CT"
	"target_count": 8,        # dummies in training
	"moving_targets": true,   # some dummies strafe on rails
}

var _values: Dictionary = {}

func _ready() -> void:
	load_settings()
	apply_all()

func get_value(key: String) -> Variant:
	return _values.get(key, DEFAULTS.get(key))

func set_value(key: String, value: Variant) -> void:
	if _values.get(key) == value:
		return
	_values[key] = value
	save_settings()
	_apply(key)
	changed.emit(key, value)

func load_settings() -> void:
	_values = DEFAULTS.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	for key in DEFAULTS:
		var v = cfg.get_value("settings", key, DEFAULTS[key])
		if typeof(v) == typeof(DEFAULTS[key]) or (DEFAULTS[key] is float and v is int):
			_values[key] = v

func save_settings() -> void:
	var cfg := ConfigFile.new()
	for key in _values:
		cfg.set_value("settings", key, _values[key])
	cfg.save(PATH)

func reset_to_defaults() -> void:
	_values = DEFAULTS.duplicate()
	save_settings()
	apply_all()
	for key in _values:
		changed.emit(key, _values[key])

func apply_all() -> void:
	for key in _values:
		_apply(key)

func _apply(key: String) -> void:
	match key:
		"master_volume", "sfx_volume", "ui_volume":
			AudioBuses.ensure()
			var bus := {"master_volume": "Master", "sfx_volume": "SFX", "ui_volume": "UI"}[key] as String
			var idx := AudioServer.get_bus_index(bus)
			var lin: float = clampf(float(_values[key]), 0.0, 1.0)
			AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(lin, 0.0001)))
			AudioServer.set_bus_mute(idx, lin <= 0.001)
		"render_scale":
			var vp := get_tree().root if is_inside_tree() else null
			if vp:
				vp.scaling_3d_scale = clampf(float(_values[key]), 0.5, 1.0)
