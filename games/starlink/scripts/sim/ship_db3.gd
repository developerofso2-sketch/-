class_name ShipDB3
## Ships 51–151 of the STARLINK fleet, and the finishing pass over the whole fleet (passive traits for the
## original 50, ultimate names/descriptions from ShipText).
##
## Every new ship is one line of design data: name, class, ultimate, weapon pattern, passive trait, one line of
## flavour. Its hull is built by _hull() from a seed made of its name: one of 12 hull archetypes, with its own
## proportions, wings, cockpit, fins, engines and colours. No two ships share the same (ultimate, weapon, trait)
## combination; tests check that and that every silhouette is different.

# name, class, ultimate, weapon, trait, flavour
const NEW := [
	# ---- BALANCED
	["REFLECTOR", 0, "reflect", "double", "none", "Takes the hit, keeps the receipt, pays it back with interest."],
	["AEGIS", 0, "mirror", "single", "ricochet", "A polished hull that sends trouble back where it came from."],
	["PALADIN", 0, "bulwark", "twin_alt", "kinetic", "Raises crystal walls and fights from behind them."],
	["MERIDIAN", 0, "portal", "double", "seeker", "Opens a door right next to the enemy."],
	["SEXTANT", 0, "echo", "single", "focus", "Reads your course before you choose it."],
	["CORONA", 0, "nova_burst", "orb", "burn", "A crown of fire that rings in every direction."],
	["TRIDENT", 0, "splinter", "spread", "ricochet", "Three prongs and endless ricochets."],
	["HERALD", 0, "hijack", "double", "shred", "Takes your shots and returns them signed."],
	["VANGUARD", 0, "hook", "single", "kinetic", "First into the fight, dragging enemies with it."],
	["SENTINEL", 0, "rod", "burst", "frost", "Plants a storm rod and holds the line."],
	["MARSHAL", 0, "orbital", "single", "pierce", "Calls the strike, then waits for you to flinch."],
	["COMPASS", 0, "tether", "twin_alt", "seeker", "Never loses its bearing, or its target."],
	["ZENITH", 0, "stasis", "orb", "split", "Freezes the moment at the top of the sky."],
	["LODESTAR", 0, "pursuer", "double", "leech", "Sends a hunter that never stops following."],
	["EQUINOX", 0, "reverse", "spread", "wobble", "Balance restored: every shot goes back."],
	["PIONEER", 0, "snare", "scatter", "frost", "Lays nets in unknown space."],
	["VALIANT", 0, "lance", "heavy", "focus", "One clean beam, straight through."],
	# ---- SPEED
	["SPARROW", 1, "hook", "needle", "split", "Small, quick, and carrying a grappling hook."],
	["SWALLOW", 1, "splinter", "burst", "ricochet", "Its shots dance off every wall."],
	["WASP", 1, "sticky", "needle", "burn", "Stings, sticks, and leaves."],
	["VIPER", 1, "jammer", "needle", "frost", "One bite and your guns go quiet."],
	["MANTA", 1, "snare", "wave", "wobble", "Glides low and casts a wide net."],
	["GLIDER", 1, "portal", "single", "seeker", "Takes the shortcut through folded space."],
	["FLICKER", 1, "hijack", "burst", "shred", "Gone, then back, with your bullets."],
	["SKIMMER", 1, "bouncer", "twin_alt", "ricochet", "Skips a heavy orb across the enemy half."],
	["KITE", 1, "tether", "needle", "kinetic", "Ties a string to you and pulls."],
	["JAVELIN", 1, "railgun", "needle", "pierce", "Thrown once, lands hard."],
	["WISP", 1, "invert", "wave", "wobble", "Turns your left into right."],
	["BLINK", 1, "echo", "burst", "split", "Marks where you will be in a blink."],
	["MERCURY", 1, "reverse", "double", "leech", "Quicksilver reflexes, quicksilver payback."],
	["QUILL", 1, "grid", "needle", "focus", "Writes laser lines across your half."],
	["RAPTOR", 1, "swarm", "burst", "seeker", "Releases a flock of hunting darts."],
	["SCOUT", 1, "orbital", "single", "leech", "Spots you first and calls the strike."],
	["COURIER", 1, "pursuer", "needle", "shred", "Delivers a drone right to your door."],
	# ---- HEAVY
	["GOLIATH", 2, "bulwark", "heavy", "kinetic", "Walls on demand, guns behind them."],
	["BEHEMOTH", 2, "black_hole", "heavy", "burn", "So heavy it bends the battle around it."],
	["JUGGERNAUT", 2, "ram", "heavy", "kinetic", "Does not stop. Does not turn. Does not need to."],
	["RAMPART", 2, "mirror", "double", "pierce", "A moving wall with a mirror finish."],
	["IRONCLAD", 2, "siphon", "heavy", "leech", "Drinks the fight to stay in it."],
	["GARRISON", 2, "turrets", "twin_alt", "frost", "Brings its own guard towers."],
	["CARAPACE", 2, "stasis", "orb", "kinetic", "Thick shell, slow time."],
	["MONOLITH", 2, "gravity_well", "heavy", "split", "Stands still. Everything else falls in."],
	["WARHAMMER", 2, "megashell", "heavy", "burn", "One shell, a dozen pieces."],
	["OBELISK", 2, "rod", "orb", "pierce", "Strikes like lightning from a stone."],
	["LEVIATHAN", 2, "vortex", "wave", "kinetic", "Swallows the crossfire whole."],
	["BRUTE", 2, "hook", "scatter", "kinetic", "Hooks you in, close enough to hurt."],
	["TERRAPIN", 2, "sticky", "orb", "frost", "Slow to move, quick to stick."],
	["DREADNOUGHT", 2, "starfall", "heavy", "ricochet", "Calls the sky down on you."],
	["MASTIFF", 2, "tether", "double", "kinetic", "Bites and does not let go."],
	["BASALT", 2, "shockwave", "scatter", "burn", "Cooled lava, hot temper."],
	["SIEGE", 2, "grid", "heavy", "pierce", "Turns your half into a kill zone."],
	# ---- ENERGY
	["NEUTRINO", 3, "jammer", "wave", "pierce", "Passes through everything and jams the rest."],
	["PHOTON", 3, "prism_burst", "needle", "ricochet", "Pure light, bent on winning."],
	["QUANTUM", 3, "portal", "orb", "split", "Here and there at once."],
	["GAMMA", 3, "emp", "wave", "burn", "A burst that switches you off."],
	["ARC", 3, "chain", "burst", "frost", "Lightning that jumps from you to your friend."],
	["STATIC", 3, "rod", "scatter", "frost", "The air crackles wherever it goes."],
	["FUSION", 3, "nova_burst", "orb", "leech", "Two stars made one."],
	["SPECTRUM", 3, "invert", "wave", "split", "Every colour, every direction, all of them wrong."],
	["MAGNETAR", 3, "vortex", "orb", "seeker", "A magnetic heart that pulls every shot in."],
	["PLASMOID", 3, "bouncer", "orb", "burn", "A ball of plasma with nowhere to stop."],
	["CATHODE", 3, "siphon", "needle", "leech", "Draws the current right out of you."],
	["HARMONIC", 3, "pulse_waves", "wave", "split", "Waves that ring through the whole arena."],
	["NIMBUS", 3, "nebula_cloud", "scatter", "frost", "Brings its own weather."],
	["LUMEN", 3, "twin_beams", "double", "focus", "Two beams sweeping the dark."],
	["EMBER", 3, "splinter", "burst", "burn", "Sparks that bounce and catch."],
	["OHM", 3, "tether", "orb", "leech", "Resistance is pulled toward you."],
	["SURGE", 3, "reverse", "burst", "wobble", "Turns the tide of fire."],
	# ---- SPECIALIZED
	["SABOTEUR", 4, "jammer", "single", "shred", "Shuts down guns before they fire."],
	["ENGINEER", 4, "turrets", "double", "ricochet", "Builds the fight it wants."],
	["WARLOCK", 4, "invert", "orb", "wobble", "Hexes your controls."],
	["ASSASSIN", 4, "hook", "needle", "focus", "Pulls you close for one exact shot."],
	["TRICKSTER", 4, "decoys", "scatter", "split", "Which one is real? Mostly neither."],
	["CIPHER", 4, "hijack", "needle", "seeker", "Rewrites the owner of every shot."],
	["GUNSLINGER", 4, "echo", "twin_alt", "focus", "Fires where you are about to be."],
	["ARCHITECT", 4, "grid", "single", "split", "Draws the arena the way it likes."],
	["HARPOON", 4, "tether", "heavy", "pierce", "A spear on a chain."],
	["ALCHEMIST", 4, "stasis", "scatter", "burn", "Turns time to syrup."],
	["SPOTTER", 4, "orbital", "double", "seeker", "Paints a target from orbit."],
	["MINELAYER", 4, "mines", "scatter", "split", "Leaves surprises in your path."],
	["DUELIST", 4, "mirror", "single", "focus", "Parries, then answers."],
	["SHEPHERD", 4, "pursuer", "orb", "frost", "Herds you with a hunting drone."],
	["JAILER", 4, "snare", "heavy", "frost", "Nets first, questions later."],
	["RICOCHET", 4, "bouncer", "spread", "ricochet", "Every wall is a weapon."],
	["DEMOLISHER", 4, "sticky", "heavy", "kinetic", "Plants a charge and steps back."],
	# ---- EXPERIMENTAL
	["PARADOX", 5, "reverse", "orb", "split", "Your shots arrive before they leave."],
	["TESSERACT", 5, "portal", "spread", "wobble", "A cube folded through four dimensions."],
	["ANOMALY", 5, "vortex", "scatter", "wobble", "Nobody knows what it will do, including it."],
	["CHIMERA", 5, "splinter", "scatter", "seeker", "Three ships stitched into one."],
	["MOBIUS", 5, "echo", "wave", "ricochet", "A loop with one side and one answer."],
	["GLITCH", 5, "invert", "burst", "shred", "A ship the universe did not render right."],
	["HORIZON", 5, "black_hole", "orb", "pierce", "Past this point, no shot returns."],
	["KALEIDO", 5, "prism_burst", "spread", "split", "Shatters light into weapons."],
	["ENTROPY", 5, "jammer", "scatter", "burn", "Everything falls apart near it."],
	["PULSAR", 5, "rod", "wave", "focus", "Ticks like a clock, strikes like one."],
	["NEXUS", 5, "tether", "spread", "shred", "Every line leads here."],
	["ORRERY", 5, "satellites", "orb", "wobble", "A clockwork of orbiting moons."],
	["NULL", 5, "stasis", "needle", "pierce", "Where it goes, time forgets to move."],
	["DRIFT", 5, "bouncer", "scatter", "kinetic", "Never flies straight, never misses the wall."],
	["OUROBOROS", 5, "helix_stream", "double", "wobble", "A stream of fire that eats its own tail."],
	["SIGIL", 5, "grid", "orb", "burn", "Brands a pattern of light into space."],
]

