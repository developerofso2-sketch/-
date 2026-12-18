class_name Rank
## STARLINK ranked ladder: 18 ranks, rating points stored locally on each phone.
## A result is applied at most once per match id (protects against duplicate network packets).
## Rule set is kept in one place so a richer system (Elo, streak bonus) can replace delta() later.

const START := 100
const WIN := 25
const LOSS := -15
const DRAW := 0
const MAX_HISTORY := 60
const MAX_IDS := 200

## [name, minimum rating, family]  family: bronze, silver, gold, phoenix, ranger, champion, master, elite, legend
const TIERS := [
	["Bronze I", 0, "bronze"], ["Bronze II", 285, "bronze"], ["Bronze III", 395, "bronze"], ["Bronze IV", 495, "bronze"],
	["Silver I", 590, "silver"], ["Silver II", 710, "silver"], ["Silver III", 825, "silver"], ["Silver IV", 940, "silver"],
	["Gold I", 1050, "gold"], ["Gold II", 1155, "gold"], ["Gold III", 1250, "gold"], ["Gold IV", 1350, "gold"],
	["Phoenix", 1440, "phoenix"], ["Ranger", 1525, "ranger"], ["Champion", 1600, "champion"], ["Master", 1675, "master"],
	["Elite", 1795, "elite"], ["The Legend", 2150, "legend"],
]

static func index_for(rating: int) -> int:
	var idx := 0
	for i in TIERS.size():
		if rating >= int(TIERS[i][1]): idx = i
	return idx

static func name_of(i: int) -> String:
	return TIERS[clampi(i, 0, TIERS.size() - 1)][0]

static func family(i: int) -> String:
	return TIERS[clampi(i, 0, TIERS.size() - 1)][2]

## sub-level 1..4 for Bronze/Silver/Gold, 0 otherwise
static func sublevel(i: int) -> int:
	return (i % 4) + 1 if i < 12 else 0

## [current tier min, next tier min (-1 at the top), 0..1 progress]
static func progress(rating: int) -> Array:
	var i := index_for(rating)
	var lo: int = TIERS[i][1]
	if i >= TIERS.size() - 1: return [lo, -1, 1.0]
	var hi: int = TIERS[i + 1][1]
	return [lo, hi, clampf(float(rating - lo) / float(hi - lo), 0.0, 1.0)]

static func delta(result: String) -> int:
	match result:
		"win": return WIN
		"loss": return LOSS
	return DRAW

static func rating(settings: Dictionary) -> int:
	return int(settings.get("rating", START))

## Applies one match result to `settings` (in place). Returns {} if this match id was already applied.
static func apply(settings: Dictionary, match_id: String, result: String, opponent := "", ship := 0, opp_ship := 0) -> Dictionary:
	if match_id == "" or not result in ["win", "loss", "draw"]: return {}
	var ids: Array = settings.get("match_ids", [])
	if match_id in ids: return {}
	var before := rating(settings)
	var after := maxi(0, before + delta(result))          # never negative
	settings.rating = after
	ids.append(match_id)
	if ids.size() > MAX_IDS: ids = ids.slice(ids.size() - MAX_IDS)
	settings.match_ids = ids
	var hist: Array = settings.get("rank_history", [])
	var entry := {"id": match_id, "t": int(Time.get_unix_time_from_system()), "result": result, "delta": after - before,
		"after": after, "opp": opponent.substr(0, 16), "ship": ship, "opp_ship": opp_ship}
	hist.append(entry)
	if hist.size() > MAX_HISTORY: hist = hist.slice(hist.size() - MAX_HISTORY)
	settings.rank_history = hist
	return {"before": before, "after": after, "delta": after - before, "rank_before": index_for(before), "rank_after": index_for(after), "result": result}

static func new_match_id() -> String:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	return "%x-%08x%08x" % [int(Time.get_unix_time_from_system()), rng.randi(), rng.randi()]
