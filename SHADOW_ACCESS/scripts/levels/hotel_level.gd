class_name HotelLevel
extends ComplexLevel
## Mission 2 "North Star" — a luxury bay-side hotel. ~64 x 40 m, two playable levels.
## Ground: driveway plaza with taxi rank (west), lobby with reception and lounges, bar
## "Aurora", pool terrace (south), back office, laundry/kitchen, security room, service
## core with stairs, service corridor and staff exit to the back alley (east).
## 7th floor (played at y = 4.2): guest corridor, housekeeping, linen room, guest rooms,
## the Courier's suite 701 (living room, bedroom, laptop). Built with the same builder,
## props and interaction systems as the business complex, but its own layout and mood.

const HY := 4.2


func build(parent: Node3D, q: int = 1) -> void:
	root = parent
	quality = q
	up_y = HY
	b = LevelBuilder.new(parent, q)
	_h_ground()
	_h_shell_ground()
	_h_shell_upper()
	_h_stairs_elevator()
	_h_furnish_ground()
	_h_furnish_upper()
	_h_outside()
	_h_zones()
	_h_waypoints()
	_h_doors()
	_h_interactables()
	_h_lights()
	_h_signs()
	flee_points = ["plaza_n", "taxi", "alley_exit", "pool_s"]
	spawn = Vector3(-22, 0.05, 2)
	spawn_yaw = deg_to_rad(-90)
	elevator_ground = Vector3(6.5, 0, 1.1)
	elevator_upper = Vector3(6.5, HY, 1.1)
	nav_points = [
		{"pos": Vector3(1.8, 0, -7.2), "kind": "stairs"}, {"pos": Vector3(1.8, HY, -0.7), "kind": "stairs"},
		{"pos": Vector3(6.5, 0, 0.2), "kind": "elevator"}, {"pos": Vector3(6.5, HY, 0.2), "kind": "elevator"},
	]
	b.commit()


## Mission 4 "closed party": a warm blue-hour evening over the bay.
func atmosphere() -> Dictionary:
	return {
		"sky_top": Color(0.05, 0.08, 0.2), "sky_horizon": Color(0.45, 0.32, 0.5), "ground": Color(0.12, 0.1, 0.14),
		"sun_rot": Vector3(-8, 120, 0), "sun_color": Color(0.75, 0.55, 0.85), "sun_energy": 0.55,
		"ambient": Color(0.42, 0.42, 0.6), "ambient_energy": 0.55, "fog": Color(0.25, 0.22, 0.35), "fog_density": 0.004,
		"exposure": 1.1, "glow": 0.8, "music": "music_lounge", "music_zones": {"h_bar": -10.0, "h_lobby": -16.0},
	}


# ------------------------------------------------------------------ geometry
func _h_ground() -> void:
	b.block(Vector3(-40, -0.6, -20), Vector3(40, 0.0, 36), "asphalt", true)
	b.block(Vector3(-40, 0.0, -14), Vector3(-12, 0.02, 16), "paving", false)
	b.block(Vector3(-12, 0.0, 16), Vector3(26, 0.03, 30), "deck", false)
	b.block(Vector3(-12, 0.0, 0), Vector3(10, 0.02, 16), "marble", false)
	b.block(Vector3(10, 0.0, 0), Vector3(26, 0.02, 16), "carpet_blue", false)
	b.block(Vector3(-12, 0.0, -8), Vector3(26, 0.02, 0), "vinyl", false)
	b.block(Vector3(-12, 0.0, -12), Vector3(26, 0.02, -8), "stone_dark", false)
	b.block(Vector3(-40, 0.0, 30), Vector3(40, 0.02, 36), "grass", false)
	# pool: coping blocks walking, water surface inside
	b.block(Vector3(-2.3, 0, 18.7), Vector3(14.3, 0.32, 19.0), "white", true)
	b.block(Vector3(-2.3, 0, 25.0), Vector3(14.3, 0.32, 25.3), "white", true)
	b.block(Vector3(-2.3, 0, 19.0), Vector3(-2.0, 0.32, 25.0), "white", true)
	b.block(Vector3(14.0, 0, 19.0), Vector3(14.3, 0.32, 25.0), "white", true)
	b.block(Vector3(-2.0, 0, 19.0), Vector3(14.0, 0.18, 25.0), "water", true)
	for i in 8:
		b.block(Vector3(-1.5 + i * 2.0, 0.181, 19.5), Vector3(-1.4 + i * 2.0, 0.185, 24.5), "light_panel", false)


