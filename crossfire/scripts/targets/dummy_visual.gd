class_name DummyVisual
extends Node3D
## Original low-poly training mannequin, built from engine primitives.
## T  = "Strikers"  (orange/yellow, headband)
## CT = "Guardians" (blue/cyan, helmet)
## To use a real character model later, give TargetDummy a `visual_scene`; this class
## is only the fallback, so the hit/health system does not change.

const PALETTE := {
	"T": {"main": Color("ff8a1f"), "accent": Color("ffd23f"), "dark": Color("3a2240"), "visor": Color("fff1a8")},
	"CT": {"main": Color("2f7bff"), "accent": Color("2de2e6"), "dark": Color("1b2350"), "visor": Color("a8fff6")},
}

var team := "CT"
var materials: Array[StandardMaterial3D] = []

func build(p_team: String) -> void:
	team = p_team
	for c in get_children():
		c.queue_free()
	materials.clear()
	var pal: Dictionary = PALETTE.get(team, PALETTE.CT)
	var m_main := _mat(pal.main)
	var m_acc := _mat(pal.accent)
	var m_dark := _mat(pal.dark)
	var m_visor := _mat(pal.visor, true)
	var m_white := _mat(Color("f4f6ff"))
	# legs + hips
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.17, 0.78, 0.2), Vector3(0.12 * sx, 0.49, 0), m_dark)
		_box(Vector3(0.2, 0.12, 0.26), Vector3(0.12 * sx, 0.12, 0.03), m_main)   # boots
		_box(Vector3(0.18, 0.16, 0.22), Vector3(0.12 * sx, 0.62, 0.0), m_main)  # knee pads
	_box(Vector3(0.42, 0.18, 0.24), Vector3(0, 0.92, 0), m_dark)
	# torso: 6-sided low-poly barrel + chest plate + stripe
	var torso := CylinderMesh.new()
	torso.top_radius = 0.27; torso.bottom_radius = 0.2; torso.height = 0.62; torso.radial_segments = 6; torso.rings = 1
	_mesh(torso, Vector3(0, 1.3, 0), m_main, Vector3(0, 30, 0))
	_box(Vector3(0.36, 0.3, 0.06), Vector3(0, 1.36, -0.22), m_acc)
	_box(Vector3(0.38, 0.05, 0.065), Vector3(0, 1.24, -0.225), m_white)
	# shoulders + arms
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.2, 0.14, 0.26), Vector3(0.33 * sx, 1.56, 0), m_acc)
		var arm := _box(Vector3(0.12, 0.56, 0.13), Vector3(0.37 * sx, 1.24, 0), m_dark)
		arm.rotation_degrees = Vector3(0, 0, 8 * sx)
		_box(Vector3(0.13, 0.12, 0.14), Vector3(0.41 * sx, 0.93, 0), m_main)  # fists
	# head
	var head := SphereMesh.new()
	head.radius = 0.15; head.height = 0.32; head.radial_segments = 8; head.rings = 4
	_mesh(head, Vector3(0, 1.76, 0), m_white)
	_box(Vector3(0.24, 0.08, 0.08), Vector3(0, 1.78, -0.12), m_visor)
	if team == "CT":
		var helmet := SphereMesh.new()
		helmet.radius = 0.18; helmet.height = 0.2; helmet.is_hemisphere = true; helmet.radial_segments = 8; helmet.rings = 2
		_mesh(helmet, Vector3(0, 1.8, 0.01), m_main)
		_box(Vector3(0.3, 0.03, 0.1), Vector3(0, 1.82, -0.15), m_main)  # brim
	else:
		var band := TorusMesh.new()
		band.inner_radius = 0.14; band.outer_radius = 0.18; band.rings = 8; band.ring_segments = 4
		_mesh(band, Vector3(0, 1.84, 0), m_main)
		_box(Vector3(0.05, 0.18, 0.03), Vector3(0.05, 1.76, 0.17), m_main).rotation_degrees.z = 20  # band tail

func set_flash(amount: float) -> void:
	for m in materials:
		m.emission = Color(1, 1, 1) * amount
		m.emission_enabled = amount > 0.01

func _mat(c: Color, emissive := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.65
	m.metallic = 0.0
	if emissive:
		m.emission_enabled = true
		m.emission = c * 0.6
	else:
		materials.append(m)
	return m

func _box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _mesh(b, pos, mat)

func _mesh(mesh: Mesh, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi
