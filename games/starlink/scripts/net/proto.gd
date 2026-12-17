class_name NetProto
## Wire format for STARLINK. Version-checked handshake, compact input packets, LAN beacons.

const PORT := 47067
const DISCOVERY_PORT := 47068
const MAGIC := "STARLINK"

static func hello(name: String, ship: int, hue: float, screen: Vector2i, dpi: float) -> Dictionary:
	return {"v": Sim.VERSION, "name": name.substr(0, 16), "ship": ship, "hue": hue, "sw": screen.x, "sh": screen.y, "dpi": dpi}

static func validate_hello(h: Dictionary) -> String:
	if typeof(h) != TYPE_DICTIONARY: return "bad handshake"
	for k in ["v", "name", "ship", "sw", "sh"]:
		if not h.has(k): return "missing " + k
	if str(h.v) != Sim.VERSION:
		return "Version mismatch: %s vs %s. Install the same STARLINK version on both phones." % [h.v, Sim.VERSION]
	if int(h.ship) < 0 or int(h.ship) >= ShipDB.count(): return "unknown ship"
	if int(h.sw) < 100 or int(h.sh) < 100: return "bad screen size"
	return ""

static func pack_input(move: Vector2, fire: bool, ult: bool) -> PackedFloat32Array:
	return PackedFloat32Array([clampf(move.x, -1, 1), clampf(move.y, -1, 1), (1.0 if fire else 0.0) + (2.0 if ult else 0.0)])

static func unpack_input(p: PackedFloat32Array) -> Dictionary:
	if p.size() < 3: return {}
	var f := int(p[2])
	return {"mx": clampf(p[0], -1, 1), "my": clampf(p[1], -1, 1), "fire": (f & 1) != 0, "ult": (f & 2) != 0}

static func beacon(name: String, port: int) -> PackedByteArray:
	return ("%s|%s|%s|%d" % [MAGIC, Sim.VERSION, name.replace("|", "/").substr(0, 16), port]).to_utf8_buffer()

static func parse_beacon(b: PackedByteArray) -> Dictionary:
	var parts := b.get_string_from_utf8().split("|")
	if parts.size() != 4 or parts[0] != MAGIC: return {}
	return {"v": parts[1], "name": parts[2], "port": int(parts[3])}
