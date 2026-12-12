class_name RiggedCharacter
extends Node3D
## A real imported character (security_guard.glb, Mixamo rig) animated with clips from the
## Universal Animation Library (Quaternius, CC0). UAL uses a different rig (Rigify "DEF-*"),
## so the clips are retargeted once at startup: for every mapped bone the world-space
## rotation change relative to a shared T-pose (UAL "A_TPose" vs. the guard's rest T-pose)
## is transferred and converted back to the guard's bone-local space. The baked library is
## shared by every instance. API mirrors Humanoid so Player and NPC can use either body.

const MODEL := "res://assets/models/characters/security_guard.glb"
const ANIMS := "res://assets/animations/ual_standard.glb"
const TARGET_HEIGHT := 1.78
const BAKE_FPS := 30.0
const KENNEY_DIR := "res://assets/models/kenney/"
const CLIPS := ["Idle", "Walk", "Walk_Formal", "Jog_Fwd", "Sprint", "Crouch_Idle", "Crouch_Fwd",
	"Idle_Talking", "Interact", "PickUp_Table", "Sitting_Idle", "Sitting_Talking", "Death01",
	"Pistol_Idle", "Pistol_Aim_Neutral", "Pistol_Shoot", "Pistol_Reload", "Hit_Chest",
	"Push", "Punch_Enter", "Spell_Simple_Idle", "Spell_Simple_Shoot", "Dance"]
const LOOPING := ["Idle", "Walk", "Walk_Formal", "Jog_Fwd", "Sprint", "Crouch_Idle", "Crouch_Fwd",
	"Idle_Talking", "Sitting_Idle", "Sitting_Talking", "Interact", "Pistol_Idle", "Pistol_Aim_Neutral",
	"Push", "Spell_Simple_Idle", "Dance"]
## Staged actions that play whatever the speed (takedown scene, throwing).
const STAGED := {
	"garrote_grab": ["Punch_Enter", 0.08, 1.2], "garrote_pull": ["Push", 0.2, 0.55],
	"garrote_lower": ["Crouch_Idle", 0.35, 1.0], "seized": ["Hit_Chest", 0.06, 0.8],
	"struggle": ["Spell_Simple_Idle", 0.15, 1.9], "throw": ["Spell_Simple_Shoot", 0.1, 1.3],
}
# UAL bone -> Mixamo bone (without the "mixamorig" prefix)
const MAP := {
	"DEF-hips": "Hips", "DEF-spine.001": "Spine", "DEF-spine.002": "Spine1|Chest", "DEF-spine.003": "Spine2|UpperChest",
	"DEF-neck": "Neck", "DEF-head": "Head",
	"DEF-shoulder.L": "LeftShoulder", "DEF-upper_arm.L": "LeftArm", "DEF-forearm.L": "LeftForeArm", "DEF-hand.L": "LeftHand",
	"DEF-shoulder.R": "RightShoulder", "DEF-upper_arm.R": "RightArm", "DEF-forearm.R": "RightForeArm", "DEF-hand.R": "RightHand",
	"DEF-thigh.L": "LeftUpLeg", "DEF-shin.L": "LeftLeg", "DEF-foot.L": "LeftFoot", "DEF-toe.L": "LeftToeBase|LeftToes",
	"DEF-thigh.R": "RightUpLeg", "DEF-shin.R": "RightLeg", "DEF-foot.R": "RightFoot", "DEF-toe.R": "RightToeBase|RightToes",
}

static var _scenes: Dictionary = {}       # model path -> PackedScene
static var _libraries: Dictionary = {}    # model path -> AnimationLibrary
static var _bake_ms := 0
static var _mask: Texture2D
static var _shader: Shader
static var _skin_cache: Dictionary = {}

var model_path := MODEL
var kenney := false
var dead := false
var hand: BoneAttachment3D
var _skel_path: NodePath

var model: Node3D
var skeleton: Skeleton3D
var player: AnimationPlayer
var meshes: Array[MeshInstance3D] = []
var _body_mats: Array = []          # [MeshInstance3D, surface, original material]
var _current := ""
var _head_bone := -1
var _head_yaw := 0.0
var _crouch := false
var _sitting := false
var look: Dictionary = {}
var hips: Node3D                    # compatibility with Humanoid-based checks
var _t := 0.0


