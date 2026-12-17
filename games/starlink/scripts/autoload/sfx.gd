extends Node
## Original procedural audio. Every sound is synthesised in code on first use and cached
## (no external samples). Voices: a small pool of players; music: a generated ambient loop.

const RATE := 22050
var _cache := {}
var _pool: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _charge_player: AudioStreamPlayer
var _last_play := {}
var _mutex := Mutex.new()
var _ready_data := {}        # name -> PackedFloat32Array made by the worker thread
var _task := -1
var _want_music := false
const PRELOAD := ["ui_click", "ui_back", "ui_select", "ui_ready", "ui_error", "fire_single", "fire_double", "fire_twin_alt", "fire_spread",
	"fire_scatter", "fire_burst", "fire_heavy", "fire_needle", "fire_wave", "fire_orb", "hit", "hurt", "deflect", "explode", "explode_big",
	"charge", "charge_loop", "fizzle", "go", "count", "round", "victory", "defeat", "wave", "chaos", "connect", "disconnect"]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 14:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_pool.append(p)
	_music = AudioStreamPlayer.new()
	add_child(_music)
	_charge_player = AudioStreamPlayer.new()
	add_child(_charge_player)
	# synthesise everything off the main thread so the first shot or ultimate never stutters
	var names: Array = ["music_loop"] + PRELOAD
	for d in ShipDB.all(): names.append("ult_" + d.ult.id)
	_task = WorkerThreadPool.add_task(_worker.bind(names), false, "sfx synth")

func _worker(names: Array) -> void:
	for n in names:
		var data := _make(n)
		_mutex.lock()
		_ready_data[n] = data
		_mutex.unlock()

func _process(_dt: float) -> void:
	if _ready_data.is_empty(): return
	_mutex.lock()
	var got := _ready_data.duplicate()
	_ready_data.clear()
	_mutex.unlock()
	for n in got:
		if not _cache.has(n): _cache[n] = _to_wav(n, got[n])
	if _want_music and got.has("music_loop"): music(true)

func _vol(kind: String) -> float:
	var v: float = Game.settings.get("music" if kind == "music" else "sfx", 0.8)
	return linear_to_db(maxf(0.0001, v))

# ---------------------------------------------------------------- public
func play(name: String, pitch := 1.0, vol := 1.0) -> void:
	if Game.settings.get("sfx", 0.9) <= 0.001: return
	var t := Time.get_ticks_msec()
	if _last_play.get(name, -1000) > t - 35: return   # avoid stacking identical sounds in one frame
	_last_play[name] = t
	var s := _sound(name)
	if s == null: return
	var p := _free_player()
	p.stream = s
	p.pitch_scale = clampf(pitch, 0.5, 2.0)
	p.volume_db = _vol("sfx") + linear_to_db(maxf(0.001, vol))
	p.play()

func ui(name := "click") -> void:
	play("ui_" + name)

func charge_start() -> void:
	_charge_player.stream = _sound("charge_loop")
	_charge_player.volume_db = _vol("sfx") - 6.0
	_charge_player.play()

func charge_progress(c: float) -> void:
	if _charge_player.playing: _charge_player.pitch_scale = 0.7 + c * 0.9

func charge_stop() -> void:
	_charge_player.stop()

func music(on: bool) -> void:
	if not on:
		_want_music = false
		_music.stop(); return
	if _music.playing: return
	if not _cache.has("music_loop"):
		_want_music = true   # still being synthesised; starts as soon as it is ready
		return
	_want_music = false
	_music.stream = _sound("music_loop")
	_music.volume_db = _vol("music") - 8.0
	_music.play()

func refresh_volume() -> void:
	_music.volume_db = _vol("music") - 8.0
	if Game.settings.get("music", 0.7) <= 0.001: _music.stop()

func _free_player() -> AudioStreamPlayer:
	for p in _pool:
		if not p.playing: return p
	var oldest := _pool[0]
	_pool.push_back(_pool.pop_front())
	return oldest

