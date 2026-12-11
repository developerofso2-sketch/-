class_name TargetDummy
extends Node3D
## Training target: health, hit zones, hit reaction, elimination, respawn, optional rail.
## Signals are the only way other systems learn about hits (no polling).

signal damaged(dummy: TargetDummy, info: HitInfo)
signal eliminated(dummy: TargetDummy, info: HitInfo)
signal respawned(dummy: TargetDummy)

@export var team: String = "CT"
@export var max_health: float = 100.0
@export var visual_scene: PackedScene   ## optional replacement model (gets `build(team)` if it has it)
@export var moving := false
@export var rail_axis := Vector3.RIGHT
@export var rail_travel := 3.0
@export var rail_speed := 2.2

var health: float
var alive := true
var _origin: Vector3
var _rail_t := 0.0

var pivot: Node3D
var flinch: Node3D
var sway: Node3D
var visual: Node3D
var body: StaticBody3D
var hurtboxes: Array[Hurtbox] = []
var anim: AnimationPlayer
var bar: MeshInstance3D
var _bar_mat: ShaderMaterial
var _bar_visible_time := 0.0
var _flash_tween: Tween
var _flinch_tween: Tween

const BAR_SHADER := preload("res://assets/shaders/billboard_bar.gdshader")

func _ready() -> void:
	health = max_health
	_origin = position
	_rail_t = randf() * TAU
	_build()
	_build_animations()
	anim.play("idle")
	anim.seek(randf() * 2.0)

func _build() -> void:
	add_to_group("target_dummies")
	# pedestal (stays when the dummy falls)
	var base := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.38; bm.bottom_radius = 0.44; bm.height = 0.08; bm.radial_segments = 8; bm.rings = 1
	base.mesh = bm
	var base_mat := StandardMaterial3D.new()
	base_mat.albedo_color = GameManager.TEAM_COLORS.get(team, Color.WHITE).darkened(0.35)
	base.material_override = base_mat
	base.position.y = 0.04
	add_child(base)

	pivot = Node3D.new(); pivot.name = "Pivot"; add_child(pivot)
	flinch = Node3D.new(); flinch.name = "Flinch"; pivot.add_child(flinch)
	sway = Node3D.new(); sway.name = "Sway"; flinch.add_child(sway)

	if visual_scene:
		visual = visual_scene.instantiate()
		if visual.has_method("build"):
			visual.build(team)
	else:
		var dv := DummyVisual.new()
		dv.build(team)
		visual = dv
	visual.name = "Visual"
	sway.add_child(visual)

	# blocks the player (layer 4), ignored by the shot ray
	body = StaticBody3D.new()
	body.collision_layer = 1 << 3
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new(); cap.radius = 0.35; cap.height = 1.9
	cs.shape = cap; cs.position.y = 0.95
	body.add_child(cs)
	add_child(body)

	# hit zones
	_add_hurtbox("head", _sphere(0.17), Vector3(0, 1.77, 0))
	_add_hurtbox("body", _boxs(Vector3(0.58, 0.72, 0.36)), Vector3(0, 1.28, 0))
	_add_hurtbox("limb", _boxs(Vector3(0.42, 0.92, 0.28)), Vector3(0, 0.46, 0))
	for sx in [-1.0, 1.0]:
		_add_hurtbox("limb", _boxs(Vector3(0.16, 0.66, 0.18)), Vector3(0.38 * sx, 1.22, 0))

	# billboard health bar
	bar = MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(0.7, 0.09)
	bar.mesh = q
	_bar_mat = ShaderMaterial.new(); _bar_mat.shader = BAR_SHADER
	bar.material_override = _bar_mat
	bar.position.y = 2.15
	bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bar)
	_update_bar()
	bar.visible = false

func _sphere(r: float) -> Shape3D:
	var s := SphereShape3D.new(); s.radius = r; return s

func _boxs(size: Vector3) -> Shape3D:
	var s := BoxShape3D.new(); s.size = size; return s

func _add_hurtbox(zone: String, shape: Shape3D, pos: Vector3) -> void:
	var hb := Hurtbox.new()
	hb.zone = zone
	hb.name = "Hurtbox_" + zone
	var cs := CollisionShape3D.new(); cs.shape = shape; cs.position = pos
	hb.add_child(cs)
	sway.add_child(hb)
	hb.receiver_path = hb.get_path_to(self)
	hurtboxes.append(hb)

func _build_animations() -> void:
	anim = AnimationPlayer.new()
	anim.name = "Anim"
	add_child(anim)
	var lib := AnimationLibrary.new()
	# idle: subtle breathing bob + sway (original procedural animation)
	var idle := Animation.new()
	idle.length = 2.4
	idle.loop_mode = Animation.LOOP_LINEAR
	var t := idle.add_track(Animation.TYPE_VALUE)
	idle.track_set_path(t, "Pivot/Flinch/Sway:position")
	idle.track_insert_key(t, 0.0, Vector3.ZERO)
	idle.track_insert_key(t, 1.2, Vector3(0, 0.025, 0))
	idle.track_insert_key(t, 2.4, Vector3.ZERO)
	var r := idle.add_track(Animation.TYPE_VALUE)
	idle.track_set_path(r, "Pivot/Flinch/Sway:rotation")
	idle.track_insert_key(r, 0.0, Vector3(0, deg_to_rad(-3), 0))
	idle.track_insert_key(r, 1.2, Vector3(0, deg_to_rad(3), deg_to_rad(1)))
	idle.track_insert_key(r, 2.4, Vector3(0, deg_to_rad(-3), 0))
	lib.add_animation("idle", idle)
	# die: fall backwards around the pedestal, sink a little
	var die := Animation.new()
	die.length = 0.55
	var d := die.add_track(Animation.TYPE_VALUE)
	die.track_set_path(d, "Pivot:rotation")
	die.track_insert_key(d, 0.0, Vector3.ZERO, 2.0)
	die.track_insert_key(d, 0.42, Vector3(deg_to_rad(84), 0, deg_to_rad(6)), 0.5)
	die.track_insert_key(d, 0.55, Vector3(deg_to_rad(80), 0, deg_to_rad(5)))
	var dp := die.add_track(Animation.TYPE_VALUE)
	die.track_set_path(dp, "Pivot:position")
	die.track_insert_key(dp, 0.0, Vector3.ZERO)
	die.track_insert_key(dp, 0.55, Vector3(0, 0.08, 0))
	lib.add_animation("die", die)
	# respawn: spring back up
	var rs := Animation.new()
	rs.length = 0.5
	var a := rs.add_track(Animation.TYPE_VALUE)
	rs.track_set_path(a, "Pivot:rotation")
	rs.track_insert_key(a, 0.0, Vector3(deg_to_rad(80), 0, 0), 0.5)
	rs.track_insert_key(a, 0.38, Vector3(deg_to_rad(-6), 0, 0))
	rs.track_insert_key(a, 0.5, Vector3.ZERO)
	var ap := rs.add_track(Animation.TYPE_VALUE)
	rs.track_set_path(ap, "Pivot:position")
	rs.track_insert_key(ap, 0.0, Vector3(0, 0.08, 0))
	rs.track_insert_key(ap, 0.5, Vector3.ZERO)
	lib.add_animation("respawn", rs)
	anim.add_animation_library("", lib)
	anim.animation_finished.connect(_on_anim_finished)

func _on_anim_finished(name: StringName) -> void:
	if name == "respawn":
		anim.play("idle")

func _physics_process(delta: float) -> void:
	if moving and alive:
		_rail_t += delta * rail_speed / maxf(rail_travel, 0.1)
		position = _origin + rail_axis.normalized() * sin(_rail_t) * rail_travel
	if _bar_visible_time > 0.0:
		_bar_visible_time -= delta
		_bar_mat.set_shader_parameter("opacity", clampf(_bar_visible_time / 0.4, 0.0, 1.0))
		if _bar_visible_time <= 0.0:
			bar.visible = false

## Called by HitDetection. Returns false when the hit is not accepted (already down).
func receive_hit(info: HitInfo) -> bool:
	if not alive:
		return false
	health = maxf(0.0, health - info.damage)
	info.eliminated = health <= 0.0
	_update_bar()
	bar.visible = true
	_bar_visible_time = 2.0
	_flash(1.6 if info.zone == "head" else 1.0)
	damaged.emit(self, info)
	if info.eliminated:
		_eliminate(info)
	else:
		_flinch_from(info.direction)
	return true

func _eliminate(info: HitInfo) -> void:
	alive = false
	for hb in hurtboxes:
		hb.collision_layer = 0
	body.collision_layer = 0
	anim.play("die")
	eliminated.emit(self, info)

func respawn() -> void:
	health = max_health
	alive = true
	for hb in hurtboxes:
		hb.collision_layer = Hurtbox.LAYER_HURTBOX
	body.collision_layer = 1 << 3
	_update_bar()
	bar.visible = false
	anim.play("respawn")
	respawned.emit(self)

## Instantly back to a fresh state (used by "restart training").
func reset_state() -> void:
	health = max_health
	alive = true
	position = _origin
	for hb in hurtboxes:
		hb.collision_layer = Hurtbox.LAYER_HURTBOX
	body.collision_layer = 1 << 3
	pivot.rotation = Vector3.ZERO
	pivot.position = Vector3.ZERO
	flinch.rotation = Vector3.ZERO
	_update_bar()
	bar.visible = false
	anim.play("idle")

func _update_bar() -> void:
	if _bar_mat == null:
		return
	var f := health / max_health
	_bar_mat.set_shader_parameter("fill", f)
	_bar_mat.set_shader_parameter("fill_color", Color("3cff8f").lerp(Color("ff3355"), 1.0 - f))

func _flash(amount: float) -> void:
	if not visual or not visual.has_method("set_flash"):
		return
	if _flash_tween: _flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_method(visual.set_flash, amount, 0.0, 0.18)

func _flinch_from(dir: Vector3) -> void:
	# lean away from the shot in the dummy's local space, then spring back
	var local := global_transform.basis.inverse() * dir
	var target := Vector3(clampf(-local.z, -1, 1) * -0.22, 0, clampf(local.x, -1, 1) * -0.18)
	if _flinch_tween: _flinch_tween.kill()
	_flinch_tween = create_tween()
	_flinch_tween.tween_property(flinch, "rotation", target, 0.06).set_ease(Tween.EASE_OUT)
	_flinch_tween.tween_property(flinch, "rotation", Vector3.ZERO, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
