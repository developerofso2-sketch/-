class_name TowerLevel
extends ComplexLevel
## Mission 3 "Monolith" — a 60 m glass skyscraper on a sunny, windy day.
## Ground (y = 0): plaza with a fountain and taxi rank, lobby with security gates, the
## elevator hall, security post, plant room, loading dock and the parking ramp.
## Floor 14 (y = 48): open-plan offices, meeting rooms, break room, server core, and a
## glass skybridge east to the "Monolith-2" construction site (same height): an open
## concrete slab with columns, scaffolding, a crane mast and the workers' hoist (exit).
## Floor 15 (y = 52.2): executive lounge, the glass boardroom on the east facade and
## Rostov's office. Roof (y = 56.4): terrace with heaters, a catering bar and a helipad.
## From the construction slab there is a clear line of sight to the boardroom and roof.

const F14 := 48.0
const F15 := 52.2
const ROOF := 56.4


func build(parent: Node3D, q: int = 1) -> void:
	root = parent
	quality = q
	up_y = F14
	b = LevelBuilder.new(parent, q)
	_t_ground()
	_t_lobby()
	_t_floor14()
	_t_floor15()
	_t_roof()
	_t_construction()
	_t_exterior()
	_t_zones()
	_t_waypoints()
	_t_doors()
	_t_interactables()
	_t_lights()
	_t_signs()
	flee_points = ["plaza_w", "plaza_e", "street_w", "dock_out"]
	spawn = Vector3(-6, 0.05, 36)
	spawn_yaw = 0.0
	elevator_ground = Vector3(0, 0, -6.6)
	elevator_upper = Vector3(0, F14, -6.6)
	elevator_car = Node3D.new()
	elevator_car.name = "ElevatorCar"
	root.add_child(elevator_car)
	nav_points = [
		{"pos": Vector3(0, 0, -6.6), "kind": "elevator"}, {"pos": Vector3(0, F14, -6.6), "kind": "elevator"},
		{"pos": Vector3(7, F14, -9.6), "kind": "stairs"}, {"pos": Vector3(7, F15, -15.6), "kind": "stairs"},
		{"pos": Vector3(-9, F15, -9.6), "kind": "stairs"}, {"pos": Vector3(-9, ROOF, -15.6), "kind": "stairs"},
	]
	b.commit()


func atmosphere() -> Dictionary:
	return {
		"sky_top": Color(0.18, 0.38, 0.72), "sky_horizon": Color(0.72, 0.82, 0.92), "ground": Color(0.35, 0.36, 0.38),
		"sun_rot": Vector3(-52, -35, 0), "sun_color": Color(1.0, 0.97, 0.9), "sun_energy": 1.6, "sun_disc": 3.0,
		"ambient": Color(0.7, 0.75, 0.85), "ambient_energy": 0.7, "fog": Color(0.7, 0.78, 0.88), "fog_density": 0.0022,
		"exposure": 0.95, "glow": 0.4, "music": "music_lounge", "music_zones": {"exec_lounge": -14.0, "roof": -12.0},
	}


# ------------------------------------------------------------------ geometry
func _t_ground() -> void:
	b.block(Vector3(-70, -0.6, -60), Vector3(80, 0.0, 70), "asphalt", true)
	b.block(Vector3(-40, 0.0, 18), Vector3(40, 0.03, 40), "paving", false)
	b.block(Vector3(18, 0.0, -30), Vector3(40, 0.03, 18), "concrete", false)
	# fountain
	b.cylinder(Vector3(0, 0.3, 28), 4.0, 0.6, "concrete", true)
	b.cylinder(Vector3(0, 0.55, 28), 3.6, 0.1, "water", false)
	b.cylinder(Vector3(0, 1.2, 28), 0.5, 1.4, "concrete", false)
	for p in [Vector3(-14, 0, 30), Vector3(14, 0, 30), Vector3(-24, 0, 24), Vector3(24, 0, 24)]:
		tree(p, 5.5)
	for x in [-30.0, -12.0, 12.0, 30.0]:
		street_lamp(Vector3(x, 0, 41))
	for x in [-8.0, 8.0]:
		bench(Vector3(x, 0, 34), true)
	car(Vector3(-30, 0, 45), true, "hazard")
	car(Vector3(-22, 0, 45), true, "black")
	car(Vector3(16, 0, 48), true, "car_white")