# ---------------------------------------------------------------- synthesis
func _sound(name: String) -> AudioStreamWAV:
	if _cache.has(name): return _cache[name]
	var data := _make(name)
	if data.is_empty(): return null
	_cache[name] = _to_wav(name, data)
	return _cache[name]

func _to_wav(name: String, data: PackedFloat32Array) -> AudioStreamWAV:
	if data.is_empty(): return null
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(data.size() * 2)
	for i in data.size():
		bytes.encode_s16(i * 2, int(clampf(data[i], -1.0, 1.0) * 32000.0))
	w.data = bytes
	if name == "music_loop" or name == "charge_loop":
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = data.size()
	return w

## one voice: dur s, frequency sweep f0->f1, wave, envelope, noise
static func tone(dur: float, f0: float, f1: float, wave := "sine", attack := 0.005, decay_pow := 1.5, noise := 0.0, vib := 0.0, vib_f := 0.0, crush := 0) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph := 0.0
	var held := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = int(f0 * 7 + f1 * 13 + dur * 1000)
	for i in n:
		var t := float(i) / RATE
		var u := t / dur
		var f := lerpf(f0, f1, u * u * (3.0 - 2.0 * u)) * (1.0 + vib * sin(TAU * vib_f * t))
		ph = fmod(ph + f / RATE, 1.0)
		var v := 0.0
		match wave:
			"sine": v = sin(TAU * ph)
			"square": v = 1.0 if ph < 0.5 else -1.0
			"saw": v = ph * 2.0 - 1.0
			"tri": v = 4.0 * absf(ph - 0.5) - 1.0
			"noise": v = rng.randf_range(-1, 1)
		if noise > 0.0: v = lerpf(v, rng.randf_range(-1, 1), noise)
		if crush > 0:
			if i % crush == 0: held = v
			v = held
		var env := minf(1.0, t / maxf(attack, 0.0005)) * pow(maxf(0.0, 1.0 - u), decay_pow)
		out[i] = v * env
	return out

static func mix(a: PackedFloat32Array, b: PackedFloat32Array, gb := 1.0, offset := 0.0) -> PackedFloat32Array:
	var off := int(offset * RATE)
	var n := maxi(a.size(), b.size() + off)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var v := a[i] if i < a.size() else 0.0
		var j := i - off
		if j >= 0 and j < b.size(): v += b[j] * gb
		out[i] = v
	return out

static func gain(a: PackedFloat32Array, g: float) -> PackedFloat32Array:
	for i in a.size(): a[i] *= g
	return a

