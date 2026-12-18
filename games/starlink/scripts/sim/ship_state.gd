class_name ShipState
extends RefCounted
## Authoritative state of one ship (player, AI opponent, drone, decoy).

var id := 0
var slot := -1          # player slot (input key): duel 0/1 = team; team battle 0..3 (0,1 = team 0, 2,3 = team 1)
var idx := 0            # index into ShipDB (or -1 - drone kind for drones)
var def: Dictionary
var team := 0           # 0 = bottom player (host), 1 = top player (client), 2 = AI enemies
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var bank := 0.0         # tilt from the facing direction, radians
var hp := 100.0
var max_hp := 100.0
var energy := 0.0
var max_energy := 100.0
var charge := 0.0       # ultimate charge 0..1 while holding
var charging := false
var fire_cd := 0.0
var ult_cd := 0.0
var burst_left := 0
var burst_t := 0.0
var alt := false        # alternating guns
var alive := true
var hit_flash := 0.0
var status := {}        # name -> seconds left: reflect, rooted, stun, jam, bomb, invert, splinter, emp, slow, dash, dark, invuln
var reflect_store := {} # Reflector: attacker id -> damage taken while the shell is up
var shots_fired := 0    # "focus" trait counter
var burn_from := -1     # "burn" trait: who set this ship on fire
var bomb_from := -1     # sticky bomb attached by this ship id
var bomb_dmg := 0.0
var respawn_t := 0.0    # capture mode: seconds until a destroyed ship returns
var revive_p := 0.0     # team battle: 0..1 progress of an ally reviving this wreck
var revived := false    # revived once this round already
var ai := ""            # "", "bot", "dummy", "drone"
var ai_t := 0.0
var ai_target := Vector2.ZERO
var ai_mem := {}       # bot "mind": plan, reaction timer, dodge state (host only, not networked)
var color_shift := 0.0  # hangar customisation hue shift
var damage_dealt := 0.0
var ults_used := 0
var decoy_of := -1      # decoys mirror this ship id

func setup(p_id: int, p_idx: int, p_team: int, p_def: Dictionary) -> ShipState:
	id = p_id; idx = p_idx; team = p_team; def = p_def
	max_hp = float(def.stats.hp) * (Balance.DRONE_HP if p_team == 2 else Balance.HP); hp = max_hp
	max_energy = maxf(1.0, def.stats.energy); energy = 0.0
	return self

func radius() -> float:
	return def.stats.radius

func has(s: String) -> bool:
	return status.get(s, 0.0) > 0.0

func facing_base() -> float:
	return -PI / 2 if team == 0 else PI / 2

func angle() -> float:
	return facing_base() + bank

func forward() -> Vector2:
	return Vector2.from_angle(angle())

## status bits sent in every snapshot (drawn by Art.draw_ship and the HUD)
const F_CHARGE := 1
const F_REFLECT := 2
const F_ROOTED := 4
const F_STUN := 8
const F_EMP := 16
const F_SLOW := 32
const F_INVULN := 64
const F_DASH := 128
const F_HIT := 256
const F_DARK := 512
const F_JAM := 1024
const F_BOMB := 2048
const F_INVERT := 4096
const F_SPLINTER := 8192

## per-ship extra for the snapshot: revive progress (team battle) or respawn countdown (capture)
func aux() -> float:
	return snappedf(revive_p if revive_p > 0.0 else respawn_t, 0.01)

func flags() -> int:
	var f := 0
	if charging: f |= F_CHARGE
	if has("reflect"): f |= F_REFLECT
	if has("rooted"): f |= F_ROOTED
	if has("stun"): f |= F_STUN
	if has("emp"): f |= F_EMP
	if has("slow"): f |= F_SLOW
	if has("invuln"): f |= F_INVULN
	if has("dash"): f |= F_DASH
	if hit_flash > 0.0: f |= F_HIT
	if has("dark"): f |= F_DARK
	if has("jam"): f |= F_JAM
	if has("bomb"): f |= F_BOMB
	if has("invert"): f |= F_INVERT
	if has("splinter"): f |= F_SPLINTER
	return f
