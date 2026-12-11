extends SceneTree
## Scans the polygon model: wall openings along key lines and props above the floor.
## godot --headless --path . --script res://tools/map_probe.gd
func _scan(ss, label: String, a: Vector3, b: Vector3, along: Vector3, from_v: float, to_v: float, step: float):
	var s := label + ": "
	var v := from_v
	var open_start = null
	var segs := []
	while v <= to_v:
		var o := along * v
		var r = ss.intersect_ray(PhysicsRayQueryParameters3D.create(a + o, b + o))
		var open: bool = r.is_empty()
		if open and open_start == null: open_start = v
		if not open and open_start != null: segs.append("[%.0f..%.0f]" % [open_start, v - step]); open_start = null
		v += step
	if open_start != null: segs.append("[%.0f..%.0f]" % [open_start, to_v])
	print(s, "openings ", segs)
func _init():
	var root: Node3D = load("res://assets/models/maps/polygon.glb").instantiate()
	get_root().add_child(root)
	for m in root.find_children("*", "MeshInstance3D", true, false):
		if m.name in ["Object_16", "Object_5"]: continue
		m.create_trimesh_collision()
	for i in 3: await physics_frame
	var ss := root.get_world_3d().direct_space_state
	for y in [3.0, 6.0]:
		_scan(ss, "wall x=29 (z) y=%d" % y, Vector3(26, y, 0), Vector3(32, y, 0), Vector3(0,0,1), -49, 49, 0.5)
		_scan(ss, "west edge x=-62 (z) y=%d" % y, Vector3(-58, y, 0), Vector3(-66, y, 0), Vector3(0,0,1), -49, 49, 0.5)
		_scan(ss, "office line z=-36 (x) y=%d" % y, Vector3(0, y, -33), Vector3(0, y, -39), Vector3(1,0,0), -73, 28, 0.5)
		_scan(ss, "office line z=38 (x) y=%d" % y, Vector3(0, y, 35), Vector3(0, y, 41), Vector3(1,0,0), -73, 28, 0.5)
		_scan(ss, "corridor mouth z=50 (x) y=%d" % y, Vector3(0, y, 46), Vector3(0, y, 54), Vector3(1,0,0), 29, 92, 0.5)
	# what is at mezzanine height: floor probes on 12.7 level
	for p in [Vector3(-68, 14, 0), Vector3(-30, 14, -45), Vector3(-30, 14, 45)]:
		var r = ss.intersect_ray(PhysicsRayQueryParameters3D.create(p, p - Vector3(0, 5, 0)))
		print("upper probe ", p, " -> ", r.get("position", "none"))
	# vertical obstacles in halls at y=1.0 above floor: sample props
	var props := []
	for x in range(-72, 92, 2):
		for z in range(-48, 50, 2):
			var p := Vector3(x, 20, z)
			var r = ss.intersect_ray(PhysicsRayQueryParameters3D.create(p, Vector3(x, 1.5, z)))
			if not r.is_empty() and r.position.y < 11 and r.position.y > 2.3:
				props.append("(%d,%d:%.1f)" % [x, z, r.position.y])
	print("props above floor: ", props.size(), " ", " ".join(props.slice(0, 120)))
	quit()