func _h_shell_ground() -> void:
	var H := 4.0
	# exterior
	b.wall_z(-12.0, -12, 0, 0, H, "facade", [], 2.5, 0.3)
	b.glass_wall(false, -12.0, 0, 16, 0, H, [[6.0, 9.0]], 3.0)
	b.glass_wall(true, 16.0, -12, 26, 0, H, [[-2.0, 0.0], [18.0, 20.0]], 2.6)
	b.wall_x(-12.0, -12, 26, 0, H, "facade", [], 2.5, 0.3)
	b.wall_z(26.0, -12, 4, 0, H, "facade", [[-11.0, -9.8]], 2.5, 0.3)
	b.glass_wall(false, 26.0, 4, 16, 0, H)
	# interior
	b.wall_x(0.0, -12, 26, 0, H, "plaster_warm", [[-10.0, -8.8], [5.3, 7.7], [12.0, 13.2]])
	b.wall_z(10.0, 0, 16, 0, H, "plaster_warm", [[8.0, 11.0]], 3.0)
	b.wall_x(-8.0, -12, 26, 0, H, "plaster", [[-6.0, -4.8], [3.5, 4.7], [14.0, 15.2], [21.0, 22.2]])
	b.wall_z(0.0, -8, 0, 0, H, "plaster")
	b.wall_z(5.0, -8, -2.5, 0, H, "plaster")
	b.wall_z(18.0, -8, 0, 0, H, "plaster")
	# ceiling over the corridor band (single storey) and the upper slab with the stair hole
	b.block(Vector3(-12, 4.0, -12), Vector3(26, 4.2, -8), "ceiling")
	b.block(Vector3(-12, 4.0, -8), Vector3(0.8, 4.2, 16), "ceiling")
	b.block(Vector3(0.8, 4.0, -0.7), Vector3(2.8, 4.2, 16), "ceiling")
	b.block(Vector3(2.8, 4.0, -8), Vector3(26, 4.2, 16), "ceiling")
	b.block(Vector3(0.8, 4.0, -8), Vector3(2.8, 4.2, -7.2), "ceiling")
	# entrance canopy on the west facade
	b.block(Vector3(-15.5, 3.3, 5.0), Vector3(-12.1, 3.45, 10.0), "metal_dark", false)
	b.block(Vector3(-15.4, 3.25, 5.1), Vector3(-12.2, 3.3, 9.9), "light_warm", false)


func _h_shell_upper() -> void:
	var y := HY
	var H := 3.6
	b.block(Vector3(-12, y, 0), Vector3(26, y + 0.02, 3), "carpet_red", false)
	b.block(Vector3(-12, y, 3), Vector3(26, y + 0.02, 16), "carpet_gray", false)
	b.block(Vector3(-12, y, -8), Vector3(0, y + 0.02, 0), "vinyl", false)
	b.block(Vector3(2.8, y, -8), Vector3(26, y + 0.02, 0), "vinyl", false)
	# exterior
	b.glass_wall(true, 16.0, -12, 26, y, H)
	b.wall_x(-8.0, -12, 26, y, H, "facade", [], 2.5, 0.3)
	b.wall_z(-12.0, -8, 3, y, H, "facade", [], 2.5, 0.3)
	b.glass_wall(false, -12.0, 3, 16, y, H)
	b.wall_z(26.0, -8, 3, y, H, "facade", [], 2.5, 0.3)
	b.glass_wall(false, 26.0, 3, 16, y, H)
	# corridor walls
	b.wall_x(0.0, -12, 26, y, H, "plaster_warm", [[-8.0, -6.8], [-2.6, -1.4], [0.5, 4.6], [5.3, 7.7], [12.0, 13.2], [20.0, 21.2]])
	b.wall_x(3.0, -12, 26, y, H, "plaster_warm", [[-7.0, -5.8], [2.0, 3.2], [16.0, 17.4]])
	for x in [-4.0, 0.0, 8.0, 16.0]:
		b.wall_z(x, -8, 0, y, H, "plaster")
	b.wall_z(5.0, -8, -2.5, y, H, "plaster")
	b.wall_z(-2.0, 3, 16, y, H, "plaster")
	b.wall_z(8.0, 3, 16, y, H, "plaster")
	# suite: living room / bedroom partition with an opening
	b.wall_x(9.0, 8, 26, y, H, "plaster_warm", [[12.0, 13.4]])
	# stair hole railings
	b.railing(false, 2.8, -7.2, -0.7, y)
	b.railing(false, 0.8, -7.2, -0.7, y)
	b.railing(true, -7.2, 0.8, 2.8, y)
	# roof
	b.block(Vector3(-12, 7.8, -8), Vector3(26, 8.0, 16), "ceiling")
	b.block(Vector3(-12.2, 8.0, 15.9), Vector3(26.2, 8.5, 16.2), "facade", false)


func _h_stairs_elevator() -> void:
	b.stairs_z(0.8, 2.8, -7.2, -0.7, 0.0, HY, 21, "concrete_dark")
	# solid elevator shaft (cab not visible), doors on the corridor side on both floors
	b.block(Vector3(5.3, 0, -2.5), Vector3(7.7, 7.8, -0.25), "metal_dark", true)
	for yy in [0.0, HY]:
		b.block(Vector3(5.5, yy, -0.26), Vector3(7.5, yy + 2.4, -0.2), "steel", false)
		b.block(Vector3(6.48, yy + 0.1, -0.2), Vector3(6.52, yy + 2.3, -0.19), "black", false)
	elevator_car = Node3D.new()
	elevator_car.name = "ElevatorCar"
	root.add_child(elevator_car)
	elevator_car.position = Vector3(6.5, 0, -1.4)


