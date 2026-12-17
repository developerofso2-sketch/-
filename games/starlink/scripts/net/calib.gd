class_name Calib
## Two-screen geometry. Phones lie top-to-top, screens facing up. The world centre line (y = hh) runs
## along the top edge of both screens. The host sees the bottom half as-is; the client sees the top half
## rotated 180°, so each player's own ship is near them and shots fly "up" into the other phone.

## world -> screen transform for a device
static func view_for(team: int, hh: float, screen: Vector2, x_offset: float) -> Transform2D:
	var s := screen.x / Sim.W
	if team == 0:
		return Transform2D(0.0, Vector2(s, s), 0.0, Vector2(x_offset * s, -hh * s))
	# rotate 180°: (x, y) -> ((W - x) * s, (hh - y) * s)
	return Transform2D(Vector2(-s, 0), Vector2(0, -s), Vector2((Sim.W + x_offset) * s, hh * s))

## single-device view: the whole arena (both halves) fits the screen
static func view_full(hh: float, screen: Vector2) -> Transform2D:
	var s := minf(screen.x / Sim.W, screen.y / (hh * 2.0))
	var ox := (screen.x - Sim.W * s) / 2.0
	var oy := (screen.y - hh * 2.0 * s) / 2.0
	return Transform2D(0.0, Vector2(s, s), 0.0, Vector2(ox, oy))

## the half height (world units) both phones can show completely: the shorter screen wins
static func shared_half_height(a: Vector2, b: Vector2) -> float:
	var ha := a.y * Sim.W / a.x
	var hb := b.y * Sim.W / b.x
	return minf(ha, hb)

## half height for a single phone showing both halves
static func single_half_height(screen: Vector2) -> float:
	return clampf(screen.y * Sim.W / screen.x / 2.0, 520.0, 900.0)
