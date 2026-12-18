class_name ShipDB
## The STARLINK fleet: 151 spacecraft (1–24 here, 25–50 in ShipDB2, 51–151 in ShipDB3), each with its own silhouette, palette, engines,
## statistics, normal weapon and ultimate. Adding ship #25 = adding one entry to SHIPS.
##
## Shapes are in ship-local units, nose pointing up (-y), roughly radius 26.
## Part: {"pts": PackedFloat32Array-like Array [x0,y0,x1,y1,...], "c": "body"|"accent"|"dark"|"glow", "ngon": [cx,cy,r,n], "ring": [cx,cy,r,w]}

const CLASSES := ["BALANCED", "SPEED", "HEAVY", "ENERGY", "SPECIALIZED", "EXPERIMENTAL"]

static func _sym(half: Array) -> Array:
	# half = right side points from nose to tail; returns full outline (mirrored on x)
	var out := half.duplicate()
	var i := half.size() - 2
	while i >= 0:
		var x: float = half[i]
		if absf(x) > 0.01:
			out.append(-x)
			out.append(half[i + 1])
		i -= 2
	return out

static func _ngon(cx: float, cy: float, r: float, n: int, rot := 0.0) -> Array:
	var out := []
	for k in n:
		var a := rot + TAU * k / n - PI / 2
		out.append(cx + cos(a) * r)
		out.append(cy + sin(a) * r)
	return out

static func _star(cx: float, cy: float, r1: float, r2: float, n: int, rot := 0.0) -> Array:
	var out := []
	for k in n * 2:
		var a := rot + PI * k / n - PI / 2
		var r := r1 if k % 2 == 0 else r2
		out.append(cx + cos(a) * r)
		out.append(cy + sin(a) * r)
	return out

static func _crescent(r: float, cut: float, off: float, n := 20) -> Array:
	# a disc of radius r minus a disc of radius `cut` centred at (off, 0): a simple (non-crossing) outline,
	# so it fills properly. Outer arc through the left side, then the inner arc back.
	var ix := (r * r - cut * cut + off * off) / (2.0 * off)
	var iy := sqrt(maxf(0.0, r * r - ix * ix))
	var t0 := atan2(iy, ix)
	var out := []
	for k in n + 1:
		var a := t0 + (TAU - 2.0 * t0) * k / n
		out.append(cos(a) * r); out.append(sin(a) * r)
	var p2 := atan2(-iy, ix - off)
	var p1 := atan2(iy, ix - off)
	if p1 > p2: p1 -= TAU
	for k in range(1, n):
		var a := p2 + (p1 - p2) * k / n
		out.append(off + cos(a) * cut); out.append(sin(a) * cut)
	return out

# weapon kinds: single, double, spread, burst, orb, heavy, needle, wave, scatter, twin_alt
# ultimate ids are implemented in Ultimates.activate
static var SHIPS: Array = []

static func all() -> Array:
	if SHIPS.is_empty():
		SHIPS = _build()
	return SHIPS

static func count() -> int:
	return all().size()

static func get_ship(idx: int) -> Dictionary:
	var a := all()
	return a[clampi(idx, 0, a.size() - 1)]

static func index_of(id: String) -> int:
	var a := all()
	for i in a.size():
		if a[i].id == id:
			return i
	return 0

static func _s(hp: float, speed: float, accel: float, bank: float, energy: float, ult_rate: float, ult_cd: float, charge: float, radius: float) -> Dictionary:
	return {"hp": hp, "speed": speed, "accel": accel, "bank": bank, "energy": energy, "ult_rate": ult_rate, "ult_cd": ult_cd, "charge": charge, "radius": radius}

static func _w(kind: String, dmg: float, rate: float, pspeed: float, size: float, extra := {}) -> Dictionary:
	var d := {"kind": kind, "dmg": dmg, "rate": rate, "speed": pspeed, "size": size}
	d.merge(extra)
	return d