## passive traits of the original 50 ships (by id)
const OLD_TRAITS := {
	"vector": "none", "nova": "burn", "falcon": "seeker", "orbit": "frost", "phantom": "shred", "comet": "kinetic",
	"spectre": "split", "razor": "ricochet", "titan": "pierce", "bastion": "frost", "colossus": "focus", "fortress": "ricochet",
	"pulse": "wobble", "volt": "pierce", "quasar": "split", "ion": "leech", "sniper": "focus", "mirage": "wobble",
	"vortex": "kinetic", "eclipse": "burn", "helix": "seeker", "prism": "ricochet", "nebula": "frost", "singularity": "pierce",
	"astra": "leech", "kestrel": "split", "halo": "kinetic", "warden": "leech", "dart": "ricochet", "swift": "burn",
	"zephyr": "wobble", "hornet": "burn", "streak": "pierce", "anvil": "kinetic", "bulwark": "frost", "mammoth": "split",
	"citadel": "shred", "flux": "frost", "tesla": "shred", "aurora": "focus", "plasma": "burn", "hunter": "seeker",
	"wraith": "wobble", "oracle": "leech", "trapper": "frost", "lancer": "pierce", "cube": "split", "gyro": "shred",
	"fractal": "split", "echo": "wobble",
}

## class stat templates: hp, speed, accel, bank, ult_rate, ult_cd, charge, radius
const CLASS_STATS := [
	[100, 332, 2350, 0.44, 9.6, 9.0, 1.05, 21],
	[73, 455, 3550, 0.57, 10.9, 8.2, 0.92, 18],
	[158, 234, 1430, 0.25, 8.0, 11.0, 1.24, 26],
	[95, 328, 2380, 0.44, 11.6, 10.0, 1.1, 21],
	[93, 335, 2420, 0.45, 9.7, 11.0, 1.2, 20],
	[98, 328, 2330, 0.45, 10.3, 11.5, 1.18, 22],
]