func _make(name: String) -> PackedFloat32Array:
	if name.begins_with("ult_"):
		return _ult_sound(name.substr(4))
	match name:
		"ui_click": return gain(tone(0.05, 1300, 900, "tri", 0.001, 2.0), 0.5)
		"ui_back": return gain(tone(0.08, 700, 420, "tri", 0.001, 2.0), 0.5)
		"ui_select": return gain(mix(tone(0.08, 880, 880, "tri"), tone(0.12, 1320, 1320, "tri"), 0.8, 0.06), 0.45)
		"ui_ready": return gain(mix(mix(tone(0.1, 660, 660, "square", 0.002, 1.0, 0, 0, 0, 3), tone(0.1, 880, 880, "square", 0.002, 1.0, 0, 0, 0, 3), 1.0, 0.09), tone(0.2, 1320, 1320, "square", 0.002, 1.5, 0, 0, 0, 3), 1.0, 0.18), 0.25)
		"ui_error": return gain(mix(tone(0.12, 220, 200, "square"), tone(0.15, 180, 160, "square"), 1.0, 0.12), 0.25)
		"fire_single", "fire_double", "fire_twin_alt": return gain(tone(0.09, 1500, 500, "square", 0.001, 2.2, 0.05, 0, 0, 2), 0.22)
		"fire_spread", "fire_scatter": return gain(tone(0.12, 900, 300, "saw", 0.001, 2.0, 0.35), 0.25)
		"fire_burst": return gain(tone(0.07, 1900, 900, "square", 0.001, 2.5, 0.0, 0, 0, 2), 0.2)
		"fire_orb": return gain(tone(0.16, 700, 350, "sine", 0.003, 1.6, 0.0, 0.1, 30), 0.3)
		"fire_heavy": return gain(mix(tone(0.22, 260, 80, "saw", 0.002, 1.8, 0.2), tone(0.08, 900, 300, "square"), 0.3), 0.35)
		"fire_laser", "fire_needle": return gain(tone(0.14, 2600, 1800, "sine", 0.001, 1.2, 0.0, 0.03, 60), 0.22)
		"fire_wave", "fire_sine": return gain(tone(0.18, 500, 900, "sine", 0.01, 1.2, 0.0, 0.12, 25), 0.3)
		"fire_homing", "fire_missile": return gain(tone(0.2, 300, 700, "saw", 0.005, 1.4, 0.4), 0.22)
		"fire_bounce": return gain(tone(0.1, 700, 1300, "tri", 0.001, 1.8), 0.3)
		"hit": return gain(tone(0.08, 400, 120, "noise", 0.001, 2.5), 0.35)
		"hurt": return gain(mix(tone(0.16, 300, 90, "square", 0.001, 1.6, 0.3, 0, 0, 3), tone(0.1, 120, 60, "sine")), 0.4)
		"deflect": return gain(tone(0.1, 2200, 3200, "tri", 0.001, 2.0), 0.25)
		"explode": return gain(tone(0.45, 160, 40, "noise", 0.002, 1.6, 0.0, 0, 0, 2), 0.5)
		"explode_big": return gain(mix(tone(1.2, 120, 30, "noise", 0.002, 1.3, 0.0, 0, 0, 3), tone(0.9, 90, 30, "sine", 0.002, 1.2), 0.8), 0.6)
		"charge": return gain(tone(0.12, 400, 800, "tri", 0.005, 1.0), 0.25)
		"charge_loop":
			var a := PackedFloat32Array(); a.resize(int(0.5 * RATE))
			for i in a.size():
				var t := float(i) / RATE
				a[i] = 0.18 * (sin(TAU * 220 * t) + 0.5 * sin(TAU * 330 * t + sin(TAU * 6 * t))) * (0.7 + 0.3 * sin(TAU * 8 * t))
			return a
		"fizzle": return gain(tone(0.25, 600, 120, "saw", 0.001, 1.2, 0.5), 0.25)
		"go": return gain(mix(tone(0.12, 880, 880, "square", 0.002, 1, 0, 0, 0, 2), tone(0.35, 1760, 1760, "square", 0.002, 1.4, 0, 0, 0, 2), 1.0, 0.1), 0.22)
		"count": return gain(tone(0.12, 660, 660, "square", 0.002, 1.5, 0, 0, 0, 2), 0.2)
		"round": return gain(mix(tone(0.3, 523, 523, "tri"), tone(0.5, 784, 784, "tri"), 1.0, 0.15), 0.4)
		"victory":
			var v := PackedFloat32Array()
			var notes := [523.25, 659.25, 783.99, 1046.5]
			for i in notes.size(): v = mix(v, tone(0.5 if i == 3 else 0.16, notes[i], notes[i], "square", 0.002, 1.2, 0, 0.01, 6, 2), 1.0, i * 0.13)
			return gain(v, 0.22)
		"defeat":
			var v := PackedFloat32Array()
			var notes := [392.0, 349.23, 311.13, 261.63]
			for i in notes.size(): v = mix(v, tone(0.6 if i == 3 else 0.22, notes[i], notes[i] * 0.98, "tri", 0.004, 1.2), 1.0, i * 0.2)
			return gain(v, 0.35)
		"wave": return gain(mix(tone(0.4, 200, 400, "saw", 0.02, 1.0, 0.1), tone(0.4, 300, 600, "saw", 0.02, 1.0, 0.1), 0.7, 0.1), 0.25)
		"chaos": return gain(tone(0.6, 200, 1200, "square", 0.01, 1.0, 0.1, 0.2, 9, 3), 0.2)
		"connect": return gain(mix(tone(0.12, 600, 900, "sine"), tone(0.2, 900, 1350, "sine"), 1.0, 0.1), 0.4)
		"disconnect": return gain(mix(tone(0.15, 900, 600, "sine"), tone(0.25, 600, 300, "sine"), 1.0, 0.12), 0.4)
		"music_loop": return _music_loop()
	return PackedFloat32Array()

