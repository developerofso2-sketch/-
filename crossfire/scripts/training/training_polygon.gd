class_name TrainingPolygon
extends Node3D
## The TRAINING map. Its core is the user's own model `assets/models/maps/polygon.glb`
## ("Polygon" by frostychaos144, CC BY 4.0), loaded unchanged and fixed at runtime:
##  * materials: the file ships every material with metallic = 1.0, which renders black
##    without reflection probes; we set metallic 0 / roughness 0.85 on copies.
##  * foliage/decals: depth-prepass alpha -> alpha scissor (cheaper on mobile GPUs).
##  * collisions: a trimesh StaticBody3D per solid mesh (decals and trees excluded).
## Around it we add original low-poly gameplay pieces: ramps over the 2.1 m range barrier,
## a firing deck, cover walls, zone signs and floor guides, plus lighting.

const POLYGON := preload("res://assets/models/maps/polygon.glb")
const FLOOR_Y := 1.99
const NON_SOLID := ["Object_5", "Object_16"]   # decals, tree cards
const ALPHA_MESHES := ["Object_5", "Object_16"]

var polygon: Node3D
var solid_bodies: Array[StaticBody3D] = []

func _ready() -> void:
	polygon = POLYGON.instantiate()
	polygon.name = "PolygonModel"
	add_child(polygon)
	move_child(polygon, 0)
	_fix_materials_and_collide()
	_build_environment()
	_build_props()

# ------------------------------------------------------------------ import fixes
func _fix_materials_and_collide() -> void:
	for mi: MeshInstance3D in polygon.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(s)
			if src is StandardMaterial3D:
				var m: StandardMaterial3D = src.duplicate()
				m.metallic = 0.0
				m.metallic_specular = 0.3
				m.roughness = 0.85
				if mi.name in ALPHA_MESHES:
					m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
					m.alpha_scissor_threshold = 0.4
				mi.set_surface_override_material(s, m)
		if mi.name in NON_SOLID:
			continue
		var body := StaticBody3D.new()
		body.name = "Collision_" + mi.name
		body.collision_layer = 1
		body.collision_mask = 0
		var cs := CollisionShape3D.new()
		cs.shape = mi.mesh.create_trimesh_shape()
		body.add_child(cs)
		mi.add_child(body)
		solid_bodies.append(body)

func _build_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("3aa0ff")
	sm.sky_horizon_color = Color("bfe6ff")
	sm.ground_horizon_color = Color("bfe6ff")
	sm.ground_bottom_color = Color("5b6b8a")
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("dfe8ff")
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.06
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.3
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "KeyLight"
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_color = Color("fff3e0")
	sun.light_energy = 0.75
	sun.shadow_enabled = false   # the hangar roof would black out the interior; cheaper too
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.name = "FillLight"
	fill.rotation_degrees = Vector3(-30, 140, 0)
	fill.light_color = Color("cfe0ff")
	fill.light_energy = 0.35
	fill.shadow_enabled = false
	add_child(fill)

# ------------------------------------------------------------------ added gameplay pieces
var _mats := {}
func _mat(c: Color, glow := false) -> StandardMaterial3D:
	var key := c.to_html() + str(glow)
	if _mats.has(key): return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.7
	if glow:
		m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = 0.8
	_mats[key] = m
	return m

## Solid box with collision. `pos` is the centre of the box's footprint (bottom face).
func block(name_: String, size: Vector3, pos: Vector3, color: Color, rot_y := 0.0) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = name_
	body.collision_layer = 1
	body.position = pos + Vector3(0, size.y * 0.5, 0)
	body.rotation_degrees.y = rot_y
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = size
	mi.mesh = bm
	mi.material_override = _mat(color)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(mi)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new(); sh.size = size
	cs.shape = sh
	body.add_child(cs)
	$Props.add_child(body)
	return body

