class_name FollowCamera
extends Node3D
## Third-person orbit camera with robust wall handling.
## The camera position is found each frame by two sphere casts against walls AND glass:
## head -> shoulder point, then shoulder point -> desired camera point. If anything is in
## the way the camera moves in immediately (never through geometry); it moves back out
## smoothly when space frees up, so there are no jumps. Aim mode (weapon drawn) pulls the
## camera in over the shoulder and narrows the field of view.

const PITCH_MIN := -62.0
const PITCH_MAX := 28.0
const PROBE_RADIUS := 0.24
const MASK := 1 | 4                 # world + glass

var target: Node3D
var yaw := 0.0
var pitch := -14.0
var cam: Camera3D
var distance := 3.4
var height := 1.55
var shoulder := 0.42
var aiming := false
var aim_fov := 50.0
var _yaw_smooth := 0.0
var _pitch_smooth := -14.0
var _mouse_look := false
var _cur_dist := 3.4
var _cur_shoulder := 0.42
var _probe := SphereShape3D.new()
var last_blocked := false           # for tests: was the camera pulled in this frame


func _ready() -> void:
	_probe.radius = PROBE_RADIUS
	cam = Camera3D.new()
	cam.fov = 68.0
	cam.near = 0.05
	cam.current = true
	add_child(cam)
	_yaw_smooth = yaw
	_pitch_smooth = pitch
	Events.settings_changed.connect(_apply_settings)
	_apply_settings()


func _apply_settings() -> void:
	if cam:
		cam.far = float(GameState.settings["view_distance"]) + 20.0


func get_yaw() -> float:
	return deg_to_rad(_yaw_smooth)


func set_yaw_rad(r: float) -> void:
	yaw = rad_to_deg(r)
	_yaw_smooth = yaw


func rotate_by(delta_px: Vector2) -> void:
	var sens := 0.22 * float(GameState.settings["sensitivity"]) * ((0.55 * clampf(aim_fov / 50.0, 0.2, 1.0)) if aiming else 1.0)
	yaw -= delta_px.x * sens
	var inv := -1.0 if bool(GameState.settings["invert_y"]) else 1.0
	pitch = clampf(pitch - delta_px.y * sens * inv, PITCH_MIN, PITCH_MAX)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_mouse_look = event.pressed
	elif event is InputEventMouseMotion and _mouse_look:
		rotate_by(event.relative)


## Distance the probe can travel from a to b before touching geometry (0..1 of the way).
func _cast(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3) -> float:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _probe
	q.transform = Transform3D(Basis.IDENTITY, a)
	q.motion = b - a
	q.collision_mask = MASK
	q.margin = 0.02
	var r := space.cast_motion(q)
	if r.is_empty():
		return 1.0
	return clampf(r[0], 0.0, 1.0)


func _process(delta: float) -> void:
	if target == null:
		return
	var crouch := 0.0
	if target.has_method("is_crouching") and target.is_crouching():
		crouch = 0.45
	var t := clampf(delta * 14.0, 0.0, 1.0)
	_yaw_smooth = lerpf(_yaw_smooth, yaw, t)
	_pitch_smooth = lerpf(_pitch_smooth, pitch, t)
	var want_dist := 1.6 if aiming else distance
	var want_sh := 0.62 if aiming else shoulder
	cam.fov = lerpf(cam.fov, aim_fov if aiming else 68.0, clampf(delta * 10.0, 0.0, 1.0))
	var pivot := target.global_position + Vector3(0, height - crouch, 0)
	global_position = global_position.lerp(pivot, clampf(delta * 14.0, 0.0, 1.0))
	rotation_degrees = Vector3(_pitch_smooth, _yaw_smooth, 0)
	var basis := global_transform.basis
	var space := get_world_3d().direct_space_state
	# 1) head -> shoulder
	var sh_point := pivot + basis.x * want_sh
	var f1 := _cast(space, pivot, sh_point) if space else 1.0
	var sh_len := want_sh * f1
	sh_point = pivot + basis.x * maxf(sh_len - 0.02, 0.0)
	# 2) shoulder -> back
	var back := basis.z * want_dist
	var f2 := _cast(space, sh_point, sh_point + back) if space else 1.0
	var allowed := maxf(want_dist * f2 - 0.05, 0.25)
	last_blocked = f1 < 0.999 or f2 < 0.999
	# in immediately, out smoothly
	_cur_dist = allowed if allowed < _cur_dist else move_toward(_cur_dist, allowed, delta * 4.0)
	_cur_shoulder = sh_len if sh_len < _cur_shoulder else move_toward(_cur_shoulder, sh_len, delta * 3.0)
	cam.global_position = pivot + basis.x * _cur_shoulder + basis.z * _cur_dist
	cam.global_basis = basis


func snap_to_target() -> void:
	if target:
		global_position = target.global_position + Vector3(0, height, 0)
		_yaw_smooth = yaw
		_pitch_smooth = pitch
		_cur_dist = 0.3


## Point the camera centre looks at (for aiming), within max range.
func aim_ray(max_range: float = 60.0) -> Array:
	var from := cam.global_position
	var dir := -cam.global_basis.z
	return [from, from + dir * max_range]
