class_name TakedownScene
extends Node3D
## Fiber-wire takedown: a short staged scene, not a combat move. It can only start from
## behind a standing, unaware person (Player.garrote_target) with the dedicated button.
## Phases (both characters synchronised on one clock):
##   approach 0.00-0.40  the player steps in behind the target, both face the same way
##   grab     0.40-0.75  wire over the head (player "garrote_grab", target "seized")
##   hold     0.75-2.90  player pulls ("garrote_pull"), target struggles ("struggle"), sway
##   lower    2.90-3.70  target goes limp (Death01), player lowers them ("garrote_lower")
## A side camera frames both. Controls are always handed back in _end(), whatever happens:
## if a guard sees it, the target becomes invalid or the scene overruns, it breaks off and
## the target fights free (before the lower phase) and raises the alarm.

signal finished(success: bool)

const APPROACH := 0.40
const GRAB := 0.75
const HOLD_END := 2.90
const END := 3.70
const WATCHDOG := 6.0

var player: Player
var target: NPC
var world: Node
var t := 0.0
var active := false
var outcome := ""                 # "", "done", "broken"
var _start_pos := Vector3.ZERO
var _behind := Vector3.ZERO
var _yaw := 0.0
var _cam: Camera3D
var _prev_cam: Camera3D
var _wire: MeshInstance3D
var _wire_mesh: ImmediateMesh
var _target_base_rot := 0.0
var _sound_pull := false


## Validates again (the button may be stale) and starts. Returns false if not allowed.
func start(p: Player, n: NPC, w: Node) -> bool:
	if p == null or n == null or not is_instance_valid(n) or not n.can_be_taken_down():
		return false
	if p.controls_locked or not GameState.has_item("fiber_wire"):
		return false
	player = p
	target = n
	world = w
	active = true
	outcome = ""
	t = 0.0
	if player.weapon:
		player.weapon.holster()
	player.controls_locked = true
	player.crouch_toggle = false
	player.run_toggle = false
	player.trigger_held = false
	player.velocity = Vector3.ZERO
	target.begin_takedown()
	world.set("takedown_active", true)
	_yaw = target.rotation.y
	_target_base_rot = target.body.rotation.y
	var fwd := -target.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
	_behind = target.global_position - fwd * 0.42
	_behind.y = player.global_position.y
	_start_pos = player.global_position
	_setup_camera(fwd)
	_setup_wire()
	Sfx.play_at("cloth", player.global_position, -6.0)
	return true


func _setup_camera(fwd: Vector3) -> void:
	_prev_cam = get_viewport().get_camera_3d()
	_cam = Camera3D.new()
	_cam.name = "TakedownCamera"
	add_child(_cam)
	var side := fwd.cross(Vector3.UP).normalized()
	var focus := target.global_position + Vector3(0, 1.35, 0)
	var eye := focus + side * 2.3 + fwd * 0.9 + Vector3(0, 0.35, 0)
	# keep the camera out of walls: pull it in along the ray if something is in the way
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(focus, eye, 1 | 4)
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		var other := focus - side * 2.3 + fwd * 0.9 + Vector3(0, 0.35, 0)
		var q2 := PhysicsRayQueryParameters3D.create(focus, other, 1 | 4)
		var hit2 := space.intersect_ray(q2)
		if hit2.is_empty():
			eye = other
		else:
			eye = focus + ((hit["position"] as Vector3) - focus) * 0.85
	_cam.fov = 52.0
	_cam.global_position = eye
	_cam.look_at(focus, Vector3.UP)
	_cam.current = true


func _setup_wire() -> void:
	_wire_mesh = ImmediateMesh.new()
	_wire = MeshInstance3D.new()
	_wire.mesh = _wire_mesh
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.78, 0.8, 0.82)
	_wire.material_override = m
	_wire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_wire.top_level = true
	add_child(_wire)
	_wire.visible = false


func _physics_process(delta: float) -> void:
	if not active:
		return
	t += delta
	if not _valid():
		_break()
		return
	# a guard who sees the scene breaks it off (civilians panic through their own perception)
	if t < HOLD_END:
		for n in world.npcs:
			var o: NPC = n
			if o != target and o.is_guard and not o.is_dead() and o.sees_player:
				_break()
				return
	if t > WATCHDOG:
		_break()
		return
	_drive(delta)
	if t >= END:
		_end(true)


