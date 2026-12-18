class_name ShipDB2
## Ships 25–50 of the STARLINK fleet. Same format as ShipDB (see its header). Each one is built from a
## different combination of geometric primitives so no two silhouettes match.
## New ultimates introduced here: overdrive, repair, mines, starfall, shockwave, swarm.

static func _e(cx: float, cy: float, rx: float, ry: float, rot := 0.0, n := 18) -> Array:
	var out := []
	for k in n:
		var a := TAU * k / n
		var p := Vector2(cos(a) * rx, sin(a) * ry).rotated(rot)
		out.append(cx + p.x); out.append(cy + p.y)
	return out

static func _rect(cx: float, cy: float, w: float, h: float, rot := 0.0) -> Array:
	var out := []
	for c in [Vector2(-w, -h), Vector2(w, -h), Vector2(w, h), Vector2(-w, h)]:
		var p: Vector2 = (c / 2.0).rotated(rot)
		out.append(cx + p.x); out.append(cy + p.y)
	return out

static func _tri(cx: float, cy: float, r: float, rot := 0.0) -> Array:
	return ShipDB._ngon(cx, cy, r, 3, rot)

static func _c(body: String, accent: String, dark: String, glow: String) -> Dictionary:
	return {"body": Color(body), "accent": Color(accent), "dark": Color(dark), "glow": Color(glow)}

