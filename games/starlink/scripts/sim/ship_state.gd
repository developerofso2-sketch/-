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
var status := {}        # name -> seconds left: phase, cloak, fortify, emp, slow, dash, dark, invuln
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

func flags() -> int:
	var f := 0
	if charging: f |= 1
	if has("phase"): f |= 2
	if has("cloak"): f |= 4
	if has("fortify"): f |= 8
	if has("emp"): f |= 16
	if has("slow"): f |= 32
	if has("invuln"): f |= 64
	if has("dash"): f |= 128
	if hit_flash > 0.0: f |= 256
	if has("dark"): f |= 512
	if has("overdrive"): f |= 1024
	if has("regen"): f |= 2048
	return f
