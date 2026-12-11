class_name Door
extends Interactable
## Sliding door. Opens by itself for NPCs and for the player when the player may pass.
## A locked door (lock_tag) shows why it is locked; keys and outfits open it (see Access).

var width := 1.2
var height := 2.5
var along_x := true          # door plane runs along X (wall at fixed z)
var lock_tag := ""
var glass := false
var double := false
var unlocked_by_code := false
var open_amount := 0.0
var _target := 0.0
var _panels: Array[AnimatableBody3D] = []
var _closed_pos: Array[Vector3] = []
var _check_timer := 0.0
var _was_open := false
var _deny_cooldown := 0.0

static var _mesh_cache: Dictionary = {}


func setup(w: float, h: float, ax: bool, tag: String, is_glass: bool, is_double: bool, mat: Material, frame_mat: Material) -> void:
	width = w
	height = h
	along_x = ax
	lock_tag = tag
	glass = is_glass
	double = is_double
	radius = 1.6
	var n := 2 if double else 1
	var pw := width / n
	for i in n:
		var body := AnimatableBody3D.new()
		body.sync_to_physics = false
		body.collision_layer = 4 if glass else 1
		body.collision_mask = 0
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = Vector3(pw, height, 0.08) if along_x else Vector3(0.08, height, pw)
		cs.shape = sh
		body.add_child(cs)
		var mi := MeshInstance3D.new()
		var key := "%.2f|%.2f|%s" % [pw, height, str(along_x)]
		if not _mesh_cache.has(key):
			var bm := BoxMesh.new()
			bm.size = sh.size
			_mesh_cache[key] = bm
		mi.mesh = _mesh_cache[key]
		mi.material_override = mat
		if glass:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(mi)
		# handle / frame strip
		var strip := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(pw, 0.06, 0.1) if along_x else Vector3(0.1, 0.06, pw)
		strip.mesh = sm
		strip.material_override = frame_mat
		strip.position = Vector3(0, -height * 0.5 + 0.03, 0)
		body.add_child(strip)
		var off := (-width * 0.5 + pw * (i + 0.5))
		var p := Vector3(off, height * 0.5, 0) if along_x else Vector3(0, height * 0.5, off)
		body.position = p
		add_child(body)
		_panels.append(body)
		_closed_pos.append(p)


func marker_offset() -> Vector3:
	return Vector3(0, 1.4, 0)


func is_locked_for_player() -> bool:
	if lock_tag == "" or unlocked_by_code:
		return false
	return not Access.can_open(lock_tag)


func get_prompt() -> String:
	return Loc.t("door_locked")


func get_detail() -> String:
	return Access.key_hint(lock_tag)


func can_interact() -> bool:
	# Only locked doors appear as interactables (to explain the lock).
	return enabled and is_locked_for_player()


func interact(_player: Node) -> void:
	Sfx.play_at("door_locked", global_position + Vector3.UP, -4.0)
	Events.toast(Access.key_hint(lock_tag), "warn")


func unlock_with_code() -> void:
	unlocked_by_code = true
	Sfx.play_at("unlock", global_position + Vector3.UP)


func _physics_process(delta: float) -> void:
	_deny_cooldown = maxf(0.0, _deny_cooldown - delta)
	_check_timer -= delta
	if _check_timer <= 0.0:
		_check_timer = 0.15
		_target = 1.0 if _someone_near() else 0.0
	var prev := open_amount
	open_amount = move_toward(open_amount, _target, delta * 1.8)
	if open_amount != prev:
		var slide := (width / (2 if double else 1)) * 0.95 * smoothstep(0.0, 1.0, open_amount)
		for i in _panels.size():
			var sgn := -1.0 if (double and i == 0) or (not double) else 1.0
			var d := Vector3(sgn * slide, 0, 0) if along_x else Vector3(0, 0, sgn * slide)
			_panels[i].position = _closed_pos[i] + d
	var is_open := open_amount > 0.5
	if is_open != _was_open:
		_was_open = is_open
		if is_open:
			Sfx.play_at("door_slide" if glass else "door_open", global_position + Vector3.UP * 1.2, -10.0 if glass else -8.0, randf_range(0.92, 1.08), 14.0)


func _someone_near() -> bool:
	var w := GameState.world
	if w == null:
		return false
	var gp := global_position
	var r := 2.0 + width * 0.5
	var p: Node3D = w.get("player")
	if p != null and absf(p.global_position.y - gp.y) < 1.5:
		var d := _flat_dist(p.global_position, gp)
		if d < r and not is_locked_for_player():
			return true
	var npcs: Array = w.get("npcs")
	for n in npcs:
		var np: Node3D = n
		if absf(np.global_position.y - gp.y) < 1.5 and _flat_dist(np.global_position, gp) < r:
			return true
	return false


func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
