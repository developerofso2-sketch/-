class_name LevelBuilder
extends RefCounted
## Builds static level geometry from code. Every primitive is merged into one mesh per
## (material, 12 m chunk) so the whole building costs a few dozen draw calls, while
## chunks stay small enough for the per-mesh light limit of the Mobile renderer.
## Collision goes into two StaticBody3D: opaque world (layer 1) and glass (layer 3).

const LAYER_WORLD := 1
const LAYER_GLASS := 4      # bit 3
const CHUNK := 12.0

var root: Node3D
var world_body: StaticBody3D
var glass_body: StaticBody3D
var mats: Dictionary = {}
var _surf: Dictionary = {}            # key -> SurfaceTool
var _surf_mat: Dictionary = {}        # key -> material name (or batch key)
var _batch: Dictionary = {}           # material name -> "vc|rough|metal" when it can share a vertex-colour material
var _vc_mats: Dictionary = {}
var _prim_cache: Dictionary = {}
var shape_count := 0
var quality := 1


func _init(parent: Node3D, q: int = 1) -> void:
	root = parent
	quality = q
	world_body = StaticBody3D.new()
	world_body.name = "WorldCollision"
	world_body.collision_layer = LAYER_WORLD
	world_body.collision_mask = 0
	root.add_child(world_body)
	glass_body = StaticBody3D.new()
	glass_body.name = "GlassCollision"
	glass_body.collision_layer = LAYER_GLASS
	glass_body.collision_mask = 0
	root.add_child(glass_body)
	_make_materials()


# ------------------------------------------------------------------ materials
func _noise_tex(freq: float, low: Color, high: Color, seed_v: int, stretch_y: float = 1.0) -> NoiseTexture2D:
	var n := FastNoiseLite.new()
	n.seed = seed_v
	n.frequency = freq
	n.fractal_octaves = 4
	var t := NoiseTexture2D.new()
	t.width = 256 if quality > 0 else 128
	t.height = int(t.width * stretch_y)
	t.seamless = true
	t.noise = n
	var g := Gradient.new()
	g.set_color(0, low)
	g.set_color(1, high)
	t.color_ramp = g
	return t


func _mat(name_: String, color: Color, rough: float, metal: float = 0.0, tex: Texture2D = null, uv_scale: float = 0.5) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if tex != null and quality > 0:
		m.albedo_texture = tex
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * uv_scale
	mats[name_] = m
	return m


const PBR_DIR := "res://assets/textures/pbr/"
static var _pbr_cache: Dictionary = {}


## A material from an ambientCG CC0 set (512 px colour + normal + roughness), mapped
## triplanar in world space so merged level geometry needs no UVs. On the lowest quality
## setting the plain colour version is kept.
func _pbr(name_: String, set_name: String, tint: Color, uv_scale: float, metal: float = 0.0, rough_mul: float = 1.0) -> void:
	if quality <= 0 or not ResourceLoader.exists(PBR_DIR + set_name + "_albedo.jpg"):
		if not mats.has(name_):
			_mat(name_, tint, 0.8 * rough_mul, metal)
		return
	var m := StandardMaterial3D.new()
	for k: String in ["albedo", "normal", "rough"]:
		var key := set_name + "_" + k
		if not _pbr_cache.has(key):
			_pbr_cache[key] = load(PBR_DIR + key + ".jpg")
	m.albedo_texture = _pbr_cache[set_name + "_albedo"]
	m.albedo_color = tint
	m.normal_enabled = true
	m.normal_texture = _pbr_cache[set_name + "_normal"]
	m.normal_scale = 0.8
	m.roughness_texture = _pbr_cache[set_name + "_rough"]
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = rough_mul
	m.metallic = metal
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_triplanar_sharpness = 4.0
	m.uv1_scale = Vector3.ONE * uv_scale
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mats[name_] = m