## Ramp from (x0, y0) to (x1, y1) along X, `width` along Z, centred at z.
func ramp_x(name_: String, x0: float, x1: float, y0: float, y1: float, z: float, width: float, color: Color) -> void:
	if x1 < x0:  # always build low->high along +X so the slab normal points up
		var tx := x0; x0 = x1; x1 = tx
		var ty := y0; y0 = y1; y1 = ty
	var run := x1 - x0
	var rise := y1 - y0
	var length := sqrt(run * run + rise * rise)
	var thick := 0.3
	var body := StaticBody3D.new()
	body.name = name_
	body.collision_layer = 1
	var ang := atan2(rise, run)
	var mid := Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, z)
	# drop the slab by half its thickness along its normal so the top surface meets the endpoints
	var normal := Vector3(-sin(ang), cos(ang), 0)
	body.position = mid - normal * thick * 0.5
	body.rotation.z = ang
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(length, thick, width)
	mi.mesh = bm; mi.material_override = _mat(color)
	body.add_child(mi)
	# guide stripes
	for i in 3:
		var st := MeshInstance3D.new()
		var sb := BoxMesh.new(); sb.size = Vector3(0.25, 0.02, width * 0.9)
		st.mesh = sb; st.material_override = _mat(Color("ffd23f"))
		st.position = Vector3(-length * 0.3 + i * length * 0.3, thick * 0.5 + 0.011, 0)
		body.add_child(st)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new(); sh.size = Vector3(length, thick, width)
	cs.shape = sh
	body.add_child(cs)
	$Props.add_child(body)

## General ramp slab from `a` to `b` (top-surface endpoints), `width` across.
func ramp(name_: String, a: Vector3, b: Vector3, width: float, color: Color, thick := 0.25) -> void:
	var dir := (b - a).normalized()
	var h := Vector3(dir.x, 0, dir.z).normalized()
	var side := Vector3(-h.z, 0, h.x)
	var up := side.cross(dir)
	if up.y < 0:
		side = -side
		up = side.cross(dir)
	var body := StaticBody3D.new()
	body.name = name_
	body.collision_layer = 1
	body.transform = Transform3D(Basis(dir, up, side), (a + b) * 0.5 - up * thick * 0.5)
	var length := a.distance_to(b)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(length, thick, width)
	mi.mesh = bm; mi.material_override = _mat(color)
	body.add_child(mi)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new(); sh.size = bm.size
	cs.shape = sh
	body.add_child(cs)
	$Props.add_child(body)

func floor_strip(size: Vector2, pos: Vector3, color: Color, rot_y := 0.0) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(size.x, 0.02, size.y)
	mi.mesh = bm
	var m := _mat(color.darkened(0.08), false)
	mi.material_override = m
	mi.position = pos + Vector3(0, 0.012, 0)
	mi.rotation_degrees.y = rot_y
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	$Props.add_child(mi)

func sign_label(text: String, pos: Vector3, rot_y: float, color: Color, size := 260) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = UITheme.head_font()
	l.font_size = size
	l.pixel_size = 0.01
	l.modulate = color
	l.outline_size = 24
	l.outline_modulate = Color(0.04, 0.05, 0.12, 0.9)
	l.position = pos
	l.rotation_degrees.y = rot_y
	l.double_sided = false
	l.shaded = false
	$Props.add_child(l)
	return l

