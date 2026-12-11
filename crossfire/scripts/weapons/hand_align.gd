class_name HandAlign
extends SkeletonModifier3D
## Runs after the arm IK: turns each wrist so the palm sits on the weapon the way the
## weapon's data asks (extra rotation over the model's own relaxed hand pose).

var hands: Array[Dictionary] = []   # {bone:int, target:Node3D, offset:Basis}
var _rest_basis: Dictionary = {}
## skeleton space -> weapon frame (the arms model is turned 180° to face the camera's -Z)
var frame := Basis(Vector3.UP, PI)

func setup(sk: Skeleton3D, bone_names: Array, targets: Array) -> void:
	hands.clear()
	for i in bone_names.size():
		var b := sk.find_bone(bone_names[i])
		hands.append({"bone": b, "target": targets[i], "offset": Basis()})
		# wrist orientation of the authored pose, relative to the skeleton
		_rest_basis[b] = sk.get_bone_global_pose(b).basis.orthonormalized()

func set_offset(index: int, euler_deg: Vector3) -> void:
	hands[index].offset = Basis.from_euler(euler_deg * (PI / 180.0))

func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	var sk_inv := sk.global_transform.affine_inverse()
	for h in hands:
		var t: Node3D = h.target
		if t == null or not is_instance_valid(t):
			continue
		var pose := sk.get_bone_global_pose(h.bone)
		# target frame expressed in skeleton space, then apply the authored relaxed hand
		var tb: Basis = (sk_inv.basis * t.global_transform.basis).orthonormalized()
		var b: Basis = tb * h.offset * frame * _rest_basis[h.bone]
		sk.set_bone_global_pose(h.bone, Transform3D(b, pose.origin))
