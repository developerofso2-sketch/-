class_name Calib
## Two-screen geometry. Phones lie top-to-top, screens facing up. The world centre line (y = hh) runs
## along the top edge of both screens. The host sees the bottom half as-is; the client sees the top half
## rotated 180°, so each player's own ship is near them and shots fly "up" into the other phone.

## world -> screen transform for a device
static func view_for(team: int, hh: float, screen: Vector2, x_offset: float, scale := -1.0) -> Transform2D:
	var s := scale if scale > 0.0 else screen.x / Sim.W
	var margin := (screen.x - Sim.W * s) / 2.0
	if team == 0:
		return Transform2D(0.0, Vector2(s, s), 0.0, Vector2(margin + x_offset * s, -hh * s))
	# rotate 180°: (x, y) -> ((W - x) * s, (hh - y) * s)
	return Transform2D(Vector2(-s, 0), Vector2(0, -s), Vector2(margin + (Sim.W + x_offset) * s, hh * s))

## Physical calibration: one world unit is the same number of millimetres on both phones, so a ship
## keeps its size when it crosses. `px` sizes are in canvas units, `dpi` is canvas units per inch.
## Returns {"s_a", "s_b", "hh"}: pixels per world unit on each phone and the shared half height.
static func physical(a_px: Vector2, a_dpi: float, b_px: Vector2, b_dpi: float) -> Dictionary:
	if a_dpi <= 0.0 or b_dpi <= 0.0:
		return {"s_a": a_px.x / Sim.W, "s_b": b_px.x / Sim.W, "hh": shared_half_height(a_px, b_px)}
	var inch_per_unit := minf(a_px.x / a_dpi, b_px.x / b_dpi) / Sim.W
	var s_a := inch_per_unit * a_dpi
	var s_b := inch_per_unit * b_dpi
	var hh := minf(a_px.y / s_a, b_px.y / s_b)
	return {"s_a": s_a, "s_b": s_b, "hh": clampf(hh, 420.0, 1400.0)}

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

## ONLINE / TEAM split view: one phone shows the whole arena split in two halves (own half at the bottom,
## the enemy's half above it), between the top bar and the control strip. Team 1 sees it rotated 180°.
const SPLIT_TOP := 96.0

static func view_split(team: int, hh: float, screen: Vector2, top: float, bottom: float) -> Transform2D:
	var avail := screen.y - top - bottom
	var s := minf(screen.x / Sim.W, avail / (hh * 2.0))
	var ox := (screen.x - Sim.W * s) / 2.0
	var oy := top + (avail - hh * 2.0 * s) / 2.0
	if team == 0:
		return Transform2D(0.0, Vector2(s, s), 0.0, Vector2(ox, oy))
	return Transform2D(Vector2(-s, 0), Vector2(0, -s), Vector2(ox + Sim.W * s, oy + hh * 2.0 * s))

## half height that lets this screen show both halves in the split view
static func split_half_height(screen: Vector2, bottom: float) -> float:
	return clampf((screen.y - SPLIT_TOP - bottom) / 2.0 * Sim.W / maxf(1.0, screen.x), 420.0, 1400.0)
