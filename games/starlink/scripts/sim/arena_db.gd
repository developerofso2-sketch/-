class_name ArenaDB
## Six arenas. Gameplay modifiers are deliberately small so projectiles stay readable.

const ARENAS := [
	{"id": "deep", "name": "DEEP SPACE", "desc": "Open space. Nothing between you and them.", "bg": Color("#05070f"), "a": Color("#1b2a4a"), "b": Color("#3a6ea5"), "mod": ""},
	{"id": "nebula", "name": "NEBULA", "desc": "Drifting pink gas clouds. Pretty, and distracting.", "bg": Color("#0d0614"), "a": Color("#5a1a5c"), "b": Color("#ff5ca8"), "mod": ""},
	{"id": "asteroids", "name": "ASTEROID FIELD", "desc": "Four rocks block shots. Use them as cover.", "bg": Color("#080806"), "a": Color("#3b3326"), "b": Color("#c9a66b"), "mod": "cover"},
	{"id": "orbit", "name": "PLANETARY ORBIT", "desc": "A planet below the battle bends every shot toward the centre.", "bg": Color("#03080d"), "a": Color("#0f3d4c"), "b": Color("#38b6d8"), "mod": "gravity"},
	{"id": "station", "name": "SPACE STATION", "desc": "Hull panels shield part of each half.", "bg": Color("#07090b"), "a": Color("#2b3640"), "b": Color("#f0a202"), "mod": "walls"},
	{"id": "void", "name": "VOID", "desc": "Almost no light. Read the glow of the shots.", "bg": Color("#000000"), "a": Color("#111111"), "b": Color("#7d5fff"), "mod": "dark"},
]

static func count() -> int:
	return ARENAS.size()

static func get_arena(i: int) -> Dictionary:
	return ARENAS[clampi(i, 0, ARENAS.size() - 1)]

static func obstacles(i: int, w: float, hh: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match i:
		2:
			for p in [[0.22, 0.55, 30.0], [0.74, 0.72, 24.0]]:
				out.append({"x": w * p[0], "y": hh * p[1], "r": p[2]})
				out.append({"x": w * (1.0 - p[0]), "y": hh * (2.0 - p[1]), "r": p[2]})
		4:
			out.append({"x": w * 0.10, "y": hh * 0.62, "w": 130.0, "h": 12.0, "wall": true})
			out.append({"x": w * 0.90 - 130.0, "y": hh * 1.38 - 12.0, "w": 130.0, "h": 12.0, "wall": true})
			out.append({"x": w * 0.62, "y": hh * 0.40, "w": 110.0, "h": 12.0, "wall": true})
			out.append({"x": w * 0.38 - 110.0, "y": hh * 1.60 - 12.0, "w": 110.0, "h": 12.0, "wall": true})
	return out