func _t_lobby() -> void:
	var H := 6.0
	b.block(Vector3(-18, 0, -18), Vector3(18, 0.02, 18), "marble", false)
	b.glass_wall(true, 18.0, -18, 18, 0, H, [[-3.0, 3.0]], 3.2, 3.0)
	b.wall_x(-18.0, -18, 18, 0, H, "concrete_dark", [], 2.5, 0.3)
	b.wall_z(-18.0, -18, 18, 0, H, "concrete_dark", [], 2.5, 0.3)
	b.wall_z(18.0, -18, 18, 0, H, "concrete_dark", [[-12.0, -9.0]], 3.0, 0.3)
	# security line: turnstiles between the public lobby and the elevator hall
	b.wall_x(2.0, -18, 18, 0, H, "stone_dark", [[-2.0, 2.0], [-13.6, -12.4], [12.4, 13.6]], 2.6)
	for x in [-1.5, -0.5, 0.5, 1.5]:
		b.block(Vector3(x - 0.08, 0, 1.6), Vector3(x + 0.08, 1.0, 2.4), "chrome", false)
	# elevator hall walls and the shaft
	b.wall_z(-8.0, -18, 2, 0, H, "stone_dark", [[-6.0, -4.8]])
	b.wall_z(8.0, -18, 2, 0, H, "stone_dark", [[-6.0, -4.8]])
	b.block(Vector3(-4, 0, -12), Vector3(4, 6, -8), "metal_dark", true)
	for x in [-2.0, 2.0]:
		b.block(Vector3(x - 0.9, 0, -8.02), Vector3(x + 0.9, 2.6, -7.96), "steel", false)
	# reception
	b.block(Vector3(-6, 0, 8.4), Vector3(6, 1.1, 9.2), "woodfloor_dark", true)
	b.block(Vector3(-6.05, 1.1, 8.35), Vector3(6.05, 1.16, 9.25), "marble", false)
	b.block(Vector3(-5, 1.2, 4.0), Vector3(5, 4.5, 4.1), "woodfloor", false)
	for c in [Vector3(-12, 0, 13), Vector3(12, 0, 13)]:
		sofa(c, 2.6, true, "leather")
		coffee_table(c + Vector3(0, 0, -1.2), 1.2, 0.7)
	for p in [Vector3(-17, 0, 17), Vector3(17, 0, 17), Vector3(-17, 0, 3), Vector3(17, 0, 3)]:
		plant(p, 1.3)
	# security post (east) and plant room (west)
	b.block(Vector3(16.6, 0, -16), Vector3(17.6, 0.76, -10), "white", true)
	b.block(Vector3(17.85, 1.2, -16), Vector3(17.95, 3.0, -10), "black", false)
	for zz in [-15.6, -13.8, -12.0]:
		b.block(Vector3(17.83, 1.3, zz), Vector3(17.85, 2.2, zz + 1.6), "screen_dark", false)
	locker_bank(Vector3(8.2, 0, -17.8), Vector3(12, 2.0, -17.3), true, "metal_dark")
	for i in 3:
		b.block(Vector3(-17 + i * 3, 0, -17), Vector3(-15 + i * 3, 2.2, -14), "metalplates", true)
	locker_bank(Vector3(-12, 0, 1.4), Vector3(-9, 2.0, 1.9), true)
	# ceiling
	b.block(Vector3(-18, 6.0, -18), Vector3(18, 6.3, 18), "ceiling")
	for x in [-10.0, 0.0, 10.0]:
		light_panel(Vector3(x, 5.98, 10), 3.0, 0.6)


func _office_floor_shell(y: float, H: float, east_gaps: Array) -> void:
	b.wall_x(-18.0, -18, 18, y, H, "concrete_dark", [], 2.5, 0.3)
	b.glass_wall(true, 18.0, -18, 18, y, H, [], 2.6, 3.0)
	b.glass_wall(false, -18.0, -18, 18, y, H, [], 2.6, 3.0)
	b.glass_wall(false, 18.0, -18, 18, y, H, east_gaps, 2.6, 3.0)
	b.block(Vector3(-18, y + H, -18), Vector3(18, y + H + 0.2, 18), "ceiling")


func _t_floor14() -> void:
	var y := F14
	var H := 4.0
	# slab (walkable) with the stair hole to floor 15 in the core
	b.block(Vector3(-18, y - 0.3, -18), Vector3(18, y, 18), "concrete_dark", true)
	b.block(Vector3(-18, y, -6), Vector3(18, y + 0.02, 18), "carpet_gray", false)
	b.block(Vector3(-18, y, -18), Vector3(4, y + 0.02, -6), "carpet_blue", false)
	b.wall_x(-18.0, -18, 18, y, H, "concrete_dark", [], 2.5, 0.3)
	b.glass_wall(true, 18.0, -18, 18, y, H, [], 2.6, 3.0)
	b.glass_wall(false, -18.0, -18, 18, y, H, [], 2.6, 3.0)
	b.glass_wall(false, 18.0, -18, 18, y, H, [[-1.6, 1.6]], 2.6, 3.0)
	# core: elevator shaft + stair to 15
	b.block(Vector3(-4, y, -12), Vector3(4, y + H, -8), "metal_dark", true)
	for x in [-2.0, 2.0]:
		b.block(Vector3(x - 0.9, y, -8.02), Vector3(x + 0.9, y + 2.6, -7.96), "steel", false)
	b.wall_z(4.0, -18, -6, y, H, "plaster", [[-8.6, -7.4]])
	b.wall_z(10.0, -18, -6, y, H, "plaster", [])
	b.wall_x(-6.0, 4, 10, y, H, "plaster", [])
	b.stairs_z(6.0, 8.0, -9.0, -15.0, y, F15 - y, 21, "concrete_dark")
	b.railing(false, 5.95, -15.0, -9.0, y)
	# meeting rooms west, glass fronts
	b.glass_wall(true, -6.0, -18, -4, y, H, [[-9.0, -7.6]], 2.4, 2.0)
	b.wall_z(-10.0, -18, -6, y, H, "plaster", [[-11.0, -9.8]])
	b.glass_wall(false, -4.0, -18, -12, y, H, [], 2.4, 2.0)
	# break room south-east
	b.wall_x(6.0, 10, 18, y, H, "plaster_warm", [[11.0, 12.2]])
	b.wall_z(10.0, 6, 18, y, H, "plaster_warm", [])
	b.block(Vector3(16.8, y, 7), Vector3(17.8, y + 0.92, 16), "white", true)
	round_table(Vector3(13, y, 12), false)
	# open office: desk rows
	for row in 3:
		for col in 4:
			desk(Vector3(-14 + col * 5.0, y, 0.5 + row * 5.0), true, Vector3(0, 0, -1))
	for p in [Vector3(-17, y, 17), Vector3(8.5, y, 17), Vector3(-17, y, -4.6)]:
		plant(p, 1.1)
	# ceilings and the slab above (floor 15) with its stair holes
	b.block(Vector3(-18, F15 - 0.3, -18), Vector3(6, F15, 18), "concrete_dark", true)
	b.block(Vector3(8, F15 - 0.3, -18), Vector3(18, F15, 18), "concrete_dark", true)
	b.block(Vector3(6, F15 - 0.3, -9), Vector3(8, F15, 18), "concrete_dark", true)
	b.block(Vector3(6, F15 - 0.3, -18), Vector3(8, F15, -15), "concrete_dark", true)
	for x in [-12.0, -2.0, 12.0]:
		for z in [2.0, 12.0]:
			light_panel(Vector3(x, F15 - 0.32, z), 2.4, 0.5)


