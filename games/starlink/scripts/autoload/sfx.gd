extends Node
## Audio player. All sounds are original WAV files generated at build time by tools/gen_audio.py and
## imported by Godot; nothing is synthesised on the phone (no threads, no CPU spikes).
## Fixed pool of voices, per-sound rate limit, two music tracks (menu / battle), mute, separate volumes.

const VOICES := 12
var _cache := {}                 # name -> AudioStream (or null when the file does not exist)
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _music_name := ""
var _charge: AudioStreamPlayer
var _engine: AudioStreamPlayer
var _last := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_music = AudioStreamPlayer.new()
	add_child(_music)
	_charge = AudioStreamPlayer.new()
	add_child(_charge)
	_engine = AudioStreamPlayer.new()
	add_child(_engine)

func _sound(name: String) -> AudioStream:
	if _cache.has(name): return _cache[name]
	var path := "res://assets/sfx/%s.wav" % name
	var s: AudioStream = null
	if ResourceLoader.exists(path):
		s = load(path)
	else:
		Diag.record("WARN", "sfx", "missing sound " + name)
	_cache[name] = s
	return s

func _muted() -> bool:
	return Game.settings.get("mute", false)

func _db(kind: String) -> float:
	var v: float = Game.settings.get(kind, 0.8)
	return linear_to_db(maxf(0.0001, v))

func play(name: String, pitch := 1.0, vol := 1.0) -> void:
	if _muted() or float(Game.settings.get("sfx", 0.9)) <= 0.001: return
	var now := Time.get_ticks_msec()
	if int(_last.get(name, -1000)) > now - 40: return     # same sound at most every 40 ms
	_last[name] = now
	var s := _sound(name)
	if s == null: return
	var p := _pool[_next]
	_next = (_next + 1) % VOICES
	p.stop()
	p.stream = s
	p.pitch_scale = clampf(pitch, 0.5, 2.0)
	p.volume_db = _db("sfx") + linear_to_db(clampf(vol, 0.001, 2.0))
	p.play()

func ui(name := "click") -> void:
	play("ui_" + name)

func charge_start() -> void:
	if _muted(): return
	_charge.stream = _sound("charge_loop")
	_charge.volume_db = _db("sfx") - 6.0
	_charge.pitch_scale = 0.7
	_charge.play()

func charge_progress(c: float) -> void:
	if _charge.playing: _charge.pitch_scale = clampf(0.7 + c * 0.9, 0.5, 2.0)

func charge_stop() -> void:
	_charge.stop()

## low engine hum while a match runs; thrust 0..1 sets pitch and level
func engine(on: bool, thrust := 0.0) -> void:
	if not on or _muted():
		if _engine.playing: _engine.stop()
		return
	if not _engine.playing:
		_engine.stream = _sound("engine_loop")
		_engine.play()
	_engine.pitch_scale = 0.8 + 0.5 * clampf(thrust, 0.0, 1.0)
	_engine.volume_db = _db("sfx") - 20.0 + 6.0 * clampf(thrust, 0.0, 1.0)

## "menu", "battle" or "" (silence); a bool is accepted for old callers
func music(track) -> void:
	if typeof(track) == TYPE_BOOL: track = "menu" if track else ""
	if track == "" or _muted() or float(Game.settings.get("music", 0.7)) <= 0.001:
		_music.stop()
		_music_name = "" if track == "" else track
		return
	if _music_name == track and _music.playing: return
	_music_name = track
	_music.stream = _sound("music_" + track)
	_music.volume_db = _db("music") - 6.0
	_music.play()

func refresh_volume() -> void:
	_music.volume_db = _db("music") - 6.0
	if _muted() or float(Game.settings.get("music", 0.7)) <= 0.001:
		_music.stop()
	elif _music_name != "" and not _music.playing:
		_music.stream = _sound("music_" + _music_name)
		_music.play()
	if _muted(): stop_all()

func stop_all() -> void:
	for p in _pool: p.stop()
	_charge.stop()
	_engine.stop()
