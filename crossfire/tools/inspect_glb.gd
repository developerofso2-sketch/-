extends SceneTree
# Usage: godot --headless --path . --script res://tools/inspect_glb.gd -- <path to .glb>
func _init():
	var path: String = OS.get_cmdline_user_args()[0]
	var ps: PackedScene = load(path)
	var root: Node = ps.instantiate()
	get_root().add_child(root)
	await process_frame
	_dump(root, 0)
	var aabb := _total_aabb(root)
	print("TOTAL AABB pos=", aabb.position, " size=", aabb.size)
	quit()

func _dump(n: Node, d: int) -> void:
	var s := "  ".repeat(d) + n.name + " [" + n.get_class() + "]"
	if n is Node3D:
		s += " pos=" + str(n.position) + " rot=" + str(n.rotation_degrees) + " scl=" + str(n.scale)
	if n is MeshInstance3D and n.mesh:
		var m: Mesh = n.mesh
		s += " aabb=" + str(n.global_transform * m.get_aabb()) + " surf=" + str(m.get_surface_count())
		for i in m.get_surface_count():
			var mat = m.surface_get_material(i)
			if mat is BaseMaterial3D:
				s += "\n" + "  ".repeat(d+2) + "mat " + str(mat.resource_name) + " col=" + str(mat.albedo_color) + " tex=" + str(mat.albedo_texture != null) + " transp=" + str(mat.transparency)
	print(s)
	for c in n.get_children(): _dump(c, d+1)

func _total_aabb(n: Node) -> AABB:
	var out := AABB(); var first := true
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var a: AABB = m.global_transform * m.mesh.get_aabb()
		if first: out = a; first = false
		else: out = out.merge(a)
	return out