func _build_props() -> void:
	var props := Node3D.new(); props.name = "Props"; add_child(props)
	var Y := FLOOR_Y
	var pink := Color("ff2e63"); var cyan := Color("2de2e6"); var yellow := Color("ffd23f")
	var white := Color("eef1ff"); var navy := Color("262c5c"); var lime := Color("7cff6b")

	# --- crossings over the 2.1 m range barrier (barrier: x 28.4..29.2, top y 4.08)
	for z in [-25.0, 25.0]:
		var tag := "N" if z < 0 else "S"
		block("Crossing%s_Top" % tag, Vector3(2.6, 0.3, 3.2), Vector3(28.8, 4.08, z), navy)
		ramp_x("Crossing%s_RampWest" % tag, 21.5, 27.5, Y, 4.38, z, 3.2, cyan)
		ramp_x("Crossing%s_RampEast" % tag, 36.1, 30.1, Y, 4.38, z, 3.2, cyan)
		for side in [-1.0, 1.0]:  # side rails
			block("Crossing%s_Rail%d" % [tag, side], Vector3(2.6, 0.9, 0.15), Vector3(28.8, 4.38, z + side * 1.55), yellow)
		floor_strip(Vector2(3.0, 3.2), Vector3(19.8, Y, z), yellow)

	# --- firing deck: stand on it to shoot over the barrier into the far hall
	block("FiringDeck", Vector3(5.0, 1.3, 14.0), Vector3(25.6, Y, 0), navy)
	block("FiringDeck_Edge", Vector3(5.0, 0.08, 0.3), Vector3(25.6, Y + 1.3, -6.85), yellow)
	block("FiringDeck_Edge2", Vector3(5.0, 0.08, 0.3), Vector3(25.6, Y + 1.3, 6.85), yellow)
	ramp_x("FiringDeck_Ramp", 16.6, 23.1, Y, Y + 1.3, 0.0, 4.0, pink)

	# --- zone A (close range, west hall): low cover walls for crouch practice
	var covers := [
		[Vector3(-12, Y, -14), Vector3(4.0, 1.1, 0.6), 0.0, pink],
		[Vector3(-6, Y, 12), Vector3(4.0, 1.1, 0.6), 0.0, cyan],
		[Vector3(4, Y, -4), Vector3(0.6, 1.1, 4.0), 0.0, yellow],
		[Vector3(-26, Y, 4), Vector3(3.0, 1.1, 0.6), 30.0, white],
		[Vector3(8, Y, 22), Vector3(3.0, 1.6, 0.6), 0.0, pink],
		[Vector3(-30, Y, -24), Vector3(2.2, 2.2, 2.2), 15.0, cyan],
		# zone B (far hall)
		[Vector3(46, Y, -14), Vector3(4.0, 1.2, 0.7), 0.0, pink],
		[Vector3(58, Y, 12), Vector3(0.7, 1.2, 4.0), 0.0, yellow],
		[Vector3(66, Y, -30), Vector3(2.4, 2.4, 2.4), 20.0, cyan],
		[Vector3(74, Y, 22), Vector3(4.0, 1.2, 0.7), -20.0, white],
		[Vector3(40, Y, 34), Vector3(2.2, 1.6, 2.2), 0.0, pink],
		# zone C (long lane): staggered half walls
		[Vector3(45, Y, 82), Vector3(3.0, 1.2, 0.6), 0.0, yellow],
		[Vector3(53, Y, 106), Vector3(3.0, 1.2, 0.6), 0.0, cyan],
	]
	var i := 0
	for c in covers:
		block("Cover_%02d" % i, c[1], c[0], c[3], c[2])
		i += 1

	# --- threshold bridge into the long lane: the model has a ~0.15 m one-sided curb at
	#     z = 49.17 across the corridor mouth that a capsule cannot step over
	ramp("LaneThreshold_In", Vector3(49, Y, 47.4), Vector3(49, Y + 0.3, 48.9), 16.3, navy)
	block("LaneThreshold_Plate", Vector3(16.3, 0.3, 0.9), Vector3(49, Y, 49.35), navy)
	ramp("LaneThreshold_Out", Vector3(49, Y + 0.3, 49.8), Vector3(49, Y, 51.3), 16.3, navy)

	# --- zone markings + signs (navigation)
	for sgn in [-1.0, 1.0]:                                                    # player pad outline
		floor_strip(Vector2(5, 0.22), Vector3(-40, Y, 2.5 * sgn), cyan)
		floor_strip(Vector2(0.22, 5), Vector3(-40 + 2.5 * sgn, Y, 0), cyan)
	floor_strip(Vector2(1.2, 1.2), Vector3(-40, Y, 0), cyan, 45)
	for k in 6:                                                               # dashed guide to the deck
		floor_strip(Vector2(2.4, 0.18), Vector3(-30 + k * 7.0, Y, 0), Color(cyan, 1))
	floor_strip(Vector2(0.35, 52), Vector3(30.8, Y, 0), pink)                 # far hall start line
	floor_strip(Vector2(16, 0.4), Vector3(49, Y, 52), lime)                   # lane mouth
	sign_label("ZONE A · CLOSE", Vector3(-61.9, 7.5, 0), 90, cyan)
	sign_label("ZONE B · MID", Vector3(90.6, 7.5, 0), -90, pink)
	sign_label("ZONE C · LONG", Vector3(49, 7.0, 137.6), 180, lime)
	sign_label("FIRING DECK", Vector3(28.0, 6.2, 0), -90, yellow, 160)
	sign_label("CROSS ▲", Vector3(21.5, 5.5, -25), -90, yellow, 120)
	sign_label("CROSS ▲", Vector3(21.5, 5.5, 25), -90, yellow, 120)

func player_spawn() -> Marker3D:
	return $Spawns/PlayerSpawn

func dummy_spawns() -> Array[Marker3D]:
	var out: Array[Marker3D] = []
	for c in $Spawns/Dummies.get_children():
		if c is Marker3D:
			out.append(c)
	return out