static func is_available() -> bool:
	return ResourceLoader.exists(MODEL) and ResourceLoader.exists(ANIMS)


static func bake_time_ms() -> int:
	return _bake_ms


func build(l: Dictionary, vis_end: float = 0.0, _seed: int = 0) -> void:
	look = l
	model_path = str(l.get("model", MODEL))
	kenney = model_path.begins_with(KENNEY_DIR)
	if not _scenes.has(model_path):
		_scenes[model_path] = load(model_path)
	model = (_scenes[model_path] as PackedScene).instantiate()
	model.name = "Model"
	add_child(model)
	skeleton = model.find_child("Skeleton3D", true, false)
	_skel_path = model.get_path_to(skeleton)
	for m in model.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = m
		meshes.append(mi)
		if vis_end > 0.0:
			mi.visibility_range_end = vis_end
	# drop the file's own AnimationPlayer (single 'idle' clip); we use the baked UAL library
	var own := model.get_node_or_null("AnimationPlayer")
	if own:
		own.queue_free()
	# scale to a believable height; glTF faces +Z, the game faces -Z
	var aabb := _rest_height()
	var s := TARGET_HEIGHT / maxf(aabb, 0.1) * float(l.get("height", 1.0))
	model.scale = Vector3.ONE * s
	model.rotation.y = PI
	if not _libraries.has(model_path):
		var t0 := Time.get_ticks_msec()
		_libraries[model_path] = _bake(skeleton, _skel_path)
		_bake_ms += Time.get_ticks_msec() - t0
	player = AnimationPlayer.new()
	player.name = "Anim"
	model.add_child(player)
	player.root_node = NodePath("..")
	player.add_animation_library("", _libraries[model_path])
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for i in skeleton.get_bone_count():
		if _norm(skeleton.get_bone_name(i)) == "Head":
			_head_bone = i
	hips = Node3D.new()
	hips.name = "HipsProxy"
	add_child(hips)
	hips.position.y = 0.95
	hand = BoneAttachment3D.new()
	hand.name = "RightHand"
	skeleton.add_child(hand)
	for i in skeleton.get_bone_count():
		if _norm(skeleton.get_bone_name(i)) == "RightHand":
			hand.bone_name = skeleton.get_bone_name(i)
	if kenney:
		_setup_kenney_material()
	else:
		_capture_materials()
	apply_outfit(l)
	_play("Idle", 0.0)


func _rest_height() -> float:
	var top := -INF
	var bottom := INF
	for i in skeleton.get_bone_count():
		var p := skeleton.get_bone_global_rest(i).origin
		top = maxf(top, p.y)
		bottom = minf(bottom, p.y)
	# bones span feet..head-top; the skeleton sits under scaled parents
	var chain := Transform3D.IDENTITY
	var n: Node = skeleton
	while n != null and n != model:
		chain = (n as Node3D).transform * chain
		n = n.get_parent()
	return (top - bottom) * chain.basis.get_scale().y * 1.04


static func _norm(bone_name: String) -> String:
	# "mixamorig_LeftArm_09" / "mixamorig:LeftArm_09" -> "LeftArm"
	var s := bone_name
	for p in ["mixamorig:", "mixamorig_", "mixamorig"]:
		if s.begins_with(p):
			s = s.substr(p.length())
			break
	var us := s.rfind("_")
	if us > 0 and s.substr(us + 1).is_valid_int():
		s = s.substr(0, us)
	return s


