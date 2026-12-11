class_name WeaponViewModel
extends Node3D
## First-person rig: the user's FPS arms (fps_arms.glb) + the current weapon model.
## Hands are placed on the weapon with TwoBoneIK3D (right hand on the grip, left hand on the
## handguard / pistol grip), so any weapon works from its WeaponData grip points alone.
## Motion (bob, recoil, aim, reload, switch, knife swing) is procedural.

const ARMS_SCENE := preload("res://assets/models/arms/fps_arms.glb")
const ARMS_SCALE := 0.01               # model is in centimetres
const ARMS_OFFSET := Vector3(0.0, -0.31, -0.13)

var data: WeaponData
var _sway_root: Node3D      # bob/aim/recoil
var _weapon_root: Node3D    # reload/switch/swing rotations; grip at origin
var _model: Node3D
var _muzzle: Node3D
var _grip_t: Node3D
var _support_t: Node3D
var _pole_r: Node3D
var _pole_l: Node3D
var _arms: Node3D
var _ik: TwoBoneIK3D
var _hands: HandAlign
var _skeleton: Skeleton3D
var debug_markers := false
var _flash: MeshInstance3D
var _flash_mat: StandardMaterial3D
var _recoil := 0.0
var _bob_t := 0.0
var _aim := 0.0
var _anim_tween: Tween
var _lowered := 0.0

func _ready() -> void:
	_sway_root = Node3D.new(); _sway_root.name = "Sway"; add_child(_sway_root)
	_weapon_root = Node3D.new(); _weapon_root.name = "Weapon"; _sway_root.add_child(_weapon_root)
	_grip_t = Node3D.new(); _grip_t.name = "GripTarget"; _weapon_root.add_child(_grip_t)
	_support_t = Node3D.new(); _support_t.name = "SupportTarget"; _weapon_root.add_child(_support_t)
	_muzzle = Node3D.new(); _muzzle.name = "Muzzle"; _weapon_root.add_child(_muzzle)
	_pole_r = Node3D.new(); _pole_r.position = Vector3(0.55, -0.6, 0.1); _sway_root.add_child(_pole_r)
	_pole_l = Node3D.new(); _pole_l.position = Vector3(-0.55, -0.6, 0.1); _sway_root.add_child(_pole_l)
	_arms = ARMS_SCENE.instantiate()
	_arms.name = "Arms"
	_arms.scale = Vector3.ONE * ARMS_SCALE
	_arms.rotation_degrees.y = 180
	_arms.position = ARMS_OFFSET
	_sway_root.add_child(_arms)
	ModelFix.fix(_arms)
	var sk: Skeleton3D = _arms.find_children("*", "Skeleton3D", true, false)[0]
	_ik = TwoBoneIK3D.new()
	_ik.name = "ArmIK"
	sk.add_child(_ik)
	_ik.setting_count = 2
	_ik.set_root_bone_name(0, "R_arm_023"); _ik.set_middle_bone_name(0, "R_elbow_024"); _ik.set_end_bone_name(0, "R_wrist_025")
	_ik.set_root_bone_name(1, "L_arm_01"); _ik.set_middle_bone_name(1, "L_elbow_02"); _ik.set_end_bone_name(1, "L_wrist_03")
	_ik.set_target_node(0, _ik.get_path_to(_grip_t)); _ik.set_pole_node(0, _ik.get_path_to(_pole_r))
	_ik.set_target_node(1, _ik.get_path_to(_support_t)); _ik.set_pole_node(1, _ik.get_path_to(_pole_l))
	_hands = HandAlign.new()
	_hands.name = "HandAlign"
	sk.add_child(_hands)
	_hands.setup(sk, ["R_wrist_025", "L_wrist_03"], [_grip_t, _support_t])
	_skeleton = sk
	# muzzle flash
	_flash = MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(0.14, 0.14); _flash.mesh = q
	_flash_mat = StandardMaterial3D.new()
	_flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_flash_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_flash_mat.albedo_color = Color(1.0, 0.9, 0.45, 0.0)
	_flash.material_override = _flash_mat
	_muzzle.add_child(_flash)