func _h_furnish_ground() -> void:
	# reception
	b.block(Vector3(-6, 0, 2.2), Vector3(0, 1.1, 3.0), "wood", true)
	b.block(Vector3(-6.05, 1.1, 2.15), Vector3(0.05, 1.16, 3.05), "marble", false)
	b.block(Vector3(-6, 0.0, 3.02), Vector3(0, 0.1, 3.06), "light_warm", false)
	b.block(Vector3(-7.0, 0.9, 0.11), Vector3(1.0, 3.6, 0.2), "wood_light", false)
	desk(Vector3(-4.5, 0, 1.6), true, Vector3(0, 0, -1))
	# lobby lounges
	for c in [Vector3(-6, 0, 13), Vector3(4, 0, 13)]:
		sofa(c, 2.4, true, "leather_tan" if c.x < 0 else "fabric_teal")
		coffee_table(c + Vector3(0, 0, -1.2), 1.2, 0.7)
	for p in [Vector3(-11, 0, 1), Vector3(9, 0, 1.2), Vector3(-11, 0, 15), Vector3(9, 0, 15)]:
		plant(p, 1.1)
	# chandelier
	for i in 10:
		var a := TAU * i / 10.0
		b.box(Vector3(-1 + cos(a) * 2.0, 3.4, 8 + sin(a) * 2.0), Vector3(0.3, 0.3, 0.06), "light_warm", false)
	b.cylinder(Vector3(-1, 3.55, 8), 2.2, 0.05, "gold", false)
	# bar Aurora
	b.block(Vector3(24.0, 0, 4), Vector3(24.8, 1.12, 12), "wood", true)
	b.block(Vector3(23.95, 1.12, 3.95), Vector3(24.85, 1.17, 12.05), "marble", false)
	b.block(Vector3(25.5, 0, 4), Vector3(25.95, 2.6, 12), "wood", true)
	b.block(Vector3(25.45, 1.3, 4), Vector3(25.5, 1.34, 12), "light_warm", false)
	for i in 12:
		b.cylinder(Vector3(25.7, 1.5 + (i % 2) * 0.55, 4.4 + i * 0.6), 0.05, 0.3, "glass", false)
	for i in 5:
		b.cylinder(Vector3(23.4, 0.38, 5.0 + i * 1.5), 0.2, 0.76, "leather", false)
	for t in [Vector3(14, 0, 13), Vector3(14, 0, 6), Vector3(19.5, 0, 4.5)]:
		round_table(t)
		for k in 4:
			var a2 := TAU * k / 4.0 + 0.4
			var dir := Vector3(cos(a2), 0, sin(a2))
			chair(t + dir * 0.95, -dir, "leather")
		b.cylinder(t + Vector3(0, 3.1, 0), 0.22, 0.22, "gold", false)
		b.cylinder(t + Vector3(0, 2.97, 0), 0.18, 0.03, "light_warm", false)
	# back office
	locker_bank(Vector3(-11.9, 0, -7), Vector3(-11.4, 2.0, -2), false)
	b.block(Vector3(-4.8, 0, -1.9), Vector3(-3.2, 0.76, -1.2), "white", true)
	b.block(Vector3(-4.3, 0.76, -1.5), Vector3(-3.7, 1.12, -1.47), "screen", false)
	light_panel(Vector3(-6, 3.98, -4), 2.4, 0.4)
	# kitchen / laundry
	b.block(Vector3(8.5, 0, -7.8), Vector3(11.5, 1.1, -7.0), "steel", true)
	b.block(Vector3(9, 0, -3.5), Vector3(11.5, 0.92, -2.4), "steel", true)
	locker_bank(Vector3(17.4, 0, -4.0), Vector3(17.9, 2.0, -2.0), false, "metal_dark")
	light_panel(Vector3(12, 3.98, -4), 3.0, 0.4)
	# security room
	b.block(Vector3(25.85, 1.2, -6.5), Vector3(25.95, 3.0, -1.0), "black", false)
	for zz in [-6.2, -4.3, -2.4]:
		b.block(Vector3(25.83, 1.3, zz), Vector3(25.85, 2.2, zz + 1.6), "screen_dark", false)
	b.block(Vector3(24.4, 0, -6.0), Vector3(25.2, 0.76, -1.5), "white", true)
	b.block(Vector3(22.3, 0, -5.4), Vector3(23.7, 0.75, -4.6), "wood", true)
	locker_bank(Vector3(18.1, 0, -1.9), Vector3(18.6, 2.0, -0.3), false, "metal_dark")
	light_panel(Vector3(22, 3.98, -4), 2.0, 0.4)
	# corridor
	for xx in [-6.0, 6.0, 18.0]:
		light_panel(Vector3(xx, 3.98, -10), 2.0, 0.3)
	b.block(Vector3(-2, 0, -11.85), Vector3(0.5, 1.0, -11.2), "steel", true)


