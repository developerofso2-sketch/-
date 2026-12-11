class_name Humanoid
extends Node3D
## Procedural stylised human: articulated body built from primitives, outfit styles
## (suit, dress, waiter, technician, security, admin, chef) and procedural animation
## (walk, run, crouch, idle, talk, work, observe, speech, phone). Used by player and NPCs.
## Faces -Z.

const SKIN_TONES := ["#f1d3bd", "#e3b998", "#c99a73", "#a8774f", "#7c5136", "#5a3a26"]
const HAIR_COLORS := ["#1b1512", "#2e2119", "#4a3424", "#6b4c32", "#a07b52", "#c9b089", "#8a8a8a", "#d9d5cf"]

static var _mat_cache: Dictionary = {}
static var _mesh_cache: Dictionary = {}

var look: Dictionary = {}
var hscale := 1.0
var hips: Node3D
var spine: Node3D
var head: Node3D
var arm_l: Node3D
var arm_r: Node3D
var elbow_l: Node3D
var elbow_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var knee_l: Node3D
var knee_r: Node3D
var _parts: Array = []                 # {mesh, xf, color, pivot, outfit}
var _bones: Array[Node3D] = []
var skeleton: Skeleton3D
var mesh_instance: MeshInstance3D
static var _skin_mat: StandardMaterial3D
var _phase := 0.0
var _t := 0.0
var _crouch := 0.0
var _move_blend := 0.0
var _hips_base := 0.95
var _vis_end := 0.0
var _rng := RandomNumberGenerator.new()


static func color_of(v: Variant) -> Color:
	if v is Color:
		return v
	return Color.html(str(v))


static func mat_for(c: Color, rough: float = 0.75, metal: float = 0.0) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f" % [c.to_html(), rough, metal]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	_mat_cache[key] = m
	return m


static func _capsule(r: float, h: float) -> CapsuleMesh:
	var key := "cap|%.3f|%.3f" % [r, h]
	if not _mesh_cache.has(key):
		var m := CapsuleMesh.new()
		m.radius = r
		m.height = h
		m.radial_segments = 12 if r >= 0.06 else 8
		m.rings = 3 if r >= 0.06 else 2
		_mesh_cache[key] = m
	return _mesh_cache[key]


static func _sphere(r: float) -> SphereMesh:
	var key := "sph|%.3f" % r
	if not _mesh_cache.has(key):
		var m := SphereMesh.new()
		m.radius = r
		m.height = r * 2.0
		m.radial_segments = 16 if r >= 0.09 else (10 if r >= 0.04 else 6)
		m.rings = m.radial_segments / 2
		_mesh_cache[key] = m
	return _mesh_cache[key]


static func _box(s: Vector3) -> BoxMesh:
	var key := "box|%.3f|%.3f|%.3f" % [s.x, s.y, s.z]
	if not _mesh_cache.has(key):
		var m := BoxMesh.new()
		m.size = s
		_mesh_cache[key] = m
	return _mesh_cache[key]


static func _cyl(top: float, bottom: float, h: float) -> CylinderMesh:
	var key := "cyl|%.3f|%.3f|%.3f" % [top, bottom, h]
	if not _mesh_cache.has(key):
		var m := CylinderMesh.new()
		m.top_radius = top
		m.bottom_radius = bottom
		m.height = h
		m.radial_segments = 12
		m.rings = 1
		_mesh_cache[key] = m
	return _mesh_cache[key]


func _part(parent: Node3D, mesh: Mesh, pos: Vector3, c: Color, scl: Vector3 = Vector3.ONE, _rough: float = 0.75, outfit: bool = false, _metal: float = 0.0) -> void:
	# Parts are not nodes: they are baked into one skinned mesh by _compile().
	_parts.append({"mesh": mesh, "xf": Transform3D(Basis.from_scale(scl), pos), "color": c, "pivot": parent, "outfit": outfit})


func _pivot(parent: Node3D, pos: Vector3, n: String) -> Node3D:
	var p := Node3D.new()
	p.name = n
	p.position = pos
	parent.add_child(p)
	return p


