class_name ComplexLevel
extends RefCounted
## "ALTAIR CENTER" — the mission map of "Closed Reception". Two floors, ~70 x 60 m.
## Ground: plaza, lobby with double-height atrium, reception, restaurant, conference hall,
## kitchen, staff room, technical room, security post, service core, service corridor,
## loading dock, terrace. Upper: gallery, office corridor, open office, manager office,
## archive (target), meeting room, records, server room, lounge, service stairwell.
## Everything is built from code: geometry, zones, NPC waypoints, interactables, lights.

const FLOOR_H := 4.0      # ground ceiling
const UP_Y := 4.2         # upper floor level
const UP_H := 3.6

var b: LevelBuilder
var root: Node3D
var zones := ZoneMap.new()
var graph := WaypointGraph.new()
var doors: Dictionary = {}
var interactables: Array = []
var lights: Array = []
var spawn := Vector3(-14, 0.05, 33)
var spawn_yaw := 0.0
var elevator_car: Node3D
var elevator_ground := Vector3(8.25, 0, 13.6)
var elevator_upper := Vector3(8.25, UP_Y, 9.3)
var quality := 1
var up_y := UP_Y
var flee_points: Array = ["plaza_s", "plaza_c", "alley_s", "dock"]
var nav_points: Array = []     # [{pos, kind: "stairs"|"elevator"}] for the radar


func build(parent: Node3D, q: int = 1) -> void:
	root = parent
	quality = q
	b = LevelBuilder.new(parent, q)
	_ground_and_outside()
	_ground_floor_shell()
	_upper_floor_shell()
	_stairs_and_elevator()
	_furnish_lobby()
	_furnish_restaurant()
	_furnish_conference()
	_furnish_service()
	_furnish_upper()
	_furnish_outside()
	_decor()
	_zones()
	_waypoints()
	_doors()
	_interactables()
	_lights()
	_signs()
	nav_points = [
		{"pos": Vector3(-8.5, 0, 18.5), "kind": "stairs"}, {"pos": Vector3(-8.5, UP_Y, 10.0), "kind": "stairs"},
		{"pos": Vector3(13.25, 0, 2.5), "kind": "stairs"}, {"pos": Vector3(13.25, UP_Y, -4.0), "kind": "stairs"},
		{"pos": Vector3(8.25, 0, 12.7), "kind": "elevator"}, {"pos": Vector3(8.25, UP_Y, 10.2), "kind": "elevator"},
	]
	b.commit()


# =================================================================== shells
func _ground_and_outside() -> void:
	# one collision slab for the whole site, visual surfaces on top
	b.block(Vector3(-46, -0.6, -26), Vector3(46, 0.0, 46), "asphalt", true)
	b.block(Vector3(-46, 0.0, 20), Vector3(10, 0.02, 46), "paving", false)
	b.block(Vector3(10, 0.0, 30), Vector3(30, 0.02, 46), "paving", false)
	b.block(Vector3(10, 0.0, 20), Vector3(30, 0.05, 30), "deck", false)
	b.block(Vector3(-46, 0.0, -10), Vector3(-30, 0.02, 20), "grass", false)
	# curb + road strip south
	b.block(Vector3(-46, 0.0, 39), Vector3(30, 0.12, 39.4), "concrete", false)
	# building footprint floor finishes
	b.block(Vector3(-10, 0.0, 4), Vector3(10, 0.02, 20), "marble", false)
	b.block(Vector3(10, 0.0, 4), Vector3(30, 0.02, 20), "wood", false)
	b.block(Vector3(-30, 0.0, 4), Vector3(-10, 0.02, 20), "carpet_blue", false)
	b.block(Vector3(16, 0.0, -6), Vector3(30, 0.02, 4), "vinyl", false)
	b.block(Vector3(10, 0.0, -6), Vector3(16, 0.02, 4), "concrete_dark", false)
	b.block(Vector3(-10, 0.0, -6), Vector3(0, 0.02, 4), "vinyl", false)
	b.block(Vector3(0, 0.0, -6), Vector3(10, 0.02, 4), "concrete_dark", false)
	b.block(Vector3(-30, 0.0, -6), Vector3(-10, 0.02, 4), "carpet_gray", false)
	b.block(Vector3(-30, 0.0, -10), Vector3(30, 0.02, -6), "stone_dark", false)
	# lobby inlay ring under the atrium
	b.block(Vector3(-4, 0.02, 12), Vector3(4, 0.025, 12.2), "gold", false)
	b.block(Vector3(-4, 0.02, 17.8), Vector3(4, 0.025, 18), "gold", false)


func _ground_floor_shell() -> void:
	var H := FLOOR_H
	# --- exterior
	b.glass_wall(true, 20.0, -30, -10, 0, H)
	b.glass_wall(true, 20.0, -10, 10, 0, 8.0, [[-2.0, 2.0]], 3.0)
	b.glass_wall(true, 20.0, 10, 30, 0, H, [[22.0, 24.0]], 2.6)
	b.wall_x(-10.0, -30, 30, 0, H, "facade", [], 2.5, 0.3)
	b.wall_z(-30.0, -10, 4, 0, H, "facade", [], 2.5, 0.3)
	b.glass_wall(false, -30.0, 4, 20, 0, H)
	b.wall_z(30.0, -10, 20, 0, H, "facade", [[-9.0, -7.8]], 2.5, 0.3)
	# --- interior
	b.wall_x(4.0, -30, 30, 0, H, "plaster", [[-8.0, -6.8], [24.0, 25.4]])
	b.wall_x(-6.0, -30, 30, 0, H, "plaster", [[-20.0, -18.8], [-4.0, -2.8], [4.0, 5.2], [10.5, 11.7], [26.0, 27.2]])
	b.wall_z(-10.0, -6, 4, 0, H, "plaster")
	b.wall_z(-10.0, 4, 10, 0, H, "plaster_warm", [[5.5, 8.0]], 3.0)
	b.wall_z(-10.0, 10, 20, 0, H, "plaster_warm")
	b.wall_z(10.0, -6, 4, 0, H, "plaster")
	b.wall_z(10.0, 4, 20, 0, H, "plaster_warm", [[14.5, 17.0]], 3.0)
	b.wall_z(0.0, -6, 4, 0, H, "plaster")
	b.wall_z(16.0, -6, 4, 0, H, "plaster")
	# atrium walls above the neighbouring roofs
	b.block(Vector3(-10.15, 4.0, 10), Vector3(-9.85, 8.0, 20), "facade")
	b.block(Vector3(9.85, 4.0, 10), Vector3(10.15, 8.0, 20), "facade")
	# --- ceilings / roofs of single-storey parts
	b.block(Vector3(16, 4.0, -10), Vector3(30, 4.2, 20), "ceiling")
	b.block(Vector3(10, 4.0, 10), Vector3(16, 4.2, 20), "ceiling")
	b.block(Vector3(-30, 4.0, 10), Vector3(-10, 4.2, 20), "ceiling")
	# roof parapets / coping
	b.block(Vector3(16, 4.2, 19.7), Vector3(30, 4.6, 20.1), "facade", false)
	b.block(Vector3(-30, 4.2, 19.7), Vector3(-10, 4.6, 20.1), "facade", false)
	b.block(Vector3(10, 4.2, 19.7), Vector3(16, 4.6, 20.1), "facade", false)
	# canopy over the main entrance
	b.block(Vector3(-4, 3.3, 20.1), Vector3(4, 3.45, 23.0), "metal_dark", false)
	b.block(Vector3(-4, 3.25, 22.9), Vector3(4, 3.3, 23.0), "light_panel", false)


func _upper_floor_shell() -> void:
	var y := UP_Y
	var H := UP_H
	# slab (ceiling of ground floor + upper floor), with the service-stair hole
	b.block(Vector3(-30, 4.0, -10), Vector3(12, 4.2, 10), "ceiling")
	b.block(Vector3(12, 4.0, -10), Vector3(14.5, 4.2, -4), "ceiling")
	b.block(Vector3(12, 4.0, 2), Vector3(14.5, 4.2, 10), "ceiling")
	b.block(Vector3(14.5, 4.0, -10), Vector3(16, 4.2, 10), "ceiling")
	# floor finishes
	b.block(Vector3(-30, y, -1), Vector3(10, y + 0.02, 2), "stone_dark", false)
	b.block(Vector3(-30, y, 2), Vector3(-10, y + 0.02, 10), "carpet_gray", false)
	b.block(Vector3(-10, y, 2), Vector3(-6, y + 0.02, 6), "marble", false)
	b.block(Vector3(-6, y, 2), Vector3(0, y + 0.02, 6), "wood", false)
	b.block(Vector3(0, y, 2), Vector3(10, y + 0.02, 6), "carpet_red", false)
	b.block(Vector3(-10, y, 6), Vector3(10, y + 0.02, 10), "marble", false)
	b.block(Vector3(10, y, 2), Vector3(16, y + 0.02, 10), "carpet_red", false)
	b.block(Vector3(-30, y, -10), Vector3(-15, y + 0.02, -1), "carpet_blue", false)
	b.block(Vector3(-15, y, -10), Vector3(0, y + 0.02, -1), "wood", false)
	b.block(Vector3(0, y, -10), Vector3(10, y + 0.02, -1), "stone_dark", false)
	b.block(Vector3(10, y, -10), Vector3(16, y + 0.02, -4), "concrete", false)
	b.block(Vector3(10, y, -4), Vector3(12, y + 0.02, 2), "concrete", false)
	b.block(Vector3(14.5, y, -4), Vector3(16, y + 0.02, 2), "concrete", false)
	# exterior walls
	b.glass_wall(true, 10.0, -30, -10, y, H)
	b.glass_wall(true, 10.0, 10, 16, y, H)
	b.wall_x(-10.0, -30, 16, y, 1.0, "facade", [], 2.5, 0.3)
	b.block(Vector3(-30, y + 1.0, -10.05), Vector3(16, y + 2.8, -9.95), "glass", true, true)
	b.wall_x(-10.0, -30, 16, y + 2.8, 0.8, "facade", [], 2.5, 0.3)
	b.glass_wall(false, -30.0, -10, 10, y, H)
	b.wall_z(16.0, -10, 2, y, H, "facade", [], 2.5, 0.3)
	b.glass_wall(false, 16.0, 2, 10, y, H)
	# interior walls
	b.wall_x(-1.0, -30, 10, y, H, "plaster", [[-23.0, -21.8], [-8.0, -6.8], [4.0, 5.2]])
	b.glass_wall(true, 2.0, -30, -10, y, H, [[-20.0, -18.8]], 2.5, 2.5)
	b.wall_x(2.0, -6, 16, y, H, "plaster", [[-3.6, -2.4], [4.0, 5.2], [14.6, 15.8]])
	b.wall_z(-15.0, -10, -1, y, H, "plaster")
	b.wall_z(0.0, -10, -1, y, H, "plaster")
	b.wall_z(10.0, -10, -1, y, H, "plaster")
	b.wall_z(10.0, -1, 2, y, H, "plaster", [[0.0, 1.2]])
	b.wall_z(10.0, 2, 6, y, H, "plaster")
	b.glass_wall(false, -10.0, 2, 10, y, H, [], 2.5, 2.0)
	b.wall_z(-6.0, 2, 6, y, H, "plaster_warm")
	b.wall_z(0.0, 2, 6, y, H, "plaster")
	b.wall_x(6.0, -6, 10, y, H, "plaster_warm")
	# gallery railing over the atrium (gaps: stair top, elevator)
	b.railing(true, 10.0, -10, -9.5, y)
	b.railing(true, 10.0, -7.5, 7.0, y)
	b.railing(true, 10.0, 9.5, 10, y)
	# service stair hole railings
	b.railing(false, 12.0, -4, 2, y)
	b.railing(false, 14.5, -4, 2, y)
	# roofs
	b.block(Vector3(-30, 7.8, -10), Vector3(16, 8.0, 10), "ceiling")
	b.block(Vector3(-30.2, 8.0, -10.2), Vector3(16.2, 8.4, -9.9), "facade", false)
	b.block(Vector3(-30.2, 8.0, 9.9), Vector3(-10, 8.4, 10.2), "facade", false)
	# atrium skylight
	b.block(Vector3(-10, 7.88, 10), Vector3(10, 7.92, 20), "glass", false)
	var x := -10.0
	while x <= 10.01:
		b.block(Vector3(x - 0.08, 7.7, 10), Vector3(x + 0.08, 7.95, 20), "metal_dark", false)
		x += 2.5
	b.block(Vector3(-10, 7.7, 14.92), Vector3(10, 7.95, 15.08), "metal_dark", false)