func _t_floor15() -> void:
	var y := F15
	var H := 4.0
	b.block(Vector3(-18, y, -6), Vector3(6, y + 0.02, 18), "woodfloor", false)
	b.block(Vector3(6, y, -6), Vector3(18, y + 0.02, 18), "carpet_red", false)
	b.wall_x(-18.0, -18, 18, y, H, "concrete_dark", [], 2.5, 0.3)
	b.glass_wall(true, 18.0, -18, 18, y, H, [], 2.6, 3.0)
	b.glass_wall(false, -18.0, -18, 18, y, H, [], 2.6, 3.0)
	b.glass_wall(false, 18.0, -18, 18, y, H, [], 2.6, 3.0)
	b.railing(true, -9.0, 6.0, 8.0, y)
	b.railing(false, 8.05, -15.0, -9.0, y)
	b.railing(false, 5.95, -15.0, -9.0, y)
	# core walls
	b.wall_x(-6.0, -18, 18, y, H, "stone_dark", [[-2.0, 2.0], [7.4, 8.6], [-9.6, -8.4]], 2.8)
	b.block(Vector3(-4, y, -12), Vector3(4, y + H, -8), "metal_dark", true)
	# boardroom (glass to the east facade) and Rostov's office
	b.glass_wall(false, 6.0, -6, 10, y, H, [[1.0, 2.4]], 2.5, 2.0)
	b.wall_x(10.0, 6, 18, y, H, "woodfloor_dark", [[8.0, 9.2]])
	b.wall_z(6.0, 10, 18, y, H, "woodfloor_dark", [])
	b.block(Vector3(9, y, -1.2), Vector3(15, y + 0.76, 4.6), "woodfloor_dark", true)
	for k in 4:
		chair(Vector3(8.2, y, -0.6 + k * 1.5), Vector3(1, 0, 0), "leather")
		chair(Vector3(15.8, y, -0.6 + k * 1.5), Vector3(-1, 0, 0), "leather")
	b.block(Vector3(6.3, y + 1.0, -5.5), Vector3(6.4, y + 2.6, -2.5), "screen", false)
	# boardroom blinds on the east facade (a separate body: the mission can raise them)
	var blinds := StaticBody3D.new()
	blinds.name = "Blinds_boardroom"
	blinds.collision_layer = 1
	var bm := MeshInstance3D.new()
	var bx := BoxMesh.new()
	bx.size = Vector3(0.05, 3.6, 15.6)
	bm.mesh = bx
	bm.material_override = b.mat("fabric_gray")
	blinds.add_child(bm)
	var bc := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = bx.size
	bc.shape = bs
	blinds.add_child(bc)
	blinds.position = Vector3(17.75, y + 1.9, 2.0)
	root.add_child(blinds)
	# Rostov's office
	b.block(Vector3(13, y, 14), Vector3(16.5, y + 0.78, 15.2), "woodfloor_dark", true)
	b.block(Vector3(14.4, y + 0.78, 14.3), Vector3(15.2, y + 0.8, 14.8), "black", false)
	sofa(Vector3(9, y, 16.8), 2.4, true, "leather")
	art(Vector3(6.12, y + 1.8, 14), Vector3(1, 0, 0), 2.0, 1.2, ["gold", "black", "white"])
	# executive lounge
	for c in [Vector3(-12, y, 4), Vector3(-12, y, 12), Vector3(-3, y, 9)]:
		sofa(c, 2.4, true, "fabric_teal")
		coffee_table(c + Vector3(0, 0, -1.2), 1.2, 0.6)
	b.block(Vector3(-17.6, y, -4), Vector3(-16.8, y + 1.1, 4), "marble", true)
	# stair to the roof (west core)
	b.wall_z(-6.0, -18, -6, y, H, "plaster", [[-8.6, -7.4]])
	b.wall_z(-12.0, -18, -6, y, H, "plaster", [])
	b.stairs_z(-10.0, -8.0, -9.0, -15.0, y, ROOF - y, 21, "concrete_dark")
	b.railing(false, -10.05, -15.0, -9.0, y)
	# roof slab with the stair hole
	b.block(Vector3(-18, ROOF - 0.3, -18), Vector3(-10, ROOF, 18), "concrete_dark", true)
	b.block(Vector3(-8, ROOF - 0.3, -18), Vector3(18, ROOF, 18), "concrete_dark", true)
	b.block(Vector3(-10, ROOF - 0.3, -9), Vector3(-8, ROOF, 18), "concrete_dark", true)
	b.block(Vector3(-10, ROOF - 0.3, -18), Vector3(-8, ROOF, -15), "concrete_dark", true)
	for x in [-12.0, 0.0, 12.0]:
		light_panel(Vector3(x, ROOF - 0.32, 8), 2.4, 0.5)


