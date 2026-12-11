class_name Player
extends CharacterBody3D
## First-person player: movement, jump, crouch (toggle), aim (toggle), hitscan fire, reload.
## Input comes from InputMap actions, so keyboard/mouse and the on-screen mobile controls
## drive the same code. Look input arrives through add_look().

signal ammo_changed(in_mag: int, mag_size: int)
signal reload_started(duration: float)
signal reload_finished
signal shot_fired
signal hit_registered(info: HitInfo)
signal shot_missed
signal health_changed(value: float, max_value: float)
signal aim_changed(aiming: bool)
signal crouch_changed(crouching: bool)
signal weapon_changed(weapon: WeaponData)

const STAND_HEIGHT := 1.8
const CROUCH_HEIGHT := 1.15
const EYE_STAND := 1.62
const EYE_CROUCH := 1.0

var cfg: TrainingConfig
var head: Node3D
var camera: FPSCamera
var view: WeaponViewModel
var loadout: Array[WeaponData] = []
var weapon: WeaponData
var weapon_index := 0
var _ammo_by_weapon: Dictionary = {}
var _switch_lock := 0.0
var col_shape: CollisionShape3D
var capsule: CapsuleShape3D

var health := 100.0
var ammo := 30
var aiming := false
var crouching := false
var reloading := false
var input_enabled := true
var shots_fired := 0
var spawn_transform: Transform3D

var _look_accum := Vector2.ZERO
var _fire_clock := 0.0
var _rng := RandomNumberGenerator.new()
var _was_on_floor := true
var _step_t := 0.0
var _pitch := 0.0

func _ready() -> void:
	cfg = GameManager.config
	collision_layer = 1 << 1
	collision_mask = (1 << 0) | (1 << 3)
	floor_max_angle = deg_to_rad(50)
	floor_snap_length = 0.35
	capsule = CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = STAND_HEIGHT
	col_shape = CollisionShape3D.new()
	col_shape.shape = capsule
	col_shape.position.y = STAND_HEIGHT * 0.5
	add_child(col_shape)
	head = Node3D.new(); head.name = "Head"; head.position.y = EYE_STAND
	add_child(head)
	camera = FPSCamera.new(); camera.name = "Camera"
	camera.near = 0.03; camera.far = 400.0
	camera.fov = cfg.fov_default; camera.target_fov = cfg.fov_default
	head.add_child(camera)
	camera.make_current()
	view = WeaponViewModel.new(); view.name = "ViewModel"
	camera.add_child(view)
	health = cfg.player_max_health
	set_loadout(GameManager.player_side())
	spawn_transform = global_transform

## Primary depends on the side: T -> AK-47, CT -> M4A1; then Glock-17 and M9 knife.
func set_loadout(side: String) -> void:
	loadout = [cfg.primary_t if side == "T" else cfg.primary_ct, cfg.secondary, cfg.melee]
	_ammo_by_weapon.clear()
	for w in loadout:
		_ammo_by_weapon[w.id] = w.magazine_size
	weapon = null  # fresh loadout: do not store the old magazine back
	equip(0, true)

func equip(index: int, instant := false) -> void:
	index = clampi(index, 0, loadout.size() - 1)
	if weapon and index == weapon_index and not instant:
		return
	if weapon:
		_ammo_by_weapon[weapon.id] = ammo
	reloading = false
	weapon_index = index
	weapon = loadout[index]
	ammo = _ammo_by_weapon.get(weapon.id, weapon.magazine_size)
	view.set_weapon(weapon)
	if not instant:
		view.play_draw(cfg.switch_time)
		_switch_lock = cfg.switch_time
		AudioManager.play("draw", -6.0)
	if aiming and weapon.melee:
		_set_aim(false)
	weapon_changed.emit(weapon)
	ammo_changed.emit(ammo, weapon.magazine_size)

func next_weapon() -> void:
	equip((weapon_index + 1) % loadout.size())

