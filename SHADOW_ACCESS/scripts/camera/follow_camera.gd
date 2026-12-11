class_name FollowCamera
extends Node3D
## Third-person orbit camera: yaw/pitch from touch drag or mouse, pitch clamp,
## SpringArm3D collision so it never passes through walls, smoothed follow and a
## right-shoulder offset. Sensitivity and inversion come from settings.

const PITCH_MIN := -62.0
const PITCH_MAX := 28.0

var target: Node3D
var yaw := 0.0
var pitch := -14.0
var arm: SpringArm3D
var cam: Camera3D
var distance := 3.4
var height := 1.55
var shoulder := 0.42
var _yaw_smooth := 0.0
var _pitch_smooth := -14.0
var _mouse_look := false


func _ready() -> void:
	arm = SpringArm3D.new()
	arm.spring_length = distance
	arm.collision_mask = 1          # world only; glass does not push the camera
	arm.margin = 0.25
	var probe := SphereShape3D.new()
	probe.radius = 0.22
	arm.shape = probe
	add_child(arm)
	cam = Camera3D.new()
	cam.fov = 68.0
	cam.near = 0.08
	cam.current = true
	arm.add_child(cam)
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


## Called by touch controls and mouse: delta in screen pixels.
func rotate_by(delta_px: Vector2) -> void:
	var sens := 0.22 * float(GameState.settings["sensitivity"])
	yaw -= delta_px.x * sens
	var inv := -1.0 if bool(GameState.settings["invert_y"]) else 1.0
	pitch = clampf(pitch - delta_px.y * sens * inv, PITCH_MIN, PITCH_MAX)


func _unhandled_input(event: InputEvent) -> void:
	# desktop: hold right mouse button to look
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_mouse_look = event.pressed
	elif event is InputEventMouseMotion and _mouse_look:
		rotate_by(event.relative)


func _process(delta: float) -> void:
	if target == null:
		return
	var crouch := 0.0
	if target.has_method("is_crouching") and target.is_crouching():
		crouch = 0.45
	var t := clampf(delta * 14.0, 0.0, 1.0)
	_yaw_smooth = lerpf(_yaw_smooth, yaw, t)
	_pitch_smooth = lerpf(_pitch_smooth, pitch, t)
	var goal := target.global_position + Vector3(0, height - crouch, 0)
	global_position = global_position.lerp(goal, clampf(delta * 12.0, 0.0, 1.0))
	rotation_degrees = Vector3(_pitch_smooth, _yaw_smooth, 0)
	arm.position = Vector3(shoulder, 0, 0)
	arm.spring_length = distance


func snap_to_target() -> void:
	if target:
		global_position = target.global_position + Vector3(0, height, 0)
		_yaw_smooth = yaw
		_pitch_smooth = pitch