static func extend(s: Array) -> void:
	var S := ShipDB
	# ---------------- BALANCED ----------------
	s.append({"id": "astra", "name": "ASTRA", "cls": 0, "desc": "Four-pointed compass star. Always knows where the enemy is.",
		"col": _c("#ffb4e6", "#ffffff", "#5a1648", "#ff8ad8"), "stats": S._s(100, 335, 2300, 0.45, 100, 10, 9, 1.0, 21),
		"parts": [{"pts": S._star(0, 0, 25, 8, 4), "c": "body"}, {"pts": S._ngon(0, 0, 7, 12), "c": "accent"}, {"pts": S._ngon(0, 0, 3, 8), "c": "dark"}],
		"engines": [[-5, 12], [5, 12]], "weapon": S._w("double", 6, 7.0, 760, 4, {"gap": 12}),
		"ult": {"id": "swarm", "name": "Starling Swarm", "desc": "Ten small homing darts that flock to the enemy."}})
	s.append({"id": "kestrel", "name": "KESTREL", "cls": 0, "desc": "Delta wing around a square cockpit. Steady and precise.",
		"col": _c("#4cc9a0", "#e8fff7", "#0d4032", "#5cf0bf"), "stats": S._s(105, 325, 2200, 0.4, 100, 9, 9, 1.0, 22),
		"parts": [{"pts": S._sym([0, -25, 23, 13, 9, 8, 0, 14]), "c": "body"}, {"pts": S._ngon(0, -1, 7, 4, PI / 4), "c": "accent"}, {"pts": _tri(-15, 9, 5, PI), "c": "dark"}, {"pts": _tri(15, 9, 5, PI), "c": "dark"}],
		"engines": [[-6, 13], [6, 13]], "weapon": S._w("twin_alt", 6, 8.0, 820, 4, {"gap": 26}),
		"ult": {"id": "missiles", "name": "Kestrel Volley", "desc": "Six homing missiles from the wingtips."}})
	s.append({"id": "halo", "name": "HALO", "cls": 0, "desc": "A triangle inside a bright ring. Pushes everything away.",
		"col": _c("#ffe066", "#fffbe6", "#5c4500", "#ffd23f"), "stats": S._s(100, 330, 2400, 0.45, 100, 10, 10, 1.1, 21),
		"parts": [{"ring": [0, 0, 20, 5], "c": "body"}, {"pts": _tri(0, 1, 13), "c": "accent"}, {"pts": S._ngon(0, 2, 4, 6), "c": "dark"}],
		"engines": [[0, 16]], "weapon": S._w("orb", 9, 4.6, 620, 6),
		"ult": {"id": "shockwave", "name": "Halo Pulse", "desc": "A shockwave that damages and throws enemies back."}})
	s.append({"id": "warden", "name": "WARDEN", "cls": 0, "desc": "Pentagon shield with a cross. Drains the enemy to stay alive.",
		"col": _c("#7aa7ff", "#eef4ff", "#16264d", "#8fb8ff"), "stats": S._s(110, 315, 2100, 0.4, 100, 9, 11, 1.1, 22),
		"parts": [{"pts": S._ngon(0, 0, 22, 5), "c": "body"}, {"pts": _rect(0, 0, 18, 5), "c": "accent"}, {"pts": _rect(0, 0, 5, 18), "c": "accent"}, {"pts": S._ngon(0, 0, 4, 4, PI / 4), "c": "dark"}],
		"engines": [[-9, 16], [9, 16]], "weapon": S._w("single", 11, 4.8, 800, 4.5),
		"ult": {"id": "siphon", "name": "Field Repair", "desc": "Restores a third of the hull and keeps regenerating."}})
	# ---------------- SPEED ----------------
	s.append({"id": "dart", "name": "DART", "cls": 1, "desc": "A thin arrow with long tail fins. Its shots never stop bouncing.",
		"col": _c("#ff6b35", "#fff1e8", "#4d1400", "#ff8c5a"), "stats": S._s(72, 465, 3600, 0.6, 100, 11, 8, 0.9, 17),
		"parts": [{"pts": S._sym([0, -28, 5, -6, 16, 18, 4, 12, 0, 20]), "c": "body"}, {"pts": S._sym([0, -18, 2, -4, 0, 0]), "c": "accent"}, {"pts": S._sym([0, 6, 3, 12, 0, 14]), "c": "dark"}],
		"engines": [[0, 18]], "weapon": S._w("needle", 5, 10.5, 1000, 3),
		"ult": {"id": "splinter", "name": "Afterburn", "desc": "Guns fire nearly three times faster for a few seconds."}})
	s.append({"id": "swift", "name": "SWIFT", "cls": 1, "desc": "Two crescent wings around a diamond. Steals your shots in flight.",
		"col": _c("#b8f2e6", "#ffffff", "#1f4d45", "#7ff5dd"), "stats": S._s(75, 450, 3500, 0.6, 100, 11, 8, 0.9, 18),
		"parts": [{"pts": _e(-11, 2, 6, 17, -0.4, 14), "c": "body"}, {"pts": _e(11, 2, 6, 17, 0.4, 14), "c": "body"}, {"pts": S._ngon(0, -3, 9, 4), "c": "accent"}, {"pts": S._ngon(0, -3, 3.5, 4), "c": "dark"}],
		"engines": [[-11, 16], [11, 16]], "weapon": S._w("burst", 6, 2.6, 900, 3.5, {"burst": 3}),
		"ult": {"id": "hijack", "name": "Slipstream", "desc": "Untouchable and faster for a few seconds."}})
	s.append({"id": "zephyr", "name": "ZEPHYR", "cls": 1, "desc": "Three small triangles flying in a V. Scatters like wind.",
		"col": _c("#a0e7ff", "#f0fbff", "#103b4d", "#6fd8ff"), "stats": S._s(74, 455, 3400, 0.6, 100, 11, 8, 0.9, 19),
		"parts": [{"pts": _tri(0, -10, 11), "c": "body"}, {"pts": _tri(-13, 9, 9), "c": "body"}, {"pts": _tri(13, 9, 9), "c": "body"}, {"pts": _tri(0, -9, 4), "c": "accent"}],
		"engines": [[-13, 15], [13, 15], [0, 0]], "weapon": S._w("scatter", 4, 6.0, 780, 3, {"count": 3, "spread": 14}),
		"ult": {"id": "blades", "name": "Gale Blades", "desc": "Five spinning blades that sweep out and come back."}})
	s.append({"id": "hornet", "name": "HORNET", "cls": 1, "desc": "Small hexagon with uneven stingers. Never alone for long.",
		"col": _c("#f7d02c", "#1a1a1a", "#3d3200", "#ffe14d"), "stats": S._s(78, 440, 3300, 0.55, 100, 11, 8, 0.9, 18),
		"parts": [{"pts": S._ngon(0, 3, 12, 6), "c": "body"}, {"pts": [-7, -5, -4, -26, -2, -5], "c": "body"}, {"pts": [7, -5, 4, -19, 2, -5], "c": "body"}, {"pts": _rect(0, 3, 14, 3), "c": "accent"}, {"pts": _rect(0, 9, 10, 3), "c": "accent"}],
		"engines": [[0, 15]], "weapon": S._w("double", 4.5, 8.5, 880, 3.5, {"gap": 8}),
		"ult": {"id": "swarm", "name": "Hive", "desc": "Ten small homing darts that flock to the enemy."}})
	s.append({"id": "streak", "name": "STREAK", "cls": 1, "desc": "A long rhombus with a side ring. Dashes through you.",
		"col": _c("#ff4fa3", "#ffe6f2", "#4d0026", "#ff7abf"), "stats": S._s(70, 475, 3700, 0.6, 100, 11, 8, 0.85, 17),
		"parts": [{"pts": [0, -28, 9, 0, 0, 22, -9, 0], "c": "body"}, {"ring": [10, 8, 6, 2.5], "c": "accent"}, {"pts": [0, -14, 3, 0, 0, 8, -3, 0], "c": "dark"}],
		"engines": [[0, 20]], "weapon": S._w("needle", 5.5, 9.5, 1020, 3),
		"ult": {"id": "ram", "name": "Streak Dash", "desc": "A burning dash forward that shreds everything in front."}})
	# ---------------- HEAVY ----------------
	s.append({"id": "anvil", "name": "ANVIL", "cls": 2, "desc": "A trapezoid of iron with a stubby cannon. Drops heavy things.",
		"col": _c("#9a8c98", "#f2e9e4", "#22223b", "#c9ada7"), "stats": S._s(150, 245, 1500, 0.25, 110, 8, 11, 1.3, 25),
		"parts": [{"pts": [-24, 14, 24, 14, 14, -10, -14, -10], "c": "body"}, {"pts": _rect(0, -16, 8, 16), "c": "dark"}, {"pts": _rect(0, 4, 30, 5), "c": "accent"}],
		"engines": [[-14, 16], [14, 16]], "weapon": S._w("heavy", 21, 1.9, 520, 7),
		"ult": {"id": "megashell", "name": "Anvil Drop", "desc": "A huge shell that bursts into twelve fragments."}})
	s.append({"id": "bulwark", "name": "BULWARK", "cls": 2, "desc": "Octagonal plate with a cross of steel. Mirrors the whole lane.",
		"col": _c("#6c757d", "#e9ecef", "#212529", "#adb5bd"), "stats": S._s(155, 240, 1500, 0.25, 110, 8, 11, 1.2, 25),
		"parts": [{"pts": S._ngon(0, 0, 24, 8, PI / 8), "c": "body"}, {"pts": _rect(0, 0, 30, 6), "c": "dark"}, {"pts": _rect(0, 0, 6, 30), "c": "dark"}, {"pts": S._ngon(0, 0, 7, 4), "c": "accent"}],
		"engines": [[-10, 20], [10, 20]], "weapon": S._w("spread", 6, 2.6, 640, 5, {"count": 4, "spread": 26}),
		"ult": {"id": "mirror", "name": "Bulwark", "desc": "A wide energy wall in front that eats incoming fire."}})
	s.append({"id": "mammoth", "name": "MAMMOTH", "cls": 2, "desc": "Twin armoured spheres on a spine. Leaves mines behind.",
		"col": _c("#8d6e63", "#efebe9", "#2e1d18", "#bc8f7f"), "stats": S._s(160, 235, 1400, 0.25, 110, 8, 12, 1.3, 26),
		"parts": [{"pts": _rect(0, 2, 26, 8), "c": "dark"}, {"pts": S._ngon(-13, 2, 12, 14), "c": "body"}, {"pts": S._ngon(13, 2, 12, 14), "c": "body"}, {"pts": S._ngon(-13, 2, 5, 8), "c": "accent"}, {"pts": S._ngon(13, 2, 5, 8), "c": "accent"}, {"pts": _tri(0, -12, 7), "c": "accent"}],
		"engines": [[-13, 16], [13, 16]], "weapon": S._w("heavy", 18, 2.2, 540, 7),
		"ult": {"id": "mines", "name": "Minefield", "desc": "Six drifting mines that explode when the enemy comes close."}})
	s.append({"id": "citadel", "name": "CITADEL", "cls": 2, "desc": "A diamond keep with four square towers. Builds a garrison.",
		"col": _c("#bfa2db", "#f9f5ff", "#2d1b4e", "#d6b8ff"), "stats": S._s(150, 245, 1500, 0.3, 110, 8, 12, 1.2, 25),
		"parts": [{"pts": S._ngon(0, 0, 20, 4), "c": "body"}, {"pts": _rect(0, -20, 8, 8), "c": "accent"}, {"pts": _rect(20, 0, 8, 8), "c": "accent"}, {"pts": _rect(-20, 0, 8, 8), "c": "accent"}, {"pts": _rect(0, 20, 8, 8), "c": "accent"}, {"pts": S._ngon(0, 0, 6, 4), "c": "dark"}],
		"engines": [[-8, 22], [8, 22]], "weapon": S._w("scatter", 5, 3.2, 640, 4, {"count": 3, "spread": 18}),
		"ult": {"id": "turrets", "name": "Garrison", "desc": "Drops two auto-turrets that fire for eight seconds."}})
	# ---------------- ENERGY ----------------
	s.append({"id": "flux", "name": "FLUX", "cls": 3, "desc": "Two rings and three spokes. Current jumps from it.",
		"col": _c("#48cae4", "#e0fbff", "#03363d", "#4ff0ff"), "stats": S._s(95, 330, 2400, 0.45, 115, 12, 10, 1.1, 21),
		"parts": [{"ring": [0, 0, 20, 3], "c": "body"}, {"ring": [0, 0, 11, 3], "c": "accent"}, {"pts": _rect(0, -15, 3, 12), "c": "body"}, {"pts": _rect(13, 8, 3, 12, -PI / 3), "c": "body"}, {"pts": _rect(-13, 8, 3, 12, PI / 3), "c": "body"}, {"pts": S._ngon(0, 0, 4, 6), "c": "dark"}],
		"engines": [[0, 18]], "weapon": S._w("wave", 7, 3.6, 600, 14),
		"ult": {"id": "chain", "name": "Flux Arc", "desc": "Lightning jumps to the enemy and everything near it."}})
	s.append({"id": "tesla", "name": "TESLA", "cls": 3, "desc": "A tower of three stacked coils. Discharges in bursts.",
		"col": _c("#c77dff", "#f8edff", "#2a0a45", "#d9a3ff"), "stats": S._s(95, 320, 2300, 0.45, 115, 12, 11, 1.1, 22),
		"parts": [{"pts": _e(0, -12, 9, 5), "c": "body"}, {"pts": _e(0, 0, 14, 6), "c": "body"}, {"pts": _e(0, 13, 19, 7), "c": "body"}, {"pts": _rect(0, 0, 3, 30), "c": "accent"}],
		"engines": [[-10, 20], [10, 20]], "weapon": S._w("burst", 6.5, 2.4, 860, 4, {"burst": 3}),
		"ult": {"id": "emp", "name": "Discharge", "desc": "Drains the enemy's energy and jams their guns."}})
	s.append({"id": "aurora", "name": "AURORA", "cls": 3, "desc": "A wide band of light. Draws curtains across the sky.",
		"col": _c("#7df9c8", "#f2fffb", "#0b3d33", "#64dfdf"), "stats": S._s(98, 325, 2300, 0.45, 115, 12, 11, 1.1, 22),
		"parts": [{"pts": S._sym([0, -8, 26, 4, 22, 12, 0, 4]), "c": "body"}, {"pts": S._sym([0, -16, 8, -4, 0, -2]), "c": "accent"}, {"pts": S._sym([0, 6, 14, 8, 0, 10]), "c": "dark"}],
		"engines": [[-12, 12], [12, 12]], "weapon": S._w("wave", 6.5, 3.8, 580, 16),
		"ult": {"id": "twin_beams", "name": "Aurora Curtain", "desc": "Two beams that sweep across the enemy half."}})
	s.append({"id": "plasma", "name": "PLASMA", "cls": 3, "desc": "A plasma blob with four orbiting droplets. Makes it rain.",
		"col": _c("#ff5e78", "#ffe5ea", "#4d0012", "#ff8095"), "stats": S._s(100, 315, 2200, 0.45, 115, 12, 11, 1.2, 22),
		"parts": [{"pts": [0, -18, 11, -12, 16, 0, 12, 12, 0, 16, -12, 12, -16, 0, -11, -12], "c": "body"}, {"pts": S._ngon(0, -22, 3.5, 8), "c": "accent"}, {"pts": S._ngon(20, 2, 3.5, 8), "c": "accent"}, {"pts": S._ngon(-20, 2, 3.5, 8), "c": "accent"}, {"pts": S._ngon(0, 21, 3.5, 8), "c": "accent"}, {"pts": S._ngon(-3, -3, 5, 8), "c": "dark"}],
		"engines": [[-6, 16], [6, 16]], "weapon": S._w("orb", 8, 4.6, 560, 7, {"slow": 0.15}),
		"ult": {"id": "starfall", "name": "Plasma Rain", "desc": "Burning shots rain down on the enemy half."}})
	# ---------------- SPECIALIZED ----------------
	s.append({"id": "hunter", "name": "HUNTER", "cls": 4, "desc": "Lopsided: one long barrel, one short wing. Marks its prey.",
		"col": _c("#e63946", "#f1faee", "#3d0a0f", "#ff5c69"), "stats": S._s(88, 310, 2000, 0.35, 100, 9, 11, 1.5, 20),
		"parts": [{"pts": [-4, -30, 2, -30, 4, 10, -6, 10], "c": "dark"}, {"pts": [2, -6, 22, 10, 18, 16, 0, 14], "c": "body"}, {"pts": [-4, -2, -14, 12, -10, 16, -4, 14], "c": "body"}, {"pts": S._ngon(0, 6, 5, 6), "c": "accent"}],
		"engines": [[-8, 16], [10, 16]], "weapon": S._w("single", 38, 1.3, 1200, 3.5, {"homing": 0.6}),
		"ult": {"id": "railgun", "name": "Hunter's Mark", "desc": "A hyper-fast piercing slug. Longer charge, harder hit."}})
	s.append({"id": "wraith", "name": "WRAITH", "cls": 4, "desc": "A ghost with a ragged hem. Slips its shots through folded space.",
		"col": _c("#e0e1dd", "#ffffff", "#1b263b", "#c8d0e0"), "stats": S._s(82, 390, 3000, 0.5, 100, 10, 10, 1.0, 19),
		"parts": [{"pts": [0, -22, 12, -16, 16, -2, 16, 16, 10, 10, 5, 18, 0, 11, -5, 18, -10, 10, -16, 16, -16, -2, -12, -16], "c": "body"}, {"pts": S._ngon(-6, -6, 3.5, 8), "c": "dark"}, {"pts": S._ngon(6, -6, 3.5, 8), "c": "dark"}],
		"engines": [[0, 14]], "weapon": S._w("needle", 6.5, 7.5, 960, 3),
		"ult": {"id": "portal", "name": "Wraith Veil", "desc": "Turns nearly invisible on the enemy's screen and fires faster."}})
	s.append({"id": "oracle", "name": "ORACLE", "cls": 4, "desc": "An open eye. Its gaze blinds the other screen.",
		"col": _c("#f4a261", "#fff6ee", "#3d2108", "#ffb983"), "stats": S._s(95, 320, 2200, 0.45, 120, 10, 12, 1.3, 21),
		"parts": [{"pts": [-24, 0, -12, -12, 0, -15, 12, -12, 24, 0, 12, 12, 0, 15, -12, 12], "c": "body"}, {"pts": S._ngon(0, 0, 9, 14), "c": "accent"}, {"pts": S._ngon(0, 0, 4.5, 10), "c": "dark"}],
		"engines": [[-10, 13], [10, 13]], "weapon": S._w("orb", 8, 4.2, 600, 6, {"homing": 0.9}),
		"ult": {"id": "darkness", "name": "Blind Gaze", "desc": "Blinds the enemy screen and drains their ultimate."}})
	s.append({"id": "trapper", "name": "TRAPPER", "cls": 4, "desc": "An empty square frame. Snares whatever wanders in.",
		"col": _c("#90be6d", "#f3fbe9", "#1e3311", "#a7e07c"), "stats": S._s(110, 300, 2000, 0.4, 115, 9, 12, 1.3, 22),
		"parts": [{"pts": _rect(0, -16, 32, 6), "c": "body"}, {"pts": _rect(0, 16, 32, 6), "c": "body"}, {"pts": _rect(-16, 0, 6, 26), "c": "body"}, {"pts": _rect(16, 0, 6, 26), "c": "body"}, {"pts": S._ngon(0, 0, 5, 4, PI / 4), "c": "accent"}],
		"engines": [[-16, 18], [16, 18]], "weapon": S._w("spread", 5.5, 3.0, 660, 4.5, {"count": 3, "spread": 20}),
		"ult": {"id": "gravity_well", "name": "Snare", "desc": "A well in the enemy half that pulls and grinds."}})
	s.append({"id": "lancer", "name": "LANCER", "cls": 4, "desc": "A thin spear with a crossguard. One straight answer.",
		"col": _c("#ffd6a5", "#ffffff", "#4d3010", "#ffc078"), "stats": S._s(92, 340, 2400, 0.45, 100, 10, 10, 1.0, 19),
		"parts": [{"pts": [0, -32, 5, 18, -5, 18], "c": "body"}, {"pts": _rect(0, 4, 30, 5), "c": "accent"}, {"pts": S._ngon(0, 12, 4, 6), "c": "dark"}],
		"engines": [[0, 19]], "weapon": S._w("needle", 7, 6.8, 1100, 3.5),
		"ult": {"id": "lance", "name": "Long Lance", "desc": "A wide piercing beam straight ahead."}})
	# ---------------- EXPERIMENTAL ----------------
	s.append({"id": "cube", "name": "CUBE", "cls": 5, "desc": "A 3×3 grid of tiles that never stops rearranging. Shatters light.",
		"col": _c("#0fd4a8", "#ffd166", "#073b4c", "#3ef0c0"), "stats": S._s(100, 315, 2200, 0.4, 125, 10, 12, 1.2, 22),
		"parts": _cube_parts(), "engines": [[-9, 18], [9, 18]], "weapon": S._w("burst", 6, 2.5, 820, 4, {"burst": 3, "bounce": 1}),
		"ult": {"id": "prism_burst", "name": "Shatter Grid", "desc": "Seven lasers in a fan that bounce off the walls."}})
	s.append({"id": "gyro", "name": "GYRO", "cls": 5, "desc": "Three crossing orbits around a nucleus. Electrons for armour.",
		"col": _c("#4361ee", "#f0f3ff", "#0b1340", "#6d8bff"), "stats": S._s(100, 320, 2300, 0.45, 125, 10, 12, 1.2, 22),
		"parts": [{"pts": _e(0, 0, 22, 8, 0.0), "c": "dark"}, {"pts": _e(0, 0, 22, 8, PI / 3), "c": "body"}, {"pts": _e(0, 0, 22, 8, -PI / 3), "c": "body"}, {"pts": S._ngon(0, 0, 6, 12), "c": "accent"}],
		"engines": [[0, 18]], "weapon": S._w("orb", 7, 5.0, 620, 5.5, {"sine": 1.2}),
		"ult": {"id": "satellites", "name": "Electron Shell", "desc": "Three orbiting satellites block shots and burn enemies."}})
	s.append({"id": "fractal", "name": "FRACTAL", "cls": 5, "desc": "A triangle made of triangles. Blooms outward.",
		"col": _c("#f72585", "#fff0f7", "#3d0021", "#ff5ca8"), "stats": S._s(98, 325, 2300, 0.45, 125, 10, 12, 1.2, 22),
		"parts": [{"pts": [0, -24, 11, -5, -11, -5], "c": "body"}, {"pts": [-11, -3, 0, 16, -22, 16], "c": "body"}, {"pts": [11, -3, 22, 16, 0, 16], "c": "body"}, {"pts": [0, 14, -5, 5, 5, 5], "c": "accent"}],
		"engines": [[-11, 17], [11, 17]], "weapon": S._w("spread", 5, 3.4, 700, 4, {"count": 3, "spread": 16}),
		"ult": {"id": "nova_burst", "name": "Fractal Bloom", "desc": "An expanding ring of energy in every direction."}})
	s.append({"id": "echo", "name": "ECHO", "cls": 5, "desc": "Two overlapping circles, one real. Leaves echoes behind.",
		"col": _c("#b5e48c", "#f7ffee", "#1e3b12", "#c8f59f"), "stats": S._s(96, 345, 2500, 0.5, 125, 10, 12, 1.1, 21),
		"parts": [{"pts": S._ngon(-6, 0, 15, 16), "c": "dark"}, {"pts": S._ngon(6, -2, 15, 16), "c": "body"}, {"pts": _tri(6, -4, 7), "c": "accent"}],
		"engines": [[-6, 15], [6, 13]], "weapon": S._w("twin_alt", 6.2, 7.6, 800, 4, {"gap": 18}),
		"ult": {"id": "decoys", "name": "Echo Chamber", "desc": "Two decoys copy your moves and soak hits."}})

static func _cube_parts() -> Array:
	var parts := []
	for gy in 3:
		for gx in 3:
			var c := "body" if (gx + gy) % 2 == 0 else "accent"
			parts.append({"pts": _rect((gx - 1) * 12.0, (gy - 1) * 12.0 + 1.0, 10.5, 10.5), "c": c})
	return parts
