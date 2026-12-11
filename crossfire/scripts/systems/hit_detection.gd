class_name HitDetection
extends RefCounted
## Hitscan arcade hit detection. Casts one ray from the camera through the crosshair
## (with optional spread) against world geometry (layer 1) and hurtboxes (layer 3).
## World geometry in front of a target blocks the hit.

const MASK := (1 << 0) | (1 << 2)

## Returns {} when nothing was hit; otherwise a Dictionary with keys
## position, normal, collider, hurtbox (Hurtbox or null), direction.
static func cast(space: PhysicsDirectSpaceState3D, origin: Vector3, direction: Vector3,
		max_range: float, exclude: Array[RID] = []) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(origin, origin + direction.normalized() * max_range, MASK, exclude)
	q.collide_with_areas = true
	q.collide_with_bodies = true
	q.hit_from_inside = false
	var r := space.intersect_ray(q)
	if r.is_empty():
		return {}
	r["direction"] = direction.normalized()
	r["hurtbox"] = r.collider if r.collider is Hurtbox else null
	return r

## Rotates `forward` by a random angle inside a cone of `spread_deg`.
static func apply_spread(forward: Vector3, spread_deg: float, rng: RandomNumberGenerator) -> Vector3:
	if spread_deg <= 0.0:
		return forward
	var up := Vector3.UP if absf(forward.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
	var right := forward.cross(up).normalized()
	up = right.cross(forward).normalized()
	var ang := deg_to_rad(spread_deg) * sqrt(rng.randf())
	var rot := rng.randf() * TAU
	return (forward + (right * cos(rot) + up * sin(rot)) * tan(ang)).normalized()

## Applies damage for a cast result. Returns the HitInfo (or null if no target was hit).
static func resolve(result: Dictionary, base_damage: float, cfg: TrainingConfig, source: Node) -> HitInfo:
	if result.is_empty() or result.hurtbox == null:
		return null
	var hb: Hurtbox = result.hurtbox
	var receiver := hb.get_receiver()
	if receiver == null or not receiver.has_method("receive_hit"):
		return null
	var info := HitInfo.new()
	info.zone = hb.zone
	var mult := 1.0
	match hb.zone:
		"head": mult = cfg.head_multiplier
		"limb": mult = cfg.limb_multiplier
	info.damage = base_damage * mult
	info.position = result.position
	info.normal = result.normal
	info.direction = result.direction
	info.source = source
	info.target = receiver
	if not receiver.receive_hit(info):
		return null
	return info
