class_name Player
extends CharacterBody3D
## Third-person player: walk / run / crouch with acceleration and braking, camera-relative
## movement, stairs via ramps, interaction search, footsteps, outfit visuals.

const WALK_SPEED := 2.0
const RUN_SPEED := 4.4
const CROUCH_SPEED := 1.25
const ACCEL := 9.0
const DECEL := 12.0
const TURN_SPEED := 10.0
const GRAVITY := 18.0

var body: Node3D                  # RiggedCharacter (imported model) or Humanoid fallback
var cam_rig: FollowCamera
var input_dir := Vector2.ZERO     # from keyboard or touch joystick, x right, y forward
var run_held := false
var run_toggle := false
var crouch_toggle := false
var controls_locked := false
var focused: Node = null
var weapon: Weapon
var _shoot_anim := 0.0
var trigger_held := false        # fire button / key held (automatic weapons)
var garrote_target: NPC = null   # someone who can be taken down from behind right now
var takedown: TakedownScene = null
const GARROTE_RANGE := 1.35
const GARROTE_BACK_DOT := 0.45   # player must be in the target's rear cone
var action_anim := ""
var _step_accum := 0.0
var _scan_timer := 0.0
var _col_stand: CollisionShape3D
var _shape_stand: CapsuleShape3D


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | 4
	floor_max_angle = deg_to_rad(48.0)
	floor_snap_length = 0.45
	floor_stop_on_slope = true
	floor_constant_speed = true
	safe_margin = 0.02
	_col_stand = CollisionShape3D.new()
	_shape_stand = CapsuleShape3D.new()
	_shape_stand.radius = 0.3
	_shape_stand.height = 1.75
	_col_stand.shape = _shape_stand
	_col_stand.position = Vector3(0, 0.875, 0)
	add_child(_col_stand)
	body = RiggedCharacter.new() if RiggedCharacter.is_available() else Humanoid.new()
	body.name = "Body"
	add_child(body)
	body.build(_player_look(), 0.0, 7)
	Events.outfit_changed.connect(_on_outfit_changed)
	weapon = Weapon.new()
	weapon.name = "Weapon"
	weapon.owner_player = self
	add_child(weapon)


func _player_look() -> Dictionary:
	var o := GameData.outfit(GameState.outfit)
	return {
		"style": o.get("style", "suit"), "colors": o.get("colors", {}),
		"skin": "#d8b294", "hair": "#1e1814", "hair_style": "short",
		"height": 1.03, "build": 1.0, "female": false,
	}


func _on_outfit_changed(id: String) -> void:
	body.apply_outfit(GameData.outfit(id))


func is_running() -> bool:
	return (run_held or run_toggle) and not crouch_toggle and input_dir.length() > 0.3


func is_crouching() -> bool:
	return crouch_toggle


func horizontal_speed() -> float:
	return Vector2(velocity.x, velocity.z).length()


func _physics_process(delta: float) -> void:
	var dir := Vector3.ZERO
	var kb := Input.get_vector("move_left", "move_right", "move_back", "move_forward")
	var stick := input_dir if input_dir.length() > kb.length() else kb
	if Input.is_action_pressed("run"):
		run_held = true
	elif kb.length() > 0.0:
		run_held = false
	if controls_locked:
		stick = Vector2.ZERO
	if stick.length() > 1.0:
		stick = stick.normalized()
	var yaw := cam_rig.get_yaw() if cam_rig else rotation.y
	var fwd := Vector3(-sin(yaw), 0, -cos(yaw))
	var right := Vector3(cos(yaw), 0, -sin(yaw))
	dir = (right * stick.x + fwd * stick.y)
	var target_speed := WALK_SPEED
	if crouch_toggle:
		target_speed = CROUCH_SPEED
	elif is_running():
		target_speed = RUN_SPEED
	# analog stick: partial deflection = slower walk
	var want := dir * target_speed * clampf(stick.length() * 1.25, 0.0, 1.0)
	var hv := Vector3(velocity.x, 0, velocity.z)
	var rate := ACCEL if want.length() > hv.length() else DECEL
	hv = hv.move_toward(want, rate * delta * maxf(target_speed, 2.0))
	velocity.x = hv.x
	velocity.z = hv.z
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.5
	move_and_slide()
	# turn body toward motion
	if hv.length() > 0.15:
		var target_yaw := atan2(-hv.x, -hv.z)
		body.rotation.y = lerp_angle(body.rotation.y, target_yaw, clampf(TURN_SPEED * delta, 0.0, 1.0))
	var spd := horizontal_speed()
	var act := action_anim
	if weapon and weapon.drawn and act == "":
		act = "reload" if weapon.reloading else ("shoot" if _shoot_anim > 0.0 else ("draw" if weapon.busy > 0.0 else "aim"))
		# while aiming the body faces where the camera looks
		if cam_rig:
			body.rotation.y = lerp_angle(body.rotation.y, cam_rig.get_yaw(), clampf(delta * 14.0, 0.0, 1.0))
	_shoot_anim = maxf(0.0, _shoot_anim - delta)
	body.animate(delta, spd, crouch_toggle, act)
	_footsteps(delta, spd)
	_scan_timer -= delta
	if _scan_timer <= 0.0:
		_scan_timer = 0.1
		_scan_interactables()
		garrote_target = _find_garrote_target()
	if global_position.y < -20.0:
		# fell out of the world: back to a safe point
		if GameState.world and GameState.world.has_method("respawn_player"):
			GameState.world.respawn_player()