func _bed(c: Vector3, along_x: bool) -> void:
	var s := Vector3(2.0, 0.5, 1.8) if along_x else Vector3(1.8, 0.5, 2.0)
	b.box(c + Vector3(0, 0.25, 0), s, "white", true)
	var head := Vector3(s.x, 1.1, 0.12) if along_x else Vector3(0.12, 1.1, s.z)
	b.box(c + (Vector3(0, 0.55, -s.z * 0.5) if along_x else Vector3(-s.x * 0.5, 0.55, 0)), head, "leather_tan", false)
	b.box(c + Vector3(0, 0.52, 0), s * Vector3(0.98, 0.06, 0.5), "fabric_teal", false)


func _h_furnish_upper() -> void:
	var y := HY
	# housekeeping: cart, shelves, lockers
	shelf(Vector3(-11.9, y, -7.8), Vector3(-11.4, y + 2.2, -4.5), "metal")
	b.block(Vector3(-10.2, y, -3.6), Vector3(-8.8, y + 0.9, -2.8), "metal", true)
	b.block(Vector3(-10.15, y + 0.9, -3.55), Vector3(-8.85, y + 0.95, -2.85), "white", false)
	# guest rooms (decor)
	_bed(Vector3(-7, y, 12), true)
	_bed(Vector3(3, y, 12), true)
	_bed(Vector3(-2.2, y, -5), true)
	_bed(Vector3(21, y, -5), true)
	# linen + technician locker
	shelf(Vector3(9.0, y, -7.8), Vector3(15.5, y + 2.2, -7.2), "metal")
	locker_bank(Vector3(8.1, y, -6.0), Vector3(8.6, y + 2.0, -4.0), false, "metal_dark")
	# suite 701
	sofa(Vector3(19, y, 8.2), 2.4, true, "leather")
	coffee_table(Vector3(19, y, 6.9), 1.2, 0.6)
	b.block(Vector3(22.5, y, 6.2), Vector3(24.5, y + 0.76, 7.0), "wood", true)
	b.block(Vector3(23.2, y + 0.76, 6.4), Vector3(23.8, y + 0.78, 6.8), "black", false)
	b.block(Vector3(23.2, y + 0.78, 6.75), Vector3(23.8, y + 1.15, 6.78), "screen_green", false)
	_bed(Vector3(20, y, 13.5), true)
	plant(Vector3(25.2, y, 3.8), 1.0)
	art(Vector3(14.0, y + 1.8, 8.88), Vector3(0, 0, -1), 2.2, 1.2, ["white", "car_red", "black"])
	# corridor lights and art
	for xx in [-9.0, -3.0, 4.0, 11.0, 18.0, 24.0]:
		light_panel(Vector3(xx, y + 3.58, 1.5), 1.2, 0.3)
	for xx in [-10.0, 10.0, 23.0]:
		art(Vector3(xx, y + 1.7, 2.88), Vector3(0, 0, -1), 1.4, 0.9, ["plaster_warm", "fabric_teal", "gold"])
	b.block(Vector3(-11.5, y + 0.02, 0.9), Vector3(25.5, y + 0.03, 2.1), "carpet_blue", false)


func _h_outside() -> void:
	# taxi rank on the driveway
	car(Vector3(-25, 0, 10.5), false, "hazard")
	car(Vector3(-25, 0, 4.0), false, "black")
	b.block(Vector3(-28.5, 0, -2), Vector3(-28.3, 2.6, 14), "metal_dark", false)
	for p in [Vector3(-18, 0, -6), Vector3(-18, 0, 14), Vector3(-34, 0, 4)]:
		tree(p, 5.0)
	for p in [Vector3(-14.5, 0, -2), Vector3(-14.5, 0, 13), Vector3(31.8, 0, 12), Vector3(31.8, 0, -12)]:
		street_lamp(p)
	# terrace sunbeds, umbrellas, side tables
	for i in 6:
		var x := -6.0 + i * 4.0
		b.block(Vector3(x - 0.4, 0.03, 26.4), Vector3(x + 0.4, 0.4, 28.4), "white", true)
		b.block(Vector3(x - 0.4, 0.4, 28.0), Vector3(x + 0.4, 0.75, 28.4), "white", false)
		b.cylinder(Vector3(x + 1.0, 0.25, 27.2), 0.22, 0.5, "wood_light", true)
	for x in [-4.0, 8.0, 20.0]:
		b.cylinder(Vector3(x, 1.3, 28.8), 0.03, 2.6, "metal_dark", false)
		b.cone(Vector3(x, 2.55, 28.8), 1.4, 0.35, "white")
	b.railing(true, 30.0, -12, 26, 0.03)
	# back alley
	b.block(Vector3(28.5, 0, -16), Vector3(31.0, 1.4, -14.0), "fabric_teal", true)
	car(Vector3(32, 0, -10.5), true, "car_white")
	b.block(Vector3(-12.2, 8.6, 15.95), Vector3(-0.2, 9.6, 16.3), "black", false)


