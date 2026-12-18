class_name Loc
## UI language. English strings are the keys; translations live in data/i18n/<lang>.json (ru, kk, zh).
## Language: settings.lang = "en" / "ru" / "kk" / "zh" / "" (auto from the phone's locale). Unknown keys fall back
## to English (and are recorded in `misses` when tests switch tracking on).


const LANGS := ["en", "ru", "kk", "zh"]
static var _tables := {}
static var misses := {}          # text shown untranslated (tests read this)
static var track_misses := false

static func lang() -> String:
	var l: String = Game.settings.get("lang", "")
	if not l in LANGS:
		match OS.get_locale_language():
			"ru", "uk", "be": l = "ru"
			"kk": l = "kk"
			"zh": l = "zh"
			_: l = "en"
	return l

static func table(l: String) -> Dictionary:
	if not _tables.has(l):
		var d := {}
		var path := "res://data/i18n/%s.json" % l
		if FileAccess.file_exists(path):
			var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
			if parsed is Dictionary: d = parsed
		_tables[l] = d
	return _tables[l]

## keys that are not plain English text
const EN := {"SELECT SHIP_BIG": "SELECT SHIP", "LANGUAGE_AUTO": "AUTO"}

static func t(s: String) -> String:
	if s == "": return s
	var l := lang()
	if l == "en": return EN.get(s, s)
	var tr = table(l).get(s)
	if tr == null:
		if track_misses: misses[s] = l
		return EN.get(s, s)
	return tr

## translated rank name, e.g. "Золото II"
static func rank_name(i: int) -> String:
	var tier: Array = Rank.TIERS[clampi(i, 0, Rank.TIERS.size() - 1)]
	return t(Rank.FAMILY_NAMES[Rank.FAMILIES.find(tier[2])]) + " " + Rank.ROMAN[int(tier[3]) - 1]

# ---- ship texts (the English text is the key in every language table)
static func ship_name(d: Dictionary) -> String:
	return t(str(d.name))

static func ship_desc(d: Dictionary) -> String:
	return t(str(d.desc))

static func ult_name(id: String) -> String:
	return t(str(ShipText.ULTS.get(id, ["", ""])[0]))

static func ult_desc(id: String) -> String:
	return t(str(ShipText.ULTS.get(id, ["", ""])[1]))

static func trait_name(id: String) -> String:
	return t(str(ShipText.TRAITS.get(id, ["", ""])[0]))

static func trait_desc(id: String) -> String:
	return t(str(ShipText.TRAITS.get(id, ["", ""])[1]))

static func weapon_name(kind: String) -> String:
	return t(str(ShipText.WEAPONS.get(kind, kind)))