func _t_roof() -> void:
	var y := ROOF
	b.block(Vector3(-18, y, -18), Vector3(18, y + 0.02, 18), "concrete", false)
	b.block(Vector3(-6, y, 4), Vector3(18, y + 0.03, 18), "deck", false)
	# parapet with glass on top
	for side in [[true, -18.0], [true, 18.0], [false, -18.0], [false, 18.0]]:
		if side[0]:
			b.block(Vector3(-18, y, side[1] - 0.15), Vector3(18, y + 0.9, side[1] + 0.15), "concrete_dark", true)
		else:
			b.block(Vector3(side[1] - 0.15, y, -18), Vector3(side[1] + 0.15, y + 0.9, 18), "concrete_dark", true)
	b.railing(true, 17.7, -18, 18, y + 0.9, 0.4)
	b.railing(false, 17.7, -18, 18, y + 0.9, 0.4)
	b.railing(false, -7.95, -15.0, -9.0, y)
	b.railing(true, -9.0, -10.0, -8.0, y)
	# stair house
	b.block(Vector3(-12.2, y, -18), Vector3(-11.9, y + 3.0, -8), "concrete_dark", true)
	b.block(Vector3(-6.1, y, -18), Vector3(-5.8, y + 3.0, -8), "concrete_dark", true)
	b.block(Vector3(-12.2, y + 3.0, -18), Vector3(-5.8, y + 3.2, -8), "concrete_dark", true)
	# helipad
	b.cylinder(Vector3(4, y + 0.04, -8), 6.0, 0.05, "concrete_dark", false)
	b.block(Vector3(3.5, y + 0.08, -11), Vector3(4.5, y + 0.09, -5), "white", false)
	b.block(Vector3(6.0, y + 0.08, -11), Vector3(7.0, y + 0.09, -5), "white", false)
	b.block(Vector3(4.5, y + 0.08, -8.5), Vector3(6.0, y + 0.09, -7.5), "white", false)
	# party: catering bar, high tables, gas heaters
	b.block(Vector3(-4, y, 14), Vector3(4, y + 1.1, 14.8), "white", true)
	for p in [Vector3(-2, y, 8), Vector3(4, y, 8), Vector3(10, y, 10), Vector3(10, y, 15)]:
		b.cylinder(p + Vector3(0, 0.55, 0), 0.06, 1.1, "chrome", false)
		b.cylinder(p + Vector3(0, 1.1, 0), 0.4, 0.04, "white", false)
	for p in [Vector3(14.5, y, 6), Vector3(14.5, y, 13)]:
		b.cylinder(p + Vector3(0, 1.1, 0), 0.15, 2.2, "metal_dark", true)
		b.cone(p + Vector3(0, 2.3, 0), 0.6, 0.3, "metal_dark")
	# lectern for the toast
	b.block(Vector3(15.6, y, 9.2), Vector3(16.4, y + 1.15, 10.4), "woodfloor_dark", true)
	for p in [Vector3(-16, y, 16), Vector3(16, y, 16.5), Vector3(-16, y, 4)]:
		plant(p, 1.4)


func _t_construction() -> void:
	var y := F14
	# skybridge (glass tube)
	b.block(Vector3(18, y - 0.3, -1.6), Vector3(30, y, 1.6), "metalplates", true)
	b.glass_wall(true, -1.6, 18, 30, y, 3.0, [], 2.6, 2.0)
	b.glass_wall(true, 1.6, 18, 30, y, 3.0, [], 2.6, 2.0)
	b.block(Vector3(18, y + 3.0, -1.7), Vector3(30, y + 3.2, 1.7), "metal_dark", true)
	# the slab, columns and a few unfinished walls
	b.block(Vector3(30, y - 0.4, -14), Vector3(54, y, 10), "concrete", true)
	for x in [30.4, 38.0, 46.0, 53.6]:
		for z in [-13.6, -6.0, 2.0, 9.6]:
			b.block(Vector3(x - 0.3, y, z - 0.3), Vector3(x + 0.3, y + 4.0, z + 0.3), "concrete_dark", true)
	b.block(Vector3(30, y + 4.0, -14), Vector3(54, y + 4.3, 10), "concrete", true)
	b.block(Vector3(44, y, -13.8), Vector3(54, y + 2.4, -13.4), "bricks", true)
	# edge protection (scaffold rails) all round except the bridge
	b.railing(true, 9.8, 30, 54, y)
	b.railing(true, -13.8, 30, 54, y)
	b.railing(false, 53.8, -14, 10, y)
	b.railing(false, 30.2, -14, -1.6, y)
	b.railing(false, 30.2, 1.6, 10, y)
	# pallets, cement bags, a sniper's nest behind plastic sheets
	for p in [Vector3(40, y, 6), Vector3(48, y, -4), Vector3(36, y, -10)]:
		b.box(p + Vector3(0, 0.5, 0), Vector3(1.2, 1.0, 1.0), "wood_light", true)
	b.block(Vector3(31.0, y, 5.0), Vector3(33.0, y + 0.5, 7.0), "wood_light", true)
	b.block(Vector3(31.0, y, 9.0), Vector3(35.0, y + 3.0, 9.1), "glass_frosted", false)
	# hoist cage (the exit) at the north-east corner
	b.block(Vector3(50.5, y, -13.6), Vector3(53.5, y + 0.1, -10.4), "diamond", true)
	b.block(Vector3(50.4, y, -13.7), Vector3(50.5, y + 2.6, -10.3), "hazard", false)
	b.block(Vector3(53.5, y, -13.7), Vector3(53.6, y + 2.6, -10.3), "hazard", false)
	b.block(Vector3(50.5, y + 2.6, -13.7), Vector3(53.5, y + 2.7, -10.3), "hazard", false)
	# the building below the slab (seen from the street): concrete frame with open floors
	b.block(Vector3(30, 0, -14), Vector3(54, 6, 10), "concrete_dark", true)
	for k in 10:
		var yy := 6.0 + k * 4.2
		b.block(Vector3(30, yy, -14), Vector3(54, yy + 0.35, 10), "concrete", false)
		for x in [30.4, 46.0, 53.6]:
			b.block(Vector3(x - 0.3, yy + 0.35, -13.9), Vector3(x + 0.3, yy + 4.2, -13.3), "concrete_dark", false)
	# crane mast and jib
	b.block(Vector3(56, 0, 12), Vector3(57.4, 70, 13.4), "hazard", true)
	b.block(Vector3(20, 69, 12.2), Vector3(80, 70, 13.2), "hazard", false)


