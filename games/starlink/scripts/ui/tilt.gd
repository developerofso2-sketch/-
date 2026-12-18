class_name Tilt
## Phone-tilt steering.
##
## Sensors: Godot only registers Android SensorManager listeners for the sensors enabled in project settings
## (input_devices/sensors/enable_accelerometer, enable_gravity, enable_gyroscope — all OFF by default in Godot 4).
## They are enabled in project.godot. Values stay zero until Android delivers the first event, so presence is
## decided from real readings over a short window, never from one read, and per sensor type:
##   gravity (TYPE_GRAVITY, fused)  -> preferred direction source
##   accelerometer (TYPE_ACCELEROMETER) -> fallback direction source (low-passed here)
##   gyroscope (TYPE_GYROSCOPE) -> optional: makes the filter react faster during quick turns
## Filtering: a One Euro filter on the direction vector — steady when the hands shake, quick when tilting.
##
## Mapping: the filtered direction minus the calibrated neutral pose gives the tilt; the calibration wizard
## measures which sensor axis is "right" and which is "away" and their signs, so it works on every phone.

const MAX_ANGLE := 0.42          # radians of tilt for full speed at sensitivity 1.0 (~24°)
const DETECT_WINDOW := 2.5       # seconds of all-zero readings before a phone counts as "no tilt sensor"

# ---- sensor monitor state (updated every frame by Tilt.update(), called from the Game autoload)
static var acc_seen := false
static var grav_seen := false
static var gyro_seen := false
static var watched := 0.0         # seconds the sensors have been observed
static var reads := 0             # frames with a usable reading
static var filtered := Vector3.ZERO
static var _dx := Vector3.ZERO
static var _hist: Array[Vector3] = []   # last ~1 s of filtered directions (for calibration averages)
static var _logged := ""
static var assume_mobile := false       # tests only: behave like a phone on desktop

static func update(dt: float) -> void:
	if dt <= 0.0: return
	watched += dt
	var a := Input.get_accelerometer()
	var g := Input.get_gravity()
	var w := Input.get_gyroscope()
	if a.length() > 0.05: acc_seen = true
	if g.length() > 0.05: grav_seen = true
	if w.length() > 0.000001: gyro_seen = true
	var src := Vector3.ZERO
	if g.length() > 0.5: src = g
	elif a.length() > 0.5: src = a
	if src != Vector3.ZERO:
		reads += 1
		_filter(src.normalized(), dt, w.length())
		_hist.append(filtered)
		if _hist.size() > 60: _hist.pop_front()
	var st := status()
	if st != _logged and st != "checking":
		_logged = st
		Diag.event("tilt", "sensors: %s (accelerometer=%s gravity=%s gyroscope=%s)" % [st, acc_seen, grav_seen, gyro_seen])

## One Euro filter (Casiez et al.) on a unit vector
static func _filter(x: Vector3, dt: float, gyro_mag: float) -> void:
	if filtered == Vector3.ZERO:
		filtered = x
		return
	var dx := (x - filtered) / dt
	_dx = _dx.lerp(dx, _alpha(1.0, dt))
	var cutoff := 1.0 + 0.6 * _dx.length() + 0.8 * gyro_mag    # Hz
	filtered = filtered.lerp(x, _alpha(cutoff, dt)).normalized()

static func _alpha(cutoff: float, dt: float) -> float:
	var tau := 1.0 / (TAU * cutoff)
	return 1.0 / (1.0 + tau / dt)

## "ok" (tilt works), "checking" (no data yet), "absent" (no usable sensor), "desktop"
static func status() -> String:
	if acc_seen or grav_seen: return "ok"
	if not (OS.has_feature("mobile") or assume_mobile): return "desktop"
	return "checking" if watched < DETECT_WINDOW else "absent"

static func describe() -> String:
	var yes := Loc.t("yes"); var no := Loc.t("no")
	return "%s: %s   ·   %s: %s   ·   %s: %s" % [Loc.t("Accelerometer"), yes if acc_seen else no, Loc.t("Gravity"), yes if grav_seen else no, Loc.t("Gyroscope"), yes if gyro_seen else no]

## filtered gravity direction (unit vector) or ZERO when no sensor delivers data
static func gravity_dir() -> Vector3:
	return filtered if (acc_seen or grav_seen) else Vector3.ZERO

## average of the last `secs` of readings (steadier than a single sample for calibration)
static func average(secs := 0.5) -> Vector3:
	if _hist.is_empty(): return gravity_dir()
	var n := clampi(int(secs * 60.0), 1, _hist.size())
	var s := Vector3.ZERO
	for i in range(_hist.size() - n, _hist.size()): s += _hist[i]
	return s.normalized() if s.length() > 0.001 else Vector3.ZERO

static func has_sensor() -> bool:
	return status() == "ok"

static func has_gyro() -> bool:
	return gyro_seen

static func neutral() -> Vector3:
	var n: Array = Game.settings.get("tilt_n", [])
	if n.size() == 3:
		var v := Vector3(float(n[0]), float(n[1]), float(n[2]))
		if v.length() > 0.001: return v.normalized()
	return Vector3(0, 0, -1)

