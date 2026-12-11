class_name FPSCamera
extends Camera3D
## Camera with smooth FOV zoom for aiming and a small screen-kick on shots.

var target_fov := 78.0
var _kick := 0.0

func _process(delta: float) -> void:
	fov = lerpf(fov, target_fov, 1.0 - exp(-delta * 14.0))
	_kick = move_toward(_kick, 0.0, delta * 6.0)
	h_offset = 0.0
	v_offset = _kick * 0.006

func kick(amount: float = 1.0) -> void:
	_kick = minf(_kick + amount, 1.5)