func _pbr_materials() -> void:
	# replacements for the procedural noise materials
	_pbr("marble", "marble", Color(1, 1, 1), 0.35, 0.0, 0.6)
	_pbr("concrete", "concrete", Color(0.95, 0.95, 0.95), 0.3)
	_pbr("concrete_dark", "concrete", Color(0.55, 0.55, 0.58), 0.3)
	_pbr("asphalt", "asphalt", Color(0.85, 0.85, 0.88), 0.18)
	_pbr("paving", "paving", Color(0.9, 0.88, 0.85), 0.3)
	_pbr("deck", "planks", Color(0.95, 0.9, 0.85), 0.4)
	_pbr("carpet_red", "carpet", Color(0.75, 0.25, 0.28), 0.8)
	_pbr("carpet_blue", "carpet", Color(0.3, 0.38, 0.55), 0.8)
	_pbr("carpet_gray", "carpet", Color(0.6, 0.6, 0.62), 0.8)
	# new surfaces for the 0.5 maps
	_pbr("woodfloor", "woodfloor", Color(1, 1, 1), 0.4)
	_pbr("woodfloor_dark", "woodfloor", Color(0.5, 0.4, 0.35), 0.4)
	_pbr("bricks", "bricks", Color(1, 1, 1), 0.35)
	_pbr("bricks_dark", "bricks", Color(0.45, 0.4, 0.4), 0.35)
	_pbr("tiles", "tiles", Color(1, 1, 1), 0.5)
	_pbr("tiles_dark", "tiles", Color(0.35, 0.36, 0.4), 0.5)
	_pbr("metalplates", "metalplates", Color(0.9, 0.9, 0.92), 0.35, 0.6)
	_pbr("diamond", "diamondplate", Color(0.85, 0.85, 0.88), 0.6, 0.8)
	_pbr("container_red", "paintedmetal", Color(0.75, 0.22, 0.16), 0.25, 0.3)
	_pbr("container_blue", "paintedmetal", Color(0.2, 0.35, 0.6), 0.25, 0.3)
	_pbr("container_green", "paintedmetal", Color(0.25, 0.45, 0.3), 0.25, 0.3)
	_pbr("container_orange", "paintedmetal", Color(0.85, 0.48, 0.15), 0.25, 0.3)
	_pbr("painted_metal", "paintedmetal", Color(0.8, 0.8, 0.82), 0.3, 0.3)
	_pbr("concrete_wet", "concrete", Color(0.42, 0.43, 0.46), 0.3, 0.0, 0.35)


func _emissive(name_: String, color: Color, energy: float) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	m.roughness = 0.4
	mats[name_] = m