func _stairs_and_elevator() -> void:
	# grand stair in the atrium: rises toward -Z, lands on the gallery
	b.stairs_z(-9.5, -7.5, 18.5, 10.0, 0.0, UP_Y, 21, "marble")
	# stair side railing + stringer
	var run := 8.5
	var ang := atan2(UP_Y, run)
	var rail_len := sqrt(run * run + UP_Y * UP_Y)
	var basis := Basis(Vector3.RIGHT, ang)
	var mid := Vector3(-7.45, UP_Y * 0.5 + 0.55, 14.25)
	b.box_xf(Transform3D(basis, mid), Vector3(0.04, 1.0, rail_len), "glass", true, true)
	b.box_xf(Transform3D(basis, mid + Vector3(0, 0.52, 0)), Vector3(0.07, 0.05, rail_len), "steel", false)
	b.box_xf(Transform3D(basis, Vector3(-7.45, UP_Y * 0.5 - 0.15, 14.25)), Vector3(0.1, 0.35, rail_len), "metal_dark", false)
	# service stair in the core: rises toward -Z
	b.stairs_z(12.0, 14.5, 2.5, -4.0, 0.0, UP_Y, 21, "concrete_dark")
	var run2 := 6.5
	var ang2 := atan2(UP_Y, run2)
	var len2 := sqrt(run2 * run2 + UP_Y * UP_Y)
	var b2 := Basis(Vector3.RIGHT, ang2)
	for xx in [11.95, 14.55]:
		b.box_xf(Transform3D(b2, Vector3(xx, UP_Y * 0.5 + 0.55, -0.75)), Vector3(0.04, 1.0, len2), "metal", true, true)
	# glass elevator shaft in the atrium (x 7..9.5, z 10.2..12.7), 0..8 m
	var x0 := 7.0
	var x1 := 9.5
	var z0 := 10.2
	var z1 := 12.7
	b.block(Vector3(x0, 0, z0), Vector3(x1, 7.8, z1), "glass", true, true)
	for p in [[x0, z0], [x1, z0], [x0, z1], [x1, z1]]:
		b.block(Vector3(p[0] - 0.07, 0, p[1] - 0.07), Vector3(p[0] + 0.07, 7.85, p[1] + 0.07), "steel", false)
	for yy in [0.02, UP_Y, 7.75]:
		b.block(Vector3(x0 - 0.05, yy, z0 - 0.05), Vector3(x1 + 0.05, yy + 0.08, z1 + 0.05), "steel", false)
	# door frames (ground faces +Z, upper faces -Z)
	b.block(Vector3(7.45, 0, z1 + 0.02), Vector3(9.05, 2.35, z1 + 0.06), "metal_dark", false)
	b.block(Vector3(7.45, UP_Y, z0 - 0.06), Vector3(9.05, UP_Y + 2.35, z0 - 0.02), "metal_dark", false)
	# the car (moved by Game during rides)
	elevator_car = Node3D.new()
	elevator_car.name = "ElevatorCar"
	root.add_child(elevator_car)
	elevator_car.position = Vector3(8.25, 0, 11.45)
	var floor_mi := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(2.2, 0.12, 2.2)
	floor_mi.mesh = fm
	floor_mi.material_override = b.mat("metal_dark")
	floor_mi.position = Vector3(0, 0.06, 0)
	elevator_car.add_child(floor_mi)
	var roof_mi := MeshInstance3D.new()
	roof_mi.mesh = fm
	roof_mi.material_override = b.mat("steel")
	roof_mi.position = Vector3(0, 2.6, 0)
	elevator_car.add_child(roof_mi)
	var lamp := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(1.4, 0.03, 1.4)
	lamp.mesh = lm
	lamp.material_override = b.mat("light_panel")
	lamp.position = Vector3(0, 2.53, 0)
	elevator_car.add_child(lamp)
	var rail := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(0.05, 0.05, 2.0)
	rail.mesh = rm
	rail.material_override = b.mat("gold")
	rail.position = Vector3(-1.0, 0.95, 0)
	elevator_car.add_child(rail)


# =================================================================== props
func sofa(c: Vector3, w: float, along_x: bool, mat_name: String) -> void:
	var d := 0.9
	var size := Vector3(w, 0.42, d) if along_x else Vector3(d, 0.42, w)
	b.box(c + Vector3(0, 0.21, 0), size, mat_name, true)
	var back := Vector3(w, 0.45, 0.22) if along_x else Vector3(0.22, 0.45, w)
	var off := Vector3(0, 0.62, d * 0.4) if along_x else Vector3(d * 0.4, 0.62, 0)
	b.box(c + off, back, mat_name, false)
	b.box(c + Vector3(0, 0.03, 0), size * Vector3(1.02, 0.1, 1.02), "black", false)


func coffee_table(c: Vector3, w: float, d: float) -> void:
	b.box(c + Vector3(0, 0.38, 0), Vector3(w, 0.05, d), "glass_frosted", true)
	b.box(c + Vector3(0, 0.19, 0), Vector3(w * 0.9, 0.36, d * 0.2), "gold", false)


func round_table(c: Vector3, cloth: bool = true) -> void:
	b.cylinder(c + Vector3(0, 0.74, 0), 0.62, 0.05, "white" if cloth else "wood", true)
	if cloth:
		b.cylinder(c + Vector3(0, 0.55, 0), 0.63, 0.38, "white", false)
	b.cylinder(c + Vector3(0, 0.37, 0), 0.06, 0.74, "metal_dark", false)
	b.cylinder(c + Vector3(0, 0.79, 0), 0.04, 0.08, "glass", false)
	b.sphere(c + Vector3(0.18, 0.86, 0.1), 0.05, "light_warm")
	b.cylinder(c + Vector3(-0.2, 0.83, -0.15), 0.035, 0.14, "glass", false)


func chair(c: Vector3, face: Vector3, mat_name: String = "leather") -> void:
	b.box(c + Vector3(0, 0.45, 0), Vector3(0.44, 0.06, 0.44), mat_name, false)
	var back := c - face * 0.2 + Vector3(0, 0.75, 0)
	if absf(face.x) > 0.5:
		b.box(back, Vector3(0.05, 0.55, 0.42), mat_name, false)
	else:
		b.box(back, Vector3(0.42, 0.55, 0.05), mat_name, false)
	b.box(c + Vector3(0, 0.22, 0), Vector3(0.05, 0.44, 0.05), "metal_dark", false)


func plant(c: Vector3, size: float = 1.0) -> void:
	b.cylinder(c + Vector3(0, 0.3 * size, 0), 0.28 * size, 0.6 * size, "pot", true)
	b.cylinder(c + Vector3(0, 0.6 * size, 0), 0.25 * size, 0.02, "soil", false)
	b.sphere(c + Vector3(0, 1.05 * size, 0), 0.42 * size, "plant", 1.2)
	b.sphere(c + Vector3(0.18 * size, 1.4 * size, 0.1 * size), 0.28 * size, "plant_dark")
	b.sphere(c + Vector3(-0.15 * size, 1.3 * size, -0.12 * size), 0.25 * size, "plant")


func desk(c: Vector3, along_x: bool, monitor_face: Vector3) -> void:
	var size := Vector3(1.6, 0.05, 0.8) if along_x else Vector3(0.8, 0.05, 1.6)
	b.box(c + Vector3(0, 0.74, 0), size, "white", true)
	b.box(c + Vector3(0, 0.36, 0), Vector3(size.x * 0.95, 0.72, size.z * 0.95) * Vector3(1, 1, 1) * Vector3(0.05 if not along_x else 1, 1, 0.05 if along_x else 1), "metal_dark", false)
	var m := c + Vector3(0, 1.0, 0) - monitor_face * 0.15
	if absf(monitor_face.z) > 0.5:
		b.box(m, Vector3(0.6, 0.36, 0.03), "black", false)
		b.box(m + monitor_face * 0.02, Vector3(0.55, 0.31, 0.01), "screen", false)
	else:
		b.box(m, Vector3(0.03, 0.36, 0.6), "black", false)
		b.box(m + monitor_face * 0.02, Vector3(0.01, 0.31, 0.55), "screen", false)
	b.box(c + Vector3(0, 0.79, 0) + monitor_face * 0.15, Vector3(0.4, 0.02, 0.14) if absf(monitor_face.z) > 0.5 else Vector3(0.14, 0.02, 0.4), "black", false)


