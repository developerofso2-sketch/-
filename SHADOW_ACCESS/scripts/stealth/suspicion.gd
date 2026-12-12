class_name Suspicion
extends RefCounted
## Pure rules of the suspicion system (no nodes), so they are testable headless.
## Each NPC keeps its own value; these functions say how fast it grows and why.

enum State { NORMAL, NOTICED, SUSPICIOUS, INVESTIGATING, ALERT }

const T_NOTICED := 0.15
const T_SUSPICIOUS := 0.45
const T_INVESTIGATE := 1.0
const T_ALERT := 1.7
const DECAY := 0.16
const DECAY_DELAY := 1.5
const SEEN_ACTION_BONUS := 0.6

const R_NONE := ""
const R_TRESPASS := "reason_trespass"
const R_SECURE := "reason_secure"
const R_ENFORCER := "reason_enforcer"
const R_COMPROMISED := "reason_compromised"
const R_RUNNING := "reason_running"
const R_SNEAKING := "reason_sneaking"
const R_ACTION := "reason_action"


## ctx keys: zone_type, allowed, enforcer, dist, vision, running, crouching, compromised, alarm
## Returns {rate: float per second, reason: String}.
static func gain(role: Dictionary, ctx: Dictionary) -> Dictionary:
	var rate := 0.0
	var reason := R_NONE
	var zone := str(ctx.get("zone_type", "PUBLIC"))
	var watches: Array = role.get("watch_zones", [])
	var guard := bool(role.get("guard", false))
	var dist := float(ctx.get("dist", 5.0))
	if bool(ctx.get("compromised", false)) and guard:
		rate += 1.3
		reason = R_COMPROMISED
	if not bool(ctx.get("allowed", true)) and watches.has(zone):
		var r := 1.4 if zone == "SECURE" else 0.9
		rate += r
		if reason == R_NONE:
			reason = R_SECURE if zone == "SECURE" else R_TRESPASS
	if bool(ctx.get("enforcer", false)) and dist < 6.0:
		rate += 0.55
		if reason == R_NONE:
			reason = R_ENFORCER
	if bool(ctx.get("running", false)):
		rate += 0.5 if bool(ctx.get("alarm", false)) and guard else 0.16
		if reason == R_NONE:
			reason = R_RUNNING
	if bool(ctx.get("crouching", false)) and zone in ["PUBLIC", "EVENT"]:
		rate += 0.12
		if reason == R_NONE:
			reason = R_SNEAKING
	if rate <= 0.0:
		return {"rate": 0.0, "reason": R_NONE}
	var vision := maxf(float(ctx.get("vision", 10.0)), 0.1)
	var proximity := lerpf(1.6, 0.45, clampf(dist / vision, 0.0, 1.0))
	rate *= float(role.get("sensitivity", 1.0)) * proximity
	return {"rate": rate, "reason": reason}


static func state_for(value: float, guard: bool) -> int:
	if value >= T_ALERT and guard:
		return State.ALERT
	if value >= T_INVESTIGATE:
		return State.INVESTIGATING if guard else State.SUSPICIOUS
	if value >= T_SUSPICIOUS:
		return State.SUSPICIOUS
	if value >= T_NOTICED:
		return State.NOTICED
	return State.NORMAL


## Is `p` inside the NPC's view cone (flat angle) and range?
static func in_cone(npc_pos: Vector3, npc_forward: Vector3, p: Vector3, vision: float, fov_deg: float, close_any: float = 1.2) -> bool:
	var d := p - npc_pos
	d.y = 0.0
	var dist := d.length()
	if dist > vision:
		return false
	if dist < close_any:
		return true   # very close: noticed from any side
	var f := Vector3(npc_forward.x, 0, npc_forward.z).normalized()
	return f.dot(d / dist) >= cos(deg_to_rad(fov_deg * 0.5))