func _make_materials() -> void:
	var marble := _noise_tex(0.012, Color(0.66, 0.64, 0.61), Color(0.84, 0.82, 0.78), 11)
	var wood := _noise_tex(0.03, Color(0.30, 0.19, 0.12), Color(0.46, 0.31, 0.20), 7, 0.25)
	var wood_l := _noise_tex(0.03, Color(0.55, 0.40, 0.27), Color(0.70, 0.53, 0.36), 8, 0.25)
	var concrete := _noise_tex(0.05, Color(0.50, 0.50, 0.49), Color(0.62, 0.61, 0.59), 3)
	var stone_d := _noise_tex(0.02, Color(0.14, 0.145, 0.155), Color(0.22, 0.225, 0.235), 5)
	var carpet := _noise_tex(0.2, Color(0.85, 0.85, 0.85), Color(1, 1, 1), 9)
	_mat("marble", Color.WHITE, 0.18, 0.0, marble, 0.18)
	_mat("stone_dark", Color.WHITE, 0.3, 0.0, stone_d, 0.25)
	_mat("wood", Color.WHITE, 0.5, 0.0, wood, 0.35)
	_mat("wood_light", Color.WHITE, 0.55, 0.0, wood_l, 0.35)
	_mat("deck", Color(0.85, 0.85, 0.85), 0.75, 0.0, wood_l, 0.5)
	_mat("concrete", Color.WHITE, 0.9, 0.0, concrete, 0.3)
	_mat("concrete_dark", Color(0.62, 0.62, 0.64), 0.85, 0.0, concrete, 0.3)
	_mat("facade", Color(0.80, 0.78, 0.74), 0.7, 0.0, concrete, 0.12)
	_mat("plaster", Color(0.80, 0.785, 0.76), 0.85)
	_mat("plaster_warm", Color(0.84, 0.79, 0.71), 0.85)
	_mat("ceiling", Color(0.78, 0.78, 0.77), 0.9)
	_mat("carpet_red", Color(0.36, 0.11, 0.13), 0.97, 0.0, carpet, 1.5)
	_mat("carpet_blue", Color(0.13, 0.17, 0.25), 0.97, 0.0, carpet, 1.5)
	_mat("carpet_gray", Color(0.33, 0.33, 0.34), 0.97, 0.0, carpet, 1.5)
	_mat("vinyl", Color(0.62, 0.64, 0.63), 0.6)
	_mat("metal", Color(0.70, 0.72, 0.74), 0.28, 0.9)
	_mat("metal_dark", Color(0.16, 0.17, 0.19), 0.35, 0.8)
	_mat("steel", Color(0.78, 0.79, 0.80), 0.22, 0.95)
	_mat("gold", Color(0.78, 0.62, 0.32), 0.25, 0.95)
	_mat("black", Color(0.06, 0.06, 0.07), 0.45)
	_mat("white", Color(0.93, 0.92, 0.89), 0.4)
	_mat("leather", Color(0.09, 0.08, 0.08), 0.42)
	_mat("leather_tan", Color(0.47, 0.30, 0.18), 0.5)
	_mat("fabric_beige", Color(0.70, 0.64, 0.54), 0.95)
	_mat("fabric_teal", Color(0.16, 0.33, 0.35), 0.95)
	_mat("fabric_gray", Color(0.38, 0.39, 0.41), 0.95)
	_mat("plant", Color(0.22, 0.40, 0.21), 0.8)
	_mat("plant_dark", Color(0.13, 0.27, 0.15), 0.85)
	_mat("bark", Color(0.27, 0.20, 0.14), 0.95)
	_mat("soil", Color(0.17, 0.12, 0.09), 1.0)
	_mat("pot", Color(0.78, 0.75, 0.70), 0.7)
	_mat("asphalt", Color(0.20, 0.205, 0.215), 0.95, 0.0, stone_d, 0.4)
	_mat("paving", Color(0.62, 0.60, 0.57), 0.85, 0.0, concrete, 0.5)
	_mat("grass", Color(0.24, 0.36, 0.19), 1.0, 0.0, carpet, 0.8)
	_mat("water", Color(0.15, 0.30, 0.36), 0.05, 0.3)
	_mat("rubber", Color(0.08, 0.08, 0.09), 0.9)
	_mat("car_red", Color(0.45, 0.06, 0.08), 0.25, 0.6)
	_mat("car_white", Color(0.85, 0.86, 0.87), 0.25, 0.5)
	_mat("hazard", Color(0.85, 0.62, 0.10), 0.6)
	_pbr_materials()
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.62, 0.78, 0.82, 0.20)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.04
	glass.metallic = 0.35
	mats["glass"] = glass
	var glass_f := glass.duplicate() as StandardMaterial3D
	glass_f.albedo_color = Color(0.85, 0.9, 0.92, 0.45)
	glass_f.roughness = 0.35
	mats["glass_frosted"] = glass_f
	_emissive("light_panel", Color(1.0, 0.95, 0.86), 2.2)
	_emissive("light_warm", Color(1.0, 0.78, 0.48), 3.0)
	_emissive("screen", Color(0.30, 0.62, 0.86), 1.4)
	_emissive("screen_dark", Color(0.10, 0.20, 0.30), 1.0)
	_emissive("screen_red", Color(0.85, 0.25, 0.22), 1.3)
	_emissive("led_green", Color(0.2, 0.9, 0.4), 3.0)
	_emissive("led_amber", Color(1.0, 0.6, 0.15), 3.0)
	_emissive("sign", Color(0.95, 0.86, 0.62), 1.6)
	_emissive("neon_red", Color(1.0, 0.08, 0.06), 4.0)
	_emissive("screen_green", Color(0.35, 1.0, 0.25), 1.6)
	_emissive("neon_pink", Color(1.0, 0.2, 0.65), 4.0)
	_emissive("neon_blue", Color(0.2, 0.6, 1.0), 4.0)
	_emissive("light_cold", Color(0.8, 0.9, 1.0), 2.4)
	_emissive("warning_red", Color(1.0, 0.15, 0.1), 3.0)
	_mat("felt", Color(0.07, 0.3, 0.18), 0.95)
	_mat("velvet", Color(0.35, 0.05, 0.08), 0.9)
	_mat("chrome", Color(0.85, 0.86, 0.88), 0.08, 1.0)
	_mat("rope", Color(0.55, 0.45, 0.3), 1.0)
	# Plain opaque colours share a few vertex-colour materials (fewer draw calls).
	for n in mats.keys():
		var m: StandardMaterial3D = mats[n]
		if m.albedo_texture == null and not m.emission_enabled and m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
			var key := "vc|%.1f|%.1f" % [snappedf(m.roughness, 0.2), snappedf(m.metallic, 0.5)]
			_batch[n] = key
			if not _vc_mats.has(key):
				var vm := StandardMaterial3D.new()
				vm.vertex_color_use_as_albedo = true
				vm.vertex_color_is_srgb = true
				vm.roughness = snappedf(m.roughness, 0.2)
				vm.metallic = snappedf(m.metallic, 0.5)
				_vc_mats[key] = vm