func add_look(delta_px: Vector2) -> void:
	_look_accum += delta_px

func _unhandled_input(event: InputEvent) -> void:
	# desktop testing: mouse look while the right button is not used for UI
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		add_look(event.relative)

func respawn_at(t: Transform3D) -> void:
	spawn_transform = t
	global_transform = Transform3D(Basis(), t.origin)
	rotation.y = t.basis.get_euler().y
	_pitch = 0.0
	head.rotation.x = 0.0
	velocity = Vector3.ZERO
	health = cfg.player_max_health
	reloading = false
	shots_fired = 0
	if aiming: _set_aim(false)
	if crouching: _set_crouch(false)
	set_loadout(GameManager.player_side())
	health_changed.emit(health, cfg.player_max_health)

func _physics_process(delta: float) -> void:
	_apply_look()
	if input_enabled:
		if Input.is_action_just_pressed("crouch"): _set_crouch(not crouching)
		if Input.is_action_just_pressed("aim"): _set_aim(not aiming)
		if Input.is_action_just_pressed("reload"): start_reload()
		if Input.is_action_just_pressed("switch_weapon"): next_weapon()
		for i in 3:
			if Input.is_action_just_pressed("weapon_%d" % (i + 1)): equip(i)
	_move(delta)
	_handle_fire(delta)
	var hspeed := Vector2(velocity.x, velocity.z).length()
	view.update_view(delta, aiming, hspeed, is_on_floor())
	head.position.y = lerpf(head.position.y, EYE_CROUCH if crouching else EYE_STAND, 1.0 - exp(-delta * 12.0))
	if global_position.y < -25.0:
		respawn_at(spawn_transform)

func _apply_look() -> void:
	if _look_accum == Vector2.ZERO:
		return
	var sens: float = cfg.look_base_sensitivity * float(Settings.get_value("look_sensitivity"))
	if aiming:
		sens *= float(Settings.get_value("aim_sensitivity"))
	var inv := -1.0 if Settings.get_value("invert_y") else 1.0
	rotation.y -= deg_to_rad(_look_accum.x * sens)
	_pitch = clampf(_pitch - deg_to_rad(_look_accum.y * sens * inv), deg_to_rad(-88), deg_to_rad(88))
	head.rotation.x = _pitch
	_look_accum = Vector2.ZERO

func _move(delta: float) -> void:
	var input := Vector2.ZERO
	if input_enabled:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (transform.basis * Vector3(input.x, 0, input.y))
	dir.y = 0
	var speed := cfg.walk_speed
	if crouching: speed = cfg.crouch_speed
	elif aiming: speed = cfg.aim_speed
	speed *= weapon.move_speed_mult if weapon else 1.0
	var target := dir * speed  # analog: joystick strength scales speed
	var accel := cfg.acceleration * (1.0 if is_on_floor() else cfg.air_control)
	var hv := Vector3(velocity.x, 0, velocity.z).move_toward(target, accel * delta)
	velocity.x = hv.x; velocity.z = hv.z
	if not is_on_floor():
		velocity.y -= cfg.gravity * delta
	elif input_enabled and Input.is_action_just_pressed("jump"):
		if crouching:
			_set_crouch(false)
		else:
			velocity.y = cfg.jump_velocity
			AudioManager.play("jump", -6.0)
	move_and_slide()
	var on_floor := is_on_floor()
	if on_floor and not _was_on_floor:
		AudioManager.play("land", -4.0)
	_was_on_floor = on_floor
	if on_floor and hv.length() > 1.5:
		_step_t += delta * hv.length()
		if _step_t > 2.1:
			_step_t = 0.0
			AudioManager.play("step", -14.0 if crouching else -9.0)

func _set_crouch(v: bool) -> void:
	if not v and not _can_stand():
		return
	crouching = v
	capsule.height = CROUCH_HEIGHT if v else STAND_HEIGHT
	col_shape.position.y = capsule.height * 0.5
	crouch_changed.emit(v)