## weapon templates: dmg, rate, speed, size, extras
const WEAPON := {
	"single": [8.0, 6.0, 820.0, 4.5, {}],
	"double": [5.5, 7.5, 780.0, 4.0, {"gap": 12}],
	"twin_alt": [6.5, 8.5, 810.0, 4.0, {"gap": 26}],
	"spread": [5.0, 3.6, 700.0, 4.0, {"count": 3, "spread": 20}],
	"scatter": [4.2, 5.5, 740.0, 3.0, {"count": 4, "spread": 26}],
	"burst": [6.0, 2.6, 860.0, 3.5, {"burst": 3}],
	"orb": [8.0, 4.8, 620.0, 6.0, {}],
	"heavy": [17.0, 2.2, 540.0, 7.0, {}],
	"needle": [5.0, 10.0, 980.0, 3.0, {}],
	"wave": [6.5, 4.0, 620.0, 11.0, {}],
}
const CLASS_DMG := [1.0, 0.86, 1.12, 1.0, 1.0, 1.0]

static func extend(s: Array) -> void:
	for i in NEW.size():
		s.append(make(NEW[i], i))

## deterministic pseudo-random numbers from a ship's name
class Rng:
	var h := 0
	func _init(seed_s: String) -> void:
		h = hash(seed_s) & 0x7fffffff
		if h == 0: h = 1
	func f() -> float:
		h = (h * 1103515245 + 12345) & 0x7fffffff
		return float(h % 100000) / 100000.0
	func r(a: float, b: float) -> float:
		return a + (b - a) * f()
	func i(n: int) -> int:
		return int(f() * n) % n