func mat(name_: String) -> Material:
	return mats.get(name_, mats["plaster"])


# ------------------------------------------------------------------ geometry
func _st_for(mat_name: String, pos: Vector3) -> SurfaceTool:
	var cx := int(floor(pos.x / CHUNK))
	var cz := int(floor(pos.z / CHUNK))
	var group: String = _batch.get(mat_name, mat_name)
	var key := "%s|%d|%d" % [group, cx, cz]
	if not _surf.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_surf[key] = st
		_surf_mat[key] = group
	var st2: SurfaceTool = _surf[key]
	if _batch.has(mat_name):
		st2.set_color((mats[mat_name] as StandardMaterial3D).albedo_color)
	return st2


## Appends a primitive mesh (cylinder, sphere) with an exact transform.
func _append_prim(mat_name: String, mesh: Mesh, xf: Transform3D) -> void:
	var st := _st_for(mat_name, xf.origin)
	var arr := mesh.surface_get_arrays(0)
	var pv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var pn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var pu: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var pi: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	for k in pi:
		st.set_normal((xf.basis * pn[k]).normalized())
		if pu.size() > k:
			st.set_uv(pu[k])
		st.add_vertex(xf * pv[k])


## Axis-aligned or transformed box. `xf` positions the box centre; size in local axes.
func box_xf(xf: Transform3D, size: Vector3, mat_name: String, collide: bool = true, glass: bool = false) -> void:
	var st := _st_for(mat_name, xf.origin)
	var h := size * 0.5
	var faces := [
		[Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)],
		[Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)],
		[Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)],
		[Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)],
		[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)],
		[Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)],
	]
	for f in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var c := n * h
		var uu := u * h
		var vv := v * h
		var p0 := c - uu - vv
		var p1 := c + uu - vv
		var p2 := c + uu + vv
		var p3 := c - uu + vv
		var wn := (xf.basis * n).normalized()
		for p in [p0, p2, p1, p0, p3, p2]:
			st.set_normal(wn)
			st.set_uv(Vector2(p.dot(u), p.dot(v)))
			st.add_vertex(xf * p)
	if collide:
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		cs.transform = xf
		(glass_body if glass else world_body).add_child(cs)
		shape_count += 1


func box(center: Vector3, size: Vector3, mat_name: String, collide: bool = true, glass: bool = false) -> void:
	box_xf(Transform3D(Basis.IDENTITY, center), size, mat_name, collide, glass)