func _t_exterior() -> void:
	# the tower between the lobby and floor 14: glass curtain with spandrel bands
	for k in 10:
		var yy := 6.3 + k * 4.17
		for side in [[true, -18.2], [true, 18.2], [false, -18.2], [false, 18.2]]:
			if side[0]:
				b.block(Vector3(-18.2, yy, side[1] - 0.12), Vector3(18.2, yy + 0.6, side[1] + 0.12), "metal_dark", false)
				b.block(Vector3(-18.2, yy + 0.6, side[1] - 0.06), Vector3(18.2, yy + 4.17, side[1] + 0.06), "glass", false)
			else:
				b.block(Vector3(side[1] - 0.12, yy, -18.2), Vector3(side[1] + 0.12, yy + 0.6, 18.2), "metal_dark", false)
				b.block(Vector3(side[1] - 0.06, yy + 0.6, -18.2), Vector3(side[1] + 0.06, yy + 4.17, 18.2), "glass", false)
	# the city around: towers of different heights (no collision, far away)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 26:
		var a := TAU * i / 26.0 + rng.randf_range(-0.08, 0.08)
		var r := rng.randf_range(95.0, 150.0)
		var c := Vector3(cos(a) * r, 0, sin(a) * r)
		var w := rng.randf_range(14.0, 30.0)
		var h := rng.randf_range(25.0, 95.0)
		b.block(c - Vector3(w * 0.5, 0, w * 0.5), c + Vector3(w * 0.5, h, w * 0.5), "facade" if i % 3 else "glass_frosted", false)
		b.block(c + Vector3(-w * 0.5, h, -w * 0.5), c + Vector3(w * 0.5, h + 0.6, w * 0.5), "metal_dark", false)


# ------------------------------------------------------------------ zones
func _t_zones() -> void:
	var z := zones
	z.add("plaza", "PUBLIC", Vector3(-70, -1, 18), Vector3(80, 10, 70), "amb_city", true)
	z.add("dock", "SERVICE", Vector3(18, -1, -30), Vector3(40, 10, 18), "amb_city", true)
	z.add("lobby", "PUBLIC", Vector3(-18, -1, 2), Vector3(18, 6, 18), "amb_cafe")
	z.add("elev_hall", "OFFICE", Vector3(-8, -1, -18), Vector3(8, 6, 2), "amb_hum")
	z.add("security_post", "SERVICE", Vector3(8, -1, -18), Vector3(18, 6, 2), "amb_room")
	z.add("plant_room", "TECH", Vector3(-18, -1, -18), Vector3(-8, 6, 2), "amb_hum")
	var a := F14 - 1.0
	var b2 := F14 + 4.0
	z.add("office14", "OFFICE", Vector3(-18, a, -18), Vector3(18, b2, 18), "amb_room")
	z.add("meeting14", "OFFICE", Vector3(-18, a, -18), Vector3(-4, b2, -6), "amb_room")
	z.add("core14", "SERVICE", Vector3(4, a, -18), Vector3(10, b2, -6), "amb_hum")
	z.add("break14", "OFFICE", Vector3(10, a, 6), Vector3(18, b2, 18), "amb_kitchen")
	z.add("skybridge", "TECH", Vector3(18, a, -1.6), Vector3(30, b2, 1.6), "amb_rooftop", true)
	z.add("construction", "TECH", Vector3(30, a, -14), Vector3(56, b2 + 1.0, 10), "amb_rooftop", true)
	var c := F15 - 1.0
	var d := F15 + 4.0
	z.add("exec_lounge", "EVENT", Vector3(-18, c, -6), Vector3(6, d, 18), "amb_cafe")
	z.add("exec_core", "SERVICE", Vector3(-18, c, -18), Vector3(18, d, -6), "amb_hum")
	z.add("boardroom", "SECURE", Vector3(6, c, -6), Vector3(18, d, 10), "amb_room")
	z.add("rostov_office", "SECURE", Vector3(6, c, 10), Vector3(18, d, 18), "amb_room")
	z.add("roof", "EVENT", Vector3(-18, ROOF - 1.0, -18), Vector3(18, ROOF + 6.0, 18), "amb_rooftop", true)
	z.add("helipad", "SECURE", Vector3(-2, ROOF - 1.0, -14), Vector3(10, ROOF + 6.0, -2), "amb_rooftop", true)
	z.add("exit_taxi", "PUBLIC", Vector3(-36, -1, 42), Vector3(-18, 6, 50), "amb_city", true)
	z.add("exit_garage", "PUBLIC", Vector3(32, -1, -30), Vector3(40, 6, -20), "amb_city", true)
	z.add("exit_hoist", "TECH", Vector3(50.5, a, -13.6), Vector3(53.5, b2, -10.4), "amb_rooftop", true)


