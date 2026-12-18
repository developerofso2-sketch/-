extends Node
## Diagnostics: records engine/script errors with the component that raised them, game-loop and network
## problems, and, on Android, pulls the system log (logcat) of the previous run so a native crash backtrace
## (Fatal signal / FATAL EXCEPTION) can be read on the hidden diagnostics screen and copied.
## Nothing here is shown to a normal player.

const LOG_PATH := "user://diag/diag.log"
const CRASH_PATH := "user://diag/last_crash.txt"
const RUN_FLAG := "user://diag/running.flag"
const MAX_LINES := 400

var lines: PackedStringArray = []
var error_count := 0
var crash_text := ""            # what logcat said about the previous run (if it did not exit cleanly)
var previous_run_crashed := false
var _mutex := Mutex.new()
var _logger: DiagLogger
var _dirty := false
var _flush_t := 0.0

class DiagLogger extends Logger:
	var owner_diag
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
		var kind: String = ["ERROR", "WARNING", "SCRIPT ERROR", "SHADER ERROR"][clampi(error_type, 0, 3)]
		var msg := rationale if rationale != "" else code
		var where := "%s:%d %s()" % [file.get_file(), line, function]
		var bt := ""
		for b in script_backtraces:
			if b != null and b.get_frame_count() > 0:
				bt += " | " + "%s:%d" % [b.get_frame_file(0).get_file(), b.get_frame_line(0)]
		owner_diag.record(kind, Diag.component_of(file), "%s @ %s%s" % [msg, where, bt])
	func _log_message(_message: String, _error: bool) -> void:
		pass

func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://diag"))
	var old := FileAccess.get_file_as_string(LOG_PATH)
	if old != "":
		var keep := old.split("\n")
		lines = keep.slice(maxi(0, keep.size() - 150))
	previous_run_crashed = FileAccess.file_exists(RUN_FLAG)
	var f := FileAccess.open(RUN_FLAG, FileAccess.WRITE)
	if f: f.store_string(Time.get_datetime_string_from_system())
	f = null
	record("INFO", "app", "start v%s %s %s %s" % [Sim.VERSION, OS.get_name(), OS.get_model_name(), OS.get_version()])
	if previous_run_crashed:
		record("WARN", "app", "previous run did not exit cleanly (crash, kill or force-stop)")
	_logger = DiagLogger.new()
	_logger.owner_diag = self
	OS.add_logger(_logger)

func _ready() -> void:
	if previous_run_crashed and OS.get_name() == "Android":
		# give the first frame a chance to draw before the blocking logcat read
		get_tree().create_timer(1.5).timeout.connect(_read_logcat)
	else:
		crash_text = FileAccess.get_file_as_string(CRASH_PATH)

static func component_of(file: String) -> String:
	var f := file.to_lower()
	for k in ["net", "sim", "ultimates", "weapons", "world_view", "art", "sfx", "match", "hangar", "lobby", "lan", "tilt", "touch", "save", "game"]:
		if f.contains(k): return k
	if f.contains("drivers/gles3") or f.contains("rendering") or f.contains("servers/rendering"): return "render"
	if f.contains("audio"): return "audio"
	if f.contains("scene/gui") or f.contains("ui/"): return "ui"
	return "engine"

## thread-safe: the logger can be called from any thread
func record(kind: String, component: String, msg: String) -> void:
	var line := "%s [%s] %s: %s" % [Time.get_time_string_from_system(), kind, component, msg]
	_mutex.lock()
	if kind.contains("ERROR"): error_count += 1
	lines.append(line)
	if lines.size() > MAX_LINES: lines = lines.slice(lines.size() - MAX_LINES)
	_dirty = true
	_mutex.unlock()

func event(component: String, msg: String) -> void:
	record("INFO", component, msg)
	if OS.get_environment("STARLINK_VERBOSE") != "": print("[diag] %s: %s" % [component, msg])

func _process(dt: float) -> void:
	_flush_t -= dt
	if _dirty and _flush_t <= 0.0:
		_flush_t = 2.0
		flush()

func flush() -> void:
	_mutex.lock()
	var text := "\n".join(lines)
	_dirty = false
	_mutex.unlock()
	var f := FileAccess.open(LOG_PATH, FileAccess.WRITE)
	if f: f.store_string(text)

func _read_logcat() -> void:
	var out := []
	var code := OS.execute("logcat", ["-d", "-v", "time", "-t", "3000"], out, true)
	if code != 0 or out.is_empty():
		record("WARN", "app", "logcat not readable (code %d)" % code)
		return
	var keep := PackedStringArray()
	var all: PackedStringArray = str(out[0]).split("\n")
	var grab := 0
	for l in all:
		var hit := l.contains("Fatal signal") or l.contains("FATAL EXCEPTION") or l.contains("AndroidRuntime") or l.contains("backtrace:") \
			or l.contains("Abort message") or l.contains("CrashHandler") or l.contains("lowmemorykiller") or l.contains("ANR in") \
			or (l.contains("godot") and (l.contains(" E/") or l.contains(" F/") or l.contains("ERROR")))
		if hit: grab = 40
		if grab > 0 or l.contains(" #0") or l.contains("pc 0"):
			keep.append(l)
			grab -= 1
	if keep.is_empty():
		crash_text = "Previous run ended unexpectedly, but logcat holds no crash lines (app killed by the system or force-stopped)."
	else:
		crash_text = "\n".join(keep.slice(maxi(0, keep.size() - 160)))
	var f := FileAccess.open(CRASH_PATH, FileAccess.WRITE)
	if f: f.store_string(crash_text)
	record("WARN", "app", "captured %d logcat lines about the previous run" % keep.size())

func report_text() -> String:
	_mutex.lock()
	var tail := "\n".join(lines.slice(maxi(0, lines.size() - 120)))
	_mutex.unlock()
	return "STARLINK %s · %s · %s %s\nerrors this run: %d\n\n== PREVIOUS RUN (logcat) ==\n%s\n\n== LOG ==\n%s" % [
		Sim.VERSION, OS.get_model_name(), OS.get_name(), OS.get_version(), error_count, crash_text if crash_text != "" else "clean exit", tail]

## called on a normal quit: removes the "still running" marker
func clean_exit() -> void:
	record("INFO", "app", "clean exit")
	flush()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RUN_FLAG))

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		flush()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		# Android may kill a backgrounded app; that is not a crash
		flush()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUN_FLAG))
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		var f := FileAccess.open(RUN_FLAG, FileAccess.WRITE)
		if f: f.store_string("resumed")