## Box given by min/max corners.
func block(a: Vector3, b: Vector3, mat_name: String, collide: bool = true, glass: bool = false) -> void:
	var lo := Vector3(minf(a.x, b.x), minf(a.y, b.y), minf(a.z, b.z))
	var hi := Vector3(maxf(a.x, b.x), maxf(a.y, b.y), maxf(a.z, b.z))
	box((lo + hi) * 0.5, hi - lo, mat_name, collide, glass)


func _prim(kind: String, a: float, b: float) -> Mesh:
	var key := "%s|%.3f|%.3f" % [kind, a, b]
	if _prim_cache.has(key):
		return _prim_cache[key]
	var m: Mesh
	var segs := 16 if quality > 0 else 10
	match kind:
		"cyl":
			var c := CylinderMesh.new()
			c.top_radius = a
			c.bottom_radius = a
			c.height = b
			c.radial_segments = segs
			c.rings = 1
			m = c
		"cone":
			var c2 := CylinderMesh.new()
			c2.top_radius = a * 0.55
			c2.bottom_radius = a
			c2.height = b
			c2.radial_segments = segs
			c2.rings = 1
			m = c2
		"sphere":
			var s := SphereMesh.new()
			s.radius = a
			s.height = b
			s.radial_segments = segs
			s.rings = segs / 2
			m = s
	_prim_cache[key] = m
	return m


func cylinder(center: Vector3, radius: float, height: float, mat_name: String, collide: bool = false) -> void:
	_append_prim(mat_name, _prim("cyl", radius, height), Transform3D(Basis.IDENTITY, center))
	if collide:
		var cs := CollisionShape3D.new()
		var sh := CylinderShape3D.new()
		sh.radius = radius
		sh.height = height
		cs.shape = sh
		cs.position = center
		world_body.add_child(cs)
		shape_count += 1


func cone(center: Vector3, radius: float, height: float, mat_name: String) -> void:
	_append_prim(mat_name, _prim("cone", radius, height), Transform3D(Basis.IDENTITY, center))


func sphere(center: Vector3, radius: float, mat_name: String, squash: float = 1.0) -> void:
	_append_prim(mat_name, _prim("sphere", radius, radius * 2.0 * squash), Transform3D(Basis.IDENTITY, center))


# ------------------------------------------------------------------ walls
## Wall running along X at fixed z. gaps: [[x0, x1], ...] door openings of height door_h.
func wall_x(z: float, x0: float, x1: float, y0: float, h: float, mat_name: String, gaps: Array = [], door_h: float = 2.5, t: float = 0.2) -> void:
	_wall(true, z, x0, x1, y0, h, mat_name, gaps, door_h, t, false)


func wall_z(x: float, z0: float, z1: float, y0: float, h: float, mat_name: String, gaps: Array = [], door_h: float = 2.5, t: float = 0.2) -> void:
	_wall(false, x, z0, z1, y0, h, mat_name, gaps, door_h, t, false)


func _wall(along_x: bool, fixed: float, a0: float, a1: float, y0: float, h: float, mat_name: String, gaps: Array, door_h: float, t: float, glass: bool) -> void:
	var sorted_gaps := gaps.duplicate()
	sorted_gaps.sort_custom(func(p, q): return p[0] < q[0])
	var cur := a0
	var trim := not glass and mat_name in ["plaster", "plaster_warm", "facade"]
	for g in sorted_gaps:
		if g[0] > cur:
			_wall_piece(along_x, fixed, cur, g[0], y0, y0 + h, mat_name, t, glass)
			if trim:
				_baseboard(along_x, fixed, cur, g[0], y0, t)
		if door_h < h:
			_wall_piece(along_x, fixed, g[0], g[1], y0 + door_h, y0 + h, mat_name if not glass else "metal_dark", t, false)
		if trim:
			_door_frame(along_x, fixed, g[0], g[1], y0, minf(door_h, h), t)
		cur = g[1]
	if cur < a1:
		_wall_piece(along_x, fixed, cur, a1, y0, y0 + h, mat_name, t, glass)
		if trim:
			_baseboard(along_x, fixed, cur, a1, y0, t)


