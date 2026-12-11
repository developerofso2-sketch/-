class_name Hurtbox
extends Area3D
## A hit zone on a target. Lives on physics layer 3 ("hurtbox") so that only the
## hit-detection ray sees it; movement collisions use the target's own body.

@export_enum("head", "body", "limb") var zone: String = "body"
@export var receiver_path: NodePath  ## node that implements `receive_hit(info: HitInfo)`

const LAYER_HURTBOX := 1 << 2

func _ready() -> void:
	collision_layer = LAYER_HURTBOX
	collision_mask = 0
	monitoring = false
	monitorable = true

func get_receiver() -> Node:
	if receiver_path.is_empty():
		return null
	return get_node_or_null(receiver_path)