# ------------------------------------------------------------------ zones
func _h_zones() -> void:
	var z := zones
	var y := HY
	z.add("plaza", "PUBLIC", Vector3(-40, -1, -20), Vector3(-12, 10, 36), "amb_city", true)
	z.add("terrace", "PUBLIC", Vector3(-12, -1, 16), Vector3(28, 10, 36), "amb_city", true)
	z.add("alley", "PUBLIC", Vector3(26, -1, -20), Vector3(40, 10, 36), "amb_city", true)
	z.add("back_lot", "PUBLIC", Vector3(-12, -1, -20), Vector3(26, 10, -12), "amb_city", true)
	var g0 := -1.0
	var g1 := 3.9
	z.add("h_lobby", "PUBLIC", Vector3(-12, g0, 0), Vector3(10, g1, 16), "amb_cafe")
	z.add("h_reception", "SERVICE", Vector3(-6.5, g0, 0), Vector3(0.5, g1, 2.2), "amb_cafe")
	z.add("h_bar", "PUBLIC", Vector3(10, g0, 0), Vector3(26, g1, 16), "amb_cafe")
	z.add("h_bar_service", "SERVICE", Vector3(24.8, g0, 3.5), Vector3(26, g1, 12.5), "amb_cafe")
	z.add("h_back_office", "SERVICE", Vector3(-12, g0, -8), Vector3(0, g1, 0), "amb_room")
	z.add("h_core", "SERVICE", Vector3(0, g0, -8), Vector3(5, g1, 0), "amb_hum")
	z.add("h_laundry", "SERVICE", Vector3(5, g0, -8), Vector3(18, g1, 0), "amb_kitchen")
	z.add("h_security", "SERVICE", Vector3(18, g0, -8), Vector3(26, g1, 0), "amb_room")
	z.add("h_corridor", "SERVICE", Vector3(-12, g0, -12), Vector3(26, g1, -8), "amb_hum")
	var u0 := 3.9
	var u1 := 8.0
	z.add("floor7", "EVENT", Vector3(-12, u0, 0), Vector3(26, u1, 3), "amb_room")
	z.add("h_housekeeping", "SERVICE", Vector3(-12, u0, -8), Vector3(-4, u1, 0), "amb_room")
	z.add("room_711", "SECURE", Vector3(-4, u0, -8), Vector3(0, u1, 0), "amb_room")
	z.add("h_stairwell", "SERVICE", Vector3(0, u0, -8), Vector3(5, u1, 0), "amb_hum")
	z.add("h_linen", "SERVICE", Vector3(8, u0, -8), Vector3(16, u1, 0), "amb_room")
	z.add("room_705", "SECURE", Vector3(16, u0, -8), Vector3(26, u1, 0), "amb_room")
	z.add("room_702", "SECURE", Vector3(-12, u0, 3), Vector3(-2, u1, 16), "amb_room")
	z.add("room_703", "SECURE", Vector3(-2, u0, 3), Vector3(8, u1, 16), "amb_room")
	z.add("suite_701", "SECURE", Vector3(8, u0, 3), Vector3(26, u1, 16), "amb_room")
	z.add("exit_taxi", "PUBLIC", Vector3(-30, -1, 1), Vector3(-22, 6, 14), "amb_city", true)
	z.add("exit_alley", "PUBLIC", Vector3(29, -1, -14), Vector3(36, 6, -7), "amb_city", true)