# ------------------------------------------------------------------ waypoints
func _t_waypoints() -> void:
	var y := F14
	var u := F15
	var r := ROOF
	var pts := {
		# plaza and street
		"street_w": Vector3(-28, 0, 44), "taxi": Vector3(-26, 0, 46), "plaza_w": Vector3(-14, 0, 26), "plaza_e": Vector3(14, 0, 26),
		"plaza_c": Vector3(0, 0, 22), "fountain_s": Vector3(0, 0, 33), "bench_w": Vector3(-8, 0, 35.2), "bench_e": Vector3(8, 0, 35.2),
		"entrance_out": Vector3(0, 0, 20), "dock_n": Vector3(26, 0, 10), "dock_door": Vector3(20, 0, -10.5),
		"dock_out": Vector3(30, 0, -16), "garage": Vector3(36, 0, -25),
		# lobby
		"entrance_in": Vector3(0, 0, 16), "lobby_c": Vector3(0, 0, 12), "lobby_w": Vector3(-10, 0, 10), "lobby_e": Vector3(10, 0, 10),
		"sofa_w": Vector3(-12, 0, 11.2), "sofa_e": Vector3(12, 0, 11.2), "recep_front": Vector3(0, 0, 10.2), "recep": Vector3(0, 0, 7.4),
		"recep_w": Vector3(-6.8, 0, 7.0), "gates_s": Vector3(0, 0, 3.4), "lobby_nw": Vector3(-8.5, 0, 5.5), "lobby_ne": Vector3(8.5, 0, 5.5), "gates_n": Vector3(0, 0, 0.6),
		"elev_hall": Vector3(0, 0, -4), "elev_front": Vector3(0, 0, -6.6), "sec_gate": Vector3(13, 0, 2.8), "sec_in": Vector3(13, 0, 0.4),
		"sec_c": Vector3(13, 0, -8), "sec_desk": Vector3(15.8, 0, -13), "sec_lockers": Vector3(10, 0, -16.7),
		"sec_dock": Vector3(16.6, 0, -10.5), "plant_gate": Vector3(-13, 0, 2.8), "plant_in": Vector3(-13, 0, 0.4),
		"plant_c": Vector3(-13, 0, -8), "plant_lockers": Vector3(-10.5, 0, 0.6), "plant_hall": Vector3(-8.6, 0, -5.4),
		"elev_w": Vector3(-6, 0, -5.4), "elev_e": Vector3(6, 0, -5.4), "sec_hall": Vector3(8.6, 0, -5.4),
		# floor 14
		"f14_elev": Vector3(0, y, -6.6), "f14_c": Vector3(0, y, -4), "f14_w": Vector3(-12, y, -4), "f14_e": Vector3(12, y, -4),
		"f14_row1": Vector3(-6.5, y, 3), "f14_row2": Vector3(-6.5, y, 8), "f14_row3": Vector3(3.5, y, 8), "f14_row4": Vector3(3.5, y, 13),
		"desk_1": Vector3(-14, y, 1.3), "desk_2": Vector3(-9, y, 1.3), "desk_3": Vector3(-4, y, 6.3), "desk_4": Vector3(1, y, 6.3),
		"desk_5": Vector3(-14, y, 11.3), "desk_6": Vector3(6, y, 1.3), "desk_7": Vector3(1, y, 11.3), "desk_8": Vector3(-9, y, 6.3),
		"meet_door": Vector3(-8.3, y, -4.6), "meet_c": Vector3(-8.3, y, -10), "meet_w": Vector3(-15, y, -12),
		"core_door": Vector3(4.6, y, -8.0), "core_c": Vector3(7, y, -7.4), "stairs14_bot": Vector3(7, y, -8.6),
		"aisle_w": Vector3(-11.5, y, 3), "aisle_e": Vector3(3.5, y, 3),
		"stairs14_top": Vector3(7, u, -15.4), "break_door": Vector3(11.6, y, 4.8), "break_c": Vector3(13, y, 10), "break_counter": Vector3(16.2, y, 11),
		"bridge_w": Vector3(16.5, y, 0), "bridge_c": Vector3(24, y, 0), "bridge_e": Vector3(31.4, y, 0),
		# construction
		"site_c": Vector3(40, y, -2), "site_nest": Vector3(32, y, 3.4), "site_n": Vector3(42, y, -10), "site_s": Vector3(42, y, 6.5),
		"site_e": Vector3(50, y, 0), "site_pallet": Vector3(48, y, -2.6), "hoist": Vector3(52, y, -12),
		# floor 15
		"f15_stairs": Vector3(9.4, u, -15.4), "f15_core": Vector3(9.4, u, -8), "f15_gate": Vector3(8, u, -5.0),
		"f15_lounge": Vector3(-2, u, 0), "f15_c": Vector3(0, u, -4.4), "lounge_1": Vector3(-12, u, 5.4), "lounge_2": Vector3(-12, u, 13.4),
		"lounge_3": Vector3(-3, u, 10.4), "lounge_bar": Vector3(-16, u, 0), "board_door": Vector3(5.0, u, 1.7),
		"board_in": Vector3(7.4, u, 1.7), "board_head": Vector3(12, u, -2.4), "board_w": Vector3(7.4, u, 6.0), "board_e": Vector3(16.6, u, 5.6),
		"rostov_door": Vector3(8.6, u, 9.0), "rostov_in": Vector3(8.6, u, 11.4), "rostov_desk": Vector3(14.8, u, 13.2), "rostov_sofa": Vector3(9, u, 15.8),
		"f15_wcore": Vector3(-8, u, -5.0), "stairs15_bot": Vector3(-9, u, -8.6), "stairs15_top": Vector3(-9, r, -15.4),
		# roof
		"roof_stairs": Vector3(-7, r, -16.5), "roof_door": Vector3(-7, r, -7.2), "roof_c": Vector3(2, r, 4), "roof_bar": Vector3(0, r, 13.2),
		"roof_t1": Vector3(-2, r, 6.8), "roof_t2": Vector3(4, r, 6.8), "roof_t3": Vector3(10, r, 8.8), "roof_t4": Vector3(10, r, 13.8),
		"lectern": Vector3(15.2, r, 9.8), "heater_n": Vector3(13.2, r, 6), "heli": Vector3(4, r, -8), "roof_e": Vector3(14, r, -4),
		"roof_w": Vector3(-14, r, 8), "roof_edge": Vector3(16.6, r, 2),
	}
	for n in pts.keys():
		graph.add_point(n, pts[n])
	var edges := [
		["taxi", "street_w"], ["street_w", "plaza_w"], ["plaza_w", "plaza_c"], ["plaza_c", "plaza_e"], ["plaza_w", "bench_w"],
		["plaza_e", "bench_e"], ["bench_w", "fountain_s"], ["bench_e", "fountain_s"], ["plaza_c", "entrance_out"],
		["plaza_e", "dock_n"], ["dock_n", "dock_door"], ["dock_n", "dock_out"], ["dock_out", "garage"], ["dock_door", "sec_dock"],
		["entrance_out", "entrance_in"], ["entrance_in", "lobby_c"], ["lobby_c", "lobby_w"], ["lobby_c", "lobby_e"],
		["lobby_w", "sofa_w"], ["lobby_e", "sofa_e"], ["lobby_c", "recep_front"], ["lobby_w", "recep_w"], ["recep_w", "recep"],
		["lobby_w", "lobby_nw"], ["lobby_nw", "gates_s"], ["lobby_e", "lobby_ne"], ["lobby_ne", "gates_s"], ["gates_s", "gates_n"], ["gates_n", "elev_hall"], ["elev_hall", "elev_front"],
		["lobby_e", "sec_gate"], ["sec_gate", "sec_in"], ["sec_in", "sec_c"], ["sec_c", "sec_desk"], ["sec_c", "sec_lockers"],
		["sec_c", "sec_dock"], ["lobby_w", "plant_gate"], ["plant_gate", "plant_in"], ["plant_in", "plant_c"], ["plant_in", "plant_lockers"],
		["plant_c", "plant_hall"], ["plant_hall", "elev_w"], ["elev_w", "elev_hall"], ["elev_hall", "elev_e"], ["elev_e", "sec_hall"],
		["sec_hall", "sec_c"],
		["elev_front", "f14_elev"],
		["f14_elev", "f14_c"], ["f14_c", "f14_w"], ["f14_c", "f14_e"], ["f14_w", "aisle_w"], ["aisle_w", "f14_row1"], ["f14_row1", "desk_1"], ["f14_row1", "desk_2"],
		["f14_row1", "f14_row2"], ["f14_row2", "desk_3"], ["f14_row2", "desk_8"], ["f14_row2", "desk_5"], ["f14_e", "aisle_e"], ["aisle_e", "f14_row3"],
		["f14_row3", "desk_4"], ["f14_row3", "f14_row4"], ["f14_row4", "desk_7"], ["f14_e", "desk_6"], ["f14_w", "meet_door"],
		["meet_door", "meet_c"], ["meet_c", "meet_w"], ["f14_c", "core_door"], ["core_door", "core_c"], ["core_c", "stairs14_bot"],
		["stairs14_bot", "stairs14_top"], ["f14_e", "break_door"], ["break_door", "break_c"], ["break_c", "break_counter"],
		["f14_e", "bridge_w"], ["bridge_w", "bridge_c"], ["bridge_c", "bridge_e"], ["bridge_e", "site_c"], ["bridge_e", "site_nest"],
		["site_c", "site_n"], ["site_c", "site_s"], ["site_c", "site_e"], ["site_e", "site_pallet"], ["site_n", "hoist"], ["site_e", "hoist"],
		["stairs14_top", "f15_stairs"], ["f15_stairs", "f15_core"], ["f15_core", "f15_gate"], ["f15_gate", "f15_c"],
		["f15_c", "f15_lounge"], ["f15_lounge", "lounge_1"], ["f15_lounge", "lounge_3"], ["lounge_1", "lounge_2"], ["f15_lounge", "lounge_bar"],
		["f15_lounge", "board_door"], ["board_door", "board_in"], ["board_in", "board_head"], ["board_in", "board_w"], ["board_head", "board_e"],
		["board_w", "rostov_door"], ["rostov_door", "rostov_in"], ["rostov_in", "rostov_desk"], ["rostov_in", "rostov_sofa"],
		["f15_c", "f15_wcore"], ["f15_wcore", "stairs15_bot"], ["stairs15_bot", "stairs15_top"],
		["stairs15_top", "roof_stairs"], ["roof_stairs", "roof_door"], ["roof_door", "roof_c"], ["roof_door", "roof_w"],
		["roof_c", "roof_bar"], ["roof_c", "roof_t1"], ["roof_c", "roof_t2"], ["roof_c", "roof_t3"], ["roof_t3", "roof_t4"],
		["roof_t3", "heater_n"], ["heater_n", "lectern"], ["roof_c", "heli"], ["roof_c", "roof_e"], ["roof_e", "roof_edge"],
		["roof_w", "roof_t1"],
	]
	for e in edges:
		graph.connect_points(e[0], e[1])