func _valid() -> bool:
	return is_instance_valid(target) and is_instance_valid(player) and target.state == NPC.S.TAKEDOWN


func _drive(delta: float) -> void:
	# position: the player glides in behind the target and both face the same way
	var k := clampf(t / APPROACH, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	var pos := _start_pos.lerp(_behind, k)
	player.global_position = Vector3(pos.x, player.global_position.y, pos.z)
	player.body.rotation.y = lerp_angle(player.body.rotation.y, _yaw, clampf(delta * 12.0, 0.0, 1.0))
	if t < APPROACH:
		player.action_anim = ""
		target.takedown_act = ""
	elif t < GRAB:
		player.action_anim = "garrote_grab"
		target.takedown_act = "seized"
		_wire.visible = true
	elif t < HOLD_END:
		player.action_anim = "garrote_pull"
		target.takedown_act = "struggle"
		if not _sound_pull:
			_sound_pull = true
			Sfx.play_at("wire_pull", target.global_position + Vector3.UP * 1.4, -6.0, 1.0, 10.0)
			Sfx.play_at("struggle", target.global_position + Vector3.UP, -4.0, 0.9, 10.0)
		# the struggle sways the target and drags it back toward the player
		var sway := sin(t * 11.0) * 0.12 * (1.0 - (t - GRAB) / (HOLD_END - GRAB) * 0.6)
		target.body.rotation.y = _target_base_rot + sway
		var lean := clampf((t - GRAB) / 0.6, 0.0, 1.0)
		target.body.rotation.x = -0.18 * lean
	else:
		if target.takedown_act != "":
			target.takedown_act = ""
			target.body.rotation.x = 0.0
			target.body.rotation.y = _target_base_rot
			target.finish_takedown()
			_wire.visible = false
		player.action_anim = "garrote_lower"
	# the camera drifts a little so the shot is not static
	if _cam:
		_cam.fov = lerpf(52.0, 44.0, clampf(t / END, 0.0, 1.0))
	_draw_wire()


func _draw_wire() -> void:
	if not _wire.visible:
		return
	var pb: RiggedCharacter = player.body as RiggedCharacter
	var tb: RiggedCharacter = target.body as RiggedCharacter
	var lh := pb.bone_world("LeftHand") if pb else player.global_position + Vector3(-0.2, 1.3, 0)
	var rh := pb.bone_world("RightHand") if pb else player.global_position + Vector3(0.2, 1.3, 0)
	var neck := tb.bone_world("Neck") if tb else target.global_position + Vector3(0, 1.5, 0)
	var fwd := Vector3(-sin(_yaw), 0, -cos(_yaw))
	var side := fwd.cross(Vector3.UP).normalized()
	var front := neck + fwd * 0.07
	var pts := [lh, front - side * 0.06, front + side * 0.06, rh]
	_wire_mesh.clear_surfaces()
	_wire_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for p in pts:
		_wire_mesh.surface_add_vertex(p)
	_wire_mesh.surface_end()


func _break() -> void:
	if outcome != "":
		return
	if is_instance_valid(target) and target.state == NPC.S.TAKEDOWN:
		target.body.rotation.x = 0.0
		target.escape_takedown(player.global_position if is_instance_valid(player) else target.global_position)
	_end(false)


## Always runs exactly once: hands control back and removes the scene's camera and wire.
func _end(success: bool) -> void:
	if outcome != "":
		return
	outcome = "done" if success else "broken"
	active = false
	if is_instance_valid(player):
		player.action_anim = ""
		player.controls_locked = false
		player.velocity = Vector3.ZERO
	if world:
		world.set("takedown_active", false)
	if _cam:
		_cam.current = false
	if _prev_cam and is_instance_valid(_prev_cam):
		_prev_cam.current = true
	if success:
		GameState.stats["takedowns"] = int(GameState.stats.get("takedowns", 0)) + 1
		Events.toast(Loc.t("msg_takedown_done"), "info")
	else:
		Events.toast(Loc.t("msg_takedown_broken"), "warn")
	finished.emit(success)
	queue_free()
