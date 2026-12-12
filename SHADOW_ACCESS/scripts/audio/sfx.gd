extends Node
## Audio: creates the Master/Music/SFX/Ambient buses, plays UI one-shots, 3D one-shots
## from a small pool, and cross-fades ambience beds by room.

const SOUNDS := [
	"step_tile_1", "step_tile_2", "step_tile_3", "step_tile_4",
	"step_concrete_1", "step_concrete_2", "step_concrete_3", "step_concrete_4",
	"door_slide", "door_locked", "unlock", "elevator_ding", "ui_tap", "ui_open", "ui_close",
	"pickup", "paper", "objective", "mission_done", "suspicious", "alert", "cloth", "typing",
	"keypad", "locker", "drawer", "applause", "ui_switch", "ui_confirm", "ui_notify",
	"weapon_shot", "weapon_reload", "weapon_draw", "weapon_holster", "weapon_empty", "bullet_impact",
	"hit_kill", "hit_tick", "door_open",
	"shot_revolver", "shot_smg", "shot_rifle", "shot_shotgun", "shot_sniper", "reload_rifle", "shotgun_pump",
	"wire_pull", "struggle", "coin_throw", "chips", "ship_horn", "thunder",
	"metal_drop", "crash", "zap", "glass_break", "phone_ring", "explosion",
]
const LOOPS := ["amb_cafe", "amb_room", "amb_city", "amb_hum", "amb_kitchen", "music_lounge", "music_menu", "music_alarm",
	"amb_rain", "amb_rooftop", "amb_port", "amb_club"]
const MIN_REPEAT_MS := 70          # the same one-shot is not restarted faster than this

var _last_played: Dictionary = {}

var _streams: Dictionary = {}
var _ui_players: Array[AudioStreamPlayer] = []
var _pool3d: Array[AudioStreamPlayer3D] = []
var _pool_index := 0
var _amb_a: AudioStreamPlayer
var _amb_b: AudioStreamPlayer
var _amb_current := ""
var _music: AudioStreamPlayer
var _music_current := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_make_buses()
	for n in SOUNDS + LOOPS:
		var path := "res://assets/audio/%s.ogg" % n
		if ResourceLoader.exists(path):
			var s: AudioStream = load(path)
			if n in LOOPS and s is AudioStreamOggVorbis:
				(s as AudioStreamOggVorbis).loop = true
			_streams[n] = s
		else:
			push_warning("Sfx: missing sound " + path)
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_ui_players.append(p)
	_amb_a = _new_loop_player("Ambient")
	_amb_b = _new_loop_player("Ambient")
	_music = _new_loop_player("Music")


func _make_buses() -> void:
	for bus_name in ["Music", "SFX", "Ambient"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")


func _new_loop_player(bus_name: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus_name
	p.volume_db = -80.0
	add_child(p)
	return p


func has_sound(n: String) -> bool:
	return _streams.has(n)


func _throttled(n: String) -> bool:
	var now := Time.get_ticks_msec()
	if now - int(_last_played.get(n, -100000)) < MIN_REPEAT_MS:
		return true
	_last_played[n] = now
	return false


func play_ui(n: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not _streams.has(n) or _throttled(n):
		return
	for p in _ui_players:
		if not p.playing:
			p.stream = _streams[n]
			p.volume_db = volume_db
			p.pitch_scale = pitch
			p.play()
			return
	_ui_players[0].stream = _streams[n]
	_ui_players[0].play()


## 3D one-shot. `world` is the node whose tree hosts the pool (the current level).
func play_at(n: String, pos: Vector3, volume_db: float = 0.0, pitch: float = 1.0, max_dist: float = 22.0) -> void:
	if not _streams.has(n) or GameState.world == null:
		return
	if not n.begins_with("step_") and _throttled(n):
		return
	if _pool3d.is_empty() or not is_instance_valid(_pool3d[0]):
		_pool3d.clear()
		for i in 10:
			var p := AudioStreamPlayer3D.new()
			p.bus = "SFX"
			p.unit_size = 4.0
			p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
			GameState.world.add_child(p)
			_pool3d.append(p)
	var pl: AudioStreamPlayer3D = _pool3d[_pool_index]
	_pool_index = (_pool_index + 1) % _pool3d.size()
	pl.stream = _streams[n]
	pl.global_position = pos
	pl.volume_db = volume_db
	pl.pitch_scale = pitch
	pl.max_distance = max_dist
	pl.play()


func set_ambience(n: String, volume_db: float = -6.0) -> void:
	if n == _amb_current or not _streams.has(n):
		return
	_amb_current = n
	var incoming := _amb_b if _amb_a.playing and _amb_a.volume_db > -60.0 else _amb_a
	var outgoing := _amb_a if incoming == _amb_b else _amb_b
	incoming.stream = _streams[n]
	incoming.volume_db = -40.0
	incoming.play()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(incoming, "volume_db", volume_db, 1.5)
	if outgoing.playing:
		tw.tween_property(outgoing, "volume_db", -60.0, 1.5)
		tw.chain().tween_callback(outgoing.stop)


func set_music(n: String, volume_db: float = -8.0) -> void:
	if n == _music_current:
		if n != "" and _music.playing:
			create_tween().tween_property(_music, "volume_db", volume_db, 1.0)
		return
	_music_current = n
	if n == "" or not _streams.has(n):
		var tw := create_tween()
		tw.tween_property(_music, "volume_db", -60.0, 1.2)
		tw.tween_callback(_music.stop)
		return
	_music.stream = _streams[n]
	_music.volume_db = -40.0
	_music.play()
	create_tween().tween_property(_music, "volume_db", volume_db, 2.0)


func stop_all_loops() -> void:
	_amb_current = ""
	_music_current = ""
	for p in [_amb_a, _amb_b, _music]:
		p.stop()
		p.volume_db = -80.0
	_pool3d.clear()