# ------------------------------------------------------------------ doors & interactables
func _t_doors() -> void:
	var y := F14
	var u := F15
	_door("main", Vector3(0, 0, 18), 3.0, true, "", true, true, 3.2)
	_door("sec_gate", Vector3(13, 0, 2), 1.2, true, "staff")
	_door("plant_gate", Vector3(-13, 0, 2), 1.2, true, "tech")
	_door("sec_hall", Vector3(8, 0, -5.4), 1.2, false)
	_door("plant_hall", Vector3(-8, 0, -5.4), 1.2, false)
	_door("dock", Vector3(18, 0, -10.5), 3.0, false)
	_door("meet", Vector3(-8.3, y, -6), 1.4, true, "", true)
	_door("core14", Vector3(4, y, -8.0), 1.2, false)
	_door("break", Vector3(11.6, y, 6), 1.2, true)
	_door("bridge", Vector3(18, y, 0), 3.0, false, "", true, true, 2.6)
	_door("f15_gate", Vector3(8, u, -6), 1.2, true, "exec")
	_door("board", Vector3(6, u, 1.7), 1.4, false, "", true)
	_door("rostov", Vector3(8.6, u, 10), 1.2, true, "exec")
	_door("roof_stairs", Vector3(-9, u, -6), 1.2, true)


