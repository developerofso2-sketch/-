class_name Interactable
extends Node3D
## Base for everything the player can use. Subclasses override the virtual methods.
## The player finds the nearest enabled interactable in front of it (see player.gd).

@export var interact_id := ""
@export var title_key := ""
@export var radius := 1.7
## Doing this in front of staff who watch this zone raises suspicion.
@export var restricted := false

var enabled := true
var _marker: MeshInstance3D
var _focused := false

static var _marker_mesh: SphereMesh
static var _marker_mat: StandardMaterial3D


func _ready() -> void:
	add_to_group("interactable")
	_make_marker()


func _make_marker() -> void:
	if _marker_mesh == null:
		_marker_mesh = SphereMesh.new()
		_marker_mesh.radius = 0.045
		_marker_mesh.height = 0.09
		_marker_mesh.radial_segments = 8
		_marker_mesh.rings = 4
		_marker_mat = StandardMaterial3D.new()
		_marker_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_marker_mat.albedo_color = Color(1.0, 0.93, 0.75)
		_marker_mat.no_depth_test = true
	_marker = MeshInstance3D.new()
	_marker.mesh = _marker_mesh
	_marker.material_override = _marker_mat
	_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marker.visibility_range_end = 7.0
	_marker.position = marker_offset()
	add_child(_marker)


func marker_offset() -> Vector3:
	return Vector3(0, 1.2, 0)


func focus_point() -> Vector3:
	return global_position


## Text on the action button / prompt.
func get_prompt() -> String:
	return Loc.t(title_key) if title_key != "" else interact_id


## Extra line under the prompt, e.g. why it is locked.
func get_detail() -> String:
	return ""


func can_interact() -> bool:
	return enabled


func interact(_player: Node) -> void:
	pass


func set_focused(f: bool) -> void:
	_focused = f
	if _marker:
		_marker.scale = Vector3.ONE * (1.8 if f else 1.0)


func set_marker_visible(v: bool) -> void:
	if _marker:
		_marker.visible = v


func announce_use(seen_check: bool = true) -> void:
	Events.player_interacted.emit(interact_id, restricted and seen_check)