static func _build() -> Array:
	var s: Array = []
	# ---------------- CLASS 1 — BALANCED ----------------
	s.append({"id": "vector", "name": "VECTOR", "cls": 0, "desc": "Reliable starter fighter. Clean lines, honest numbers, no surprises.",
		"col": {"body": Color("#36c5f0"), "accent": Color("#e8f6ff"), "dark": Color("#0d3b57"), "glow": Color("#46e0ff")},
		"stats": _s(100, 330, 2200, 0.40, 100, 9, 9, 1.0, 22),
		"parts": [{"pts": _sym([0, -26, 18, 16, 6, 10, 0, 16]), "c": "body"}, {"pts": [0, -16, 5, -2, 0, 4, -5, -2], "c": "accent"}, {"pts": _sym([0, 2, 4, 10, 0, 12]), "c": "dark"}],
		"engines": [[-7, 14], [7, 14]],
		"weapon": _w("double", 6, 7.5, 760, 4, {"gap": 10}),
		"ult": {"id": "lance", "name": "Vector Lance", "desc": "A wide piercing beam straight ahead."}})
	s.append({"id": "nova", "name": "NOVA", "cls": 0, "desc": "Compact star-frame. Quick to turn, bursts outward when cornered.",
		"col": {"body": Color("#ffd23f"), "accent": Color("#fff6c9"), "dark": Color("#6b4b00"), "glow": Color("#ffe066")},
		"stats": _s(90, 370, 2600, 0.45, 100, 10, 8, 1.1, 18),
		"parts": [{"pts": _star(0, 0, 21, 8, 4), "c": "body"}, {"pts": _ngon(0, 0, 7, 8), "c": "accent"}, {"pts": _ngon(0, 0, 3.5, 6), "c": "dark"}],
		"engines": [[0, 16]],
		"weapon": _w("single", 8, 6.0, 820, 5),
		"ult": {"id": "nova_burst", "name": "Supernova", "desc": "An expanding ring of energy in every direction."}})
	s.append({"id": "falcon", "name": "FALCON", "cls": 0, "desc": "Forward-swept classic. Two guns, one purpose.",
		"col": {"body": Color("#e85d75"), "accent": Color("#ffe1e6"), "dark": Color("#5a1020"), "glow": Color("#ff7a90")},
		"stats": _s(105, 320, 2100, 0.38, 100, 9, 9, 1.0, 22),
		"parts": [{"pts": _sym([0, -28, 5, -10, 22, -4, 8, 8, 6, 18, 0, 16]), "c": "body"}, {"pts": _sym([0, -18, 3, -6, 0, -2]), "c": "accent"}, {"pts": [14, -8, 17, -18, 18, -6], "c": "dark"}, {"pts": [-14, -8, -17, -18, -18, -6], "c": "dark"}],
		"engines": [[-4, 17], [4, 17]],
		"weapon": _w("twin_alt", 7, 9.0, 800, 4, {"gap": 32}),
		"ult": {"id": "missiles", "name": "Talon Swarm", "desc": "Six homing missiles that hunt the enemy."}})
	s.append({"id": "orbit", "name": "ORBIT", "cls": 0, "desc": "Circular hull with a gyro ring. Turns on a coin.",
		"col": {"body": Color("#7bd389"), "accent": Color("#eaffef"), "dark": Color("#164a24"), "glow": Color("#8ff0a0")},
		"stats": _s(95, 345, 3000, 0.55, 100, 10, 9, 1.0, 20),
		"parts": [{"ring": [0, 0, 19, 4], "c": "accent"}, {"pts": _ngon(0, 0, 13, 16), "c": "body"}, {"pts": [0, -21, 4, -13, -4, -13], "c": "accent"}, {"pts": _ngon(0, 0, 5, 6), "c": "dark"}],
		"engines": [[-12, 12], [12, 12], [0, 16]],
		"weapon": _w("orb", 9, 4.5, 600, 6),
		"ult": {"id": "satellites", "name": "Gyro Shield", "desc": "Three orbiting satellites block shots and burn enemies."}})
	# ---------------- CLASS 2 — SPEED ----------------
	s.append({"id": "phantom", "name": "PHANTOM", "cls": 1, "desc": "Stealth chevron. Fragile, and it turns your own fire against you.",
		"col": {"body": Color("#9b8cff"), "accent": Color("#efeaff"), "dark": Color("#261f63"), "glow": Color("#b3a6ff")},
		"stats": _s(70, 470, 3600, 0.55, 100, 11, 8, 0.9, 18),
		"parts": [{"pts": _sym([0, -22, 26, 14, 10, 8, 0, 20]), "c": "body"}, {"pts": _sym([0, -12, 8, 6, 0, 2]), "c": "dark"}, {"pts": _sym([0, -16, 2, -10, 0, -8]), "c": "accent"}],
		"engines": [[-9, 10], [9, 10]],
		"weapon": _w("needle", 4.5, 11.0, 980, 3),
		"ult": {"id": "hijack", "name": "Phase Shift", "desc": "Untouchable and faster for a few seconds."}})
	s.append({"id": "comet", "name": "COMET", "cls": 1, "desc": "A needle with an engine. Brutal acceleration, paper armour.",
		"col": {"body": Color("#ff9f1c"), "accent": Color("#fff0d9"), "dark": Color("#5c3300"), "glow": Color("#ffb347")},
		"stats": _s(72, 450, 4200, 0.42, 100, 11, 8, 0.9, 16),
		"parts": [{"pts": _sym([0, -32, 5, 10, 3, 22, 0, 22]), "c": "body"}, {"pts": _sym([4, 0, 13, 12, 5, 12]), "c": "dark"}, {"pts": _sym([0, -24, 2, -10, 0, -8]), "c": "accent"}],
		"engines": [[0, 23]],
		"weapon": _w("single", 6, 8.0, 1000, 3.5),
		"ult": {"id": "ram", "name": "Comet Run", "desc": "A burning dash forward that damages everything in its path."}})
	s.append({"id": "spectre", "name": "SPECTRE", "cls": 1, "desc": "Twin hulls joined by a beam. Opens doors where you least expect.",
		"col": {"body": Color("#c8d6e5"), "accent": Color("#ffffff"), "dark": Color("#34495e"), "glow": Color("#dfe9f5")},
		"stats": _s(68, 455, 3400, 0.5, 100, 11, 9, 1.0, 19),
		"parts": [{"pts": [-10, -22, -5, 16, -15, 16], "c": "body"}, {"pts": [10, -22, 15, 16, 5, 16], "c": "body"}, {"pts": [-6, -2, 6, -2, 6, 3, -6, 3], "c": "dark"}, {"pts": _ngon(0, 0, 3, 4), "c": "accent"}],
		"engines": [[-10, 16], [10, 16]],
		"weapon": _w("double", 4.5, 9.0, 900, 3, {"gap": 20}),
		"ult": {"id": "portal", "name": "Fade", "desc": "Turns nearly invisible on the enemy's screen and fires faster."}})
	s.append({"id": "razor", "name": "RAZOR", "cls": 1, "desc": "Asymmetric blade. Hits from odd angles.",
		"col": {"body": Color("#ff4d6d"), "accent": Color("#ffd6de"), "dark": Color("#4d0717"), "glow": Color("#ff6b85")},
		"stats": _s(76, 430, 3300, 0.6, 100, 10, 9, 1.0, 19),
		"parts": [{"pts": [0, -28, 20, -4, 6, 6, 16, 20, -2, 12, -14, 18, -8, -2], "c": "body"}, {"pts": [0, -18, 8, -4, 0, 2], "c": "accent"}, {"pts": [-8, 4, -2, 8, -10, 14], "c": "dark"}],
		"engines": [[12, 16], [-9, 14]],
		"weapon": _w("spread", 4, 6.5, 820, 3, {"count": 3, "spread": 18}),
		"ult": {"id": "blades", "name": "Blade Fan", "desc": "Five spinning blades that sweep out and boomerang back."}})
	# ---------------- CLASS 3 — HEAVY ----------------
	s.append({"id": "titan", "name": "TITAN", "cls": 2, "desc": "A flying hexagon of armour with a mirror-bright face.",
		"col": {"body": Color("#4a6fa5"), "accent": Color("#dbe8ff"), "dark": Color("#162a46"), "glow": Color("#7aa7ff")},
		"stats": _s(165, 230, 1400, 0.25, 100, 8, 10, 1.2, 27),
		"parts": [{"pts": _ngon(0, 2, 23, 6, PI / 6), "c": "body"}, {"pts": [-18, -16, 0, -26, 18, -16, 14, -10, 0, -18, -14, -10], "c": "accent"}, {"pts": _ngon(0, 3, 9, 6, PI / 6), "c": "dark"}],
		"engines": [[-12, 20], [-4, 22], [4, 22], [12, 20]],
		"weapon": _w("heavy", 16, 2.6, 560, 7),
		"ult": {"id": "mirror", "name": "Aegis Wall", "desc": "A wide energy wall in front that eats incoming fire."}})
	s.append({"id": "bastion", "name": "BASTION", "cls": 2, "desc": "Wide armoured platform. Raises crystal walls in front of it.",
		"col": {"body": Color("#8d99ae"), "accent": Color("#f1f3f6"), "dark": Color("#2b2d42"), "glow": Color("#c0c9d6")},
		"stats": _s(155, 240, 1500, 0.22, 100, 8, 10, 1.2, 28),
		"parts": [{"pts": [-30, 4, -24, -10, -8, -14, 0, -22, 8, -14, 24, -10, 30, 4, 20, 16, -20, 16], "c": "body"}, {"pts": [-22, -6, -16, -6, -16, 4, -22, 4], "c": "dark"}, {"pts": [16, -6, 22, -6, 22, 4, 16, 4], "c": "dark"}, {"pts": _ngon(0, -4, 6, 4), "c": "accent"}],
		"engines": [[-14, 17], [14, 17]],
		"weapon": _w("burst", 7, 2.2, 720, 4, {"burst": 3}),
		"ult": {"id": "bulwark", "name": "Lockdown", "desc": "Anchors in place: 70% less damage and triple guns."}})
	s.append({"id": "colossus", "name": "COLOSSUS", "cls": 2, "desc": "Octagonal juggernaut with a cannon the size of a house.",
		"col": {"body": Color("#b56576"), "accent": Color("#ffe5ec"), "dark": Color("#3d1520"), "glow": Color("#e5989b")},
		"stats": _s(175, 215, 1300, 0.22, 100, 8, 11, 1.3, 28),
		"parts": [{"pts": _ngon(0, 2, 24, 8, PI / 8), "c": "body"}, {"pts": [-5, -30, 5, -30, 6, -10, -6, -10], "c": "dark"}, {"pts": _ngon(0, 2, 10, 12), "c": "accent"}, {"pts": _ngon(0, 2, 5, 12), "c": "dark"}],
		"engines": [[-10, 22], [10, 22]],
		"weapon": _w("heavy", 20, 1.9, 520, 8.5),
		"ult": {"id": "megashell", "name": "Siege Shell", "desc": "A huge shell that bursts into twelve fragments."}})
	s.append({"id": "fortress", "name": "FORTRESS", "cls": 2, "desc": "A square tower with four pods. Deploys turrets.",
		"col": {"body": Color("#5e8c61"), "accent": Color("#e3f2e1"), "dark": Color("#1d3320"), "glow": Color("#8fd694")},
		"stats": _s(160, 225, 1400, 0.24, 100, 8, 11, 1.2, 26),
		"parts": [{"pts": [-14, -14, 14, -14, 14, 14, -14, 14], "c": "body"}, {"pts": _ngon(-17, -17, 6, 8), "c": "dark"}, {"pts": _ngon(17, -17, 6, 8), "c": "dark"}, {"pts": _ngon(-17, 17, 6, 8), "c": "dark"}, {"pts": _ngon(17, 17, 6, 8), "c": "dark"}, {"pts": [-3, -26, 3, -26, 3, -12, -3, -12], "c": "accent"}],
		"engines": [[-17, 22], [17, 22]],
		"weapon": _w("single", 12, 3.5, 680, 6),
		"ult": {"id": "turrets", "name": "Outpost", "desc": "Drops two auto-turrets that fire for eight seconds."}})
	# ---------------- CLASS 4 — ENERGY ----------------
	s.append({"id": "pulse", "name": "PULSE", "cls": 3, "desc": "Concentric diamond. Everything it fires comes in waves.",
		"col": {"body": Color("#00f5d4"), "accent": Color("#e0fffa"), "dark": Color("#004d43"), "glow": Color("#00ffe0")},
		"stats": _s(95, 330, 2300, 0.4, 120, 12, 8, 1.0, 21),
		"parts": [{"pts": [0, -26, 20, 0, 0, 22, -20, 0], "c": "body"}, {"pts": [0, -16, 11, 0, 0, 13, -11, 0], "c": "dark"}, {"pts": [0, -8, 5, 0, 0, 6, -5, 0], "c": "accent"}],
		"engines": [[-6, 15], [6, 15]],
		"weapon": _w("wave", 6, 5.0, 640, 9),
		"ult": {"id": "pulse_waves", "name": "Resonance", "desc": "Three expanding arcs that pass through cover."}})
	s.append({"id": "volt", "name": "VOLT", "cls": 3, "desc": "Bolt-shaped frame. Fires fast, sparks constantly.",
		"col": {"body": Color("#fee440"), "accent": Color("#ffffff"), "dark": Color("#3a3300"), "glow": Color("#fff27a")},
		"stats": _s(88, 360, 2700, 0.45, 110, 12, 8, 0.95, 19),
		"parts": [{"pts": [4, -28, -10, -2, 1, -3, -6, 22, 12, -7, 1, -6, 12, -28], "c": "body"}, {"pts": [6, -22, -2, -6, 3, -6], "c": "accent"}],
		"engines": [[-4, 18], [6, 10]],
		"weapon": _w("needle", 3.5, 14.0, 950, 2.5),
		"ult": {"id": "chain", "name": "Overload", "desc": "Lightning jumps to the enemy and everything near it."}})
	s.append({"id": "quasar", "name": "QUASAR", "cls": 3, "desc": "Hexagram reactor. Its beams sweep the field.",
		"col": {"body": Color("#f15bb5"), "accent": Color("#ffe3f5"), "dark": Color("#4d0a35"), "glow": Color("#ff7cc8")},
		"stats": _s(100, 315, 2200, 0.4, 120, 11, 10, 1.15, 22),
		"parts": [{"pts": _ngon(0, 0, 23, 3), "c": "body"}, {"pts": _ngon(0, 0, 23, 3, PI), "c": "body"}, {"pts": _ngon(0, 0, 9, 12), "c": "accent"}, {"pts": _ngon(0, 0, 4, 8), "c": "dark"}],
		"engines": [[-10, 13], [10, 13]],
		"weapon": _w("orb", 7, 5.5, 680, 5),
		"ult": {"id": "twin_beams", "name": "Twin Sweep", "desc": "Two beams that sweep across the enemy half."}})
	s.append({"id": "ion", "name": "ION", "cls": 3, "desc": "Hollow ring with a floating core. Shuts enemy systems down.",
		"col": {"body": Color("#4cc9f0"), "accent": Color("#d6f6ff"), "dark": Color("#0b3c4d"), "glow": Color("#72efff")},
		"stats": _s(92, 340, 2500, 0.45, 110, 11, 10, 1.1, 21),
		"parts": [{"ring": [0, 0, 18, 5], "c": "body"}, {"pts": [-2, -18, 2, -18, 2, 18, -2, 18], "c": "dark"}, {"pts": [-18, -2, 18, -2, 18, 2, -18, 2], "c": "dark"}, {"pts": _ngon(0, 0, 7, 10), "c": "accent"}],
		"engines": [[0, 21]],
		"weapon": _w("burst", 4, 3.0, 860, 3, {"burst": 4}),
		"ult": {"id": "emp", "name": "EMP", "desc": "Drains the enemy's energy and jams their guns."}})
	# ---------------- CLASS 5 — SPECIALIZED ----------------
	s.append({"id": "sniper", "name": "SNIPER", "cls": 4, "desc": "A barrel with wings. Slow guns, enormous damage.",
		"col": {"body": Color("#adb5bd"), "accent": Color("#ff5d5d"), "dark": Color("#212529"), "glow": Color("#ff7b7b")},
		"stats": _s(86, 306, 2000, 0.3, 100, 9, 11, 1.6, 18),
		"parts": [{"pts": [-3, -38, 3, -38, 3, -6, -3, -6], "c": "dark"}, {"pts": _sym([0, -8, 16, 14, 4, 10, 0, 14]), "c": "body"}, {"pts": [-4, -36, 4, -36, 4, -33, -4, -33], "c": "accent"}],
		"engines": [[0, 14]],
		"weapon": _w("single", 42, 1.1, 1250, 3.5),
		"ult": {"id": "railgun", "name": "Railgun", "desc": "A hyper-fast piercing slug. Longer charge, harder hit."}})
	s.append({"id": "mirage", "name": "MIRAGE", "cls": 4, "desc": "Layered ghost frame. You never know which one is real.",
		"col": {"body": Color("#80ffdb"), "accent": Color("#ffffff"), "dark": Color("#00544a"), "glow": Color("#a0ffe8")},
		"stats": _s(82, 400, 3000, 0.5, 100, 10, 10, 1.0, 19),
		"parts": [{"pts": _sym([0, -18, 18, 14, 0, 8]), "c": "dark", "off": [-5, 5]}, {"pts": _sym([0, -18, 18, 14, 0, 8]), "c": "dark", "off": [5, 5]}, {"pts": _sym([0, -24, 18, 14, 0, 8]), "c": "body"}, {"pts": [0, -14, 3, 0, -3, 0], "c": "accent"}],
		"engines": [[-8, 12], [8, 12]],
		"weapon": _w("scatter", 4, 6.0, 760, 3, {"count": 2, "spread": 8}),
		"ult": {"id": "decoys", "name": "Hall of Mirrors", "desc": "Two decoys copy your moves and soak hits."}})
	s.append({"id": "vortex", "name": "VORTEX", "cls": 4, "desc": "Three curved arms around a core. Bends space.",
		"col": {"body": Color("#9d4edd"), "accent": Color("#f3e5ff"), "dark": Color("#2a0a44"), "glow": Color("#c77dff")},
		"stats": _s(98, 320, 2400, 0.5, 110, 10, 11, 1.2, 22),
		"parts": [{"pts": [0, -24, 9, -14, 6, -4, 0, -6], "c": "body"}, {"pts": [20, 14, 8, 15, 2, 6, 7, 3], "c": "body"}, {"pts": [-20, 14, -14, 2, -6, 2, -7, 8], "c": "body"}, {"pts": _ngon(0, 2, 8, 10), "c": "dark"}, {"pts": _ngon(0, 2, 4, 6), "c": "accent"}],
		"engines": [[0, 16]],
		"weapon": _w("spread", 5, 4.0, 700, 4, {"count": 4, "spread": 24, "curve": 1.6}),
		"ult": {"id": "gravity_well", "name": "Gravity Well", "desc": "A well in the enemy half that pulls and grinds."}})
	s.append({"id": "eclipse", "name": "ECLIPSE", "cls": 4, "desc": "A dark crescent. Brings the night to the other screen.",
		"col": {"body": Color("#495057"), "accent": Color("#ffb703"), "dark": Color("#0b0c0e"), "glow": Color("#ffc94d")},
		"stats": _s(95, 345, 2500, 0.45, 100, 10, 11, 1.2, 21),
		"parts": [{"pts": _crescent(22, 17, 9), "c": "body"}, {"pts": _ngon(-8, -2, 4, 8), "c": "accent"}],
		"engines": [[-10, 16], [2, 20]],
		"weapon": _w("double", 5, 7.0, 800, 3.5, {"gap": 14}),
		"ult": {"id": "darkness", "name": "Total Eclipse", "desc": "Blinds the enemy screen and drains their ultimate."}})
	# ---------------- CLASS 6 — EXPERIMENTAL ----------------
	s.append({"id": "helix", "name": "HELIX", "cls": 5, "desc": "Segmented spine of four pods. Fires in spirals.",
		"col": {"body": Color("#06d6a0"), "accent": Color("#e6fff7"), "dark": Color("#00402f"), "glow": Color("#3df5c3")},
		"stats": _s(90, 350, 2600, 0.5, 110, 11, 10, 1.1, 20),
		"parts": [{"pts": _ngon(0, -18, 6, 8), "c": "body"}, {"pts": _ngon(4, -6, 6, 8), "c": "body"}, {"pts": _ngon(-4, 6, 6, 8), "c": "body"}, {"pts": _ngon(0, 17, 6, 8), "c": "body"}, {"pts": [-16, -2, -8, -6, -8, 2], "c": "dark"}, {"pts": [16, 2, 8, -2, 8, 6], "c": "dark"}, {"pts": _ngon(0, -18, 2.5, 6), "c": "accent"}],
		"engines": [[0, 24]],
		"weapon": _w("double", 5, 6.5, 720, 4, {"gap": 10, "sine": 1.0}),
		"ult": {"id": "helix_stream", "name": "Double Helix", "desc": "Two intertwining streams of shots for three seconds."}})
	s.append({"id": "prism", "name": "PRISM", "cls": 5, "desc": "Tall glass prism. Light splits and ricochets.",
		"col": {"body": Color("#e0fbfc"), "accent": Color("#ff6b6b"), "dark": Color("#3d5a80"), "glow": Color("#98c1d9")},
		"stats": _s(92, 335, 2400, 0.42, 110, 11, 10, 1.1, 21),
		"parts": [{"pts": [0, -28, 16, 18, -16, 18], "c": "body"}, {"pts": [0, -28, 4, 18, -4, 18], "c": "dark"}, {"pts": [-10, 8, 10, 8, 12, 12, -12, 12], "c": "accent"}],
		"engines": [[-9, 18], [9, 18]],
		"weapon": _w("single", 7, 5.5, 760, 4, {"bounce": 1}),
		"ult": {"id": "prism_burst", "name": "Refraction", "desc": "Seven lasers in a fan that bounce off the walls."}})
	s.append({"id": "nebula", "name": "NEBULA", "cls": 5, "desc": "A drifting cloud of plasma. Slows everything around it.",
		"col": {"body": Color("#ff70a6"), "accent": Color("#ffe0ee"), "dark": Color("#5a1235"), "glow": Color("#ff9ac4")},
		"stats": _s(105, 310, 2100, 0.45, 120, 11, 10, 1.1, 23),
		"parts": [{"pts": [0, -22, 9, -18, 18, -8, 20, 4, 14, 16, 2, 20, -10, 17, -19, 8, -20, -6, -12, -18], "c": "body"}, {"pts": _ngon(-6, -4, 5, 8), "c": "accent"}, {"pts": _ngon(6, 6, 4, 8), "c": "dark"}, {"pts": _ngon(4, -9, 2.5, 6), "c": "accent"}],
		"engines": [[-6, 19], [7, 19]],
		"weapon": _w("orb", 6, 6.0, 560, 7, {"slow": 0.2}),
		"ult": {"id": "nebula_cloud", "name": "Nebula Cloud", "desc": "A cloud in the enemy half that slows ship and shots."}})
	s.append({"id": "singularity", "name": "SINGULARITY", "cls": 5, "desc": "Eight shards around a black core. Reverses fate.",
		"col": {"body": Color("#ffffff"), "accent": Color("#7b2cbf"), "dark": Color("#05000a"), "glow": Color("#c77dff")},
		"stats": _s(100, 325, 2300, 0.45, 130, 10, 13, 1.4, 23),
		"parts": _singularity_parts(),
		"engines": [[-8, 20], [8, 20]],
		"weapon": _w("single", 9, 5.0, 700, 4.5, {"homing": 0.8}),
		"ult": {"id": "black_hole", "name": "Event Horizon", "desc": "A black hole that reflects every enemy shot."}})
	ShipDB2.extend(s)     # ships 25–50
	ShipDB3.extend(s)     # ships 51–151
	ShipDB3.finish(s)     # traits + ultimate texts for everyone
	return s