func shelf(a: Vector3, bb: Vector3, mat_name: String = "wood") -> void:
	b.block(a, bb, mat_name, true)
	var h := bb.y - a.y
	var n := 4
	for i in range(1, n):
		var yy := a.y + h * i / n
		b.block(Vector3(a.x - 0.01, yy, a.z - 0.01), Vector3(bb.x + 0.01, yy + 0.03, bb.z + 0.01), "black", false)


func light_panel(c: Vector3, w: float, d: float) -> void:
	b.box(c, Vector3(w, 0.03, d), "light_panel", false)


func locker_bank(a: Vector3, bb: Vector3, along_x: bool, col: String = "metal") -> void:
	b.block(a, bb, col, true)
	var n := int((bb.x - a.x if along_x else bb.z - a.z) / 0.5)
	for i in n:
		if along_x:
			var xx := a.x + 0.5 * i
			b.block(Vector3(xx, a.y + 0.05, minf(a.z, bb.z) - 0.01), Vector3(xx + 0.02, bb.y - 0.05, minf(a.z, bb.z) + 0.01), "metal_dark", false)
		else:
			var zz := a.z + 0.5 * i
			b.block(Vector3(maxf(a.x, bb.x) - 0.01, a.y + 0.05, zz), Vector3(maxf(a.x, bb.x) + 0.01, bb.y - 0.05, zz + 0.02), "metal_dark", false)


func server_rack(a: Vector3, bb: Vector3) -> void:
	b.block(a, bb, "black", true)
	var y := a.y + 0.3
	while y < bb.y - 0.2:
		b.block(Vector3(a.x + 0.1, y, a.z - 0.01), Vector3(a.x + 0.16, y + 0.03, a.z + 0.01), "led_green" if randf() > 0.3 else "led_amber", false)
		b.block(Vector3(a.x + 0.3, y, a.z - 0.01), Vector3(bb.x - 0.1, y + 0.02, a.z + 0.005), "metal_dark", false)
		y += 0.18


func tree(c: Vector3, h: float = 4.5) -> void:
	b.cylinder(c + Vector3(0, h * 0.35, 0), 0.14, h * 0.7, "bark", true)
	b.sphere(c + Vector3(0, h * 0.78, 0), h * 0.26, "plant_dark", 1.1)
	b.sphere(c + Vector3(0.5, h * 0.7, 0.3), h * 0.18, "plant")
	b.sphere(c + Vector3(-0.45, h * 0.66, -0.25), h * 0.17, "plant")
	b.cylinder(c + Vector3(0, 0.05, 0), 0.9, 0.1, "soil", false)


func street_lamp(c: Vector3) -> void:
	b.cylinder(c + Vector3(0, 2.2, 0), 0.07, 4.4, "metal_dark", true)
	b.box(c + Vector3(0, 4.45, 0), Vector3(0.6, 0.12, 0.3), "metal_dark", false)
	b.box(c + Vector3(0, 4.38, 0), Vector3(0.5, 0.03, 0.22), "light_warm", false)


func bench(c: Vector3, along_x: bool) -> void:
	var s := Vector3(1.8, 0.08, 0.5) if along_x else Vector3(0.5, 0.08, 1.8)
	b.box(c + Vector3(0, 0.46, 0), s, "wood_light", true)
	b.box(c + Vector3(0, 0.22, 0), s * Vector3(0.9, 5.5, 0.6), "concrete_dark", false)


func car(c: Vector3, along_x: bool, mat_name: String) -> void:
	var L := 4.4
	var W := 1.85
	var s := Vector3(L, 0.75, W) if along_x else Vector3(W, 0.75, L)
	b.box(c + Vector3(0, 0.62, 0), s, mat_name, true)
	var s2 := Vector3(L * 0.55, 0.55, W * 0.9) if along_x else Vector3(W * 0.9, 0.55, L * 0.55)
	b.box(c + Vector3(0, 1.25, 0), s2, "glass", false)
	b.box(c + Vector3(0, 1.53, 0), s2 * Vector3(1, 0.05, 1), mat_name, false)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var wp := Vector3(sx * L * 0.33, 0.33, sz * W * 0.48) if along_x else Vector3(sx * W * 0.48, 0.33, sz * L * 0.33)
			b.box(c + wp, Vector3(0.66, 0.66, 0.24) if along_x else Vector3(0.24, 0.66, 0.66), "rubber", false)


# =================================================================== furnishing
func _furnish_lobby() -> void:
	# reception desk (front at z 9..9.8), back counter, logo wall
	b.block(Vector3(-2.5, 0, 9.0), Vector3(2.5, 1.1, 9.8), "white", true)
	b.block(Vector3(-2.55, 1.1, 8.95), Vector3(2.55, 1.16, 9.85), "marble", false)
	b.block(Vector3(-2.5, 0.0, 9.82), Vector3(2.5, 0.12, 9.86), "light_warm", false)
	b.block(Vector3(-2.5, 0, 4.2), Vector3(2.5, 0.9, 4.8), "wood", true)
	b.block(Vector3(-3.2, 0.9, 4.11), Vector3(3.2, 3.6, 4.2), "wood", false)
	desk(Vector3(-1.2, 0, 8.3), true, Vector3(0, 0, -1))
	desk(Vector3(1.2, 0, 8.3), true, Vector3(0, 0, -1))
	# lounge in the south-east of the atrium
	sofa(Vector3(5.5, 0, 18.6), 2.6, true, "leather_tan")
	sofa(Vector3(3.6, 0, 17.2), 1.8, false, "leather_tan")
	coffee_table(Vector3(5.5, 0, 17.3), 1.4, 0.8)
	plant(Vector3(8.9, 0, 18.9), 1.2)
	plant(Vector3(-9.0, 0, 4.9), 1.1)
	plant(Vector3(9.0, 0, 4.9), 1.1)
	plant(Vector3(-3.6, 0, 19.2), 0.9)
	plant(Vector3(3.6, 0, 19.2), 0.9)
	# west lounge under the gallery
	sofa(Vector3(-3.8, 0, 5.2), 2.2, true, "fabric_teal")
	coffee_table(Vector3(-3.8, 0, 6.3), 1.2, 0.7)
	# info board stand
	b.block(Vector3(-3.7, 0, 15.95), Vector3(-2.3, 1.9, 16.05), "black", true)
	b.block(Vector3(-3.6, 0.6, 16.06), Vector3(-2.4, 1.8, 16.08), "screen_dark", false)
	# ceiling lights (under the gallery) and pendant ring in the atrium
	for xx in [-6.0, -2.0, 2.0, 6.0]:
		light_panel(Vector3(xx, 3.98, 7.0), 1.6, 0.3)
	for i in 12:
		var a := TAU * i / 12.0
		b.box(Vector3(cos(a) * 2.6, 6.2, 15 + sin(a) * 2.6), Vector3(0.5, 0.05, 0.12), "light_warm", false)
	b.cylinder(Vector3(0, 7.0, 15), 0.02, 1.6, "metal_dark", false)
	b.cylinder(Vector3(0, 6.22, 15), 2.75, 0.06, "gold", false)
	b.cylinder(Vector3(0, 6.22, 15), 2.45, 0.07, "black", false)


func _furnish_restaurant() -> void:
	var tables := [Vector3(15, 0, 17.2), Vector3(20, 0, 18), Vector3(25, 0, 16), Vector3(15, 0, 8), Vector3(21, 0, 8.5), Vector3(27, 0, 18.4), Vector3(18, 0, 5.6)]
	for t in tables:
		round_table(t)
		for k in 4:
			var a := TAU * k / 4.0 + 0.4
			var dir := Vector3(cos(a), 0, sin(a))
			chair(t + dir * 0.95, -dir, "fabric_beige")
	# bar along the east wall
	b.block(Vector3(28.0, 0, 6), Vector3(28.7, 1.12, 14), "wood", true)
	b.block(Vector3(27.95, 1.12, 5.95), Vector3(28.75, 1.17, 14.05), "marble", false)
	b.block(Vector3(29.4, 0, 6), Vector3(29.9, 2.6, 14), "wood", true)
	for i in 14:
		b.cylinder(Vector3(29.6, 1.5 + (i % 2) * 0.55, 6.4 + i * 0.55), 0.05, 0.3, "glass", false)
	b.block(Vector3(29.35, 1.32, 6), Vector3(29.4, 1.36, 14), "light_warm", false)
	for i in 5:
		b.cylinder(Vector3(27.5, 0.38, 7.2 + i * 1.5), 0.2, 0.76, "leather", false)
	# lounge piano
	b.block(Vector3(12.0, 0, 18.4), Vector3(14.2, 1.0, 19.5), "black", true)
	b.block(Vector3(12.0, 1.0, 18.4), Vector3(14.2, 1.03, 18.8), "white", false)
	# pendant lights
	for t in tables:
		b.cylinder(t + Vector3(0, 3.1, 0), 0.25, 0.25, "gold", false)
		b.cylinder(t + Vector3(0, 2.96, 0), 0.2, 0.03, "light_warm", false)
	plant(Vector3(10.8, 0, 4.8), 1.1)
	plant(Vector3(29.2, 0, 19.2), 1.2)
	plant(Vector3(10.8, 0, 19.2), 1.0)


func _furnish_conference() -> void:
	# stage + ramp + lectern + screen
	b.block(Vector3(-29.8, 0, 6.5), Vector3(-25.0, 0.3, 18), "wood", true)
	var ramp_basis := Basis(Vector3.FORWARD, atan2(0.3, 1.4))
	b.box_xf(Transform3D(ramp_basis, Vector3(-24.3, 0.12, 12.25)), Vector3(1.45, 0.08, 2.0), "wood", true)
	b.block(Vector3(-25.75, 0.3, 11.8), Vector3(-25.35, 1.45, 12.7), "wood", true)
	b.block(Vector3(-25.8, 1.45, 11.75), Vector3(-25.3, 1.5, 12.75), "gold", false)
	b.block(Vector3(-29.85, 1.2, 8.0), Vector3(-29.75, 3.7, 16.5), "black", false)
	b.block(Vector3(-29.75, 1.3, 8.1), Vector3(-29.72, 3.6, 16.4), "screen", false)
	# rows of chairs with a centre aisle (z 10.6..13.9) and a cross aisle at x -17.25
	for rx in [-22.0, -20.5, -19.0, -15.5, -14.0]:
		for zz in [7.5, 8.2, 8.9, 9.6, 10.3, 14.2, 14.9, 15.6, 16.3, 17.0]:
			chair(Vector3(rx, 0, zz), Vector3(-1, 0, 0), "fabric_teal")
	for zz in [7.0, 12.25, 17.5]:
		light_panel(Vector3(-20, 3.98, zz), 6.0, 0.4)
	plant(Vector3(-11, 0, 19.2), 1.1)
	plant(Vector3(-29.2, 0, 19.2), 1.1)
	plant(Vector3(-11, 0, 4.8), 1.0)