func _baseboard(along_x: bool, fixed: float, a: float, b: float, y0: float, t: float) -> void:
	if b - a < 0.05:
		return
	var o := t * 0.5 + 0.012
	if along_x:
		block(Vector3(a, y0, fixed - o), Vector3(b, y0 + 0.09, fixed + o), "black", false)
	else:
		block(Vector3(fixed - o, y0, a), Vector3(fixed + o, y0 + 0.09, b), "black", false)


func _door_frame(along_x: bool, fixed: float, a: float, b: float, y0: float, dh: float, t: float) -> void:
	var o := t * 0.5 + 0.02
	var w := 0.07
	if along_x:
		block(Vector3(a - w, y0, fixed - o), Vector3(a, y0 + dh + w, fixed + o), "metal_dark", false)
		block(Vector3(b, y0, fixed - o), Vector3(b + w, y0 + dh + w, fixed + o), "metal_dark", false)
		block(Vector3(a, y0 + dh, fixed - o), Vector3(b, y0 + dh + w, fixed + o), "metal_dark", false)
	else:
		block(Vector3(fixed - o, y0, a - w), Vector3(fixed + o, y0 + dh + w, a), "metal_dark", false)
		block(Vector3(fixed - o, y0, b), Vector3(fixed + o, y0 + dh + w, b + w), "metal_dark", false)
		block(Vector3(fixed - o, y0 + dh, a), Vector3(fixed + o, y0 + dh + w, b), "metal_dark", false)


func _wall_piece(along_x: bool, fixed: float, a: float, b: float, ylo: float, yhi: float, mat_name: String, t: float, glass: bool) -> void:
	if b - a < 0.01:
		return
	if along_x:
		block(Vector3(a, ylo, fixed - t * 0.5), Vector3(b, yhi, fixed + t * 0.5), mat_name, true, glass)
	else:
		block(Vector3(fixed - t * 0.5, ylo, a), Vector3(fixed + t * 0.5, yhi, b), mat_name, true, glass)


## Curtain wall: glass panes, vertical mullions every `step` metres, base and head frames.
func glass_wall(along_x: bool, fixed: float, a0: float, a1: float, y0: float, h: float, gaps: Array = [], door_h: float = 2.6, step: float = 2.0) -> void:
	_wall(along_x, fixed, a0, a1, y0, h, "glass", gaps, door_h, 0.06, true)
	var a := a0
	while a <= a1 + 0.001:
		var in_gap := false
		for g in gaps:
			if a > g[0] + 0.05 and a < g[1] - 0.05:
				in_gap = true
		var top := y0 + h
		var bottom := y0 if not in_gap else y0 + door_h
		if along_x:
			block(Vector3(a - 0.05, bottom, fixed - 0.08), Vector3(a + 0.05, top, fixed + 0.08), "metal_dark", false)
		else:
			block(Vector3(fixed - 0.08, bottom, a - 0.05), Vector3(fixed + 0.08, top, a + 0.05), "metal_dark", false)
		a += step
	# head and sill frames
	if along_x:
		block(Vector3(a0, y0 + h - 0.12, fixed - 0.09), Vector3(a1, y0 + h, fixed + 0.09), "metal_dark", false)
	else:
		block(Vector3(fixed - 0.09, y0 + h - 0.12, a0), Vector3(fixed + 0.09, y0 + h, a1), "metal_dark", false)
	var cur := a0
	var sorted_gaps := gaps.duplicate()
	sorted_gaps.sort_custom(func(p, q): return p[0] < q[0])
	for g in sorted_gaps + [[a1, a1]]:
		if g[0] > cur:
			if along_x:
				block(Vector3(cur, y0, fixed - 0.09), Vector3(g[0], y0 + 0.1, fixed + 0.09), "metal_dark", false)
			else:
				block(Vector3(fixed - 0.09, y0, cur), Vector3(fixed + 0.09, y0 + 0.1, g[0]), "metal_dark", false)
		cur = g[1]