static func make(row: Array, n: int) -> Dictionary:
	var name: String = row[0]
	var cls: int = row[1]
	var g := Rng.new(name)
	var cs: Array = CLASS_STATS[cls]
	var j := func(v: float, amt: float) -> float: return v * g.r(1.0 - amt, 1.0 + amt)
	# tougher hulls fly slower and the other way round, so no ship is simply better than another
	var u := g.r(-1.0, 1.0)
	var hp: float = roundf(float(cs[0]) * (1.0 + 0.06 * u))
	var stats := ShipDB._s(hp, roundf(float(cs[1]) * (1.0 - 0.05 * u)), roundf(j.call(cs[2], 0.08) / 50.0) * 50.0, snappedf(j.call(cs[3], 0.1), 0.01),
		100, snappedf(j.call(cs[4], 0.05), 0.1), snappedf(j.call(cs[5], 0.06), 0.5), snappedf(j.call(cs[6], 0.06), 0.05), roundf(j.call(cs[7], 0.06)))
	var wt: Array = WEAPON[row[3]]
	var k: float = g.r(0.92, 1.08)             # damage up, rate down by the same factor: same damage per second
	var extra: Dictionary = wt[4].duplicate()
	var weapon := ShipDB._w(row[3], snappedf(wt[0] * k * CLASS_DMG[cls], 0.1), snappedf(wt[1] / k, 0.1), roundf(wt[2] * g.r(0.95, 1.05)), wt[3], extra)
	var hull := _hull(g, n, stats.radius)
	return {"id": name.to_lower().replace(" ", "_"), "name": name, "cls": cls, "desc": row[5], "trait": row[4],
		"col": _colors(g, n), "stats": stats, "parts": hull.parts, "engines": hull.engines, "weapon": weapon,
		"ult": {"id": row[2], "name": "", "desc": ""}}

static func _colors(g: Rng, n: int) -> Dictionary:
	# golden-ratio steps around the colour wheel: neighbours in the list never share a colour
	var h := fposmod(0.13 + n * 0.618034, 1.0)
	var sat := 0.5 + 0.4 * fposmod(n * 0.37, 1.0)
	var body := Color.from_hsv(h, sat, g.r(0.82, 0.98))
	var glow := Color.from_hsv(fposmod(h + g.r(-0.04, 0.04), 1.0), sat * 0.8, 1.0)
	var accent := Color.from_hsv(fposmod(h + 0.5 + g.r(-0.08, 0.08), 1.0), 0.25, 1.0) if n % 3 == 0 else Color.from_hsv(h, 0.1, 1.0)
	var dark := Color.from_hsv(fposmod(h + g.r(-0.06, 0.06), 1.0), minf(1.0, sat + 0.15), 0.28)
	return {"body": body, "accent": accent, "dark": dark, "glow": glow}