## look: {style, colors{jacket,shirt,pants,shoes,accent}, skin, hair, hair_style, height, build, female}
func build(l: Dictionary, vis_end: float = 0.0, seed_v: int = 0) -> void:
	look = l
	_vis_end = vis_end
	_rng.seed = seed_v
	_phase = _rng.randf() * TAU
	for c in get_children():
		c.queue_free()
	_parts.clear()
	_bones.clear()
	skeleton = null
	mesh_instance = null
	hscale = float(l.get("height", 1.0))
	var build_w := float(l.get("build", 1.0))
	var skin := color_of(l.get("skin", SKIN_TONES[1]))
	var hair := color_of(l.get("hair", HAIR_COLORS[1]))
	_hips_base = 0.95 * hscale
	var root := _pivot(self, Vector3.ZERO, "Body")
	root.scale = Vector3(build_w, hscale, build_w)
	_hips_base = 0.95
	hips = _pivot(root, Vector3(0, 0.95, 0), "Hips")
	spine = _pivot(hips, Vector3(0, 0.06, 0), "Spine")
	head = _pivot(spine, Vector3(0, 0.68, 0), "Head")
	arm_l = _pivot(spine, Vector3(-0.215, 0.53, 0), "ArmL")
	arm_r = _pivot(spine, Vector3(0.215, 0.53, 0), "ArmR")
	elbow_l = _pivot(arm_l, Vector3(0, -0.29, 0), "ElbowL")
	elbow_r = _pivot(arm_r, Vector3(0, -0.29, 0), "ElbowR")
	leg_l = _pivot(hips, Vector3(-0.1, -0.02, 0), "LegL")
	leg_r = _pivot(hips, Vector3(0.1, -0.02, 0), "LegR")
	knee_l = _pivot(leg_l, Vector3(0, -0.44, 0), "KneeL")
	knee_r = _pivot(leg_r, Vector3(0, -0.44, 0), "KneeR")
	# head (skin, hair, face hints) - not part of outfit
	_part(head, _capsule(0.045, 0.14), Vector3(0, -0.06, 0), skin)
	_part(head, _sphere(0.105), Vector3(0, 0.07, 0), skin, Vector3(0.92, 1.1, 0.98), 0.6)
	_part(head, _sphere(0.014), Vector3(-0.037, 0.085, -0.093), Color(0.06, 0.05, 0.05), Vector3.ONE, 0.3)
	_part(head, _sphere(0.014), Vector3(0.037, 0.085, -0.093), Color(0.06, 0.05, 0.05), Vector3.ONE, 0.3)
	_part(head, _box(Vector3(0.022, 0.035, 0.03)), Vector3(0, 0.05, -0.105), skin.darkened(0.05))
	_part(head, _box(Vector3(0.034, 0.008, 0.01)), Vector3(-0.038, 0.11, -0.098), hair.darkened(0.2), Vector3.ONE, 0.8)
	_part(head, _box(Vector3(0.034, 0.008, 0.01)), Vector3(0.038, 0.11, -0.098), hair.darkened(0.2), Vector3.ONE, 0.8)
	_part(head, _box(Vector3(0.04, 0.008, 0.01)), Vector3(0, 0.012, -0.1), skin.darkened(0.25), Vector3.ONE, 0.6)
	_part(head, _sphere(0.022), Vector3(-0.098, 0.07, 0.0), skin.darkened(0.04), Vector3(0.6, 1.1, 0.9))
	_part(head, _sphere(0.022), Vector3(0.098, 0.07, 0.0), skin.darkened(0.04), Vector3(0.6, 1.1, 0.9))
	var hs := str(l.get("hair_style", "short"))
	match hs:
		"short":
			_part(head, _sphere(0.112), Vector3(0, 0.115, 0.012), hair, Vector3(0.96, 0.62, 1.02), 0.9)
		"long":
			_part(head, _sphere(0.115), Vector3(0, 0.11, 0.01), hair, Vector3(0.98, 0.7, 1.04), 0.9)
			_part(head, _box(Vector3(0.2, 0.26, 0.07)), Vector3(0, -0.02, 0.07), hair, Vector3.ONE, 0.9)
		"bun":
			_part(head, _sphere(0.112), Vector3(0, 0.115, 0.012), hair, Vector3(0.96, 0.62, 1.02), 0.9)
			_part(head, _sphere(0.055), Vector3(0, 0.15, 0.1), hair, Vector3.ONE, 0.9)
		"bald":
			pass
		_:
			_part(head, _sphere(0.112), Vector3(0, 0.115, 0.012), hair, Vector3(0.96, 0.62, 1.02), 0.9)
	_build_outfit()