func _furnish_service() -> void:
	# kitchen: island, stoves, fridges, key board
	b.block(Vector3(19, 0, -1.2), Vector3(24, 0.92, 0.6), "steel", true)
	b.block(Vector3(17, 0, -5.8), Vector3(23, 0.92, -5.0), "steel", true)
	b.block(Vector3(17, 0.92, -5.8), Vector3(23, 0.95, -5.0), "black", false)
	b.block(Vector3(17, 1.9, -5.9), Vector3(23, 2.6, -5.0), "steel", false)
	b.block(Vector3(29.1, 0, -5.8), Vector3(29.9, 2.1, -2.0), "steel", true)
	b.block(Vector3(16.2, 0, 0.8), Vector3(17.0, 0.92, 3.8), "steel", true)
	b.block(Vector3(29.85, 1.1, 1.0), Vector3(29.9, 1.8, 2.2), "wood_light", false)
	for zz in [-4.5, -0.5, 2.5]:
		light_panel(Vector3(23, 3.98, zz), 3.0, 0.4)
	# staff room: lockers, table, coffee counter
	locker_bank(Vector3(-9.9, 0, -5), Vector3(-9.4, 2.0, 2.0), false)
	b.block(Vector3(-4.3, 0.72, 0.9), Vector3(-2.7, 0.76, 2.1), "wood_light", true)
	b.block(Vector3(-3.55, 0, 1.45), Vector3(-3.45, 0.72, 1.55), "metal_dark", false)
	for p in [Vector3(-4.7, 0, 1.5), Vector3(-2.3, 0, 1.5)]:
		chair(p, Vector3(1 if p.x < -3.5 else -1, 0, 0), "fabric_gray")
	b.block(Vector3(-0.7, 0, -3.0), Vector3(-0.1, 0.92, 1.0), "white", true)
	b.block(Vector3(-0.6, 0.92, -2.0), Vector3(-0.2, 1.35, -1.6), "black", false)
	light_panel(Vector3(-5, 3.98, -1), 2.4, 0.4)
	# technical room: cabinets, boiler, workbench, technician locker
	for zz in [-5.0, -3.0, -1.0, 1.0]:
		b.block(Vector3(0.2, 0, zz), Vector3(0.8, 2.2, zz + 1.6), "metal", true)
		b.block(Vector3(0.79, 1.6, zz + 0.2), Vector3(0.81, 1.68, zz + 0.3), "led_green", false)
	b.cylinder(Vector3(8.3, 1.2, -4.3), 0.8, 2.4, "steel", true)
	for yy in [2.8, 3.3]:
		b.block(Vector3(0.2, yy, -5.8), Vector3(9.8, yy + 0.15, -5.65), "metal_dark", false)
	b.block(Vector3(3.0, 0, 3.0), Vector3(7.0, 0.9, 3.8), "wood", true)
	locker_bank(Vector3(9.3, 0, 1.0), Vector3(9.9, 2.0, 3.0), false, "metal_dark")
	light_panel(Vector3(5, 3.98, -1), 2.4, 0.4)
	# security post: CCTV wall, desk, locker
	b.block(Vector3(-29.85, 1.2, -4.5), Vector3(-29.7, 3.0, 1.5), "black", false)
	for zz in [-4.2, -2.2, -0.2]:
		for yy in [1.3, 2.15]:
			b.block(Vector3(-29.7, yy, zz), Vector3(-29.68, yy + 0.75, zz + 1.8), "screen_dark", false)
	b.block(Vector3(-28.0, 0, -0.9), Vector3(-24.0, 0.76, 0.0), "white", true)
	desk(Vector3(-26.0, 0, -0.45), true, Vector3(-1, 0, 0))
	locker_bank(Vector3(-15.0, 0, 3.4), Vector3(-13.0, 2.0, 3.9), true, "metal_dark")
	light_panel(Vector3(-20, 3.98, -1), 3.0, 0.4)
	# core room storage
	b.block(Vector3(14.6, 0, -5.8), Vector3(15.9, 1.2, -3.0), "concrete_dark", true)
	# corridor details
	b.block(Vector3(-13, 0, -9.85), Vector3(-11.8, 1.9, -9.1), "car_red", true)
	b.block(Vector3(-12.8, 0.9, -9.12), Vector3(-12.0, 1.7, -9.08), "screen", false)
	b.block(Vector3(18, 0, -9.85), Vector3(20.5, 1.0, -9.2), "steel", true)
	for xx in [-24.0, -12.0, 0.0, 12.0, 24.0]:
		light_panel(Vector3(xx, 3.98, -8), 2.0, 0.3)


func _furnish_upper() -> void:
	var y := UP_Y
	# open office: desk clusters
	for xx in [-27.0, -23.0, -14.0]:
		for zz in [4.4, 7.6]:
			desk(Vector3(xx, y, zz), true, Vector3(0, 0, 1 if zz < 6 else -1))
			desk(Vector3(xx + 1.6, y, zz), true, Vector3(0, 0, 1 if zz < 6 else -1))
	plant(Vector3(-29.3, y, 9.3), 1.0)
	plant(Vector3(-10.7, y, 9.3), 1.0)
	for xx in [-25.0, -15.0]:
		light_panel(Vector3(xx, y + 3.58, 6), 6.0, 0.4)
	# manager office
	b.block(Vector3(-4, y, 4.3), Vector3(-1.5, y + 0.76, 5.0), "wood", true)
	b.block(Vector3(-3.0, y + 0.76, 4.6), Vector3(-2.4, y + 1.1, 4.62), "screen", false)
	chair(Vector3(-2.75, y, 5.5), Vector3(0, 0, -1), "leather")
	shelf(Vector3(-5.9, y, 2.3), Vector3(-5.5, y + 2.2, 5.7))
	plant(Vector3(-0.5, y, 5.5), 0.9)
	light_panel(Vector3(-3, y + 3.58, 4), 1.6, 0.4)
	# archive: cabinets
	for zz in [2.4, 3.3, 4.2, 5.1]:
		b.block(Vector3(0.2, y, zz), Vector3(0.8, y + 1.9, zz + 0.8), "metal", true)
	for xx in [1.5, 2.5, 3.5]:
		b.block(Vector3(xx, y, 5.3), Vector3(xx + 0.9, y + 1.9, 5.9), "metal", true)
	b.block(Vector3(9.2, y, 3.0), Vector3(9.9, y + 1.5, 5.2), "metal_dark", true)
	light_panel(Vector3(5, y + 3.58, 4), 2.0, 0.4)
	# gallery benches and plants
	bench(Vector3(-3, y, 7.0), true)
	bench(Vector3(3, y, 7.0), true)
	plant(Vector3(-9.3, y, 6.6), 0.9)
	plant(Vector3(5.8, y, 6.6), 0.9)
	# lounge
	sofa(Vector3(14.6, y, 7.5), 2.2, false, "leather")
	sofa(Vector3(12.6, y, 9.2), 2.0, true, "leather")
	coffee_table(Vector3(13.2, y, 7.6), 1.0, 1.0)
	plant(Vector3(15.4, y, 9.4), 1.0)
	light_panel(Vector3(13, y + 3.58, 6), 2.0, 0.4)
	# records room
	shelf(Vector3(-29.0, y, -9.8), Vector3(-17.0, y + 2.3, -9.3))
	shelf(Vector3(-29.0, y, -6.0), Vector3(-25.0, y + 2.0, -5.4))
	shelf(Vector3(-29.0, y, -3.4), Vector3(-25.0, y + 2.0, -2.8))
	locker_bank(Vector3(-16.4, y, -9.9), Vector3(-15.3, y + 2.1, -9.3), true, "wood")
	light_panel(Vector3(-22, y + 3.58, -5.5), 3.0, 0.4)
	# meeting room
	b.block(Vector3(-11, y, -6.5), Vector3(-4, y + 0.76, -4.5), "wood", true)
	for xx in [-10.0, -8.5, -7.0, -5.5]:
		chair(Vector3(xx, y, -4.0), Vector3(0, 0, -1), "leather")
		chair(Vector3(xx, y, -7.0), Vector3(0, 0, 1), "leather")
	b.block(Vector3(-14.85, y + 1.0, -7.5), Vector3(-14.8, y + 2.6, -3.5), "screen_dark", false)
	light_panel(Vector3(-7.5, y + 3.58, -5.5), 5.0, 0.4)
	# server room
	for xx in [1.0, 3.2, 5.4, 7.6]:
		server_rack(Vector3(xx, y, -8.6), Vector3(xx + 1.4, y + 2.1, -7.8))
		server_rack(Vector3(xx, y, -6.4), Vector3(xx + 1.4, y + 2.1, -5.6))
	b.block(Vector3(0.6, y, -1.9), Vector3(2.6, y + 0.76, -1.25), "white", true)
	b.block(Vector3(1.0, y + 0.76, -1.5), Vector3(2.2, y + 1.5, -1.44), "black", false)
	b.block(Vector3(1.05, y + 0.8, -1.52), Vector3(2.15, y + 1.46, -1.5), "screen_green", false)
	b.block(Vector3(3.0, y + 1.0, -9.85), Vector3(6.0, y + 2.6, -9.8), "screen_green", false)
	# red neon strips along the ceiling and down the racks
	for zz in [-7.0, -4.4]:
		b.block(Vector3(0.4, y + 3.45, zz - 0.04), Vector3(9.6, y + 3.52, zz + 0.04), "neon_red", false)
	b.block(Vector3(0.4, y + 3.45, -9.6), Vector3(0.48, y + 3.52, -1.4), "neon_red", false)
	b.block(Vector3(9.52, y + 3.45, -9.6), Vector3(9.6, y + 3.52, -1.4), "neon_red", false)
	# upper corridor lights
	for xx in [-24.0, -14.0, -4.0, 6.0]:
		light_panel(Vector3(xx, y + 3.58, 0.5), 1.6, 0.3)
	light_panel(Vector3(0, y + 3.58, 8), 6.0, 0.3)


