class_name Tilt
## Phone-tilt steering. Reads the gravity vector (accelerometer, low-passed by Android, refined by the
## gyroscope where the phone fuses them), subtracts the calibrated neutral pose and maps the tilt angle to
## a -1..1 movement vector with dead zone, sensitivity and inversion.
##
## Axis signs differ between phones and Godot versions, so the calibration wizard measures them: the player
## holds neutral, then tilts RIGHT, then tilts the TOP AWAY. Settings keep {neutral, axis map, signs}.

const MAX_ANGLE := 0.42          # radians of tilt for full speed at sensitivity 1.0 (~24°)

## raw gravity direction (unit vector) or ZERO when the phone has no usable sensor
static func gravity_dir() -> Vector3:
	var g := Input.get_gravity()
	if g.length() < 0.5:
		g = Input.get_accelerometer()
	if g.length() < 0.5:
		return Vector3.ZERO
	return g.normalized()

static func has_sensor() -> bool:
	return gravity_dir() != Vector3.ZERO

static func has_gyro() -> bool:
	return Input.get_gyroscope().length() > 0.0001

static func neutral() -> Vector3:
	var n: Array = Game.settings.get("tilt_n", [])
	if n.size() == 3: return Vector3(n[0], n[1], n[2]).normalized()
	return Vector3(0, 0, -1)

static func calibrated() -> bool:
	return Game.settings.get("tilt_n", []).size() == 3

## tilt in radians around the two screen axes, after axis mapping: x>0 = right, y>0 = toward the player (down)
static func raw_tilt(g: Vector3) -> Vector2:
	var n := neutral()
	var d := g - n
	var m: Array = Game.settings.get("tilt_map", [])
	if m.size() != 4: m = [0, 1.0, 1, 1.0]
	var comps := [d.x, d.y, d.z]
	return Vector2(comps[int(m[0])] * float(m[1]), comps[int(m[2])] * float(m[3]))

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
	Game.save()
	return true