func _build_outfit() -> void:
	var kept: Array = []
	for p in _parts:
		if not p["outfit"]:
			kept.append(p)
	_parts = kept
	var l := look
	var cols: Dictionary = l.get("colors", {})
	var jacket := color_of(cols.get("jacket", "#2a2e36"))
	var shirt := color_of(cols.get("shirt", "#d9d4c7"))
	var pants := color_of(cols.get("pants", "#23262d"))
	var shoes := color_of(cols.get("shoes", "#141518"))
	var accent := color_of(cols.get("accent", "#5c1d28"))
	var skin := color_of(l.get("skin", SKIN_TONES[1]))
	var style := str(l.get("style", "suit"))
	var female := bool(l.get("female", false))
	var dress := style == "dress"
	var rough_j := 0.7 if style != "security" else 0.55
	# torso
	var torso_scale := Vector3(1.12, 1.0, 0.78) if not female else Vector3(1.0, 1.0, 0.78)
	_part(spine, _capsule(0.165, 0.66), Vector3(0, 0.3, 0), jacket, torso_scale, rough_j, true)
	_part(hips, _box(Vector3(0.33 if not female else 0.35, 0.17, 0.21)), Vector3(0, -0.02, 0), jacket if dress else pants, Vector3.ONE, 0.8, true)
	# shirt front + tie / details
	match style:
		"suit", "admin", "security":
			_part(spine, _box(Vector3(0.11, 0.2, 0.02)), Vector3(0, 0.48, -0.128), shirt, Vector3.ONE, 0.6, true)
			_part(spine, _box(Vector3(0.035, 0.22, 0.012)), Vector3(0, 0.44, -0.14), accent, Vector3.ONE, 0.5, true)
			if style == "admin":
				_part(spine, _box(Vector3(0.06, 0.035, 0.01)), Vector3(-0.09, 0.46, -0.138), accent, Vector3.ONE, 0.3, true, 0.8)
			if style == "security":
				_part(head, _sphere(0.016), Vector3(0.1, 0.06, 0.0), Color(0.05, 0.05, 0.05), Vector3.ONE, 0.4, true)
		"dress":
			_part(spine, _box(Vector3(0.15, 0.05, 0.02)), Vector3(0, 0.56, -0.12), skin, Vector3.ONE, 0.6, true)
			_part(spine, _sphere(0.02), Vector3(0, 0.5, -0.13), accent, Vector3.ONE, 0.2, true, 0.9)
		"waiter":
			_part(spine, _box(Vector3(0.3, 0.34, 0.03)), Vector3(0, 0.3, -0.12), accent, Vector3.ONE, 0.6, true)
			_part(spine, _box(Vector3(0.06, 0.03, 0.02)), Vector3(0, 0.55, -0.13), Color(0.05, 0.05, 0.05), Vector3.ONE, 0.5, true)
			_part(hips, _box(Vector3(0.34, 0.5, 0.02)), Vector3(0, -0.25, -0.12), accent, Vector3.ONE, 0.7, true)
		"technician":
			_part(spine, _box(Vector3(0.36, 0.05, 0.27)), Vector3(0, 0.2, 0), accent, Vector3.ONE, 0.5, true)
			_part(spine, _box(Vector3(0.36, 0.05, 0.27)), Vector3(0, 0.36, 0), accent, Vector3.ONE, 0.5, true)
			_part(head, _sphere(0.118), Vector3(0, 0.125, 0.0), jacket, Vector3(1.0, 0.55, 1.05), 0.6, true)
			_part(head, _box(Vector3(0.17, 0.015, 0.09)), Vector3(0, 0.12, -0.13), jacket, Vector3.ONE, 0.6, true)
		"chef":
			_part(spine, _box(Vector3(0.09, 0.26, 0.02)), Vector3(0.05, 0.4, -0.13), Color(0.75, 0.75, 0.73), Vector3.ONE, 0.6, true)
			_part(head, _cyl(0.1, 0.085, 0.2), Vector3(0, 0.25, 0.0), Color(0.97, 0.97, 0.96), Vector3.ONE, 0.8, true)
		"receptionist":
			_part(spine, _box(Vector3(0.11, 0.16, 0.02)), Vector3(0, 0.5, -0.128), shirt, Vector3.ONE, 0.6, true)
			_part(spine, _box(Vector3(0.2, 0.04, 0.03)), Vector3(0, 0.6, -0.11), accent, Vector3.ONE, 0.6, true)
	# shoulder caps hide the joint between torso and arm
	var cap_col := jacket if style != "dress" else skin
	_part(spine, _sphere(0.072), Vector3(-0.2, 0.52, 0), cap_col, Vector3(1.0, 0.9, 0.95), rough_j, true)
	_part(spine, _sphere(0.072), Vector3(0.2, 0.52, 0), cap_col, Vector3(1.0, 0.9, 0.95), rough_j, true)
	if not dress:
		_part(hips, _box(Vector3(0.335, 0.035, 0.215)), Vector3(0, 0.055, 0), Color(0.06, 0.05, 0.05), Vector3.ONE, 0.4, true)
	# arms
	for side in [[arm_l, elbow_l, -1.0], [arm_r, elbow_r, 1.0]]:
		var a: Node3D = side[0]
		var e: Node3D = side[1]
		var sleeve := jacket
		if style == "dress":
			sleeve = skin
		_part(a, _capsule(0.056, 0.33), Vector3(0, -0.14, 0), sleeve, Vector3.ONE, rough_j, true)
		_part(e, _capsule(0.049, 0.29), Vector3(0, -0.13, 0), sleeve if style != "waiter" else shirt, Vector3.ONE, rough_j, true)
		_part(e, _sphere(0.05), Vector3(0, -0.29, -0.01), skin, Vector3(0.9, 1.1, 0.8), 0.6, true)
	# legs
	for side in [[leg_l, knee_l], [leg_r, knee_r]]:
		var lg: Node3D = side[0]
		var kn: Node3D = side[1]
		var leg_col := skin if dress else pants
		_part(lg, _capsule(0.078 if not female else 0.07, 0.48), Vector3(0, -0.22, 0), leg_col, Vector3.ONE, 0.8, true)
		_part(kn, _capsule(0.062 if not female else 0.055, 0.46), Vector3(0, -0.21, 0), leg_col, Vector3.ONE, 0.8, true)
		_part(kn, _box(Vector3(0.1, 0.075, 0.25)), Vector3(0, -0.44, -0.05), shoes, Vector3.ONE, 0.35, true)
	if dress:
		_part(hips, _cyl(0.17, 0.27, 0.56), Vector3(0, -0.27, 0), jacket, Vector3(1.0, 1.0, 0.85), 0.65, true)
	_compile()


