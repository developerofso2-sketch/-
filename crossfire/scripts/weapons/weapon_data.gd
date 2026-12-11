class_name WeaponData
extends Resource
## One weapon = one .tres in res://data/weapons. Model fitting + gameplay numbers.

@export var id: String = ""
@export var display_name: String = ""
@export_enum("primary", "secondary", "melee") var slot: String = "primary"

@export_group("Model")
@export var model: PackedScene
@export var model_scale: float = 1.0
@export var model_rotation_deg: Vector3 = Vector3.ZERO   ## turns the model so the muzzle points -Z, up +Y
@export var grip_point: Vector3 = Vector3.ZERO           ## model units: where the right hand holds
@export var support_point: Vector3 = Vector3.ZERO        ## model units: where the left hand holds
@export var two_handed := true
@export var muzzle_point: Vector3 = Vector3.ZERO         ## model units
@export var view_hip: Vector3 = Vector3(0.13, -0.19, -0.28)  ## camera space position of the grip
@export var view_aim: Vector3 = Vector3(0.0, -0.13, -0.24)
@export var view_rotation_deg: Vector3 = Vector3.ZERO      ## small cant/tilt of the whole weapon
@export var right_hand_rot_deg: Vector3 = Vector3.ZERO     ## wrist turn on the grip (camera space)
@export var left_hand_rot_deg: Vector3 = Vector3.ZERO      ## wrist turn on the support point
@export var arms_offset: Vector3 = Vector3(0.0, -0.31, -0.13)

@export_group("Gameplay")
@export var damage: float = 30.0
@export var fire_interval: float = 0.1
@export var automatic := true
@export var magazine_size: int = 30
@export var reload_time: float = 2.0
@export var spread_hip_deg: float = 1.0
@export var spread_aim_deg: float = 0.2
@export var max_range: float = 250.0
@export var melee := false            ## knife: short ray, no ammo
@export var recoil_kick: float = 1.0
@export var shot_pitch: float = 1.0
@export var move_speed_mult: float = 1.0

func uses_ammo() -> bool:
	return not melee
