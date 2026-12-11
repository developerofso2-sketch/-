extends Node
## Plays short sounds. All sounds are synthesised at start-up from code
## (original, no third-party samples), so the build has zero audio files to miss.

const SAMPLE_RATE := 22050
var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	AudioBuses.ensure()
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_build_sounds()

## name: ui_click, ui_back, ui_locked, ui_toggle, shot, hit, head_hit, kill, reload, empty,
## jump, land, step, complete, spawn
func play(sound: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not _streams.has(sound):
		push_warning("Unknown sound: " + sound)
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[sound]
	p.bus = "UI" if sound.begins_with("ui_") else "SFX"
	p.volume_db = volume_db
	p.pitch_scale = pitch * randf_range(0.97, 1.03)
	p.play()

func has_sound(sound: String) -> bool:
	return _streams.has(sound)

# ---------------------------------------------------------------- synthesis
func _build_sounds() -> void:
	_streams["ui_click"] = _tone([[1400.0, 0.0, 0.035, 0.5]], 0.05, 0.0)
	_streams["ui_toggle"] = _tone([[900.0, 0.0, 0.03, 0.4], [1350.0, 0.03, 0.04, 0.4]], 0.08, 0.0)
	_streams["ui_back"] = _tone([[1100.0, 0.0, 0.04, 0.4], [700.0, 0.035, 0.05, 0.4]], 0.1, 0.0)
	_streams["ui_locked"] = _tone([[220.0, 0.0, 0.09, 0.5], [180.0, 0.07, 0.1, 0.5]], 0.18, 0.0, true)
	_streams["shot"] = _shot()
	_streams["hit"] = _tone([[2300.0, 0.0, 0.05, 0.55], [3100.0, 0.0, 0.03, 0.25]], 0.07, 0.15)
	_streams["head_hit"] = _tone([[2900.0, 0.0, 0.06, 0.55], [3900.0, 0.01, 0.05, 0.35]], 0.09, 0.2)
	_streams["kill"] = _tone([[660.0, 0.0, 0.09, 0.45], [990.0, 0.07, 0.1, 0.45], [1320.0, 0.14, 0.16, 0.4]], 0.32, 0.05)
	_streams["complete"] = _tone([[523.0, 0.0, 0.14, 0.4], [659.0, 0.12, 0.14, 0.4], [784.0, 0.24, 0.14, 0.4], [1046.0, 0.36, 0.35, 0.4]], 0.75, 0.0)
	_streams["reload"] = _clicks([0.0, 0.32, 0.62], 0.75)
	_streams["empty"] = _clicks([0.0], 0.08)
	_streams["jump"] = _noise_burst(0.12, 0.25, 900.0)
	_streams["land"] = _noise_burst(0.1, 0.45, 300.0)
	_streams["step"] = _noise_burst(0.06, 0.18, 500.0)
	_streams["swing"] = _noise_burst(0.18, 0.35, 2200.0)
	_streams["draw"] = _clicks([0.0, 0.12], 0.2)
	_streams["spawn"] = _tone([[400.0, 0.0, 0.18, 0.3]], 0.2, 0.0, false, 900.0)

func _to_stream(data: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(data.size() * 2)
	for i in data.size():
		bytes.encode_s16(i * 2, int(clampf(data[i], -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = SAMPLE_RATE
	s.stereo = false
	s.data = bytes
	return s

## notes: [freq, start, duration, amp]; noise: amount of white noise mixed in
func _tone(notes: Array, length: float, noise: float, square := false, glide_to := 0.0) -> AudioStreamWAV:
	var n := int(length * SAMPLE_RATE)
	var buf := PackedFloat32Array(); buf.resize(n)
	for note in notes:
		var f: float = note[0]; var st := int(note[1] * SAMPLE_RATE); var dur := int(note[2] * SAMPLE_RATE); var amp: float = note[3]
		var phase := 0.0
		for i in dur:
			var idx := st + i
			if idx >= n: break
			var t := float(i) / dur
			var freq := lerpf(f, glide_to, t) if glide_to > 0.0 else f
			phase += TAU * freq / SAMPLE_RATE
			var env := minf(1.0, i / (SAMPLE_RATE * 0.003)) * pow(1.0 - t, 2.0)
			var v := sin(phase)
			if square: v = signf(v) * 0.6
			buf[idx] += v * amp * env
	if noise > 0.0:
		for i in mini(n, int(0.03 * SAMPLE_RATE)):
			buf[i] += randf_range(-1, 1) * noise * (1.0 - float(i) / (0.03 * SAMPLE_RATE))
	return _to_stream(buf)

func _shot() -> AudioStreamWAV:
	# Arcade "pew-thump": filtered noise burst + fast pitch drop. Not a real gun recording.
	var n := int(0.22 * SAMPLE_RATE)
	var buf := PackedFloat32Array(); buf.resize(n)
	var lp := 0.0; var phase := 0.0
	for i in n:
		var t := float(i) / n
		lp = lerpf(lp, randf_range(-1, 1), 0.35)
		phase += TAU * lerpf(520.0, 90.0, pow(t, 0.4)) / SAMPLE_RATE
		var env := pow(1.0 - t, 3.0)
		buf[i] = (lp * 0.7 + sin(phase) * 0.6) * env * 0.8
	return _to_stream(buf)

func _clicks(times: Array, length: float) -> AudioStreamWAV:
	var n := int(length * SAMPLE_RATE)
	var buf := PackedFloat32Array(); buf.resize(n)
	for tt in times:
		var st := int(tt * SAMPLE_RATE)
		for i in int(0.025 * SAMPLE_RATE):
			if st + i >= n: break
			var env := 1.0 - float(i) / (0.025 * SAMPLE_RATE)
			buf[st + i] += (randf_range(-1, 1) * 0.5 + sin(i * 0.9) * 0.5) * env * 0.6
	return _to_stream(buf)

func _noise_burst(length: float, amp: float, cutoff: float) -> AudioStreamWAV:
	var n := int(length * SAMPLE_RATE)
	var buf := PackedFloat32Array(); buf.resize(n)
	var a := clampf(cutoff / SAMPLE_RATE * 6.0, 0.01, 1.0)
	var lp := 0.0
	for i in n:
		lp = lerpf(lp, randf_range(-1, 1), a)
		buf[i] = lp * amp * pow(1.0 - float(i) / n, 2.0) * 3.0
	return _to_stream(buf)