# ------------------------------------------------------------------ retargeting
static func _bake(tgt: Skeleton3D, skel_path: NodePath) -> AnimationLibrary:
	var src_root: Node = (load(ANIMS) as PackedScene).instantiate()
	var src: Skeleton3D = src_root.get_node("Rig/Skeleton3D")
	var src_ap: AnimationPlayer = src_root.get_node("AnimationPlayer")
	var tgt_index: Dictionary = {}
	for i in tgt.get_bone_count():
		tgt_index[_norm(tgt.get_bone_name(i))] = i
	var pairs: Dictionary = {}            # target bone -> source bone
	for sname in MAP.keys():
		var si := src.find_bone(sname)
		for tn in str(MAP[sname]).split("|"):
			if si >= 0 and tgt_index.has(tn):
				pairs[tgt_index[tn]] = si
				break
	var ref := src_ap.get_animation("A_TPose")
	var src_ref_g := _src_globals(src, ref, 0.0)
	var tgt_ref_g: Array = []
	for i in tgt.get_bone_count():
		tgt_ref_g.append(tgt.get_bone_global_rest(i).basis.get_rotation_quaternion())
	var t_hips: int = tgt_index.get("Hips", -1)
	var s_hips := src.find_bone("DEF-hips")
	var src_hips_ref: Vector3 = _src_global_pos(src, ref, 0.0, s_hips)
	var tgt_hips_rest := tgt.get_bone_global_rest(t_hips).origin
	var ratio := tgt_hips_rest.y / maxf(src_hips_ref.y, 0.01)
	var lib := AnimationLibrary.new()
	for clip in CLIPS:
		if not src_ap.has_animation(clip):
			continue
		var a := src_ap.get_animation(clip)
		var out := Animation.new()
		out.length = a.length
		out.loop_mode = Animation.LOOP_LINEAR if clip in LOOPING else Animation.LOOP_NONE
		var rot_tracks: Dictionary = {}
		for ti in pairs.keys():
			var tr := out.add_track(Animation.TYPE_ROTATION_3D)
			out.track_set_path(tr, NodePath("%s:%s" % [skel_path, tgt.get_bone_name(ti)]))
			rot_tracks[ti] = tr
		var pos_track := out.add_track(Animation.TYPE_POSITION_3D)
		out.track_set_path(pos_track, NodePath("%s:%s" % [skel_path, tgt.get_bone_name(t_hips)]))
		var steps := maxi(2, int(ceil(a.length * BAKE_FPS)) + 1)
		for k in steps:
			var time := minf(a.length, k / BAKE_FPS)
			var sg := _src_globals(src, a, time)
			# walk the target hierarchy parent-first
			var tg: Array = []
			tg.resize(tgt.get_bone_count())
			for ti in tgt.get_bone_count():
				var parent := tgt.get_bone_parent(ti)
				var pg: Quaternion = tg[parent] if parent >= 0 else Quaternion.IDENTITY
				var g: Quaternion
				if pairs.has(ti):
					var si: int = pairs[ti]
					var delta: Quaternion = sg[si] * (src_ref_g[si] as Quaternion).inverse()
					g = delta * (tgt_ref_g[ti] as Quaternion)
					var local := pg.inverse() * g
					out.rotation_track_insert_key(rot_tracks[ti], time, local.normalized())
				else:
					g = pg * tgt.get_bone_rest(ti).basis.get_rotation_quaternion()
				tg[ti] = g
			# hips translation (vertical bob, crouch, sit), horizontal drift removed for loops
			var sp := _src_global_pos(src, a, time, s_hips)
			var d := (sp - src_hips_ref) * ratio
			if out.loop_mode == Animation.LOOP_LINEAR:
				d.x = 0.0
				d.z = 0.0
			var hp := tgt_hips_rest + d
			var parent_h := tgt.get_bone_parent(t_hips)
			if parent_h >= 0:
				hp = tgt.get_bone_global_rest(parent_h).affine_inverse() * hp
			out.position_track_insert_key(pos_track, time, hp)
		lib.add_animation(clip, out)
	src_root.free()
	return lib


static func _src_local(src: Skeleton3D, a: Animation, bone: int, time: float) -> Quaternion:
	var path := NodePath("Rig/Skeleton3D:" + src.get_bone_name(bone))
	var tr := a.find_track(path, Animation.TYPE_ROTATION_3D)
	if tr >= 0:
		return a.rotation_track_interpolate(tr, time)
	return src.get_bone_rest(bone).basis.get_rotation_quaternion()


