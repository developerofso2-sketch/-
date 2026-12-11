class_name AgentPreview
extends SubViewportContainer
## Turntable 3D preview of the two training agents (own world, own light).

var _pivots: Array[Node3D] = []
var _vp: SubViewport

func _ready() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.transparent_bg = true
	_vp.msaa_3d = Viewport.MSAA_2X
	add_child(_vp)
	var root := Node3D.new(); _vp.add_child(root)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("c9d4ff"); env.environment.ambient_light_energy = 0.7
	root.add_child(env)
	var key := DirectionalLight3D.new(); key.rotation_degrees = Vector3(-35, -30, 0); key.light_energy = 1.1
	root.add_child(key)
	var rim := DirectionalLight3D.new(); rim.rotation_degrees = Vector3(-20, 160, 0); rim.light_energy = 0.8; rim.light_color = UITheme.ACCENT
	root.add_child(rim)
	for i in 2:
		var team: String = ["T", "CT"][i]
		var p := Node3D.new(); p.position = Vector3(-0.75 + i * 1.5, 0, 0)
		root.add_child(p)
		var dv := DummyVisual.new(); dv.build(team); p.add_child(dv)
		var disc := MeshInstance3D.new(); var cm := CylinderMesh.new()
		cm.top_radius = 0.55; cm.bottom_radius = 0.6; cm.height = 0.06; cm.radial_segments = 10
		disc.mesh = cm
		var dm := StandardMaterial3D.new(); dm.albedo_color = GameManager.TEAM_COLORS[team]; dm.emission_enabled = true
		dm.emission = GameManager.TEAM_COLORS[team] * 0.5
		disc.material_override = dm
		disc.position.y = -0.03
		p.add_child(disc)
		_pivots.append(p)
	var cam := Camera3D.new(); cam.position = Vector3(0, 1.2, 3.9); cam.fov = 40
	root.add_child(cam)
	cam.look_at(Vector3(0, 0.95, 0))

func _process(delta: float) -> void:
	for i in _pivots.size():
		_pivots[i].rotation.y += delta * (0.6 if i == 0 else -0.6)