func _can_stand() -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var s := CapsuleShape3D.new(); s.radius = capsule.radius * 0.95; s.height = STAND_HEIGHT
	q.shape = s
	q.transform = Transform3D(Basis(), global_position + Vector3(0, STAND_HEIGHT * 0.5 + 0.02, 0))
	q.collision_mask = 1
	q.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

func _set_aim(v: bool) -> void:
	if v and weapon and weapon.melee:
		return
	aiming = v
	camera.target_fov = cfg.fov_aim if v else cfg.fov_default
	aim_changed.emit(v)

func start_reload() -> void:
	if reloading or not weapon.uses_ammo() or ammo >= weapon.magazine_size:
		return
	reloading = true
	var w := weapon
	reload_started.emit(w.reload_time)
	view.play_reload(w.reload_time)
	AudioManager.play("reload", -3.0)
	await get_tree().create_timer(w.reload_time, false).timeout
	if not reloading or weapon != w:
		return
	ammo = w.magazine_size
	reloading = false
	ammo_changed.emit(ammo, w.magazine_size)
	reload_finished.emit()

func _handle_fire(delta: float) -> void:
	# fixed clock (never reset to "now") so the fire rate is frame-rate independent
	_switch_lock = maxf(_switch_lock - delta, 0.0)
	_fire_clock = maxf(_fire_clock - delta, -weapon.fire_interval)
	if not input_enabled or not Input.is_action_pressed("fire") or _switch_lock > 0.0:
		_fire_clock = maxf(_fire_clock, 0.0)
		return
	# semi-automatic weapons fire once per press
	if not weapon.automatic and not Input.is_action_just_pressed("fire"):
		_fire_clock = maxf(_fire_clock, 0.0)
		return
	while _fire_clock <= 0.0:
		if reloading:
			_fire_clock = 0.0
			return
		if weapon.uses_ammo() and ammo <= 0:
			if Input.is_action_just_pressed("fire"):
				AudioManager.play("empty")
			start_reload()
			_fire_clock = 0.0
			return
		fire_once()
		_fire_clock += weapon.fire_interval
		if not weapon.automatic:
			break

## One hitscan shot through the crosshair. Public so tests can drive it.
func fire_once() -> HitInfo:
	var w := weapon
	if w.uses_ammo():
		ammo -= 1
		ammo_changed.emit(ammo, w.magazine_size)
	shots_fired += 1
	var origin := camera.global_position
	var fwd := -camera.global_transform.basis.z
	var moving := Vector2(velocity.x, velocity.z).length() > 1.0
	var spread := w.spread_aim_deg if aiming else w.spread_hip_deg
	if moving: spread *= 1.8
	if shots_fired == 1 or (aiming and not moving): spread *= 0.3
	var dir := HitDetection.apply_spread(fwd, spread, _rng)
	var res := HitDetection.cast(get_world_3d().direct_space_state, origin, dir, w.max_range, [get_rid()])
	if w.melee:
		view.play_swing()
		AudioManager.play("swing", -3.0)
	else:
		view.kick(w.recoil_kick)
		camera.kick((0.6 if aiming else 1.0) * w.recoil_kick)
		AudioManager.play("shot", -4.0, w.shot_pitch)
	shot_fired.emit()
	var end := origin + dir * w.max_range
	if not res.is_empty():
		end = res.position
	if not w.melee:
		Effects.tracer(get_tree().current_scene, view.muzzle_global(), end)
	var info := HitDetection.resolve(res, w.damage, cfg, self)
	if info:
		Effects.impact(get_tree().current_scene, res.position, res.normal, Color(1, 0.35, 0.4) if info.eliminated else Color(1, 1, 1))
		hit_registered.emit(info)
	else:
		if not res.is_empty():
			Effects.impact(get_tree().current_scene, res.position, res.normal, Color(1, 0.85, 0.4, 0.9))
		shot_missed.emit()
	return info