static func _src_globals(src: Skeleton3D, a: Animation, time: float) -> Array:
	var g: Array = []
	g.resize(src.get_bone_count())
	for i in src.get_bone_count():
		var p := src.get_bone_parent(i)
		var local := _src_local(src, a, i, time)
		g[i] = ((g[p] as Quaternion) * local) if p >= 0 else local
	return g


static func _src_global_pos(src: Skeleton3D, a: Animation, time: float, bone: int) -> Vector3:
	# compose positions up the chain with animated rotations / positions
	var chain: Array = []
	var b := bone
	while b >= 0:
		chain.push_front(b)
		b = src.get_bone_parent(b)
	var xf := Transform3D.IDENTITY
	for i in chain:
		var path := NodePath("Rig/Skeleton3D:" + src.get_bone_name(i))
		var pt := a.find_track(path, Animation.TYPE_POSITION_3D)
		var pos: Vector3 = a.position_track_interpolate(pt, time) if pt >= 0 else src.get_bone_rest(i).origin
		xf = xf * Transform3D(Basis(_src_local(src, a, i, time)), pos)
	return xf.origin


# ------------------------------------------------------------------ outfit tint
func _capture_materials() -> void:
	for mi in meshes:
		var head := mi.get_aabb().position.y > 1.2 and mi.get_aabb().size.y < 0.6
		if head:
			continue
		for si in mi.mesh.get_surface_count():
			var m: Material = mi.get_active_material(si)
			if m is StandardMaterial3D:
				_body_mats.append([mi, si, m])


func _setup_kenney_material() -> void:
	if _shader == null:
		_shader = load("res://assets/shaders/outfit_recolor.gdshader")
		_mask = load(KENNEY_DIR + "outfit_mask.png")
	var skin_name := str(look.get("skin", "humanMaleA"))
	if not _skin_cache.has(skin_name):
		_skin_cache[skin_name] = load(KENNEY_DIR + skin_name + ".png")
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("base_tex", _skin_cache[skin_name])
	m.set_shader_parameter("mask_tex", _mask)
	for mi in meshes:
		mi.material_override = m
	_body_mats = [m]


## Outfit look. Kenney bodies: clothing areas recoloured by shader (jacket, shirt, tie,
## trousers, shoes). Guard model: the clothing texture is tinted strongly enough to read
## as a different uniform; the head is never touched.
func apply_outfit(outfit_look: Dictionary) -> void:
	if kenney:
		var m: ShaderMaterial = _body_mats[0]
		var cols: Dictionary = outfit_look.get("colors", look.get("colors", {}))
		var style := str(outfit_look.get("style", look.get("style", "suit")))
		m.set_shader_parameter("jacket_col", Humanoid.color_of(cols.get("jacket", "#2a2e36")))
		m.set_shader_parameter("shirt_col", Humanoid.color_of(cols.get("shirt", "#e6e2d8")))
		m.set_shader_parameter("tie_col", Humanoid.color_of(cols.get("accent", "#5c1d28")))
		m.set_shader_parameter("pants_col", Humanoid.color_of(cols.get("pants", "#22252b")))
		m.set_shader_parameter("shoes_col", Humanoid.color_of(cols.get("shoes", "#141414")))
		m.set_shader_parameter("strip", 0.0 if style in ["dress", "technician", "chef", "security"] else 1.0)
		look["style"] = style
		return
	var tint: Color = Color.WHITE
	var style := str(outfit_look.get("style", "security"))
	match style:
		"security":
			tint = Color.WHITE
		"suit":
			tint = Color(0.32, 0.33, 0.38)
		"waiter":
			tint = Color(1.9, 1.9, 1.85)
		"technician":
			tint = Color(0.45, 0.75, 1.5)
		"admin":
			tint = Color(0.3, 0.42, 1.3)
		"housekeeping":
			tint = Color(1.25, 0.85, 1.6)
		_:
			tint = Color(0.8, 0.8, 0.8)
	if outfit_look.has("tint"):
		tint = Humanoid.color_of(outfit_look["tint"])
	for e in _body_mats:
		var mi: MeshInstance3D = e[0]
		var orig: StandardMaterial3D = e[2]
		if tint == Color.WHITE:
			mi.set_surface_override_material(e[1], null)
		else:
			var m := orig.duplicate() as StandardMaterial3D
			m.albedo_color = orig.albedo_color * tint
			mi.set_surface_override_material(e[1], m)


