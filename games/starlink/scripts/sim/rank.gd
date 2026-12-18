class_name Rank
## STARLINK ranked ladder: 14 ranks × 3 divisions, rating points stored locally on each phone.
## A result is applied at most once per match id (protects against duplicate network packets).
## Rule set is kept in one place so a richer system (Elo, streak bonus) can replace delta() later.

const START := 100
const WIN := 25
const LOSS := -15
const DRAW := 0
const MAX_HISTORY := 60
const MAX_IDS := 200

## 14 ranks × 3 divisions (I, II, III) = 42 steps. Every division is DIV_STEP rating points wide: with +25 per
## win that is 3 wins (3–4 games with a loss in between) to reach the next division. New players (100) start
## at Iron I. [display name, minimum rating, family, division 1..3]
const FAMILIES := ["iron", "bronze", "silver", "gold", "platinum", "diamond", "ascendant", "immortal",
	"radiant", "legend", "champion", "master", "grandmaster", "supreme"]
const FAMILY_NAMES := ["Iron", "Bronze", "Silver", "Gold", "Platinum", "Diamond", "Ascendant", "Immortal",
	"Radiant", "Legend", "Champion", "Master", "Grandmaster", "Supreme"]
const FAMILY_COLORS := ["#c9ced8", "#e09a5a", "#d5dbe8", "#ffcf4a", "#5fe0f0", "#8f8cff", "#4be39a", "#ff4d6d",
	"#ffe27a", "#ffc94d", "#b77cff", "#a970ff", "#ff4f7a", "#ffd23f"]
const DIV_STEP := 75
const ROMAN := ["I", "II", "III"]
static var TIERS: Array = _make_tiers()

static func _make_tiers() -> Array:
	var out := []
	for f in FAMILIES.size():
		for d in 3:
			var k := f * 3 + d
			out.append([FAMILY_NAMES[f] + " " + ROMAN[d], 0 if k == 0 else START + DIV_STEP * k, FAMILIES[f], d + 1])
	return out

static func index_for(rating: int) -> int:
	var idx := 0
	for i in TIERS.size():
		if rating >= int(TIERS[i][1]): idx = i
	return idx

## English name, e.g. "Gold II" (the UI shows Loc.rank_name(i), translated)
static func name_of(i: int) -> String:
	return TIERS[clampi(i, 0, TIERS.size() - 1)][0]

static func family(i: int) -> String:
	return TIERS[clampi(i, 0, TIERS.size() - 1)][2]

static func color(i: int) -> Color:
	return Color(FAMILY_COLORS[FAMILIES.find(family(i))])

## division 1..3 (I, II, III)
static func sublevel(i: int) -> int:
	return int(TIERS[clampi(i, 0, TIERS.size() - 1)][3])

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