func _furnish_outside() -> void:
	# plaza: trees, benches, lamps, planters, waiting car
	for p in [Vector3(-24, 0, 24), Vector3(-24, 0, 31), Vector3(-6, 0, 29), Vector3(4, 0, 33), Vector3(-34, 0, 27), Vector3(-36, 0, 12), Vector3(-36, 0, 0)]:
		tree(p, 4.8)
	bench(Vector3(-17, 0, 24.5), true)
	bench(Vector3(-8, 0, 31.5), true)
	for p in [Vector3(-28, 0, 22.5), Vector3(-15, 0, 36.8), Vector3(-2, 0, 36.8), Vector3(8, 0, 36.8), Vector3(36, 0, 20), Vector3(36, 0, 0), Vector3(36, 0, -16)]:
		street_lamp(p)
	car(Vector3(-20, 0, 42.5), true, "black")
	car(Vector3(4, 0, 42.5), true, "car_white")
	# entrance planters, flag poles
	for xx in [-6.0, 6.0]:
		b.block(Vector3(xx - 1.2, 0, 21.0), Vector3(xx + 1.2, 0.6, 22.2), "concrete", true)
		b.block(Vector3(xx - 1.1, 0.6, 21.1), Vector3(xx + 1.1, 0.9, 22.1), "plant_dark", false)
	# terrace: railing, planters, tables with umbrellas, heaters, string lights
	b.railing(true, 30.0, 10, 30, 0.05)
	b.railing(false, 30.0, 20, 25.5, 0.05)
	b.railing(false, 30.0, 29, 30, 0.05)
	b.block(Vector3(9.6, 0, 20.2), Vector3(10.4, 0.8, 22.0), "concrete", true)
	b.block(Vector3(9.6, 0, 26.0), Vector3(10.4, 0.8, 30.0), "concrete", true)
	b.block(Vector3(9.7, 0.8, 26.1), Vector3(10.3, 1.1, 29.9), "plant", false)
	for t in [Vector3(13.5, 0.05, 27.5), Vector3(17.5, 0.05, 28.2), Vector3(24, 0.05, 28.0), Vector3(16, 0.05, 22.6)]:
		round_table(t, false)
		b.cylinder(t + Vector3(0, 1.3, 0), 0.03, 2.6, "metal_dark", false)
		b.cone(t + Vector3(0, 2.55, 0), 1.3, 0.35, "fabric_beige")
		for k in 2:
			var dir := Vector3(1 if k == 0 else -1, 0, 0)
			chair(t + dir * 0.9, -dir, "wood_light")
	for xx in [12.0, 20.0, 28.0]:
		b.cylinder(Vector3(xx, 1.1, 29.4), 0.12, 2.2, "steel", true)
		b.cone(Vector3(xx, 2.3, 29.4), 0.35, 0.25, "steel")
	for i in 20:
		b.sphere(Vector3(10.5 + i * 1.0, 3.2 - sin(PI * (i % 10) / 10.0) * 0.35, 20.6), 0.06, "light_warm")
	# alley + loading dock: painted bay, truck with open rear doors, bins
	b.block(Vector3(30.3, 0.0, -12.5), Vector3(39.0, 0.03, -4.5), "concrete_dark", false)
	for i in 6:
		b.block(Vector3(30.4 + i * 1.4, 0.03, -12.4), Vector3(30.9 + i * 1.4, 0.04, -12.0), "hazard", false)
	b.block(Vector3(33.0, 0, -19.5), Vector3(38.5, 3.2, -12.2), "car_white", true)
	b.block(Vector3(33.4, 0.4, -12.22), Vector3(38.1, 3.0, -12.18), "black", false)
	b.block(Vector3(33.0, 0, -22.5), Vector3(38.5, 2.6, -19.5), "car_red", true)
	b.block(Vector3(33.3, 1.5, -22.52), Vector3(38.2, 2.4, -22.48), "glass", false)
	for p in [Vector3(31.5, 0, 2.0), Vector3(31.5, 0, 4.0)]:
		b.block(p, p + Vector3(1.2, 1.3, 1.6), "fabric_teal", true)
	# building sign band on the south facade
	b.block(Vector3(-10, 8.4, 19.9), Vector3(10, 9.4, 20.3), "black", false)


# =================================================================== decor
## Framed abstract art on a wall. normal: direction the picture faces (+-X or +-Z).
func art(c: Vector3, normal: Vector3, w: float, h: float, palette: Array) -> void:
	var along_x := absf(normal.z) > 0.5
	var depth := 0.04
	var fs := Vector3(w + 0.1, h + 0.1, depth) if along_x else Vector3(depth, h + 0.1, w + 0.1)
	b.box(c, fs, "black", false)
	var cs := Vector3(w, h, 0.01) if along_x else Vector3(0.01, h, w)
	b.box(c + normal * 0.022, cs, palette[0], false)
	# two abstract blocks
	var u := Vector3(1, 0, 0) if along_x else Vector3(0, 0, 1)
	var bs := Vector3(w * 0.38, h * 0.55, 0.01) if along_x else Vector3(0.01, h * 0.55, w * 0.38)
	b.box(c + normal * 0.03 - u * w * 0.17 + Vector3(0, h * 0.08, 0), bs, palette[1], false)
	var bs2 := Vector3(w * 0.22, h * 0.3, 0.01) if along_x else Vector3(0.01, h * 0.3, w * 0.22)
	b.box(c + normal * 0.035 + u * w * 0.22 - Vector3(0, h * 0.18, 0), bs2, palette[2], false)


func sconce(c: Vector3, normal: Vector3) -> void:
	var along_x := absf(normal.z) > 0.5
	b.box(c, Vector3(0.18, 0.28, 0.06) if along_x else Vector3(0.06, 0.28, 0.18), "gold", false)
	b.box(c + normal * 0.035, Vector3(0.12, 0.2, 0.01) if along_x else Vector3(0.01, 0.2, 0.12), "light_warm", false)


func _decor() -> void:
	var y := UP_Y
	var warm := ["plaster_warm", "car_red", "gold"]
	var cool := ["white", "fabric_teal", "black"]
	var earth := ["fabric_beige", "leather_tan", "carpet_blue"]
	# lobby / restaurant / conference
	art(Vector3(9.88, 2.1, 7.0), Vector3(-1, 0, 0), 2.6, 1.4, warm)
	art(Vector3(14.0, 2.0, 4.12), Vector3(0, 0, 1), 2.2, 1.3, earth)
	art(Vector3(19.5, 2.0, 4.12), Vector3(0, 0, 1), 2.2, 1.3, cool)
	art(Vector3(-20.0, 2.1, 4.12), Vector3(0, 0, 1), 3.0, 1.5, cool)
	art(Vector3(-14.5, 2.1, 4.12), Vector3(0, 0, 1), 1.8, 1.2, warm)
	# upper floor
	for xx in [-26.0, -12.5, 0.5]:
		art(Vector3(xx, y + 1.7, -0.88), Vector3(0, 0, 1), 1.6, 1.0, earth if int(xx) % 2 == 0 else cool)
	for xx in [-13.5, 7.5]:
		art(Vector3(xx, y + 1.7, 1.88), Vector3(0, 0, -1), 1.6, 1.0, warm)
	art(Vector3(-2.8, y + 1.8, 6.12), Vector3(0, 0, 1), 2.4, 1.2, cool)
	art(Vector3(3.2, y + 1.8, 6.12), Vector3(0, 0, 1), 2.4, 1.2, warm)
	art(Vector3(-0.12, y + 1.7, 4.0), Vector3(-1, 0, 0), 1.2, 0.9, earth)
	for xx in [-29.0, -18.0, -10.0, 2.0]:
		sconce(Vector3(xx, y + 2.2, -0.88), Vector3(0, 0, 1))
		sconce(Vector3(xx + 3.0, y + 2.2, 1.88), Vector3(0, 0, -1))
	b.block(Vector3(-29.5, y + 0.02, -0.2), Vector3(9.5, y + 0.03, 1.2), "carpet_red", false)
	# restaurant rug zones and lobby sconces
	for zz in [7.0, 17.0]:
		sconce(Vector3(-9.88, 2.4, zz), Vector3(1, 0, 0))
	for xx in [12.0, 17.0, 22.0, 27.0]:
		sconce(Vector3(xx, 2.4, 4.12), Vector3(0, 0, 1))


# =================================================================== zones
func _zones() -> void:
	var z := zones
	# outdoor
	z.add("plaza", "PUBLIC", Vector3(-46, -1, 20), Vector3(10, 10, 46), "amb_city", true)
	z.add("terrace", "PUBLIC", Vector3(10, -1, 20), Vector3(30, 10, 32), "amb_city", true)
	z.add("alley", "PUBLIC", Vector3(30, -1, -26), Vector3(46, 10, 46), "amb_city", true)
	z.add("back_lot", "PUBLIC", Vector3(-46, -1, -26), Vector3(30, 10, -10), "amb_city", true)
	z.add("garden", "PUBLIC", Vector3(-46, -1, -10), Vector3(-30, 10, 20), "amb_city", true)
	z.add("dock", "SERVICE", Vector3(30, -1, -14), Vector3(40, 10, -4), "amb_city", true)
	# ground floor
	var g0 := -1.0
	var g1 := 3.9
	z.add("lobby", "PUBLIC", Vector3(-10, g0, 4), Vector3(10, 9, 20), "amb_cafe")
	z.add("reception", "SERVICE", Vector3(-3, g0, 4), Vector3(3, g1, 9.0), "amb_cafe")
	z.add("restaurant", "EVENT", Vector3(10, g0, 4), Vector3(30, g1, 20), "amb_cafe")
	z.add("conference", "EVENT", Vector3(-30, g0, 4), Vector3(-10, g1, 20), "amb_room")
	z.add("kitchen", "SERVICE", Vector3(16, g0, -6), Vector3(30, g1, 4), "amb_kitchen")
	z.add("core", "SERVICE", Vector3(10, g0, -6), Vector3(16, g1, 4), "amb_hum")
	z.add("staff_room", "SERVICE", Vector3(-10, g0, -6), Vector3(0, g1, 4), "amb_room")
	z.add("tech_room", "TECH", Vector3(0, g0, -6), Vector3(10, g1, 4), "amb_hum")
	z.add("security_post", "SERVICE", Vector3(-30, g0, -6), Vector3(-10, g1, 4), "amb_room")
	z.add("service_corridor", "SERVICE", Vector3(-30, g0, -10), Vector3(30, g1, -6), "amb_hum")
	# upper floor
	var u0 := 3.9
	var u1 := 8.0
	z.add("office_corridor", "OFFICE", Vector3(-30, u0, -1), Vector3(10, u1, 2), "amb_room")
	z.add("open_office", "OFFICE", Vector3(-30, u0, 2), Vector3(-10, u1, 10), "amb_room")
	z.add("passage", "OFFICE", Vector3(-10, u0, 2), Vector3(-6, u1, 6), "amb_room")
	z.add("manager_office", "SECURE", Vector3(-6, u0, 2), Vector3(0, u1, 6), "amb_room")
	z.add("archive", "SECURE", Vector3(0, u0, 2), Vector3(10, u1, 6), "amb_room")
	z.add("gallery", "OFFICE", Vector3(-10, u0, 6), Vector3(10, u1, 10), "amb_cafe")
	z.add("lounge", "OFFICE", Vector3(10, u0, 2), Vector3(16, u1, 10), "amb_room")
	z.add("records", "OFFICE", Vector3(-30, u0, -10), Vector3(-15, u1, -1), "amb_room")
	z.add("meeting_room", "OFFICE", Vector3(-15, u0, -10), Vector3(0, u1, -1), "amb_room")
	z.add("server_room", "TECH", Vector3(0, u0, -10), Vector3(10, u1, -1), "amb_hum")
	z.add("upper_stairwell", "SERVICE", Vector3(10, u0, -10), Vector3(16, u1, 2), "amb_hum")
	# exits (checked by the mission)
	z.add("exit_street", "PUBLIC", Vector3(-30, -1, 37), Vector3(12, 6, 46), "amb_city", true)
	z.add("exit_dock", "SERVICE", Vector3(32.6, -1, -12.2), Vector3(38.8, 6, -10.0), "amb_city", true)