func _process(_delta: float) -> void:
	if weapon == null:
		return
	if cam_rig:
		cam_rig.aiming = weapon.drawn
		cam_rig.aim_fov = weapon.aim_fov()
	if weapon.drawn and cam_rig:
		var hp: Vector3 = body.hand.global_position if body is RiggedCharacter and body.hand else global_position + Vector3(0.25, 1.35, 0)
		var ray := cam_rig.aim_ray()
		weapon.global_position = hp
		var aim_at: Vector3 = ray[1]
		if hp.distance_to(aim_at) > 0.5:
			weapon.look_at(aim_at, Vector3.UP)
		# the hand holds the grip, which sits behind the centre of the gun
		weapon.global_position = hp - weapon.global_transform.basis.z * float(weapon.def.get("grip", 0.04))
	# automatic weapons keep firing while the trigger is held
	if trigger_held and weapon.drawn and weapon.is_auto():
		fire_weapon()


func toggle_weapon() -> void:
	if controls_locked or GameState.carried_weapons().is_empty():
		return
	if not GameState.has_item(weapon.wid):
		weapon.set_weapon(GameState.carried_weapons()[0])
		GameState.equipped = weapon.wid
	weapon.toggle()
	if weapon.drawn:
		run_toggle = false


func fire_weapon() -> Dictionary:
	if weapon == null or not weapon.drawn or controls_locked or cam_rig == null:
		return {}
	var ray := cam_rig.aim_ray(weapon.fire_range())
	var res := weapon.fire(ray[0], ray[1])
	if res.is_empty():
		return res
	_shoot_anim = 0.25
	if res.get("npc") != null:
		Events.hit_marker.emit(bool(res["killed"]))
	# anyone who sees the shot reacts at once
	if GameState.world:
		for n in GameState.world.npcs:
			var npc: NPC = n
			if npc.is_dead() or not npc.sees_player:
				continue
			if npc.is_guard:
				npc.last_known = global_position
				npc.start_alert()
			else:
				npc.start_panic(global_position)
	return res


## Someone standing within reach with their back to the player, unaware, same floor.
## Returns null when the takedown is not possible (no wire, busy, gun drawn, seen...).
func _find_garrote_target() -> NPC:
	if controls_locked or not GameState.has_item("fiber_wire") or GameState.world == null:
		return null
	if (weapon and weapon.drawn) or GameState.alarm_active and GameState.is_compromised():
		return null
	var best: NPC = null
	var bd := GARROTE_RANGE
	for n in GameState.world.npcs:
		var npc: NPC = n
		if npc.is_dead() or not npc.can_be_taken_down():
			continue
		var d := npc.global_position - global_position
		if absf(d.y) > 0.5:
			continue
		d.y = 0.0
		var dist := d.length()
		if dist > bd or dist < 0.15:
			continue
		var nf := -npc.global_transform.basis.z
		nf.y = 0.0
		# the target faces away from the player: its forward points along player->target
		if nf.normalized().dot(d / dist) < GARROTE_BACK_DOT:
			continue
		# the player looks roughly at the target too (no takedown by walking past)
		var pf := -body.global_transform.basis.z
		pf.y = 0.0
		if pf.normalized().dot(d / dist) < 0.2:
			continue
		bd = dist
		best = npc
	return best


## Starts the fiber-wire takedown on garrote_target (dedicated button only).
func start_garrote() -> bool:
	if takedown != null and is_instance_valid(takedown):
		return false
	var tgt := _find_garrote_target()
	if tgt == null or GameState.world == null:
		return false
	var sc := TakedownScene.new()
	sc.name = "Takedown"
	GameState.world.add_child(sc)
	if not sc.start(self, tgt, GameState.world):
		sc.queue_free()
		return false
	takedown = sc
	garrote_target = null
	return true


## Uses the active tool: a coin is thrown to where the camera looks (max 14 m) and the
## people near the landing spot walk over to check the noise.
func use_tool() -> bool:
	if controls_locked or GameState.active_tool != "coin" or GameState.coins <= 0 or cam_rig == null:
		return false
	var ray := cam_rig.aim_ray(14.0)
	var land: Vector3 = ray[1]
	GameState.coins -= 1
	if GameState.coins <= 0:
		GameState.remove_item("coin")
		GameState.active_tool = ""
	action_anim = "throw"
	var d := land - global_position
	body.rotation.y = atan2(-d.x, -d.z)
	await get_tree().create_timer(0.45).timeout
	action_anim = ""
	await get_tree().create_timer(0.25).timeout
	Sfx.play_at("coin_throw", land, -2.0, randf_range(0.95, 1.05), 14.0)
	if GameState.world:
		for n in GameState.world.npcs:
			var npc: NPC = n
			if not npc.is_dead() and npc.global_position.distance_to(land) < 7.5:
				npc.hear_distraction(land)
	return true


