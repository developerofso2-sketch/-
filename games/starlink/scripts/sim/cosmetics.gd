class_name Cosmetics
## Purely visual customisation. Nothing here touches stats, hitboxes or damage: the Sim never reads it.
## A player's choice travels to the other phones with the hello / match config, so everyone sees it.

const CATALOG := {
	"engine": ["ship", "cyan", "pink", "gold", "lime", "white", "violet", "crimson"],
	"trail": ["none", "line", "dots", "sparks", "ribbon"],
	"hit": ["sparks", "rings", "stars", "pixels"],
	"spawn": ["warp", "ring", "flash"],
	"death": ["classic", "shatter", "supernova"],
	"decal": ["none", "stripes", "stars", "chevron", "dots"],
	"victory": ["fireworks", "confetti", "halo"],
}
const ORDER := ["engine", "trail", "hit", "spawn", "death", "decal", "victory"]
const TITLES := {"engine": "ENGINE COLOUR", "trail": "TRAIL", "hit": "HIT EFFECT", "spawn": "SPAWN EFFECT", "death": "DESTRUCTION",
	"decal": "HULL DECAL", "victory": "VICTORY ANIMATION"}
const ENGINE_COLORS := {"cyan": Color("#3ee6ff"), "pink": Color("#ff2d78"), "gold": Color("#ffd23f"), "lime": Color("#8dff4d"),
	"white": Color("#ffffff"), "violet": Color("#9b5cff"), "crimson": Color("#ff3b3b")}

static func defaults() -> Dictionary:
	return {"engine": "ship", "trail": "line", "hit": "sparks", "spawn": "warp", "death": "classic", "decal": "none", "victory": "fireworks"}

## keep only known keys and values (data from the network is never trusted)
static func sanitize(d) -> Dictionary:
	var out := defaults()
	if typeof(d) != TYPE_DICTIONARY: return out
	for k in CATALOG:
		if d.has(k) and str(d[k]) in CATALOG[k]: out[k] = str(d[k])
	return out

static func mine() -> Dictionary:
	return sanitize(Game.settings.get("cosmetics", {}))

static func engine_color(cos: Dictionary, fallback: Color) -> Color:
	return ENGINE_COLORS.get(str(cos.get("engine", "ship")), fallback)
