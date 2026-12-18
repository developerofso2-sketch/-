class_name Balance
## All global balance numbers in one place. Both phones run the same code, and only the host's simulation
## deals damage (the client renders snapshots), so these rules are applied identically to both players.
## Tuned with tools/measure_balance.gd so a duel between active players lasts ~30–60 s.

static var WEAPON_DMG := 1.7        # multiplier on every ship's normal-weapon damage (ShipDB values)
static var ULT_DMG := 1.2           # multiplier on damage dealt by ultimates (projectiles and zones)
const HP := 1.0                 # multiplier on every ship's hull
const DRONE_HP := 1.0           # survival / co-op enemies
const MAX_HIT := 0.4            # no single hit may take more than 40% of max hull (no one-shots)
const ENERGY_PER_DMG := 0.35    # ultimate energy gained per point of damage dealt (x ult_rate / 10)
const TAP_PULSE := 0.24         # seconds one tap keeps the trigger down (1–2 shots for most guns)
const ROUND_TIME := 75.0        # seconds per round before the hull-percentage decision