func set_visibility_range(end: float) -> void:
	for mi in meshes:
		mi.visibility_range_end = end


# ------------------------------------------------------------------ animation
func _play(clip: String, blend: float = 0.25, speed: float = 1.0) -> void:
	if player == null or not player.has_animation(clip):
		return
	if clip != _current:
		_current = clip
		player.play(clip, blend)
	player.speed_scale = speed


func current_clip() -> String:
	return _current


## Same signature as Humanoid.animate(). action: "", talk, work, observe, speech, phone, change, sit, sit_talk
func animate(delta: float, speed: float, crouch: bool, action: String = "") -> void:
	_t += delta
	if dead:
		player.advance(delta)
		return
	if STAGED.has(action):
		var st: Array = STAGED[action]
		_play(st[0], st[1], st[2])
		hips.position.y = 0.6 if action == "garrote_lower" else 0.95
		player.advance(delta)
		return
	if action in ["aim", "shoot", "reload", "draw"] and speed < 0.2:
		match action:
			"shoot":
				_play("Pistol_Shoot", 0.05)
			"reload":
				_play("Pistol_Reload", 0.1)
			"draw":
				_play("Pistol_Idle", 0.15)
			_:
				_play("Pistol_Aim_Neutral", 0.15)
		player.advance(delta)
		return
	if crouch:
		if speed > 0.2:
			_play("Crouch_Fwd", 0.2, clampf(speed / 1.2, 0.6, 1.4))
		else:
			_play("Crouch_Idle", 0.25)
	elif speed > 3.2:
		_play("Sprint", 0.2, clampf(speed / 5.5, 0.7, 1.3))
	elif speed > 2.2:
		_play("Jog_Fwd", 0.2, clampf(speed / 3.4, 0.7, 1.3))
	elif speed > 0.15:
		var formal := str(look.get("walk", "")) == "formal"
		_play("Walk_Formal" if formal else "Walk", 0.25, clampf(speed / 1.35, 0.5, 1.6))
	else:
		match action:
			"talk", "speech", "phone":
				_play("Idle_Talking", 0.35)
			"work", "change":
				_play("Interact", 0.3)
			"sit":
				_play("Sitting_Idle", 0.4)
			"sit_talk":
				_play("Sitting_Talking", 0.4)
			"dance":
				_play("Dance", 0.4, 0.9 + fmod(float(get_instance_id() % 7) * 0.05, 0.3))
			_:
				_play("Idle", 0.35)
	hips.position.y = 0.6 if crouch else 0.95
	if action in ["sit", "sit_talk"] and speed < 0.15:
		hips.position.y = 0.5
	player.advance(delta)
	if _head_bone >= 0 and absf(_head_yaw) > 0.01:
		var q := skeleton.get_bone_pose_rotation(_head_bone)
		skeleton.set_bone_pose_rotation(_head_bone, Quaternion(Vector3.UP, _head_yaw * 0.6) * q)
	_head_yaw = move_toward(_head_yaw, 0.0, delta * 2.0)


## World position of a bone by its plain name (LeftHand, RightHand, Neck, Head), or the
## character's chest height when the rig has no such bone.
func bone_world(bone: String) -> Vector3:
	if skeleton:
		for i in skeleton.get_bone_count():
			if _norm(skeleton.get_bone_name(i)) == bone:
				return skeleton.global_transform * skeleton.get_bone_global_pose(i).origin
	return global_position + Vector3(0, 1.45, 0)


func die() -> void:
	if dead:
		return
	dead = true
	_current = ""
	_play("Death01", 0.1)


func attach_to_hand(n: Node3D) -> void:
	if hand:
		hand.add_child(n)


func look_at_point(p: Vector3, weight: float = 1.0) -> void:
	# small additive head turn applied after the animation each frame
	var local := to_local(p)
	_head_yaw = clampf(atan2(-local.x, -local.z), -0.9, 0.9) * weight