## Bakes every part into one skinned ArrayMesh driven by a Skeleton3D whose bones mirror
## the pivot nodes: one draw call per character instead of ~40.
func _compile() -> void:
	if _skin_mat == null:
		_skin_mat = StandardMaterial3D.new()
		_skin_mat.vertex_color_use_as_albedo = true
		_skin_mat.vertex_color_is_srgb = true
		_skin_mat.roughness = 0.72
	var body_root: Node3D = hips.get_parent()
	if _bones.is_empty():
		_bones = [body_root, hips, spine, head, arm_l, elbow_l, arm_r, elbow_r, leg_l, knee_l, leg_r, knee_r]
	if skeleton == null:
		skeleton = Skeleton3D.new()
		skeleton.name = "Skeleton"
		add_child(skeleton)
		for i in _bones.size():
			var b: Node3D = _bones[i]
			skeleton.add_bone(b.name)
			var parent_i := _bones.find(b.get_parent())
			if parent_i >= 0:
				skeleton.set_bone_parent(i, parent_i)
			skeleton.set_bone_rest(i, b.transform)
		skeleton.reset_bone_poses()
	# model-space rest transform of each pivot
	var model: Dictionary = {}
	for b in _bones:
		var t: Transform3D = b.transform
		var par: Node = b.get_parent()
		while par != null and par != self:
			t = (par as Node3D).transform * t
			par = par.get_parent()
		model[b] = t
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var idx := PackedInt32Array()
	for p in _parts:
		var m: Mesh = p["mesh"]
		var arr := m.surface_get_arrays(0)
		var pv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var pn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var pi: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var xf: Transform3D = model[p["pivot"]] * p["xf"]
		var nb := xf.basis.inverse().transposed()
		var bi := _bones.find(p["pivot"])
		var base := verts.size()
		var col: Color = p["color"]
		for k in pv.size():
			verts.append(xf * pv[k])
			norms.append((nb * pn[k]).normalized())
			cols.append(col)
			bones.append_array([bi, 0, 0, 0])
			weights.append_array([1.0, 0.0, 0.0, 0.0])
		for k in pi.size():
			idx.append(base + pi[k])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	arrays[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	am.surface_set_material(0, _skin_mat)
	if mesh_instance == null:
		mesh_instance = MeshInstance3D.new()
		mesh_instance.name = "Mesh"
		add_child(mesh_instance)
		mesh_instance.skin = skeleton.create_skin_from_rest_transforms()
		mesh_instance.skeleton = NodePath("../Skeleton")
	mesh_instance.mesh = am
	if _vis_end > 0.0:
		mesh_instance.visibility_range_end = _vis_end
	_sync_skeleton()


func _sync_skeleton() -> void:
	if skeleton == null:
		return
	for i in _bones.size():
		var b: Node3D = _bones[i]
		skeleton.set_bone_pose_position(i, b.position)
		skeleton.set_bone_pose_rotation(i, b.quaternion)
		skeleton.set_bone_pose_scale(i, b.scale)


## Repaint for a new outfit, keeping body, skin and hair.
func apply_outfit(outfit_look: Dictionary) -> void:
	look["style"] = outfit_look.get("style", look.get("style", "suit"))
	look["colors"] = outfit_look.get("colors", look.get("colors", {}))
	_build_outfit()


func set_visibility_range(end: float) -> void:
	_vis_end = end
	if mesh_instance:
		mesh_instance.visibility_range_end = end


## speed m/s; action: "", "talk", "work", "observe", "speech", "phone", "change"
func animate(delta: float, speed: float, crouch: bool, action: String = "") -> void:
	if hips == null:
		return
	_t += delta
	_crouch = move_toward(_crouch, 1.0 if crouch else 0.0, delta * 5.0)
	var moving := clampf(speed / 1.4, 0.0, 1.0)
	_move_blend = lerpf(_move_blend, moving, clampf(delta * 8.0, 0.0, 1.0))
	var run := clampf((speed - 2.2) / 2.0, 0.0, 1.0)
	var stride := 1.0 + run * 0.9 - _crouch * 0.2
	_phase += delta * (speed * 3.4 / maxf(stride, 0.5)) if speed > 0.05 else 0.0
	var amp := _move_blend * (0.42 + run * 0.32) * (1.0 - _crouch * 0.35)
	var s := sin(_phase)
	var c := cos(_phase)
	# legs
	var crouch_hip := _crouch * 1.0
	var crouch_knee := -_crouch * 1.75
	var sitting := action in ["sit", "sit_talk"] and speed < 0.15
	if sitting:
		crouch_hip = 1.5
		crouch_knee = -1.5
	leg_l.rotation.x = s * amp + crouch_hip
	leg_r.rotation.x = -s * amp + crouch_hip
	knee_l.rotation.x = -maxf(0.0, -c) * amp * 1.5 + crouch_knee - _move_blend * 0.08
	knee_r.rotation.x = -maxf(0.0, c) * amp * 1.5 + crouch_knee - _move_blend * 0.08
	# body
	var bob := absf(c) * 0.035 * _move_blend * (1.0 + run)
	hips.position.y = _hips_base - _crouch * 0.36 + bob - _move_blend * 0.01
	if sitting:
		hips.position.y = 0.5
	spine.rotation.x = -(_crouch * 0.45 + run * 0.18 + sin(_t * 1.7) * 0.012 * (1.0 - _move_blend))
	spine.rotation.y = s * 0.08 * _move_blend
	head.rotation.x = _crouch * 0.3 + run * 0.1
	head.rotation.y = 0.0
	# arms (default swing)
	var arm_amp := amp * (0.85 + run * 0.4)
	var al := -s * arm_amp + _crouch * 0.5
	var ar := s * arm_amp + _crouch * 0.5
	var el := 0.18 + run * 1.0 + _crouch * 0.4
	var er := el
	var al_z := 0.06
	var ar_z := -0.06
	if _move_blend < 0.5:
		var w := 1.0 - _move_blend * 2.0
		match action:
			"sit":
				al = lerpf(al, 0.35, w)
				ar = lerpf(ar, 0.35, w)
				el = lerpf(el, 0.9, w)
				er = lerpf(er, 0.9, w)
			"talk", "sit_talk":
				ar = lerpf(ar, 0.55 + sin(_t * 3.1) * 0.25, w)
				er = lerpf(er, 1.0 + sin(_t * 2.3) * 0.3, w)
				al = lerpf(al, 0.2 + sin(_t * 1.9 + 1.0) * 0.12, w)
				el = lerpf(el, 0.5, w)
				head.rotation.x += sin(_t * 2.6) * 0.06 * w
				head.rotation.y = sin(_t * 0.9) * 0.15 * w
			"speech":
				ar = lerpf(ar, 1.0 + sin(_t * 2.2) * 0.35, w)
				er = lerpf(er, 0.8 + sin(_t * 3.0) * 0.3, w)
				ar_z = lerpf(ar_z, -0.35, w)
				head.rotation.y = sin(_t * 0.7) * 0.35 * w
			"work":
				al = lerpf(al, 0.75 + sin(_t * 5.0) * 0.07, w)
				ar = lerpf(ar, 0.8 + sin(_t * 4.3 + 1.0) * 0.08, w)
				el = lerpf(el, 0.75, w)
				er = lerpf(er, 0.7, w)
				head.rotation.x += 0.25 * w
			"observe":
				al = lerpf(al, -0.25, w)
				ar = lerpf(ar, -0.25, w)
				el = lerpf(el, 0.6, w)
				er = lerpf(er, 0.6, w)
				al_z = lerpf(al_z, 0.18, w)
				ar_z = lerpf(ar_z, -0.18, w)
				head.rotation.y = sin(_t * 0.45) * 0.5 * w
			"phone":
				ar = lerpf(ar, 0.35, w)
				er = lerpf(er, 2.35, w)
				ar_z = lerpf(ar_z, -0.55, w)
				head.rotation.x += 0.12 * w
			"change":
				al = lerpf(al, 1.4 + sin(_t * 9.0) * 0.4, w)
				ar = lerpf(ar, 1.3 + sin(_t * 8.0 + 1.0) * 0.4, w)
				el = lerpf(el, 1.2, w)
				er = lerpf(er, 1.2, w)
			_:
				al = lerpf(al, sin(_t * 1.1) * 0.03, w)
				ar = lerpf(ar, sin(_t * 1.1 + 0.5) * 0.03, w)
	arm_l.rotation = Vector3(al, 0, al_z)
	arm_r.rotation = Vector3(ar, 0, ar_z)
	elbow_l.rotation.x = el
	elbow_r.rotation.x = er
	_sync_skeleton()


## Turn the head (local yaw) toward a world point, limited.
func look_at_point(p: Vector3, weight: float = 1.0) -> void:
	if head == null:
		return
	var local := to_local(p)
	var yaw := atan2(-local.x, -local.z)
	head.rotation.y = clampf(yaw, -1.0, 1.0) * weight
	_sync_skeleton()