## Next carried weapon (HUD tap, key 2). Animated swap when drawn.
func cycle_weapon(step: int = 1) -> void:
	var list := GameState.carried_weapons()
	if controls_locked or list.size() < 2 or weapon == null:
		return
	var i := list.find(weapon.wid)
	select_weapon(list[(i + step + list.size()) % list.size()])


func select_weapon(id: String) -> void:
	if weapon == null or not GameState.has_item(id) or not GameData.weapons.has(id):
		return
	weapon.switch_to(id)
	Events.toast(Loc.t(str(GameData.item(id).get("name_key", id))), "info")


func reload_weapon() -> void:
	if weapon:
		weapon.reload()


func _footsteps(delta: float, spd: float) -> void:
	if spd < 0.4 or not is_on_floor():
		_step_accum = 0.0
		return
	var interval := 0.52 if spd < 3.0 else 0.33
	if crouch_toggle:
		interval = 0.7
	_step_accum += delta
	if _step_accum >= interval:
		_step_accum = 0.0
		var outside: bool = GameState.world != null and GameState.world.has_method("is_outdoors") and GameState.world.is_outdoors(global_position)
		var n := ("step_concrete_%d" if outside else "step_tile_%d") % (randi() % 4 + 1)
		var vol := -14.0 if crouch_toggle else (-6.0 if spd > 3.0 else -10.0)
		Sfx.play_at(n, global_position, vol, randf_range(0.93, 1.07), 16.0)


func _scan_interactables() -> void:
	var best: Node = null
	var best_score := INF
	var facing := -body.global_transform.basis.z
	var my := global_position
	for n in get_tree().get_nodes_in_group("interactable"):
		var it: Node3D = n
		if not it.is_inside_tree() or not it.visible:
			continue
		if not it.call("can_interact"):
			continue
		var fp: Vector3 = it.call("focus_point")
		var r: float = it.get("radius")
		var d := Vector2(fp.x - my.x, fp.z - my.z)
		var dist := d.length()
		if dist > r or absf(fp.y - my.y) > 1.7:
			continue
		var dir3 := Vector3(d.x, 0, d.y).normalized() if dist > 0.05 else facing
		var facing_pen := (1.0 - facing.dot(dir3)) * 0.6
		var score := dist + facing_pen
		if score < best_score:
			best_score = score
			best = it
	if best != focused:
		if focused and is_instance_valid(focused):
			focused.call("set_focused", false)
		focused = best
		if focused:
			focused.call("set_focused", true)


func try_interact() -> void:
	if controls_locked or focused == null or not is_instance_valid(focused):
		return
	if not focused.call("can_interact"):
		return
	var target: Node3D = focused
	# face the target
	var tp: Vector3 = target.call("focus_point")
	var d := tp - global_position
	if Vector2(d.x, d.z).length() > 0.1:
		body.rotation.y = atan2(-d.x, -d.z)
	target.call("interact", self)


## Change into clothes from the inventory (taken from a locker or a body).
## The outfit switches only after the changing animation; the message comes after that.
func wear_outfit(oid: String) -> void:
	if controls_locked or GameState.outfit == oid:
		return
	if weapon:
		weapon.holster()
	Sfx.play_ui("cloth")
	await play_change()
	GameState.set_outfit(oid)
	Events.toast(Loc.t("msg_outfit", [Loc.t(GameData.outfit(oid).get("name_key", oid))]), "outfit")


## Short changing animation used by lockers (awaited).
func play_change() -> void:
	controls_locked = true
	action_anim = "change"
	await get_tree().create_timer(1.1).timeout
	action_anim = ""
	controls_locked = false


func toggle_crouch() -> void:
	crouch_toggle = not crouch_toggle
	if crouch_toggle:
		run_toggle = false


func toggle_run() -> void:
	run_toggle = not run_toggle
	if run_toggle:
		crouch_toggle = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		try_interact()
	elif event.is_action_pressed("weapon"):
		toggle_weapon()
	elif event.is_action_pressed("fire"):
		trigger_held = true
		fire_weapon()
	elif event.is_action_released("fire"):
		trigger_held = false
	elif event.is_action_pressed("next_weapon"):
		cycle_weapon()
	elif event.is_action_pressed("garrote"):
		start_garrote()
	elif event.is_action_pressed("use_tool"):
		use_tool()
	elif event.is_action_pressed("reload"):
		reload_weapon()
	elif event.is_action_pressed("crouch"):
		toggle_crouch()
