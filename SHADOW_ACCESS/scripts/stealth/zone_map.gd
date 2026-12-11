class_name ZoneMap
extends RefCounted
## Named boxes that say which room a point is in and its zone type (PUBLIC, EVENT,
## SERVICE, TECH, OFFICE, SECURE). Later entries win, so small zones can sit inside big ones.

var zones: Array = []   # {id, type, aabb: AABB, amb, outdoor}


func add(id: String, type: String, a: Vector3, b: Vector3, amb: String = "", outdoor: bool = false) -> void:
	var lo := Vector3(minf(a.x, b.x), minf(a.y, b.y), minf(a.z, b.z))
	var hi := Vector3(maxf(a.x, b.x), maxf(a.y, b.y), maxf(a.z, b.z))
	zones.append({"id": id, "type": type, "aabb": AABB(lo, hi - lo), "amb": amb, "outdoor": outdoor})


func zone_at(p: Vector3) -> Dictionary:
	for i in range(zones.size() - 1, -1, -1):
		var z: Dictionary = zones[i]
		var box: AABB = z["aabb"]
		if box.has_point(p):
			return z
	return {"id": "outside", "type": "PUBLIC", "aabb": AABB(), "amb": "amb_city", "outdoor": true}


func type_at(p: Vector3) -> String:
	return str(zone_at(p)["type"])


func by_id(id: String) -> Dictionary:
	for z in zones:
		if z["id"] == id:
			return z
	return {}