## Swap the held weapon model and re-target the hands.
func set_weapon(w: WeaponData) -> void:
	data = w
	if _model:
		_model.get_parent().remove_child(_model)
		_model.queue_free()
	_model = w.model.instantiate()
	_model.name = "Model"
	ModelFix.fix(_model)
	var basis := Basis.from_euler(w.model_rotation_deg * (PI / 180.0)).scaled(Vector3.ONE * w.model_scale)
	_model.transform = Transform3D(basis, -(basis * w.grip_point))
	_weapon_root.add_child(_model)
	_grip_t.position = Vector3.ZERO
	_grip_t.rotation = Vector3.ZERO
	if w.two_handed:
		_support_t.position = basis * (w.support_point - w.grip_point)
	else:
		_support_t.position = Vector3(-0.35, -0.75, 0.45)  # rest the free hand out of view
	_muzzle.position = basis * (w.muzzle_point - w.grip_point)
	_arms.position = w.arms_offset
	_hands.set_offset(0, w.right_hand_rot_deg)
	_hands.set_offset(1, w.left_hand_rot_deg)
	if debug_markers:
		for n in [[_grip_t, Color.RED], [_support_t, Color.GREEN], [_muzzle, Color.YELLOW]]:
			for c in n[0].get_children(): if c.name == "Dbg": c.queue_free()
			var mi := MeshInstance3D.new(); mi.name = "Dbg"
			var sm := SphereMesh.new(); sm.radius = 0.012; sm.height = 0.024; mi.mesh = sm
			var mm := StandardMaterial3D.new(); mm.albedo_color = n[1]; mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mm.no_depth_test = true
			mi.material_override = mm
			n[0].add_child(mi)
	_weapon_root.rotation_degrees = w.view_rotation_deg
	_flash.visible = not w.melee

func muzzle_global() -> Vector3:
	return _muzzle.global_position

func kick(amount := 1.0) -> void:
	_recoil = minf(_recoil + amount, 1.8)
	if data and not data.melee:
		_flash_mat.albedo_color.a = 1.0
		_flash.rotation.z = randf() * TAU

func play_swing() -> void:
	_play([[Vector3(deg_to_rad(10), deg_to_rad(35), deg_to_rad(-20)), Vector3(0.05, 0.03, 0.05), 0.08],
		[Vector3(deg_to_rad(-15), deg_to_rad(-40), deg_to_rad(25)), Vector3(-0.12, -0.02, -0.12), 0.12],
		[Vector3.ZERO, Vector3.ZERO, 0.22]])

func play_reload(duration: float) -> void:
	_play([[Vector3(deg_to_rad(-20), deg_to_rad(10), deg_to_rad(40)), Vector3(0, -0.04, 0.02), duration * 0.3],
		[Vector3(deg_to_rad(-26), deg_to_rad(10), deg_to_rad(40)), Vector3(0, -0.08, 0.02), duration * 0.35],
		[Vector3.ZERO, Vector3.ZERO, duration * 0.35]])

func play_draw(duration := 0.35) -> void:
	_weapon_root.rotation = Vector3(deg_to_rad(-60), 0, deg_to_rad(10))
	_weapon_root.position = Vector3(0, -0.25, 0.05)
	_play([[Vector3.ZERO, Vector3.ZERO, duration]])

func _play(keys: Array) -> void:
	if _anim_tween: _anim_tween.kill()
	_anim_tween = create_tween()
	var base_rot := (data.view_rotation_deg if data else Vector3.ZERO) * (PI / 180.0)
	for k in keys:
		_anim_tween.set_parallel(true)
		_anim_tween.tween_property(_weapon_root, "rotation", base_rot + k[0], k[2]).set_trans(Tween.TRANS_SINE)
		_anim_tween.tween_property(_weapon_root, "position", k[1], k[2]).set_trans(Tween.TRANS_SINE)
		_anim_tween.set_parallel(false)
		_anim_tween.tween_interval(0.0)

func update_view(delta: float, aiming: bool, move_speed: float, on_floor: bool) -> void:
	if data == null:
		return
	_aim = move_toward(_aim, 1.0 if aiming else 0.0, delta * 7.0)
	_recoil = move_toward(_recoil, 0.0, delta * 8.0)
	if on_floor and move_speed > 0.5:
		_bob_t += delta * move_speed * 1.9
	var bob_amt := lerpf(1.0, 0.15, _aim) * clampf(move_speed / 5.0, 0.0, 1.0)
	var bob := Vector3(sin(_bob_t) * 0.011, absf(cos(_bob_t)) * 0.011, 0) * bob_amt
	var base := data.view_hip.lerp(data.view_aim, ease(_aim, 0.6))
	_sway_root.position = base + bob + Vector3(0, 0, _recoil * 0.03 * data.recoil_kick)
	_sway_root.rotation.x = _recoil * deg_to_rad(3.5) * data.recoil_kick
	_flash_mat.albedo_color.a = move_toward(_flash_mat.albedo_color.a, 0.0, delta * 20.0)