## a hull from one of 12 archetypes, its proportions taken from the ship's seed
static func _hull(g: Rng, n: int, radius: float) -> Dictionary:
	var S := ShipDB
	var z: float = 26.0 * minf(radius, 24.0) / 21.0
	var arche := (n * 7 + n / 12) % 12                  # spread the 12 hull types evenly over the list
	var parts: Array = []
	var engines: Array = []
	match arche:
		0:   # arrow
			var w1 := z * g.r(0.25, 0.45); var w2 := z * g.r(0.6, 0.95)
			parts.append({"pts": S._sym([0, -z * 1.1, w1, -z * 0.2, w2, z * g.r(0.4, 0.7), w1 * 0.6, z * 0.5, 0, z * 0.7]), "c": "body"})
			engines = [[-w1 * 0.6, z * 0.55], [w1 * 0.6, z * 0.55]]
		1:   # delta
			var w := z * g.r(0.8, 1.1)
			parts.append({"pts": S._sym([0, -z, w, z * g.r(0.45, 0.65), z * 0.3, z * 0.4, 0, z * 0.55]), "c": "body"})
			engines = [[-z * 0.25, z * 0.45], [z * 0.25, z * 0.45]]
		2:   # ring hull
			var sides := 5 + g.i(4)
			parts.append({"ring": [0, 0, z * 0.78, 3.0 + g.r(0, 3)], "c": "body"})
			parts.append({"pts": S._ngon(0, 0, z * 0.5, sides, g.r(0, 1)), "c": "body"})
			parts.append({"pts": [0, -z * 1.05, z * 0.18, -z * 0.6, -z * 0.18, -z * 0.6], "c": "accent"})
			engines = [[0, z * 0.7]]
		3:   # star
			var points := 3 + g.i(4)
			parts.append({"pts": S._star(0, 0, z * g.r(0.9, 1.05), z * g.r(0.35, 0.5), points), "c": "body"})
			engines = [[0, z * 0.6]]
		4:   # twin hulls
			var dx := z * g.r(0.4, 0.55)
			parts.append({"pts": ShipDB2._e(-dx, 0, z * 0.22, z * g.r(0.8, 1.0), 0.0, 14), "c": "body"})
			parts.append({"pts": ShipDB2._e(dx, 0, z * 0.22, z * g.r(0.8, 1.0), 0.0, 14), "c": "body"})
			parts.append({"pts": ShipDB2._rect(0, z * g.r(-0.1, 0.2), dx * 2.0, z * 0.18), "c": "dark"})
			engines = [[-dx, z * 0.8], [dx, z * 0.8]]
		5:   # crescent
			parts.append({"pts": S._crescent(z * 0.9, z * 0.69, z * 0.37), "c": "body"})
			engines = [[-z * 0.3, z * 0.6], [z * 0.3, z * 0.6]]
		6:   # saucer
			var rx := z * g.r(0.95, 1.1)
			parts.append({"pts": ShipDB2._e(0, 0, rx, z * g.r(0.45, 0.6), 0.0, 20), "c": "body"})
			parts.append({"pts": ShipDB2._tri(-rx * 0.8, z * 0.25, z * 0.25, PI), "c": "dark"})
			parts.append({"pts": ShipDB2._tri(rx * 0.8, z * 0.25, z * 0.25, PI), "c": "dark"})
			engines = [[-z * 0.4, z * 0.45], [0, z * 0.5], [z * 0.4, z * 0.45]]
		7:   # trident
			var sx := z * g.r(0.5, 0.75)
			parts.append({"pts": S._sym([0, -z * 1.15, z * 0.16, -z * 0.2, sx, -z * 0.75, sx + z * 0.12, z * 0.2, z * 0.2, z * 0.45, 0, z * 0.6]), "c": "body"})
			engines = [[0, z * 0.55]]
		8:   # hex block with side pods
			parts.append({"pts": S._ngon(0, 0, z * g.r(0.65, 0.8), 6, PI / 6.0), "c": "body"})
			parts.append({"pts": ShipDB2._rect(-z * 0.85, z * 0.1, z * 0.3, z * g.r(0.7, 1.0)), "c": "dark"})
			parts.append({"pts": ShipDB2._rect(z * 0.85, z * 0.1, z * 0.3, z * g.r(0.7, 1.0)), "c": "dark"})
			engines = [[-z * 0.85, z * 0.6], [z * 0.85, z * 0.6]]
		9:   # diamond cross
			parts.append({"pts": S._ngon(0, 0, z * g.r(0.8, 1.0), 4), "c": "body"})
			parts.append({"pts": ShipDB2._rect(0, z * 0.1, z * g.r(1.5, 1.9), z * 0.16), "c": "dark"})
			engines = [[0, z * 0.85]]
		10:  # x-wing
			for sgn in [-1.0, 1.0]:
				parts.append({"pts": ShipDB2._rect(sgn * z * 0.5, -z * 0.25, z * 0.14, z * g.r(0.8, 1.0), sgn * 0.6), "c": "dark"})
				parts.append({"pts": ShipDB2._rect(sgn * z * 0.5, z * 0.35, z * 0.14, z * g.r(0.6, 0.8), -sgn * 0.6), "c": "dark"})
			parts.append({"pts": S._ngon(0, 0, z * 0.42, 10), "c": "body"})
			engines = [[0, z * 0.5]]
		_:   # manta: wide curved wing
			var pts := [0, -z * 0.85]
			for k in 4:
				var f := float(k + 1) / 4.0
				pts.append(z * (0.3 + 0.8 * f)); pts.append(-z * 0.5 + z * (0.9 * f * f))
			pts.append(z * 0.25); pts.append(z * 0.45)
			pts.append(0); pts.append(z * 0.3)
			parts.append({"pts": S._sym(pts), "c": "body"})
			engines = [[-z * 0.2, z * 0.4], [z * 0.2, z * 0.4]]
	# wing add-on (one of six, or none) layered under the hull: changes the outline a lot
	var wing := (n / 12 + n) % 7
	var wl: Array = []
	match wing:
		1: wl = S._sym([z * 0.3, -z * 0.1, z * g.r(1.0, 1.25), z * g.r(0.2, 0.5), z * 0.35, z * 0.35])          # swept wings
		2: wl = S._sym([z * 0.2, -z * 0.6, z * g.r(0.85, 1.1), -z * g.r(0.8, 1.0), z * 0.35, -z * 0.1])        # forward prongs
		3: wl = S._sym([z * 0.25, z * 0.3, z * g.r(0.7, 0.9), z * g.r(0.95, 1.15), z * 0.1, z * 0.6])          # rear fork
		4: wl = S._sym([z * 0.4, -z * 0.2, z * g.r(1.05, 1.2), -z * 0.05, z * g.r(1.05, 1.2), z * 0.15, z * 0.4, z * 0.2])   # straight bars
		5: wl = S._sym([z * 0.3, -z * 0.35, z * g.r(0.9, 1.1), z * 0.0, z * 0.3, z * 0.25])                      # diamond wings
		6: wl = S._sym([z * 0.2, z * 0.0, z * g.r(0.6, 0.8), -z * g.r(0.4, 0.6), z * g.r(0.9, 1.05), z * 0.3, z * 0.25, z * 0.35])  # bat wings
	if not wl.is_empty():
		parts.push_front({"pts": wl, "c": "dark" if n % 2 == 0 else "accent"})
	# cockpit / core: its shape and place vary by seed
	var ck := 3 + g.i(5)
	parts.append({"pts": S._ngon(0, z * g.r(-0.4, 0.05), z * g.r(0.16, 0.26), ck, g.r(0, 1)), "c": "accent"})
	# optional fins and stripes
	if g.f() < 0.55:
		var fy := z * g.r(0.1, 0.5)
		var fx := z * g.r(0.35, 0.7)
		parts.append({"pts": ShipDB2._tri(-fx, fy, z * 0.16, PI), "c": "accent"})
		parts.append({"pts": ShipDB2._tri(fx, fy, z * 0.16, PI), "c": "accent"})
	if g.f() < 0.5:
		parts.append({"pts": ShipDB2._rect(0, z * g.r(0.0, 0.35), z * 0.08, z * g.r(0.3, 0.6)), "c": "dark"})
	if g.f() < 0.3:
		parts.append({"ring": [0, 0, z * g.r(0.3, 0.45), 1.5], "c": "accent"})
	return {"parts": parts, "engines": engines}

## final pass over all ships: traits for the original fleet, ultimate texts from ShipText
static func finish(s: Array) -> void:
	for d in s:
		if not d.has("trait"):
			d["trait"] = OLD_TRAITS.get(d.id, "none")
		var t: Array = ShipText.ULTS.get(d.ult.id, ["", ""])
		d.ult.name = t[0]
		d.ult.desc = t[1]
