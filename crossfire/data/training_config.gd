class_name TrainingConfig
extends Resource
## All tunable arcade values for TRAINING live here (data, not code).
## Edit res://data/training_config.tres to rebalance without touching scripts.

@export_group("Targets")
@export var dummy_max_health: float = 100.0
@export var dummy_respawn_delay: float = 2.5   ## used only in endless mode
@export var min_targets: int = 1
@export var max_targets: int = 16
@export var moving_target_speed: float = 2.2   ## m/s along the rail
@export var moving_target_travel: float = 3.0  ## half-length of the rail, metres

@export_group("Hit zones")
@export var head_multiplier: float = 2.5
@export var limb_multiplier: float = 0.75

@export_group("Loadout")
@export var primary_t: WeaponData = preload("res://data/weapons/ak47.tres")
@export var primary_ct: WeaponData = preload("res://data/weapons/m4a1.tres")
@export var secondary: WeaponData = preload("res://data/weapons/glock17.tres")
@export var melee: WeaponData = preload("res://data/weapons/m9.tres")
@export var switch_time: float = 0.35

@export_group("Markers")
@export var hitmarker_duration: float = 0.22
@export var elimination_marker_duration: float = 0.55

@export_group("Player")
@export var player_max_health: float = 100.0
@export var walk_speed: float = 5.6
@export var crouch_speed: float = 2.6
@export var aim_speed: float = 3.4
@export var jump_velocity: float = 5.4
@export var gravity: float = 16.0
@export var acceleration: float = 40.0
@export var air_control: float = 0.35
@export var look_base_sensitivity: float = 0.16 ## degrees per pixel at 1.0
@export var fov_default: float = 78.0
@export var fov_aim: float = 52.0