# =================================================================== waypoints
func _waypoints() -> void:
	var y := UP_Y
	var pts := {
		# outside
		"plaza_s": Vector3(-20, 0, 34), "plaza_c": Vector3(-12, 0, 27), "plaza_e": Vector3(0, 0, 25),
		"entrance_out": Vector3(0, 0, 22), "terrace_w": Vector3(12, 0.05, 23.5), "terrace_c": Vector3(19, 0.05, 25),
		"terrace_e": Vector3(27, 0.05, 26.5), "terrace_door_out": Vector3(23, 0.05, 21.4),
		"alley_s": Vector3(34, 0, 28), "alley_m": Vector3(34, 0, 8), "alley_n": Vector3(34, 0, -2.5),
		"dock": Vector3(34.8, 0, -9.5), "dock_door_out": Vector3(31.4, 0, -8.4), "dock_ramp": Vector3(34.6, 0, -6.0),
		# lobby
		"entrance_in": Vector3(0, 0, 18.2), "lobby_c": Vector3(0, 0, 13.5), "lobby_w": Vector3(-5.5, 0, 14.5),
		"lobby_e": Vector3(5.5, 0, 15.2), "lobby_nw": Vector3(-6.2, 0, 7.6), "reception_front": Vector3(0, 0, 10.7),
		"desk_front_e": Vector3(3.6, 0, 10.5), "desk_side": Vector3(3.6, 0, 8.4), "reception": Vector3(0, 0, 7.4),
		"board": Vector3(-3.0, 0, 17.2), "stairs_turn": Vector3(-6.6, 0, 19.3), "stairs_front": Vector3(-8.5, 0, 19.3),
		"stairs_bot": Vector3(-8.5, 0, 18.5), "stairs_top": Vector3(-8.5, y, 10.0), "elevator_g": Vector3(8.25, 0, 13.6),
		"staff_door_l": Vector3(-7.4, 0, 5.0), "conf_arch_e": Vector3(-8.6, 0, 6.75), "rest_arch_w": Vector3(8.8, 0, 15.75),
		# restaurant
		"rest_arch_e": Vector3(11.2, 0, 15.75), "rest_c": Vector3(20, 0, 12.5), "rest_t1": Vector3(15, 0, 16.1),
		"rest_t2": Vector3(20, 0, 16.9), "rest_t3": Vector3(25, 0, 14.9), "rest_t4": Vector3(15, 0, 9.1),
		"rest_t5": Vector3(21, 0, 9.6), "rest_bar": Vector3(27.2, 0, 10), "rest_kitchen_in": Vector3(24.7, 0, 5.4),
		"rest_terrace_in": Vector3(23, 0, 18.8), "rest_piano": Vector3(13.1, 0, 17.6),
		# kitchen
		"kit_door_n": Vector3(24.7, 0, 2.8), "kit_c": Vector3(26.3, 0, -1.0), "kit_stove": Vector3(19.5, 0, -4.3),
		"kit_door_s": Vector3(26.6, 0, -4.8), "kit_keys": Vector3(28.6, 0, 1.6),
		# service corridor
		"cor_e": Vector3(28.4, 0, -8.2), "cor_kit": Vector3(26.6, 0, -8.0), "cor_core": Vector3(11.1, 0, -8.0),
		"cor_tech": Vector3(4.6, 0, -8.0), "cor_staff": Vector3(-3.4, 0, -8.0), "cor_sec": Vector3(-19.4, 0, -8.0),
		"cor_w": Vector3(-27, 0, -8.0), "cor_dock_in": Vector3(29.2, 0, -8.4),
		# rooms
		"staff_in_n": Vector3(-7.4, 0, 2.9), "staff_c": Vector3(-5.5, 0, -1.5), "staff_lockers": Vector3(-8.5, 0, -2.0),
		"staff_in_s": Vector3(-3.4, 0, -4.8), "tech_in": Vector3(4.6, 0, -4.8), "tech_c": Vector3(5, 0, -0.5),
		"tech_bench": Vector3(5, 0, 2.3), "core_in": Vector3(11.1, 0, -4.8), "core_n": Vector3(11.0, 0, 3.3),
		"stairs2_front": Vector3(13.25, 0, 3.3), "stairs2_bot": Vector3(13.25, 0, 2.5), "stairs2_top": Vector3(13.25, y, -4.0),
		"sec_in": Vector3(-19.4, 0, -4.8), "sec_c": Vector3(-25.5, 0, -1.6), "sec_locker": Vector3(-14, 0, 2.7),
		# conference
		"conf_arch_w": Vector3(-11.4, 0, 6.75), "conf_side": Vector3(-12.5, 0, 12.25), "conf_c": Vector3(-19.5, 0, 12.25),
		"conf_front": Vector3(-23.4, 0, 12.25), "conf_stage": Vector3(-26.4, 0.3, 12.25),
		"conf_ramp_top": Vector3(-25.0, 0.3, 12.25), "conf_stage_n": Vector3(-25.6, 0.3, 13.5),
		"conf_seats": Vector3(-17.25, 0, 15.6), "conf_seats2": Vector3(-17.25, 0, 9.0),
		# upper
		"gal_stairs": Vector3(-8.5, y, 9.2), "gal_w": Vector3(-7.8, y, 8.0), "gal_c": Vector3(0, y, 8.3),
		"gal_e": Vector3(8.6, y, 8.0), "elevator_u": Vector3(8.25, y, 9.2), "lounge_w": Vector3(11.2, y, 8.0),
		"lounge_c": Vector3(13.0, y, 6.2), "lounge_door": Vector3(15.2, y, 3.0), "sw_e": Vector3(15.2, y, 0.5),
		"sw_land_e": Vector3(15.2, y, -6.5), "sw_land": Vector3(13.25, y, -6.5), "sw_w": Vector3(11.0, y, -6.5),
		"sw_door": Vector3(11.0, y, 0.6), "cor_u_e": Vector3(8.8, y, 0.6), "cor_u_45": Vector3(4.6, y, 0.5),
		"cor_u_mgr": Vector3(-3.0, y, 0.5), "cor_u_pass": Vector3(-8.0, y, 0.5), "cor_u_open": Vector3(-19.4, y, 0.5),
		"cor_u_rec": Vector3(-22.4, y, 0.5), "cor_u_w": Vector3(-27, y, 0.5), "passage": Vector3(-8.0, y, 4.0),
		"mgr_in": Vector3(-3.0, y, 3.0), "mgr_side": Vector3(-0.75, y, 3.4), "mgr_side2": Vector3(-0.75, y, 5.6),
		"mgr_desk": Vector3(-2.75, y, 5.6), "arch_in": Vector3(4.6, y, 3.0), "arch_c": Vector3(6.5, y, 4.0),
		"open_in": Vector3(-19.4, y, 3.1), "open_c": Vector3(-20, y, 6.0), "open_w": Vector3(-26.5, y, 6.0),
		"open_e": Vector3(-12.0, y, 6.0), "rec_in": Vector3(-22.4, y, -2.2), "rec_c": Vector3(-21, y, -5.3), "rec_e": Vector3(-16.5, y, -7.8),
		"meet_in": Vector3(-7.4, y, -2.2), "meet_c": Vector3(-7.5, y, -3.6), "meet_e": Vector3(-2.2, y, -3.6),
		# seats (NPC "sit" steps)
		"sofa_se_app": Vector3(7.3, 0, 17.95), "sofa_se_a": Vector3(6.1, 0, 18.45), "sofa_se_b": Vector3(4.9, 0, 18.45),
		"lounge_sofa_a": Vector3(14.45, y, 7.1), "lounge_sofa_b": Vector3(14.45, y, 7.9),
		"conf_chair_a": Vector3(-19.0, 0, 14.9), "conf_chair_b": Vector3(-19.0, 0, 16.3), "conf_chair_c": Vector3(-19.0, 0, 8.9),
		"rest_seat_t1": Vector3(14.125, 0, 16.83), "rest_seat_t2": Vector3(19.125, 0, 17.63),
		"rest_seat_t4": Vector3(15.875, 0, 8.37), "rest_seat_t5": Vector3(20.63, 0, 9.375),
		"srv_in": Vector3(4.6, y, -2.2), "srv_c": Vector3(5, y, -4.2), "srv_term": Vector3(1.6, y, -2.8),
	}
	for n in pts.keys():
		graph.add_point(n, pts[n])
	var edges := [
		["plaza_s", "plaza_c"], ["plaza_c", "plaza_e"], ["plaza_e", "entrance_out"], ["plaza_e", "terrace_w"],
		["terrace_w", "terrace_c"], ["terrace_c", "terrace_e"], ["terrace_c", "terrace_door_out"], ["terrace_e", "alley_s"],
		["alley_s", "alley_m"], ["alley_m", "alley_n"], ["alley_n", "dock_ramp"], ["dock_ramp", "dock"],
		["dock_ramp", "dock_door_out"],
		["entrance_out", "entrance_in"], ["entrance_in", "lobby_c"], ["entrance_in", "board"], ["board", "lobby_w"],
		["lobby_c", "lobby_w"], ["lobby_c", "lobby_e"], ["lobby_c", "reception_front"], ["lobby_c", "elevator_g"],
		["lobby_e", "elevator_g"], ["lobby_e", "rest_arch_w"], ["lobby_w", "lobby_nw"], ["lobby_nw", "conf_arch_e"],
		["lobby_nw", "staff_door_l"], ["reception_front", "desk_front_e"], ["desk_front_e", "desk_side"],
		["desk_side", "reception"], ["lobby_w", "stairs_turn"], ["entrance_in", "stairs_turn"],
		["stairs_turn", "stairs_front"], ["stairs_front", "stairs_bot"], ["stairs_bot", "stairs_top"],
		["rest_arch_w", "rest_arch_e"], ["rest_arch_e", "rest_t1"], ["rest_arch_e", "rest_c"], ["rest_arch_e", "rest_piano"],
		["rest_c", "rest_t1"], ["rest_c", "rest_t2"], ["rest_c", "rest_t3"], ["rest_c", "rest_t4"], ["rest_c", "rest_t5"],
		["rest_c", "rest_bar"], ["rest_c", "rest_kitchen_in"], ["rest_bar", "rest_kitchen_in"], ["rest_c", "rest_terrace_in"],
		["rest_t3", "rest_terrace_in"], ["rest_terrace_in", "terrace_door_out"],
		["rest_kitchen_in", "kit_door_n"], ["kit_door_n", "kit_c"], ["kit_c", "kit_stove"], ["kit_c", "kit_door_s"],
		["kit_c", "kit_keys"], ["kit_door_s", "cor_kit"],
		["cor_w", "cor_sec"], ["cor_sec", "cor_staff"], ["cor_staff", "cor_tech"], ["cor_tech", "cor_core"],
		["cor_core", "cor_kit"], ["cor_kit", "cor_e"], ["cor_e", "cor_dock_in"], ["cor_dock_in", "dock_door_out"],
		["staff_door_l", "staff_in_n"], ["staff_in_n", "staff_c"], ["staff_c", "staff_lockers"], ["staff_c", "staff_in_s"],
		["staff_in_s", "cor_staff"], ["cor_tech", "tech_in"], ["tech_in", "tech_c"], ["tech_c", "tech_bench"],
		["cor_core", "core_in"], ["core_in", "core_n"], ["core_n", "stairs2_front"], ["stairs2_front", "stairs2_bot"],
		["stairs2_bot", "stairs2_top"], ["cor_sec", "sec_in"], ["sec_in", "sec_c"], ["sec_in", "sec_locker"],
		["conf_arch_e", "conf_arch_w"], ["conf_arch_w", "conf_side"], ["conf_side", "conf_c"], ["conf_c", "conf_front"],
		["conf_front", "conf_ramp_top"], ["conf_ramp_top", "conf_stage_n"], ["conf_stage_n", "conf_stage"], ["conf_c", "conf_seats"], ["conf_c", "conf_seats2"],
		["stairs_top", "gal_stairs"], ["gal_stairs", "gal_w"], ["gal_w", "gal_c"], ["gal_c", "gal_e"],
		["gal_e", "elevator_u"], ["gal_e", "lounge_w"], ["lounge_w", "lounge_c"], ["lounge_c", "lounge_door"],
		["lounge_door", "sw_e"], ["sw_e", "sw_land_e"], ["sw_land_e", "sw_land"], ["sw_land", "stairs2_top"],
		["sw_land", "sw_w"], ["sw_w", "sw_door"], ["sw_door", "cor_u_e"], ["cor_u_e", "cor_u_45"],
		["cor_u_45", "cor_u_mgr"], ["cor_u_mgr", "cor_u_pass"], ["cor_u_pass", "cor_u_open"], ["cor_u_open", "cor_u_rec"],
		["cor_u_rec", "cor_u_w"], ["gal_w", "passage"], ["passage", "cor_u_pass"], ["cor_u_mgr", "mgr_in"],
		["mgr_in", "mgr_side"], ["mgr_side", "mgr_side2"], ["mgr_side2", "mgr_desk"], ["cor_u_45", "arch_in"],
		["arch_in", "arch_c"], ["cor_u_45", "srv_in"], ["srv_in", "srv_c"], ["srv_in", "srv_term"],
		["cor_u_open", "open_in"], ["open_in", "open_c"], ["open_c", "open_w"], ["open_c", "open_e"],
		["lobby_e", "sofa_se_app"], ["sofa_se_app", "sofa_se_a"], ["sofa_se_a", "sofa_se_b"],
		["lounge_c", "lounge_sofa_a"], ["lounge_sofa_a", "lounge_sofa_b"],
		["conf_seats", "conf_chair_a"], ["conf_seats", "conf_chair_b"], ["conf_seats2", "conf_chair_c"],
		["rest_t1", "rest_seat_t1"], ["rest_t2", "rest_seat_t2"], ["rest_t4", "rest_seat_t4"], ["rest_t5", "rest_seat_t5"],
		["cor_u_rec", "rec_in"], ["rec_in", "rec_c"], ["rec_c", "rec_e"], ["cor_u_pass", "meet_in"], ["meet_in", "meet_c"], ["meet_c", "meet_e"],
	]
	for e in edges:
		graph.connect_points(e[0], e[1])