# ------------------------------------------------------------------ waypoints
func _h_waypoints() -> void:
	var y := HY
	var pts := {
		# outside
		"plaza_c": Vector3(-20, 0, 2), "plaza_n": Vector3(-20, 0, -8), "taxi": Vector3(-23, 0, 7.2),
		"entrance_out": Vector3(-13.6, 0, 7.5), "plaza_sw": Vector3(-14.5, 0, 20.0),
		"pool_w": Vector3(-6, 0, 21.8), "pool_nw": Vector3(-1, 0, 17.6), "pool_s": Vector3(6, 0, 26.0),
		"pool_sw": Vector3(-4.5, 0, 26.0), "pool_e": Vector3(17.5, 0, 22.0), "bar_pool_out": Vector3(19, 0, 17.6),
		"terrace_e": Vector3(27.5, 0, 20.0), "alley_s": Vector3(30, 0, 10.0), "alley_n": Vector3(30, 0, -6.0),
		"staff_exit_out": Vector3(27.4, 0, -10.4), "alley_exit": Vector3(32, 0, -8.0),
		# lobby
		"entrance_in": Vector3(-10.5, 0, 7.5), "lobby_c": Vector3(-3, 0, 8), "lobby_e": Vector3(4, 0, 7.5),
		"lobby_s": Vector3(-1, 0, 14.6), "recep_front": Vector3(-3, 0, 4.2), "recep_gate": Vector3(1.4, 0, 4.2),
		"recep_back": Vector3(1.4, 0, 1.2), "recep": Vector3(-3, 0, 1.2), "recep_b": Vector3(-1.2, 0, 1.2),
		"elev_front": Vector3(6.5, 0, 1.4), "bo_door_l": Vector3(-9.4, 0, 1.4),
		"lobby_sw": Vector3(-4.2, 0, 11.6), "lobby_sofa_a": Vector3(-6.6, 0, 12.85), "lobby_sofa_b": Vector3(-5.4, 0, 12.85),
		"lobby_se": Vector3(1.8, 0, 11.6), "lobby2_sofa_a": Vector3(3.4, 0, 12.85), "lobby2_sofa_b": Vector3(4.6, 0, 12.85),
		"pool_in": Vector3(-1, 0, 15.0),
		# bar
		"bar_arch_w": Vector3(8.8, 0, 9.5), "bar_arch_e": Vector3(11.2, 0, 9.5), "bar_c": Vector3(16.5, 0, 9.5),
		"bar_t1": Vector3(14, 0, 11.9), "bar_t2": Vector3(14, 0, 7.1), "bar_seat_t1": Vector3(13.125, 0, 12.63),
		"bar_seat_t2": Vector3(14.875, 0, 6.37), "bar_counter": Vector3(23.0, 0, 8.0), "bar_counter_end": Vector3(23.0, 0, 2.8),
		"bar_back": Vector3(25.3, 0, 2.8), "bartender": Vector3(25.3, 0, 8.0), "bar_kit": Vector3(12.6, 0, 1.3),
		"bar_deal_a": Vector3(20.2, 0, 13.0), "bar_deal_b": Vector3(21.6, 0, 13.0), "bar_pool_in": Vector3(19, 0, 15.0),
		# service
		"bo_in_n": Vector3(-9.4, 0, -1.2), "bo_c": Vector3(-7, 0, -4), "bo_lockers": Vector3(-10.6, 0, -4.5),
		"bo_desk": Vector3(-4, 0, -2.6), "bo_in_s": Vector3(-5.4, 0, -6.8),
		"kit_in_n": Vector3(12.6, 0, -1.2), "kit_c": Vector3(13.5, 0, -5.0), "kit_wash": Vector3(10, 0, -6.2),
		"kit_locker": Vector3(16.6, 0, -3.0), "kit_in_s": Vector3(14.6, 0, -6.8),
		"sec_in": Vector3(21.6, 0, -6.8), "sec_c": Vector3(21.5, 0, -3.0), "sec_desk": Vector3(23.6, 0, -3.5),
		"sec_locker": Vector3(19.4, 0, -1.1),
		"core_in": Vector3(4.1, 0, -7.0), "stairs_front": Vector3(1.8, 0, -7.6), "stairs_bot": Vector3(1.8, 0, -7.2),
		"stairs_top": Vector3(1.8, y, -0.7),
		"cor_w": Vector3(-10.5, 0, -10), "cor_bo": Vector3(-5.4, 0, -9.8), "cor_core": Vector3(4.1, 0, -9.8),
		"cor_kit": Vector3(14.6, 0, -9.8), "cor_sec": Vector3(21.6, 0, -9.8), "cor_e": Vector3(24.6, 0, -10.4),
		"staff_exit_in": Vector3(25.4, 0, -10.4),
		# floor 7
		"f7_w": Vector3(-10.5, y, 1.5), "f7_hk": Vector3(-7.4, y, 1.5), "f7_702": Vector3(-6.4, y, 1.5),
		"f7_711": Vector3(-2, y, 1.5), "f7_core": Vector3(1.8, y, 1.5), "f7_703": Vector3(2.6, y, 1.5),
		"f7_elev": Vector3(6.5, y, 1.5), "f7_linen": Vector3(12.6, y, 1.5), "f7_suite": Vector3(16.7, y, 1.5),
		"f7_705": Vector3(20.6, y, 1.5), "f7_e": Vector3(24.5, y, 1.5),
		"hk_in": Vector3(-7.4, y, -1.0), "hk_c": Vector3(-8, y, -4.8), "hk_cart": Vector3(-9.5, y, -2.0),
		"linen_in": Vector3(12.6, y, -1.0), "linen_c": Vector3(12, y, -4.5), "linen_locker": Vector3(9.2, y, -5.0),
		"suite_in": Vector3(16.7, y, 4.2), "suite_living": Vector3(14, y, 5.6), "suite_sofa": Vector3(19, y, 7.7),
		"suite_desk": Vector3(23.5, y, 5.3), "suite_gap": Vector3(12.7, y, 8.0), "suite_bed": Vector3(12.7, y, 11.5),
	}
	for n in pts.keys():
		graph.add_point(n, pts[n])
	var edges := [
		["plaza_n", "plaza_c"], ["plaza_c", "taxi"], ["plaza_c", "entrance_out"], ["taxi", "entrance_out"],
		["plaza_c", "plaza_sw"], ["plaza_sw", "pool_w"], ["pool_w", "pool_nw"], ["pool_w", "pool_sw"], ["pool_sw", "pool_s"],
		["pool_s", "pool_e"], ["pool_e", "bar_pool_out"], ["pool_e", "terrace_e"], ["terrace_e", "alley_s"],
		["alley_s", "alley_n"], ["alley_n", "alley_exit"], ["alley_exit", "staff_exit_out"],
		["entrance_out", "entrance_in"], ["entrance_in", "lobby_c"], ["lobby_c", "lobby_e"], ["lobby_c", "recep_front"],
		["lobby_c", "lobby_sw"], ["lobby_sw", "lobby_sofa_b"], ["lobby_sofa_b", "lobby_sofa_a"], ["lobby_c", "lobby_s"],
		["lobby_s", "pool_in"], ["pool_in", "pool_nw"], ["lobby_e", "lobby_se"], ["lobby_se", "lobby2_sofa_a"],
		["lobby2_sofa_a", "lobby2_sofa_b"], ["lobby_e", "elev_front"], ["lobby_e", "recep_gate"], ["recep_gate", "recep_back"],
		["recep_back", "recep_b"], ["recep_b", "recep"], ["entrance_in", "bo_door_l"], ["bo_door_l", "bo_in_n"],
		["lobby_e", "bar_arch_w"], ["bar_arch_w", "bar_arch_e"], ["bar_arch_e", "bar_c"], ["bar_c", "bar_t1"],
		["bar_c", "bar_t2"], ["bar_t1", "bar_seat_t1"], ["bar_t2", "bar_seat_t2"], ["bar_c", "bar_counter"],
		["bar_c", "bar_counter_end"], ["bar_counter_end", "bar_back"], ["bar_back", "bartender"], ["bar_c", "bar_deal_a"],
		["bar_deal_a", "bar_deal_b"], ["bar_c", "bar_pool_in"], ["bar_pool_in", "bar_pool_out"], ["bar_arch_e", "bar_kit"],
		["bar_kit", "kit_in_n"], ["bar_c", "bar_kit"],
		["bo_in_n", "bo_c"], ["bo_c", "bo_lockers"], ["bo_c", "bo_desk"], ["bo_c", "bo_in_s"], ["bo_in_s", "cor_bo"],
		["kit_in_n", "kit_c"], ["kit_c", "kit_wash"], ["kit_c", "kit_locker"], ["kit_c", "kit_in_s"], ["kit_in_s", "cor_kit"],
		["sec_in", "sec_c"], ["sec_c", "sec_desk"], ["sec_c", "sec_locker"], ["sec_in", "cor_sec"],
		["core_in", "cor_core"], ["core_in", "stairs_front"], ["stairs_front", "stairs_bot"], ["stairs_bot", "stairs_top"],
		["stairs_top", "f7_core"],
		["cor_w", "cor_bo"], ["cor_bo", "cor_core"], ["cor_core", "cor_kit"], ["cor_kit", "cor_sec"], ["cor_sec", "cor_e"],
		["cor_e", "staff_exit_in"], ["staff_exit_in", "staff_exit_out"],
		["f7_w", "f7_hk"], ["f7_hk", "f7_702"], ["f7_702", "f7_711"], ["f7_711", "f7_core"], ["f7_core", "f7_703"],
		["f7_703", "f7_elev"], ["f7_elev", "f7_linen"], ["f7_linen", "f7_suite"], ["f7_suite", "f7_705"], ["f7_705", "f7_e"],
		["f7_hk", "hk_in"], ["hk_in", "hk_c"], ["hk_in", "hk_cart"], ["f7_linen", "linen_in"], ["linen_in", "linen_c"],
		["linen_c", "linen_locker"], ["f7_suite", "suite_in"], ["suite_in", "suite_living"], ["suite_in", "suite_desk"],
		["suite_living", "suite_sofa"], ["suite_living", "suite_gap"], ["suite_gap", "suite_bed"],
	]
	for e in edges:
		graph.connect_points(e[0], e[1])


