class_name WaypointGraph
extends RefCounted
## Named navigation points joined by edges; A* paths between them (AStar3D).
## NPCs walk these paths kinematically, including both staircases.

var astar := AStar3D.new()
var ids: Dictionary = {}        # name -> id
var names: Dictionary = {}      # id -> name
var edges: Array = []           # [name_a, name_b]


func add_point(n: String, p: Vector3) -> void:
	var id := ids.size()
	ids[n] = id
	names[id] = n
	astar.add_point(id, p)


func connect_points(a: String, b: String) -> void:
	if not ids.has(a) or not ids.has(b):
		push_error("WaypointGraph: unknown point in edge %s - %s" % [a, b])
		return
	astar.connect_points(ids[a], ids[b], true)
	edges.append([a, b])


func has(n: String) -> bool:
	return ids.has(n)


func pos(n: String) -> Vector3:
	return astar.get_point_position(ids[n])


func path(from_name: String, to_name: String) -> PackedVector3Array:
	if not ids.has(from_name) or not ids.has(to_name):
		return PackedVector3Array()
	return astar.get_point_path(ids[from_name], ids[to_name])


func path_from_pos(from: Vector3, to_name: String, space: PhysicsDirectSpaceState3D = null) -> PackedVector3Array:
	var start := nearest(from, space)
	if start == "" or not ids.has(to_name):
		return PackedVector3Array()
	var p := astar.get_point_path(ids[start], ids[to_name])
	return p


func path_between_positions(from: Vector3, to: Vector3, space: PhysicsDirectSpaceState3D = null) -> PackedVector3Array:
	var a := nearest(from, space)
	var b := nearest(to, space)
	if a == "" or b == "":
		return PackedVector3Array()
	var p := astar.get_point_path(ids[a], ids[b])
	p.append(to)
	return p


## Nearest point on the same floor; with a physics space, prefers points in line of sight.
func nearest(p: Vector3, space: PhysicsDirectSpaceState3D = null) -> String:
	var cands: Array = []
	for n in ids.keys():
		var q := astar.get_point_position(ids[n])
		if absf(q.y - p.y) > 2.2:
			continue
		cands.append([Vector2(q.x - p.x, q.z - p.z).length_squared(), n])
	if cands.is_empty():
		var id := astar.get_closest_point(p)
		return names.get(id, "")
	cands.sort_custom(func(a, b): return a[0] < b[0])
	if space != null:
		for i in mini(6, cands.size()):
			var n: String = cands[i][1]
			var q := astar.get_point_position(ids[n])
			var rq := PhysicsRayQueryParameters3D.create(p + Vector3.UP, q + Vector3.UP, 1)
			if space.intersect_ray(rq).is_empty():
				return n
	return cands[0][1]


func all_names() -> Array:
	return ids.keys()