## Railing: glass panel with a metal handrail, collides (glass layer, so it never blocks sight).
func railing(along_x: bool, fixed: float, a0: float, a1: float, y0: float, h: float = 1.05) -> void:
	if a1 - a0 < 0.05:
		return
	if along_x:
		block(Vector3(a0, y0 + 0.05, fixed - 0.02), Vector3(a1, y0 + h - 0.05, fixed + 0.02), "glass", true, true)
		block(Vector3(a0, y0 + h - 0.05, fixed - 0.04), Vector3(a1, y0 + h, fixed + 0.04), "steel", false)
	else:
		block(Vector3(fixed - 0.02, y0 + 0.05, a0), Vector3(fixed + 0.02, y0 + h - 0.05, a1), "glass", true, true)
		block(Vector3(fixed - 0.04, y0 + h - 0.05, a0), Vector3(fixed + 0.04, y0 + h, a1), "steel", false)


## Straight stair flight along Z. Visual solid steps + one smooth collision ramp + blocks under it.
func stairs_z(x0: float, x1: float, z_bottom: float, z_top: float, y0: float, rise: float, steps: int, mat_name: String) -> void:
	var dir := signf(z_top - z_bottom)
	var run := absf(z_top - z_bottom)
	var step_run := run / steps
	var step_rise := rise / steps
	for i in steps:
		var za := z_bottom + dir * i * step_run
		var zb := z_bottom + dir * (i + 1) * step_run
		block(Vector3(x0, y0, za), Vector3(x1, y0 + (i + 1) * step_rise, zb), mat_name, false)
		# nosing strip
		block(Vector3(x0, y0 + (i + 1) * step_rise - 0.012, za + (zb - za) * 0.85), Vector3(x1, y0 + (i + 1) * step_rise + 0.004, zb), "metal_dark", false)
	# collision ramp along the nosing line
	var length := sqrt(run * run + rise * rise)
	var ang := atan2(rise, run)
	# Rotating about +X by +ang lifts the -Z direction; by -ang lifts +Z.
	var basis := Basis(Vector3.RIGHT, ang) if dir < 0 else Basis(Vector3.RIGHT, -ang)
	var thick := 0.2
	var mid := Vector3((x0 + x1) * 0.5, y0 + rise * 0.5, (z_bottom + z_top) * 0.5)
	var normal := basis * Vector3.UP
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(absf(x1 - x0), thick, length + 0.3)
	cs.shape = sh
	cs.transform = Transform3D(basis, mid - normal * thick * 0.5)
	world_body.add_child(cs)
	shape_count += 1
	# solid blocks below the ramp so nothing walks under the flight from the side
	var k := 0
	while k < steps:
		var za2 := z_bottom + dir * k * step_run
		var zb2 := z_bottom + dir * minf(k + 3, steps) * step_run
		var top := y0 + k * step_rise - 0.06
		if top > y0 + 0.05:
			var c2 := CollisionShape3D.new()
			var s2 := BoxShape3D.new()
			s2.size = Vector3(absf(x1 - x0), top - y0, absf(zb2 - za2))
			c2.shape = s2
			c2.position = Vector3((x0 + x1) * 0.5, (y0 + top) * 0.5, (za2 + zb2) * 0.5)
			world_body.add_child(c2)
			shape_count += 1
		k += 3


# ------------------------------------------------------------------ finish
func commit() -> int:
	var count := 0
	for key in _surf.keys():
		var st: SurfaceTool = _surf[key]
		var mat_name: String = _surf_mat[key]
		st.index()
		var mesh := st.commit()
		if mesh == null or mesh.get_surface_count() == 0:
			continue
		mesh.surface_set_material(0, _vc_mats[mat_name] if _vc_mats.has(mat_name) else mat(mat_name))
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.name = "Geo_" + key.replace("|", "_").replace("-", "m")
		if mat_name in ["glass", "glass_frosted", "light_panel", "light_warm", "led_green", "led_amber", "screen", "screen_dark", "screen_red", "sign", "neon_red", "screen_green", "neon_pink", "neon_blue", "light_cold", "warning_red"]:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		count += 1
	_surf.clear()
	_surf_mat.clear()
	return count