## every ultimate gets its own sound, built from a small recipe per id
func _ult_sound(id: String) -> PackedFloat32Array:
	var h := absi(hash(id))
	var base := 120.0 + float(h % 200)
	var body := PackedFloat32Array()
	match id:
		"lance", "twin_beams", "railgun", "prism_burst":
			body = mix(tone(0.9, base * 4, base * 2, "saw", 0.01, 1.0, 0.1, 0.04, 30), tone(0.9, base * 2, base, "sine", 0.01, 0.8), 0.8)
		"nova_burst", "pulse_waves", "emp":
			body = mix(tone(0.8, base * 2, base * 0.5, "square", 0.002, 1.4, 0.3, 0, 0, 3), tone(0.6, 80, 30, "sine", 0.002, 1.2), 1.0)
		"missiles", "turrets", "helix_stream", "megashell":
			body = tone(0.25, base * 3, base, "square", 0.002, 2.0, 0.2, 0, 0, 2)
			for i in 4: body = mix(body, tone(0.18, base * (3.5 - i * 0.3), base, "square", 0.002, 2.0, 0.25, 0, 0, 2), 0.8, 0.1 * (i + 1))
		"black_hole", "gravity_well", "darkness":
			body = mix(tone(1.5, 300, 40, "sine", 0.05, 0.8, 0.0, 0.08, 3), tone(1.5, 60, 25, "saw", 0.1, 0.6, 0.4), 0.6)
		"phase", "cloak", "decoys", "ram":
			body = mix(tone(0.5, base * 6, base * 1.5, "sine", 0.005, 1.0, 0.0, 0.2, 18), tone(0.4, base * 3, base * 8, "tri", 0.005, 1.4), 0.5)
		"barrier", "fortify", "satellites", "nebula_cloud":
			body = mix(tone(0.9, base * 2, base * 2.5, "tri", 0.03, 0.8, 0.0, 0.03, 5), tone(0.9, base * 3, base * 3.75, "tri", 0.03, 0.8), 0.7)
		"blades", "chain":
			body = mix(tone(0.4, 3000, 800, "noise", 0.001, 1.8), tone(0.5, base * 5, base * 2, "square", 0.001, 1.5, 0.2, 0, 0, 2), 0.6)
		_:
			body = tone(0.7, base * 3, base, "saw", 0.005, 1.2, 0.2)
	return gain(mix(body, tone(0.15, 90, 40, "sine", 0.001, 1.5), 1.0), 0.45)

## 8-bar ambient synth loop in A minor
func _music_loop() -> PackedFloat32Array:
	var bpm := 96.0
	var beat := 60.0 / bpm
	var bars := 8
	var n := int(bars * 4 * beat * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var chords := [[220.0, 261.63, 329.63], [174.61, 220.0, 261.63], [196.0, 246.94, 293.66], [164.81, 207.65, 246.94]]
	var arp := [0, 1, 2, 1, 0, 2, 1, 2]
	for i in n:
		var t := float(i) / RATE
		var bar := int(t / (4 * beat)) % bars
		var ch: Array = chords[(bar / 2) % 4]
		var v := 0.0
		for f in ch: v += sin(TAU * f * 0.5 * t) * 0.06
		var step_t := fmod(t, beat / 2.0)
		var step := int(t / (beat / 2.0)) % 8
		var af: float = ch[arp[step]] * 2.0
		v += (1.0 if fmod(af * t, 1.0) < 0.5 else -1.0) * 0.03 * exp(-step_t * 9.0)
		var bt := fmod(t, beat)
		v += sin(TAU * (55.0 + 30.0 * exp(-bt * 30.0)) * bt) * 0.22 * exp(-bt * 9.0) if int(t / beat) % 2 == 0 else 0.0
		out[i] = v
	return out

func _exit_tree() -> void:
	if _task != -1:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