# ------------------------------------------------------------------ doors & interactables
func _h_doors() -> void:
	var y := HY
	_door("main", Vector3(-12, 0, 7.5), 3.0, false, "", true, true, 3.0)
	_door("pool_lobby", Vector3(-1, 0, 16), 2.0, true, "", true, true, 2.6)
	_door("pool_bar", Vector3(19, 0, 16), 2.0, true, "", true, true, 2.6)
	_door("bo_lobby", Vector3(-9.4, 0, 0), 1.2, true)
	_door("bo_cor", Vector3(-5.4, 0, -8), 1.2, true)
	_door("core", Vector3(4.1, 0, -8), 1.2, true)
	_door("kit_bar", Vector3(12.6, 0, 0), 1.2, true)
	_door("kit_cor", Vector3(14.6, 0, -8), 1.2, true)
	_door("sec_cor", Vector3(21.6, 0, -8), 1.2, true)
	_door("staff_exit", Vector3(26, 0, -10.4), 1.2, false)
	_door("hk", Vector3(-7.4, y, 0), 1.2, true)
	_door("r702", Vector3(-6.4, y, 3), 1.2, true, "guest_room")
	_door("r711", Vector3(-2, y, 0), 1.2, true, "guest_room")
	_door("r703", Vector3(2.6, y, 3), 1.2, true, "guest_room")
	_door("linen", Vector3(12.6, y, 0), 1.2, true)
	_door("suite", Vector3(16.7, y, 3), 1.4, true, "suite701")
	_door("r705", Vector3(20.6, y, 0), 1.2, true, "guest_room")


