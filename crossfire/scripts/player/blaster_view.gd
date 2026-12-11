class_name BlasterView
extends Node3D
## First-person view model: an original low-poly "training blaster" built from primitives,
## with procedural recoil, aim, walk bob and reload animations (tweens, no imported clips).

var _body: Node3D
var _muzzle: Node3D
var _flash: MeshInstance3D
var _flash_mat: StandardMaterial3D
var _recoil := 0.0
var _bob_t := 0.0
var _aim := 0.0
var _reload_tween: Tween

const HIP_POS := Vector3(0.15, -0.155, -0.34)
const AIM_POS := Vector3(0.0, -0.105, -0.28)

func _ready() -> void:
	_body = Node3D.new(); add_child(_body)
	_body.scale = Vector3.ONE * 0.72
	var c_main := _mat(Color("f4f6ff"))
	var c_acc := _mat(Color("ff2e63"))
	var c_dark := _mat(Color("1d2140"))
	var c_glow := _mat(Color("2de2e6"), true)
	_box(Vector3(0.07, 0.09, 0.34), Vector3(0, 0, 0), c_main)            # receiver
	_box(Vector3(0.075, 0.035, 0.2), Vector3(0, 0.062, 0.02), c_acc)     # top rail
	_box(Vector3(0.04, 0.04, 0.2), Vector3(0, 0.005, -0.25), c_dark)     # barrel
	_box(Vector3(0.06, 0.06, 0.05), Vector3(0, 0.005, -0.36), c_acc)     # muzzle ring
	_box(Vector3(0.05, 0.13, 0.06), Vector3(0, -0.1, 0.07), c_dark).rotation_degrees.x = -14  # grip
	_box(Vector3(0.045, 0.12, 0.07), Vector3(0, -0.09, -0.08), c_acc)    # magazine
	_box(Vector3(0.06, 0.07, 0.12), Vector3(0, -0.01, 0.2), c_dark)      # stock
	_box(Vector3(0.078, 0.02, 0.12), Vector3(0, 0.0, -0.06), c_glow)     # energy strip
	_box(Vector3(0.03, 0.03, 0.03), Vector3(0, 0.095, -0.02), c_glow)    # sight dot
	_muzzle = Node3D.new(); _muzzle.position = Vector3(0, 0.005, -0.4); _body.add_child(_muzzle)
	_flash = MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(0.16, 0.16); _flash.mesh = q
	_flash_mat = StandardMaterial3D.new()
	_flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_flash_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_flash_mat.albedo_color = Color(1.0, 0.95, 0.5, 0.0)
	_flash.material_override = _flash_mat
	_muzzle.add_child(_flash)
	position = HIP_POS

func muzzle_global() -> Vector3:
	return _muzzle.global_position

func kick() -> void:
	_recoil = minf(_recoil + 1.0, 1.6)
	_flash_mat.albedo_color.a = 1.0
	_flash.rotation.z = randf() * TAU

func play_reload(duration: float) -> void:
	if _reload_tween: _reload_tween.kill()
	_reload_tween = create_tween()
	_reload_tween.tween_property(_body, "rotation", Vector3(deg_to_rad(-25), 0, deg_to_rad(35)), duration * 0.3).set_trans(Tween.TRANS_BACK)
	_reload_tween.tween_property(_body, "position", Vector3(0, -0.06, 0), duration * 0.15)
	_reload_tween.tween_property(_body, "position", Vector3.ZERO, duration * 0.2)
	_reload_tween.tween_property(_body, "rotation", Vector3.ZERO, duration * 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func update_view(delta: float, aiming: bool, move_speed: float, on_floor: bool) -> void:
	_aim = move_toward(_aim, 1.0 if aiming else 0.0, delta * 7.0)
	_recoil = move_toward(_recoil, 0.0, delta * 9.0)
	if on_floor and move_speed > 0.5:
		_bob_t += delta * move_speed * 1.9
	var bob_amt := lerpf(1.0, 0.15, _aim) * clampf(move_speed / 5.0, 0.0, 1.0)
	var bob := Vector3(sin(_bob_t) * 0.012, absf(cos(_bob_t)) * 0.012, 0) * bob_amt
	var base := HIP_POS.lerp(AIM_POS, ease(_aim, 0.6))
	position = base + bob + Vector3(0, 0, _recoil * 0.035)
	rotation.x = _recoil * deg_to_rad(4.0)
	_flash_mat.albedo_color.a = move_toward(_flash_mat.albedo_color.a, 0.0, delta * 22.0)

func _mat(c: Color, glow := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.5
	if glow:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = 1.4
	return m

func _box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new(); b.size = size
	mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_body.add_child(mi)
	return mi
