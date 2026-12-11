class_name HitInfo
extends RefCounted
## One registered arcade hit. Passed from HitDetection -> Hurtbox -> target.

var damage: float = 0.0
var zone: String = "body"        # "head", "body", "limb"
var position: Vector3
var normal: Vector3
var direction: Vector3
var source: Node = null
var target: Node = null
var eliminated: bool = false     # filled in by the target after damage is applied