func _t_interactables() -> void:
	var y := F14
	var u := F15
	_pickup("exec_card", Vector3(17.1, 0.77, -14.5), "card_gold", true)
	_pickup("sniper", Vector3(32.0, y + 0.52, 6.0), "folder", true)
	_pickup("wrench", Vector3(48.0, y + 1.02, -4.0), "key", false)
	_pickup("office_pass", Vector3(-4.0, 1.17, 8.8), "card", true)
	for l in [["office_worker", Vector3(-15.5, y, -15.0)], ["security", Vector3(10.0, 0, -16.8)],
			["technician", Vector3(-10.5, 0, 1.0)]]:
		var lk := Locker.new()
		lk.name = "Locker_" + l[0]
		lk.position = l[1]
		lk.setup(l[0])
		root.add_child(lk)
		interactables.append(lk)
	var tm := Terminal.new()
	tm.name = "Terminal_cctv"
	tm.position = Vector3(16.0, 0, -12.0)
	tm.setup("cctv")
	root.add_child(tm)
	interactables.append(tm)
	for f in [[0, Vector3(2.6, 0, -7.6)], [1, Vector3(2.6, y, -7.6)]]:
		var e := ElevatorPanel.new()
		e.name = "Elevator_%d" % f[0]
		e.position = f[1]
		e.setup(f[0])
		e.lock_tag = "office_lift"
		root.add_child(e)
		interactables.append(e)


func _t_lights() -> void:
	var cold := Color(0.85, 0.92, 1.0)
	var warm := Color(1.0, 0.85, 0.65)
	_omni(Vector3(0, 5.2, 10), 1.4, 14.0, warm)
	_omni(Vector3(0, 5.2, -4), 1.0, 9.0, cold)
	_omni(Vector3(13, 5.0, -10), 0.8, 8.0, cold)
	_omni(Vector3(-13, 5.0, -10), 0.8, 8.0, Color(0.9, 0.8, 0.6))
	_omni(Vector3(-6, F14 + 3.4, 6), 1.2, 13.0, cold)
	_omni(Vector3(8, F14 + 3.4, 6), 1.0, 12.0, cold)
	_omni(Vector3(-10, F14 + 3.4, -12), 0.7, 7.0, cold)
	_omni(Vector3(7, F14 + 3.4, -12), 0.6, 6.0, cold)
	_omni(Vector3(-8, F15 + 3.4, 6), 1.2, 13.0, warm)
	_omni(Vector3(12, F15 + 3.4, 2), 1.0, 9.0, warm)
	_omni(Vector3(12, F15 + 3.4, 14), 0.8, 8.0, warm)
	_omni(Vector3(0, F15 + 3.4, -12), 0.6, 9.0, cold)


func _t_signs() -> void:
	var font: FontFile = load("res://assets/fonts/Montserrat-ExtraBold.ttf")
	var add := func(text: String, pos: Vector3, rot_y: float, size: int, col: Color) -> void:
		var l := Label3D.new()
		l.text = text
		l.font = font
		l.font_size = size
		l.pixel_size = 0.004
		l.modulate = col
		l.position = pos
		l.rotation.y = rot_y
		l.double_sided = false
		root.add_child(l)
	add.call("MONOLITH", Vector3(0, 5.0, 18.4), 0.0, 220, Color(0.95, 0.95, 0.98))
	add.call("MONOLITH", Vector3(0, ROOF + 3.0, 18.3), 0.0, 400, Color(0.9, 0.92, 0.98))
	add.call("14", Vector3(0, F14 + 3.2, -7.9), 0.0, 120, Color(0.95, 0.85, 0.6))
	add.call("15", Vector3(0, F15 + 3.2, -7.9), 0.0, 120, Color(0.95, 0.85, 0.6))
	add.call(Loc.t("sign_mo_site"), Vector3(30.4, F14 + 3.0, -1.0), -PI * 0.5, 46, Color(1.0, 0.8, 0.2))
	add.call("H", Vector3(5.25, ROOF + 0.11, -8), 0.0, 10, Color(1, 1, 1, 0))