# =================================================================== doors
func _door(id: String, center: Vector3, w: float, along_x: bool, lock: String = "", glass: bool = false, dbl: bool = false, h: float = 2.5) -> Door:
	var d := Door.new()
	d.name = "Door_" + id
	d.interact_id = "door_" + id
	d.position = center
	var m := b.mat("glass") if glass else b.mat("wood")
	if not glass and lock != "":
		m = b.mat("metal")
	d.setup(w, h, along_x, lock, glass, dbl, m, b.mat("metal_dark"))
	root.add_child(d)
	doors[id] = d
	return d


func _doors() -> void:
	var y := UP_Y
	_door("main", Vector3(0, 0, 20), 4.0, true, "", true, true, 3.0)
	_door("terrace", Vector3(23, 0, 20), 2.0, true, "", true, true, 2.6)
	_door("staff_lobby", Vector3(-7.4, 0, 4), 1.2, true)
	_door("rest_kitchen", Vector3(24.7, 0, 4), 1.4, true)
	_door("sec", Vector3(-19.4, 0, -6), 1.2, true)
	_door("staff_cor", Vector3(-3.4, 0, -6), 1.2, true)
	_door("tech", Vector3(4.6, 0, -6), 1.2, true, "tech")
	_door("core", Vector3(11.1, 0, -6), 1.2, true)
	_door("kitchen_cor", Vector3(26.6, 0, -6), 1.2, true)
	_door("dock", Vector3(30, 0, -8.4), 1.2, false)
	_door("records", Vector3(-22.4, y, -1), 1.2, true)
	_door("meeting", Vector3(-7.4, y, -1), 1.2, true, "", true)
	_door("server", Vector3(4.6, y, -1), 1.2, true, "tech")
	_door("open_office", Vector3(-19.4, y, 2), 1.2, true, "", true)
	_door("manager", Vector3(-3.0, y, 2), 1.2, true)
	_door("archive", Vector3(4.6, y, 2), 1.2, true, "archive")
	_door("lounge_sw", Vector3(15.2, y, 2), 1.2, true)
	_door("upper_sw", Vector3(10, y, 0.6), 1.2, false)


# =================================================================== interactables
func _pick_visual(kind: String) -> Node3D:
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	match kind:
		"card":
			bm.size = Vector3(0.09, 0.006, 0.055)
			mi.material_override = b.mat("white")
		"card_gold":
			bm.size = Vector3(0.09, 0.006, 0.055)
			mi.material_override = b.mat("gold")
		"key":
			bm.size = Vector3(0.03, 0.01, 0.09)
			mi.material_override = b.mat("steel")
		"paper":
			bm.size = Vector3(0.22, 0.004, 0.3)
			mi.material_override = b.mat("white")
		"folder":
			bm.size = Vector3(0.25, 0.03, 0.33)
			mi.material_override = b.mat("car_red")
		"invite":
			bm.size = Vector3(0.16, 0.004, 0.11)
			mi.material_override = b.mat("gold")
	mi.mesh = bm
	n.add_child(mi)
	return n


## Per-map atmosphere (see Game._apply_atmosphere). ALTAIR CENTER keeps the default sunset.
func atmosphere() -> Dictionary:
	return {"music": "music_lounge"}


## Visuals for mission story props (StoryProp): built from boxes and cylinders.
func prop_visual(kind: String) -> Node3D:
	var n := Node3D.new()
	var add := func(size: Vector3, pos: Vector3, mat: String, cyl: bool = false) -> void:
		var mi := MeshInstance3D.new()
		if cyl:
			var cm := CylinderMesh.new()
			cm.top_radius = size.x
			cm.bottom_radius = size.x
			cm.height = size.y
			cm.radial_segments = 10
			mi.mesh = cm
		else:
			var bm := BoxMesh.new()
			bm.size = size
			mi.mesh = bm
		mi.material_override = b.mat(mat)
		mi.position = pos
		n.add_child(mi)
	match kind:
		"panel":
			add.call(Vector3(0.6, 0.9, 0.18), Vector3(0, 1.35, 0), "metal")
			add.call(Vector3(0.5, 0.08, 0.02), Vector3(0, 1.62, 0.1), "hazard")
			add.call(Vector3(0.08, 0.12, 0.04), Vector3(0.15, 1.3, 0.11), "car_red")
		"valve":
			add.call(Vector3(0.06, 1.4, 0.0), Vector3(0, 0.7, 0), "metal_dark", true)
			add.call(Vector3(0.16, 0.03, 0.0), Vector3(0, 1.1, 0.12), "car_red", true)
		"crate":
			add.call(Vector3(1.2, 1.0, 1.0), Vector3(0, 0.5, 0), "wood_light")
		"phone":
			add.call(Vector3(0.2, 0.08, 0.16), Vector3(0, 0.8, 0), "black")
		"bottle":
			add.call(Vector3(0.04, 0.3, 0.0), Vector3(0, 0.95, 0), "glass", true)
		"laptop":
			add.call(Vector3(0.34, 0.02, 0.24), Vector3(0, 0.77, 0), "black")
			add.call(Vector3(0.34, 0.22, 0.02), Vector3(0, 0.88, -0.12), "screen")
		"lever":
			add.call(Vector3(0.3, 0.5, 0.15), Vector3(0, 1.1, 0), "metal_dark")
			add.call(Vector3(0.04, 0.4, 0.04), Vector3(0, 1.4, 0.1), "hazard")
		"radio":
			add.call(Vector3(0.3, 0.2, 0.15), Vector3(0, 0.85, 0), "metal_dark")
			add.call(Vector3(0.01, 0.3, 0.01), Vector3(0.1, 1.05, 0), "black")
		_:
			add.call(Vector3(0.4, 0.3, 0.3), Vector3(0, 0.8, 0), "metal")
	return n