func _h_interactables() -> void:
	var y := HY
	_pickup("room_key_712", Vector3(3.0, 0.52, 27.2), "card", false)
	_pickup("master_key", Vector3(-9.5, y + 0.97, -3.2), "card_gold", true)
	_pickup("courier_route", Vector3(23.0, 0.77, -5.0), "folder", true, "paper")
	for l in [["housekeeping", Vector3(-11.0, 0, -4.5)], ["waiter", Vector3(17.0, 0, -3.0)],
			["security", Vector3(18.9, 0, -1.1)], ["technician", Vector3(8.9, y, -5.0)]]:
		var lk := Locker.new()
		lk.name = "Locker_" + l[0]
		lk.position = l[1]
		lk.setup(l[0])
		root.add_child(lk)
		interactables.append(lk)
	for t in [["keycard", Vector3(-4.0, 0, -1.6)], ["copy", Vector3(23.5, y, 6.1)], ["cctv", Vector3(24.8, 0, -3.5)]]:
		var tm := Terminal.new()
		tm.name = "Terminal_" + t[0]
		tm.position = t[1]
		tm.setup(t[0])
		root.add_child(tm)
		interactables.append(tm)
	for f in [[0, Vector3(8.3, 0, 0.5)], [1, Vector3(8.3, y, 0.5)]]:
		var e := ElevatorPanel.new()
		e.name = "Elevator_%d" % f[0]
		e.position = f[1]
		e.setup(f[0])
		root.add_child(e)
		interactables.append(e)
		var pm := MeshInstance3D.new()
		var pbm := BoxMesh.new()
		pbm.size = Vector3(0.12, 0.25, 0.04)
		pm.mesh = pbm
		pm.material_override = b.mat("steel")
		pm.position = Vector3(0, 1.2, 0)
		e.add_child(pm)


func _h_lights() -> void:
	var warm := Color(1.0, 0.8, 0.58)
	var neutral := Color(1.0, 0.93, 0.85)
	var y := HY
	_omni(Vector3(-1, 3.3, 8), 1.6, 11.0, warm)
	_omni(Vector3(-6, 3.4, 3), 0.9, 6.0, warm)
	_omni(Vector3(16, 3.2, 9), 1.5, 10.0, Color(0.9, 0.55, 0.95))
	_omni(Vector3(24.5, 2.2, 8), 0.9, 5.0, Color(1.0, 0.6, 0.4))
	_omni(Vector3(-6, 3.5, -4), 1.0, 7.0, neutral)
	_omni(Vector3(12, 3.5, -4), 1.0, 8.0, Color(0.85, 0.9, 1.0))
	_omni(Vector3(22, 3.5, -4), 1.0, 6.0, neutral)
	_omni(Vector3(2.5, 3.5, -4), 0.8, 6.0, neutral)
	for xx in [-6.0, 6.0, 18.0]:
		_omni(Vector3(xx, 3.5, -10), 0.9, 8.0, Color(0.85, 0.9, 1.0))
	for xx in [-6.0, 6.0, 18.0]:
		_omni(Vector3(xx, y + 3.2, 1.5), 1.0, 8.0, warm)
	_omni(Vector3(-8, y + 3.2, -4), 0.8, 6.0, neutral)
	_omni(Vector3(12, y + 3.2, -4), 0.8, 6.0, neutral)
	_omni(Vector3(17, y + 3.2, 6), 1.2, 9.0, warm)
	_omni(Vector3(17, y + 3.2, 13), 0.9, 8.0, warm)
	_omni(Vector3(6, 0.5, 22), 1.6, 10.0, Color(0.4, 0.8, 1.0))
	_omni(Vector3(-25, 3.0, 7), 1.2, 9.0, Color(1.0, 0.78, 0.5))
	_omni(Vector3(30, 4.2, -10), 1.2, 9.0, Color(1.0, 0.78, 0.5))


func _h_signs() -> void:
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
	add.call("NORTH STAR", Vector3(-12.35, 9.1, 7.5), -PI * 0.5, 130, Color(0.98, 0.92, 0.75))
	add.call("NORTH STAR", Vector3(-6.2, 9.1, 16.35), 0.0, 90, Color(0.98, 0.92, 0.75))
	add.call(Loc.t("sign_h_bar"), Vector3(9.88, 3.3, 9.5), -PI * 0.5, 46, Color(0.9, 0.7, 1.0))
	add.call(Loc.t("sign_reception"), Vector3(-3, 1.32, 3.07), 0.0, 36, Color(0.2, 0.2, 0.22))
	add.call(Loc.t("sign_staff_only"), Vector3(-9.4, 2.75, 0.12), 0.0, 26, Color(0.9, 0.3, 0.25))
	add.call("701", Vector3(16.7, HY + 2.7, 2.88), PI, 40, Color(0.95, 0.85, 0.6))
	add.call(Loc.t("sign_h_floor"), Vector3(6.5, HY + 2.9, 0.12), 0.0, 34, Color(0.95, 0.85, 0.6))
	add.call(Loc.t("sign_h_taxi"), Vector3(-28.2, 2.2, 6.0), PI * 0.5, 40, Color(1.0, 0.85, 0.2))