static func calibrated() -> bool:
	return Game.settings.get("tilt_n", []).size() == 3

## tilt in radians around the two screen axes, after axis mapping: x>0 = right, y>0 = toward the player (down).
## The tilt is the real rotation angle from the neutral pose (not the change of one gravity component, which is
## non-linear: holding the phone at 40° and tilting it back toward upright barely changes that component, so
## flying "backward" was slower than forward). Both directions now give the same angle for the same tilt.
static func raw_tilt(g: Vector3) -> Vector2:
	var n := neutral()
	var gn := g.normalized()
	var c := clampf(n.dot(gn), -1.0, 1.0)
	var perp := gn - n * c
	if perp.length() < 0.00001: return Vector2.ZERO
	var tv := perp.normalized() * acos(c)      # rotation angle along the direction the gravity moved
	var ax := _axes(n)
	return Vector2(tv.dot(ax[0]), tv.dot(ax[1]))

## screen "right" and "down" directions in sensor space, perpendicular to the neutral gravity.
## From the calibration samples when present; else from the older per-axis map (saves from v2/v3).
static func _axes(n: Vector3) -> Array:
	var rd: Array = Game.settings.get("tilt_dirs", [])
	var r := Vector3.ZERO
	var d := Vector3.ZERO
	if rd.size() == 6:
		r = Vector3(float(rd[0]), float(rd[1]), float(rd[2]))
		d = Vector3(float(rd[3]), float(rd[4]), float(rd[5]))
	else:
		var m: Array = Game.settings.get("tilt_map", [])
		if m.size() != 4: m = [0, 1.0, 1, 1.0]
		var e := [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
		r = e[clampi(int(m[0]), 0, 2)] * float(m[1])
		d = e[clampi(int(m[2]), 0, 2)] * float(m[3])
	r = (r - n * n.dot(r))
	d = (d - n * n.dot(d))
	return [r.normalized() if r.length() > 0.0001 else Vector3.RIGHT, d.normalized() if d.length() > 0.0001 else Vector3.UP]

## -1..1 movement on screen axes
static func move(g: Vector3) -> Vector2:
	if g == Vector3.ZERO: return Vector2.ZERO
	var t := raw_tilt(g)
	var sens: float = Game.settings.get("tilt_sens", 1.0)
	var dead: float = Game.settings.get("tilt_dead", 0.05)
	var full := MAX_ANGLE / clampf(sens, 0.3, 3.0)
	var out := Vector2(_shape(t.x, dead, full), _shape(t.y, dead, full))
	if Game.settings.get("invert_x", false): out.x = -out.x
	if Game.settings.get("invert_y", false): out.y = -out.y
	return out.limit_length(1.0)

static func _shape(v: float, dead: float, full: float) -> float:
	var a := absf(v)
	if a <= dead: return 0.0
	var f := clampf((a - dead) / maxf(0.01, full - dead), 0.0, 1.0)
	f = f * f * (3.0 - 2.0 * f) * 0.35 + f * 0.65   # soft start, linear middle
	return signf(v) * f

static func save_neutral(g: Vector3) -> void:
	if g == Vector3.ZERO: return
	Game.settings.tilt_n = [g.x, g.y, g.z]
	Game.save()

## from the "tilt right" and "tilt top away" samples, find which raw axis is which and its sign
static func save_axes(right_g: Vector3, away_g: Vector3) -> bool:
	var n := neutral()
	var dr := right_g - n
	var da := away_g - n
	var r := [absf(dr.x), absf(dr.y), absf(dr.z)]
	var ax := 0 if r[0] >= r[1] else 1
	var ay := 1 - ax
	var cr := [dr.x, dr.y, dr.z]
	var ca := [da.x, da.y, da.z]
	if absf(cr[ax]) < 0.12 or absf(ca[ay]) < 0.12:
		return false   # tilts too small to measure
	# right tilt must give +x; "top away" means the ship should go UP the screen, i.e. y must be negative
	Game.settings.tilt_map = [ax, signf(cr[ax]), ay, -signf(ca[ay])]
	# exact directions (perpendicular to the neutral pose): "right" and "down" (= opposite of "top away")
	var rv := dr - n * n.dot(dr)
	var dv := -(da - n * n.dot(da))
	if rv.length() > 0.05 and dv.length() > 0.05:
		rv = rv.normalized()
		dv = (dv - rv * rv.dot(dv)).normalized()      # keep the two axes independent
		Game.settings.tilt_dirs = [rv.x, rv.y, rv.z, dv.x, dv.y, dv.z]
	Game.save()
	return true

## test hook: feed a reading as if it came from the sensors
static func inject(g: Vector3, gyro := 0.0, dt := 1.0 / 60.0) -> void:
	grav_seen = true
	_filter(g.normalized(), dt, gyro)
	_hist.append(filtered)
	if _hist.size() > 60: _hist.pop_front()

static func reset_monitor() -> void:
	acc_seen = false; grav_seen = false; gyro_seen = false
	watched = 0.0; reads = 0
	filtered = Vector3.ZERO; _dx = Vector3.ZERO
	_hist.clear()