func _pickup(item_id: String, pos: Vector3, kind: String, restricted: bool, snd: String = "pickup") -> Pickup:
	var p := Pickup.new()
	p.name = "Pickup_" + item_id
	p.position = pos
	p.setup(item_id, _pick_visual(kind), restricted, snd)
	root.add_child(p)
	interactables.append(p)
	return p


func _interactables() -> void:
	var y := UP_Y
	# items
	_pickup("guest_pass", Vector3(13.5, 0.8, 27.5), "invite", false, "paper")
	_pickup("staff_keycard", Vector3(1.6, 0.92, 4.5), "card", true)
	_pickup("tech_key", Vector3(29.8, 1.45, 1.6), "key", true)
	_pickup("manager_keycard", Vector3(-1.9, y + 0.79, 4.55), "card_gold", true)
	_pickup("floor_plan", Vector3(5.0, 0.92, 3.4), "paper", true, "paper")
	_pickup("document", Vector3(9.55, y + 1.52, 4.1), "folder", true, "paper")
	# lockers / outfits
	var lockers := [
		["waiter", Vector3(-9.3, 0, -2.0)],
		["technician", Vector3(9.2, 0, 2.0)],
		["security", Vector3(-14.0, 0, 3.3)],
		["administrator", Vector3(-15.85, y, -9.2)],
	]
	for l in lockers:
		var lk := Locker.new()
		lk.name = "Locker_" + l[0]
		lk.position = l[1]
		lk.setup(l[0])
		root.add_child(lk)
		interactables.append(lk)
	# terminals
	var t1 := Terminal.new()
	t1.name = "Terminal_confirm"
	t1.position = Vector3(1.6, y, -1.7)
	t1.setup("confirm")
	root.add_child(t1)
	interactables.append(t1)
	var t2 := Terminal.new()
	t2.name = "Terminal_email"
	t2.position = Vector3(-14.0, y, 4.4)
	t2.setup("email")
	root.add_child(t2)
	interactables.append(t2)
	var t3 := Terminal.new()
	t3.name = "Terminal_cctv"
	t3.position = Vector3(-26.0, 0, -0.45)
	t3.setup("cctv")
	root.add_child(t3)
	interactables.append(t3)
	# keypad by the archive door
	var kp := Keypad.new()
	kp.name = "Keypad_archive"
	kp.position = Vector3(5.55, y + 1.25, 1.85)
	kp.setup(doors["archive"])
	root.add_child(kp)
	interactables.append(kp)
	var kpm := MeshInstance3D.new()
	var kbm := BoxMesh.new()
	kbm.size = Vector3(0.12, 0.18, 0.03)
	kpm.mesh = kbm
	kpm.material_override = b.mat("screen_dark")
	kp.add_child(kpm)
	# schedule board
	var ib := InfoBoard.new()
	ib.name = "InfoBoard"
	ib.position = Vector3(-3.0, 0, 16.4)
	ib.setup()
	root.add_child(ib)
	interactables.append(ib)
	# elevator panels
	var e0 := ElevatorPanel.new()
	e0.name = "Elevator_0"
	e0.position = Vector3(9.4, 0, 13.0)
	e0.setup(0)
	root.add_child(e0)
	interactables.append(e0)
	var e1 := ElevatorPanel.new()
	e1.name = "Elevator_1"
	e1.position = Vector3(9.4, y, 9.85)
	e1.setup(1)
	root.add_child(e1)
	interactables.append(e1)
	for e in [e0, e1]:
		var pm := MeshInstance3D.new()
		var pbm := BoxMesh.new()
		pbm.size = Vector3(0.12, 0.25, 0.04)
		pm.mesh = pbm
		pm.material_override = b.mat("steel")
		pm.position = Vector3(0, 1.2, 0)
		e.add_child(pm)


# =================================================================== lights
func _omni(p: Vector3, energy: float, rng: float, col: Color = Color(1.0, 0.9, 0.78)) -> void:
	var l := OmniLight3D.new()
	l.position = p
	l.light_energy = energy
	l.omni_range = rng
	l.light_color = col
	l.shadow_enabled = false
	l.omni_attenuation = 1.2
	l.distance_fade_enabled = true
	l.distance_fade_begin = 45.0
	l.distance_fade_length = 10.0
	root.add_child(l)
	lights.append(l)


func _lights() -> void:
	var warm := Color(1.0, 0.82, 0.62)
	var neutral := Color(1.0, 0.93, 0.85)
	var cool := Color(0.82, 0.9, 1.0)
	var y := UP_Y
	# lobby + atrium
	_omni(Vector3(0, 3.6, 7.0), 1.0, 8.0, neutral)
	_omni(Vector3(0, 6.0, 15.0), 1.5, 12.0, warm)
	_omni(Vector3(-6, 3.6, 16.0), 1.0, 7.0, warm)
	_omni(Vector3(6, 3.6, 17.0), 1.0, 7.0, warm)
	# restaurant
	_omni(Vector3(15, 3.3, 12), 1.8, 10.0, warm)
	_omni(Vector3(24, 3.3, 12), 1.8, 10.0, warm)
	_omni(Vector3(28.5, 2.2, 10), 0.8, 5.0, Color(1.0, 0.7, 0.45))
	# conference
	_omni(Vector3(-18, 3.5, 12), 1.6, 11.0, neutral)
	_omni(Vector3(-27, 3.0, 12), 1.0, 6.0, cool)
	# service
	_omni(Vector3(23, 3.5, -1), 1.4, 9.0, cool)
	_omni(Vector3(13, 3.5, -1), 0.9, 7.0, neutral)
	_omni(Vector3(-5, 3.5, -1), 1.2, 7.0, neutral)
	_omni(Vector3(5, 3.5, -1), 1.0, 7.0, cool)
	_omni(Vector3(-20, 3.5, -1), 1.2, 9.0, neutral)
	for xx in [-20.0, 0.0, 20.0]:
		_omni(Vector3(xx, 3.5, -8), 1.0, 9.0, cool)
	# upper
	_omni(Vector3(-20, y + 3.2, 6), 1.5, 10.0, neutral)
	_omni(Vector3(-3, y + 3.2, 4), 1.0, 5.5, warm)
	_omni(Vector3(5, y + 3.2, 4), 0.9, 6.0, neutral)
	_omni(Vector3(0, y + 3.2, 8), 1.2, 9.0, warm)
	_omni(Vector3(13, y + 3.2, 6), 1.0, 6.5, warm)
	_omni(Vector3(-15, y + 3.2, 0.5), 1.0, 10.0, neutral)
	_omni(Vector3(3, y + 3.2, 0.5), 1.0, 8.0, neutral)
	_omni(Vector3(-22, y + 3.2, -5.5), 1.0, 8.0, neutral)
	_omni(Vector3(-7.5, y + 3.2, -5.5), 1.0, 8.0, warm)
	_omni(Vector3(5, y + 3.2, -5), 1.6, 8.0, Color(1.0, 0.12, 0.08))
	_omni(Vector3(1.6, y + 1.3, -2.2), 0.6, 3.0, Color(0.4, 1.0, 0.3))
	_omni(Vector3(13, y + 3.2, -5), 0.8, 7.0, neutral)
	# outside
	_omni(Vector3(0, 3.0, 22.5), 1.2, 7.0, warm)
	_omni(Vector3(20, 2.8, 24), 1.4, 10.0, Color(1.0, 0.72, 0.42))
	for p in [Vector3(-15, 4.2, 36.8), Vector3(-2, 4.2, 36.8), Vector3(36, 4.2, 0), Vector3(36, 4.2, -16)]:
		_omni(p, 1.4, 10.0, Color(1.0, 0.78, 0.5))


func _signs() -> void:
	var font: FontFile = load("res://assets/fonts/Montserrat-ExtraBold.ttf")
	var add := func(text: String, pos: Vector3, rot_y: float, size: int, col: Color) -> void:
		var l := Label3D.new()
		l.text = text
		l.font = font
		l.font_size = size
		l.pixel_size = 0.004
		l.modulate = col
		l.outline_size = 0
		l.position = pos
		l.rotation.y = rot_y
		l.double_sided = false
		root.add_child(l)
	add.call("ALTAIR CENTER", Vector3(0, 8.9, 20.32), 0.0, 120, Color(0.98, 0.9, 0.7))
	add.call("ALTAIR", Vector3(0, 2.6, 4.25), 0.0, 90, Color(0.85, 0.7, 0.4))
	add.call(Loc.t("sign_reception"), Vector3(0, 1.32, 9.87), 0.0, 40, Color(0.2, 0.2, 0.22))
	add.call(Loc.t("sign_restaurant"), Vector3(9.88, 3.4, 15.75), -PI * 0.5, 48, Color(0.95, 0.85, 0.65))
	add.call(Loc.t("sign_conference"), Vector3(-9.88, 3.4, 6.75), PI * 0.5, 48, Color(0.95, 0.85, 0.65))
	add.call(Loc.t("sign_staff_only"), Vector3(-7.4, 2.75, 4.12), 0.0, 28, Color(0.9, 0.3, 0.25))
	add.call(Loc.t("sign_tech"), Vector3(4.6, 2.75, -5.88), 0.0, 26, Color(0.9, 0.6, 0.2))
	add.call(Loc.t("sign_archive"), Vector3(4.6, UP_Y + 2.75, 2.12), 0.0, 28, Color(0.9, 0.85, 0.75))
	add.call(Loc.t("sign_server"), Vector3(4.6, UP_Y + 2.75, -0.88), 0.0, 26, Color(0.6, 0.8, 1.0))
	add.call(Loc.t("sign_office"), Vector3(-8.5, UP_Y + 2.9, 9.95), PI, 32, Color(0.9, 0.85, 0.75))
	add.call(Loc.t("sign_event"), Vector3(-29.7, 3.2, 12.25), PI * 0.5, 64, Color(1, 1, 1))
	add.call(Loc.t("sign_dock"), Vector3(30.18, 2.8, -8.4), PI * 0.5, 30, Color(0.9, 0.6, 0.2))


# =================================================================== queries
func is_outdoors(p: Vector3) -> bool:
	return bool(zones.zone_at(p).get("outdoor", false))