static func _singularity_parts() -> Array:
	var parts: Array = [{"ring": [0, 0, 11, 2.5], "c": "accent"}, {"pts": _ngon(0, 0, 9, 16), "c": "dark"}]
	for k in 8:
		var a := TAU * k / 8 - PI / 2
		var c := Vector2(cos(a), sin(a))
		var t := Vector2(-c.y, c.x)
		var p1 := c * 24
		var p2 := c * 14 + t * 4
		var p3 := c * 14 - t * 4
		parts.append({"pts": [p1.x, p1.y, p2.x, p2.y, p3.x, p3.y], "c": "body"})
	return parts

## Drones for SURVIVAL / CO-OP: smaller, simpler AI craft
static var _DRONES: Array = []
static func drone(kind: int) -> Dictionary:
	if _DRONES.is_empty(): _DRONES = _drones()
	return _DRONES[posmod(kind, _DRONES.size())]

static func _drones() -> Array:
	var kinds := [
		{"id": "drone_dart", "name": "Dart", "col": {"body": Color("#ff5d5d"), "accent": Color("#ffd0d0"), "dark": Color("#400"), "glow": Color("#ff6d6d")}, "stats": _s(18, 200, 1500, 0.3, 0, 0, 0, 1, 13), "parts": [{"pts": [0, -14, 10, 10, 0, 5, -10, 10], "c": "body"}], "engines": [[0, 8]], "weapon": _w("single", 5, 1.2, 420, 4)},
		{"id": "drone_orb", "name": "Orb", "col": {"body": Color("#ff9f43"), "accent": Color("#fff"), "dark": Color("#430"), "glow": Color("#ffb066")}, "stats": _s(30, 140, 1000, 0.3, 0, 0, 0, 1, 15), "parts": [{"pts": _ngon(0, 0, 13, 10), "c": "body"}, {"pts": _ngon(0, 0, 5, 6), "c": "dark"}], "engines": [[0, 12]], "weapon": _w("spread", 4, 0.8, 360, 4, {"count": 3, "spread": 30})},
		{"id": "drone_brute", "name": "Brute", "col": {"body": Color("#c0392b"), "accent": Color("#f5b7b1"), "dark": Color("#300"), "glow": Color("#e74c3c")}, "stats": _s(70, 100, 700, 0.2, 0, 0, 0, 1, 20), "parts": [{"pts": _ngon(0, 0, 18, 6), "c": "body"}, {"pts": _ngon(0, 0, 8, 6, PI / 6), "c": "accent"}], "engines": [[-8, 16], [8, 16]], "weapon": _w("heavy", 10, 0.6, 320, 7)},
	]
	return kinds
