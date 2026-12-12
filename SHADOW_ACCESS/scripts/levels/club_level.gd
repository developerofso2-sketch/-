class_name ClubLevel
extends ComplexLevel
## Mission 2 "Red Lotus" — the syndicate's club-casino on a canal, at night, in the rain.
## ~68 x 62 m, two levels. Ground: wet street with taxis (north), foyer and cloakroom,
## casino hall (roulette, card tables, slots, bar), night club with dance floor and DJ
## booth, kitchen, dealers' staff room, security room, cash-counting room (secure).
## Upper (y = 4.2): VIP lounge, gallery over the casino, the accountant's room, the boss's
## office with a smoking balcony over the street, storage and the service stair.
## Back: an alley along the canal with a pier and a boat (second exit).

const CY := 4.2


func build(parent: Node3D, q: int = 1) -> void:
	root = parent
	quality = q
	up_y = CY
	b = LevelBuilder.new(parent, q)
	_c_ground()
	_c_shell()
	_c_upper()
	_c_stairs()
	_c_casino()
	_c_club()
	_c_service()
	_c_upper_furnish()
	_c_outside()
	_c_zones()
	_c_waypoints()
	_c_doors()
	_c_interactables()
	_c_lights()
	_c_signs()
	flee_points = ["street_w", "street_e", "alley_w", "pier"]
	spawn = Vector3(-8, 0.05, -27)
	spawn_yaw = deg_to_rad(180)
	elevator_ground = Vector3(0, 0, 0)
	elevator_upper = Vector3(0, CY, 0)
	nav_points = [
		{"pos": Vector3(-1, 0, 12.6), "kind": "stairs"}, {"pos": Vector3(-1, CY, 5.4), "kind": "stairs"},
		{"pos": Vector3(23, 0, 13.4), "kind": "stairs"}, {"pos": Vector3(23, CY, 6.4), "kind": "stairs"},
	]
	b.commit()


func atmosphere() -> Dictionary:
	return {
		"sky_top": Color(0.02, 0.025, 0.05), "sky_horizon": Color(0.12, 0.1, 0.16), "ground": Color(0.03, 0.03, 0.04),
		"sun_rot": Vector3(-55, 30, 0), "sun_color": Color(0.45, 0.55, 0.8), "sun_energy": 0.22, "sun_disc": 0.0,
		"ambient": Color(0.3, 0.3, 0.42), "ambient_energy": 0.42, "fog": Color(0.1, 0.1, 0.16), "fog_density": 0.012,
		"exposure": 1.25, "glow": 1.1, "rain": true, "storm": true, "outdoor_amb": "amb_rain",
		"music": "music_lounge", "music_zones": {"club": -6.0, "casino": -14.0, "vip": -13.0, "gallery": -15.0},
	}


func is_outdoors(p: Vector3) -> bool:
	return bool(zones.zone_at(p).get("outdoor", false))


# ------------------------------------------------------------------ geometry
func _c_ground() -> void:
	b.block(Vector3(-40, -0.6, -40), Vector3(40, 0.0, 34), "asphalt", true)
	b.block(Vector3(-40, 0.0, -22), Vector3(40, 0.03, -18), "paving", false)
	b.block(Vector3(-24, 0.0, -18), Vector3(24, 0.02, -10), "marble", false)
	b.block(Vector3(-24, 0.0, -10), Vector3(8, 0.02, 14), "carpet_red", false)
	b.block(Vector3(8, 0.0, -10), Vector3(24, 0.02, 6), "tiles_dark", false)
	b.block(Vector3(8, 0.0, 6), Vector3(24, 0.02, 14), "tiles", false)
	b.block(Vector3(6, 0.0, -18), Vector3(24, 0.025, -10), "vinyl", false)
	b.block(Vector3(-24, 0.0, -18), Vector3(-14, 0.025, -10), "concrete", false)
	# back alley and canal
	b.block(Vector3(-40, 0.0, 14), Vector3(40, 0.03, 22), "paving", false)
	b.block(Vector3(24, 0.0, -18), Vector3(34, 0.03, 14), "paving", false)
	b.block(Vector3(-40, -1.6, 22), Vector3(40, -1.2, 34), "water", true)
	b.block(Vector3(-40, -1.2, 22), Vector3(40, 0.0, 22.6), "bricks_dark", true)
	# the pier
	b.block(Vector3(4, -0.1, 22), Vector3(12, 0.05, 27), "deck", true)
	for x in [4.3, 7.9, 11.7]:
		for z in [24.0, 26.7]:
			b.cylinder(Vector3(x, -0.8, z), 0.12, 1.6, "bark", false)
	# canal edge railing
	b.railing(true, 22.0, -40, 4, 0.03)
	b.railing(true, 22.0, 12, 40, 0.03)
	# no walking into the water around the pier
	b.block(Vector3(-40, 0.0, 22.4), Vector3(4, 1.2, 22.6), "black", true)
	b.block(Vector3(12, 0.0, 22.4), Vector3(40, 1.2, 22.6), "black", true)
	b.block(Vector3(3.8, 0.05, 22.6), Vector3(4.0, 1.1, 27.2), "metal_dark", true)
	b.block(Vector3(12.0, 0.05, 22.6), Vector3(12.2, 1.1, 23.2), "metal_dark", true)
	b.block(Vector3(12.0, 0.05, 25.8), Vector3(12.2, 1.1, 27.2), "metal_dark", true)
	b.block(Vector3(12.0, -0.1, 23.2), Vector3(13.2, 0.05, 25.8), "deck", true)   # gangway to the boat
	b.block(Vector3(4.0, 0.05, 27.0), Vector3(12.0, 1.1, 27.2), "metal_dark", true)


func _c_shell() -> void:
	var H := 4.0
	# exterior (bricks); the street front is dark stone with a glass entrance
	b.wall_x(-18.0, -24, 24, 0, H, "stone_dark", [[-1.5, 1.5]], 3.0, 0.3)
	b.wall_x(14.0, -24, 24, 0, H, "bricks_dark", [[16.0, 17.2]], 2.5, 0.3)
	b.wall_z(-24.0, -18, 14, 0, H, "bricks_dark", [], 2.5, 0.3)
	b.wall_z(24.0, -18, 14, 0, H, "bricks_dark", [], 2.5, 0.3)
	# north band: cash room | cloakroom | foyer | staff room | security
	b.wall_z(-14.0, -18, -10, 0, H, "plaster", [[-12.8, -11.6]])
	b.wall_z(-6.0, -18, -10, 0, H, "plaster_warm", [[-16.0, -12.0]], 3.0)
	b.wall_z(6.0, -18, -10, 0, H, "plaster_warm", [[-12.8, -11.6]])
	b.wall_z(14.0, -18, -10, 0, H, "plaster", [[-12.8, -11.6]])
	b.wall_x(-10.0, -24, 24, 0, H, "plaster_warm", [[-1.5, 1.5], [9.0, 10.2], [18.0, 19.2]], 3.0)
	# casino | club | kitchen
	b.wall_z(8.0, -10, 14, 0, H, "bricks", [[-6.0, -2.0], [10.0, 11.2]], 3.2)
	b.wall_x(6.0, 8, 24, 0, H, "bricks", [[16.0, 17.2]])
	# ceiling slab (stair holes left open)
	b.block(Vector3(-24, 4.0, -18), Vector3(24, 4.2, 6), "ceiling")
	b.block(Vector3(-24, 4.0, 6), Vector3(-2, 4.2, 14), "ceiling")
	b.block(Vector3(0, 4.0, 6), Vector3(22, 4.2, 14), "ceiling")
	b.block(Vector3(-2, 4.0, 12), Vector3(0, 4.2, 14), "ceiling")
	b.block(Vector3(22, 4.0, 6), Vector3(24, 4.2, 7), "ceiling")
	b.block(Vector3(22, 4.0, 13), Vector3(24, 4.2, 14), "ceiling")
	# entrance canopy and red carpet
	b.block(Vector3(-4, 3.3, -22.5), Vector3(4, 3.5, -18.1), "metal_dark", false)
	b.block(Vector3(-3.9, 3.25, -22.4), Vector3(3.9, 3.3, -18.2), "neon_red", false)
	b.block(Vector3(-1.4, 0.03, -22), Vector3(1.4, 0.05, -18), "carpet_red", false)
	for x in [-3.6, 3.6]:
		b.cylinder(Vector3(x, 1.65, -22.2), 0.06, 3.3, "gold", false)


func _c_upper() -> void:
	var y := CY
	var H := 3.6
	b.block(Vector3(-24, y, -2), Vector3(-6, y + 0.02, 14), "carpet_red", false)
	b.block(Vector3(-24, y, -10), Vector3(-6, y + 0.02, -2), "woodfloor_dark", false)
	b.block(Vector3(-6, y, -10), Vector3(8, y + 0.02, 14), "woodfloor", false)
	b.block(Vector3(8, y, -18), Vector3(24, y + 0.02, 14), "concrete", false)
	b.block(Vector3(-24, y, -18), Vector3(8, y + 0.02, -10), "concrete_dark", false)
	# exterior
	b.wall_x(-18.0, -24, 24, y, H, "stone_dark", [[-17.1, -15.9]], 2.4, 0.3)
	b.wall_x(14.0, -24, 24, y, H, "bricks_dark", [], 2.5, 0.3)
	b.wall_z(-24.0, -18, 14, y, H, "bricks_dark", [], 2.5, 0.3)
	b.wall_z(24.0, -18, 14, y, H, "bricks_dark", [], 2.5, 0.3)
	# the north band upstairs is plant / ducts, closed off
	b.wall_x(-10.0, -24, 24, y, H, "concrete_dark", [[-17.1, -15.9]], 2.4)
	# boss office | accountant | gallery | lounge
	b.wall_x(-2.0, -24, -6, y, H, "woodfloor_dark", [[-19.0, -17.8]])
	b.wall_z(-12.0, -10, -2, y, H, "woodfloor_dark", [[-6.6, -5.4]])
	b.wall_z(-6.0, -10, 14, y, H, "plaster_warm", [[-6.6, -5.4], [3.0, 7.0]], 2.8)
	b.wall_z(8.0, -10, 14, y, H, "bricks", [[-8.0, -6.8]])
	b.wall_z(8.0, -18, -10, y, H, "bricks", [])
	# gallery railing around the stair hole
	b.railing(false, -2.0, 6.0, 12.0, y)
	b.railing(false, 0.0, 6.0, 12.0, y)
	b.railing(true, 12.0, -2.0, 0.0, y)
	b.railing(false, 22.0, 7.0, 13.0, y)
	# roof
	b.block(Vector3(-24, 7.8, -18), Vector3(24, 8.0, 14), "concrete_dark")
	# balcony over the street from the boss's office (outside the north wall)
	b.block(Vector3(-20, y - 0.2, -21.5), Vector3(-12, y, -18), "stone_dark", true)
	b.railing(true, -21.4, -20, -12, y)
	b.railing(false, -19.9, -21.4, -18, y)
	b.railing(false, -12.1, -21.4, -18, y)


func _c_stairs() -> void:
	# grand stair from the casino up to the gallery (goes north)
	b.stairs_z(-2.0, 0.0, 12.0, 6.0, 0.0, CY, 21, "marble")
	b.railing(false, -2.05, 6.0, 12.0, 0.0)
	b.railing(false, 0.05, 6.0, 12.0, 0.0)
	# service stair in the kitchen (goes north)
	b.stairs_z(22.0, 24.0, 13.0, 7.0, 0.0, CY, 21, "concrete_dark")
	b.railing(false, 21.95, 7.0, 13.0, 0.0)


func _table_felt(c: Vector3, w: float, d: float) -> void:
	b.box(c + Vector3(0, 0.42, 0), Vector3(w, 0.84, d), "wood", true)
	b.box(c + Vector3(0, 0.86, 0), Vector3(w - 0.12, 0.03, d - 0.12), "felt", false)
	b.box(c + Vector3(0, 0.86, 0), Vector3(w + 0.04, 0.05, d + 0.04), "leather", false)


func _c_casino() -> void:
	# roulette tables (round wheel in the middle) and card tables
	for c in [Vector3(-18, 0, -4), Vector3(-18, 0, 4), Vector3(-10, 0, -4), Vector3(-10, 0, 4)]:
		_table_felt(c, 3.0, 1.6)
		b.cylinder(c + Vector3(0.8, 0.9, 0), 0.32, 0.08, "wood", false)
		b.cylinder(c + Vector3(0.8, 0.94, 0), 0.22, 0.02, "gold", false)
		# players sit on the side facing the middle of the hall, the dealer stands opposite
		var side := 1.0 if c.z < 0.0 else -1.0
		for k in 3:
			chair(c + Vector3(-1.0 + k * 1.0, 0, 1.25 * side), Vector3(0, 0, -side), "velvet")
	# slot machines along the west wall
	for i in 8:
		var z := -8.0 + i * 1.6
		b.block(Vector3(-23.8, 0, z), Vector3(-23.0, 1.7, z + 1.1), "metal_dark", true)
		b.block(Vector3(-23.02, 0.9, z + 0.15), Vector3(-22.98, 1.45, z + 0.95), "neon_pink" if i % 2 == 0 else "neon_blue", false)
	# bar along the south wall
	b.block(Vector3(-22, 0, 11.6), Vector3(-6, 1.1, 12.4), "woodfloor_dark", true)
	b.block(Vector3(-22.05, 1.1, 11.55), Vector3(-5.95, 1.15, 12.45), "marble", false)
	b.block(Vector3(-22, 0, 13.4), Vector3(-6, 2.4, 13.85), "wood", true)
	b.block(Vector3(-22, 1.3, 13.38), Vector3(-6, 1.33, 13.4), "light_warm", false)
	for i in 14:
		b.cylinder(Vector3(-21.4 + i * 1.1, 1.5 + (i % 2) * 0.5, 13.6), 0.05, 0.3, "glass", false)
	for i in 7:
		b.cylinder(Vector3(-20.5 + i * 2.2, 0.38, 10.9), 0.2, 0.76, "leather", false)
	# chandeliers over the tables
	for c in [Vector3(-14, 3.4, 0)]:
		for i in 12:
			var a := TAU * i / 12.0
			b.box(c + Vector3(cos(a) * 2.2, 0, sin(a) * 2.2), Vector3(0.2, 0.35, 0.05), "light_warm", false)
		b.cylinder(c + Vector3(0, 0.25, 0), 2.4, 0.05, "gold", false)
	# cashier cage
	b.block(Vector3(2, 0, -9.8), Vector3(7.8, 1.1, -9.0), "wood", true)
	b.block(Vector3(2, 1.1, -9.05), Vector3(7.8, 2.6, -9.0), "glass", true, true)
	for p in [Vector3(-23, 0, 12.6), Vector3(7, 0, 12.6), Vector3(-5, 0, -9)]:
		plant(p, 1.2)


func _c_club() -> void:
	# dance floor with light tiles
	for i in 6:
		for k in 5:
			var mat := "neon_pink" if (i + k) % 3 == 0 else ("neon_blue" if (i + k) % 3 == 1 else "black")
			b.block(Vector3(11 + i * 1.6, 0.02, -6 + k * 1.6), Vector3(12.5 + i * 1.6, 0.05, -4.5 + k * 1.6), mat, false)
	# DJ booth (raised, east)
	b.block(Vector3(20, 0, -9.8), Vector3(23.8, 0.6, -6), "metal_dark", true)
	b.block(Vector3(20, 0.6, -6.3), Vector3(23.8, 1.6, -6.0), "black", true)
	b.block(Vector3(20.5, 1.2, -6.0), Vector3(23.3, 1.25, -5.95), "neon_blue", false)
	b.block(Vector3(20.2, 0.0, -6.0), Vector3(21.0, 0.6, -5.2), "metal_dark", true)   # step
	for x in [20.4, 23.4]:
		b.block(Vector3(x - 0.4, 0.6, -9.6), Vector3(x + 0.4, 2.2, -9.0), "black", true)
	# booths along the south wall
	for x in [10.0, 14.0, 19.5]:
		sofa(Vector3(x, 0, 4.8), 2.6, true, "velvet")
		coffee_table(Vector3(x, 0, 3.6), 1.2, 0.6)
	# neon strips on the ceiling
	for z in [-8.0, -3.0, 2.0]:
		b.block(Vector3(9, 3.9, z), Vector3(23, 3.95, z + 0.1), "neon_pink", false)


func _c_service() -> void:
	# dealers' staff room: lockers and a bench
	locker_bank(Vector3(6.2, 0, -17.8), Vector3(10.0, 2.0, -17.3), true)
	bench(Vector3(11.5, 0, -16.2), true)
	# security room
	b.block(Vector3(23.85, 1.2, -17.5), Vector3(23.95, 3.0, -12.0), "black", false)
	for zz in [-17.2, -15.4, -13.6]:
		b.block(Vector3(23.83, 1.3, zz), Vector3(23.85, 2.2, zz + 1.6), "screen_dark", false)
	b.block(Vector3(22.4, 0, -17.0), Vector3(23.3, 0.76, -12.5), "white", true)
	locker_bank(Vector3(14.2, 0, -17.8), Vector3(18.0, 2.0, -17.3), true, "metal_dark")
	# cash room: counting tables, money bags, safe
	b.block(Vector3(-20, 0, -16), Vector3(-16, 0.9, -14.6), "steel", true)
	for i in 5:
		b.box(Vector3(-19.4 + i * 0.7, 1.0, -15.3), Vector3(0.4, 0.18, 0.3), "fabric_beige", false)
	b.block(Vector3(-23.8, 0, -17.8), Vector3(-22.4, 1.8, -16.6), "metal_dark", true)
	# cloakroom counter and racks
	b.block(Vector3(-13.6, 0, -17.4), Vector3(-12.8, 1.1, -14.8), "wood", true)
	for i in 6:
		b.block(Vector3(-12.0 + i * 0.9, 1.2, -17.8), Vector3(-11.8 + i * 0.9, 2.2, -17.4), "fabric_gray", false)
	b.block(Vector3(-13.8, 1.95, -17.9), Vector3(-6.2, 2.0, -17.85), "steel", false)
	# kitchen: counters, stove, cold room
	b.block(Vector3(9, 0, 13.2), Vector3(15, 0.92, 13.9), "steel", true)
	b.block(Vector3(10, 0, 8.5), Vector3(14, 0.92, 9.6), "steel", true)
	b.block(Vector3(18.6, 0, 13.2), Vector3(21.6, 0.95, 13.9), "metal_dark", true)
	locker_bank(Vector3(8.2, 0, 6.4), Vector3(8.7, 2.0, 9.4), false)
	light_panel(Vector3(14, 3.98, 10), 3.0, 0.5)
	# foyer: reception desk and velvet ropes
	b.block(Vector3(-4, 0, -12.6), Vector3(-1.8, 1.1, -11.8), "woodfloor_dark", true)
	for x in [-3.0, 3.0]:
		b.cylinder(Vector3(x, 0.5, -15.5), 0.05, 1.0, "gold", false)


func _c_upper_furnish() -> void:
	var y := CY
	# VIP lounge: sofas around low tables, a private bar
	for c in [Vector3(-20, y, 4), Vector3(-12, y, 4), Vector3(-16, y, 10)]:
		sofa(c + Vector3(0, 0, 1.2), 2.6, true, "velvet")
		sofa(c + Vector3(0, 0, -1.4), 2.6, true, "leather")
		coffee_table(c, 1.4, 0.8)
	b.block(Vector3(-23.6, y, 0), Vector3(-22.8, y + 1.1, 8), "woodfloor_dark", true)
	b.block(Vector3(-23.65, y + 1.1, -0.05), Vector3(-22.75, y + 1.15, 8.05), "marble", false)
	for p in [Vector3(-7, y, 13), Vector3(-23, y, 13)]:
		plant(p, 1.2)
	# boss office: desk, safe, leather chairs, a wall of art
	b.block(Vector3(-20, y, -7), Vector3(-16, y + 0.78, -5.8), "woodfloor_dark", true)
	b.block(Vector3(-18.4, y + 0.78, -6.6), Vector3(-17.6, y + 1.1, -6.55), "screen", false)
	b.block(Vector3(-23.8, y, -9.8), Vector3(-22.6, y + 1.4, -8.6), "steel", true)
	art(Vector3(-20, y + 1.8, -9.88), Vector3(0, 0, 1), 3.0, 1.4, ["car_red", "gold", "black"])
	sofa(Vector3(-21, y, -3.2), 2.2, true, "leather")
	# accountant: desks with ledgers
	desk(Vector3(-9, y, -7), true, Vector3(0, 0, 1))
	shelf(Vector3(-11.8, y, -9.8), Vector3(-6.4, y + 2.2, -9.3))
	# gallery over the casino
	for z in [-8.0, 0.0]:
		round_table(Vector3(2, y, z), true)
	# storage: crates, the mobsters' changing corner
	for i in 4:
		b.box(Vector3(12 + i * 2.5, y + 0.6, -8), Vector3(1.6, 1.2, 1.2), "wood_light", true)
	locker_bank(Vector3(23.4, y, -2), Vector3(23.9, y + 2.0, 2), false, "metal_dark")
	for i in 3:
		b.box(Vector3(14 + i * 1.8, y + 0.5, 10), Vector3(1.2, 1.0, 1.2), "wood_light", true)


func _c_outside() -> void:
	# street: parked cars and taxis, lamps, a news kiosk
	car(Vector3(-20, 0, -29), true, "black")
	car(Vector3(-11, 0, -29), true, "hazard")
	car(Vector3(12, 0, -29), true, "car_red")
	car(Vector3(22, 0, -33), true, "car_white")
	for x in [-30.0, -14.0, 14.0, 30.0]:
		street_lamp(Vector3(x, 0, -23))
	b.block(Vector3(-36, 0, -24), Vector3(-33, 2.4, -21.5), "metal_dark", true)
	# side lane east: dumpsters and crates
	b.block(Vector3(30, 0, -6), Vector3(33.5, 1.4, -3.6), "container_green", true)
	b.block(Vector3(30, 0, 2), Vector3(33.5, 1.4, 4.4), "container_blue", true)
	# alley: a van, bins, the boat at the pier
	car(Vector3(-16, 0, 15.8), true, "car_white")
	for x in [-6.0, -4.6]:
		b.block(Vector3(x, 0, 14.3), Vector3(x + 1.2, 1.3, 15.3), "container_green", true)
	street_lamp(Vector3(0, 0, 21))
	street_lamp(Vector3(20, 0, 21))
	# the boat
	b.block(Vector3(13.0, -0.9, 23.0), Vector3(19.5, -0.1, 25.8), "white", true)
	b.block(Vector3(15.5, -0.1, 23.4), Vector3(18.0, 1.0, 25.4), "black", false)
	b.block(Vector3(13.2, -0.12, 23.2), Vector3(19.3, -0.08, 25.6), "deck", false)


# ------------------------------------------------------------------ zones
func _c_zones() -> void:
	var z := zones
	var y := CY
	z.add("street", "PUBLIC", Vector3(-40, -1, -40), Vector3(40, 10, -18), "amb_city", true)
	z.add("side_lane", "PUBLIC", Vector3(24, -1, -18), Vector3(40, 10, 14), "amb_city", true)
	z.add("alley", "PUBLIC", Vector3(-40, -1, 14), Vector3(40, 10, 34), "amb_city", true)
	var g0 := -1.0
	var g1 := 3.9
	z.add("foyer", "PUBLIC", Vector3(-6, g0, -18), Vector3(6, g1, -10), "amb_club")
	z.add("cloakroom", "PUBLIC", Vector3(-14, g0, -18), Vector3(-6, g1, -10), "amb_room")
	z.add("cash_room", "SECURE", Vector3(-24, g0, -18), Vector3(-14, g1, -10), "amb_hum")
	z.add("staff_room", "SERVICE", Vector3(6, g0, -18), Vector3(14, g1, -10), "amb_room")
	z.add("security_room", "SERVICE", Vector3(14, g0, -18), Vector3(24, g1, -10), "amb_room")
	z.add("casino", "PUBLIC", Vector3(-24, g0, -10), Vector3(8, g1, 14), "amb_club")
	z.add("club", "PUBLIC", Vector3(8, g0, -10), Vector3(24, g1, 6), "amb_club")
	z.add("dj_booth", "SERVICE", Vector3(20, g0, -10), Vector3(24, g1, -5.2), "amb_club")
	z.add("kitchen", "SERVICE", Vector3(8, g0, 6), Vector3(24, g1, 14), "amb_kitchen")
	var u0 := 3.9
	var u1 := 8.0
	z.add("vip", "EVENT", Vector3(-24, u0, -2), Vector3(-6, u1, 14), "amb_club")
	z.add("boss_office", "SECURE", Vector3(-24, u0, -10), Vector3(-12, u1, -2), "amb_room")
	z.add("accounts", "SECURE", Vector3(-12, u0, -10), Vector3(-6, u1, -2), "amb_room")
	z.add("gallery", "EVENT", Vector3(-6, u0, -10), Vector3(8, u1, 14), "amb_club")
	z.add("storage", "SERVICE", Vector3(8, u0, -10), Vector3(24, u1, 14), "amb_hum")
	z.add("balcony", "SECURE", Vector3(-20, u0, -21.5), Vector3(-12, u1, -18), "amb_city", true)
	z.add("exit_street", "PUBLIC", Vector3(-32, -1, -36), Vector3(-26, 6, -26), "amb_city", true)
	z.add("exit_boat", "PUBLIC", Vector3(13, -2, 22.6), Vector3(20, 4, 26), "amb_city", true)


# ------------------------------------------------------------------ waypoints
func _c_waypoints() -> void:
	var y := CY
	var pts := {
		# street
		"street_w": Vector3(-28, 0, -24), "street_c": Vector3(-8, 0, -23), "street_e": Vector3(20, 0, -23),
		"taxi": Vector3(-28, 0, -30), "queue": Vector3(-4.5, 0, -21), "door_out": Vector3(0, 0, -20.5),
		"lane_n": Vector3(28, 0, -20), "lane_c": Vector3(28.5, 0, -1), "lane_s": Vector3(28, 0, 17),
		# alley
		"alley_e": Vector3(20, 0, 18), "back_out": Vector3(16.6, 0, 15.6), "alley_c": Vector3(4, 0, 18),
		"alley_w": Vector3(-20, 0, 18), "pier": Vector3(8, 0, 24.5), "boat": Vector3(10.8, 0, 25.6),
		# foyer / cloakroom / cash room
		"door_in": Vector3(0, 0, -16.6), "foyer_c": Vector3(0, 0, -14), "foyer_desk": Vector3(-2.9, 0, -13.4),
		"foyer_s": Vector3(0, 0, -11.2), "cloak_arch": Vector3(-6, 0, -14), "cloak_c": Vector3(-10, 0, -14),
		"cloak_counter": Vector3(-12.2, 0, -16.0), "cash_door": Vector3(-12.8, 0, -12.2), "cash_c": Vector3(-19, 0, -13),
		"cash_table": Vector3(-20, 0, -13.6), "cash_safe": Vector3(-21.8, 0, -16.2),
		# staff room / security
		"staff_door": Vector3(7.2, 0, -12.2), "staff_c": Vector3(10, 0, -13.4), "staff_lockers": Vector3(8, 0, -16.7),
		"staff_club": Vector3(9.6, 0, -11.0), "sec_door": Vector3(15.2, 0, -12.2), "sec_c": Vector3(19, 0, -14),
		"sec_desk": Vector3(21.6, 0, -14.5), "sec_lockers": Vector3(16, 0, -16.7), "sec_club": Vector3(18.6, 0, -11.0),
		# casino
		"cas_n": Vector3(0, 0, -8.6), "cas_c": Vector3(-6, 0, 0), "cas_w": Vector3(-14, 0, 0),
		"cas_t1": Vector3(-18, 0, -2.2), "cas_t2": Vector3(-18, 0, 2.2), "cas_t3": Vector3(-10, 0, -2.2), "cas_t4": Vector3(-10, 0, 2.2),
		"dealer_1": Vector3(-18, 0, -5.4), "dealer_2": Vector3(-18, 0, 5.4), "dealer_3": Vector3(-10, 0, -5.4), "dealer_4": Vector3(-10, 0, 5.4),
		"slots_n": Vector3(-21.8, 0, -6), "slots_s": Vector3(-21.8, 0, 3), "bar_front": Vector3(-14, 0, 10.2),
		"bar_back": Vector3(-14, 0, 12.9), "bar_end": Vector3(-5.2, 0, 12.9), "bar_w": Vector3(-20, 0, 10.2),
		"cage": Vector3(5, 0, -8.2), "stairs_foot": Vector3(-1, 0, 13.2), "stairs_bot": Vector3(-1, 0, 12.4),
		"cas_s": Vector3(2, 0, 9.0), "stairs_e": Vector3(1.0, 0, 13.2), "aisle_n": Vector3(-14, 0, -6.6), "aisle_s": Vector3(-14, 0, 6.6), "cas_arch_w": Vector3(6.6, 0, -4), "cas_kit": Vector3(6.6, 0, 10.6),
		# club
		"club_arch": Vector3(9.4, 0, -4), "club_c": Vector3(15, 0, -3), "dance_1": Vector3(13, 0, -4.5),
		"dance_2": Vector3(16, 0, -2.5), "dance_3": Vector3(18, 0, -5), "dance_4": Vector3(14, 0, -1.0),
		"booth_1": Vector3(10, 0, 2.8), "booth_2": Vector3(14, 0, 2.8), "booth_3": Vector3(19.5, 0, 2.8),
		"dj_step": Vector3(20.6, 0, -4.6), "dj": Vector3(22, 0.6, -7.6), "club_kit": Vector3(16.6, 0, 4.9),
		# kitchen
		"kit_n": Vector3(16.6, 0, 7.2), "kit_c": Vector3(16, 0, 11), "kit_stove": Vector3(20, 0, 12.6),
		"kit_lockers": Vector3(9.4, 0, 8), "kit_w": Vector3(9.4, 0, 10.6), "kit_back": Vector3(16.6, 0, 12.9),
		"svc_stairs_front": Vector3(23, 0, 13.6), "svc_stairs_bot": Vector3(23, 0, 13.0), "svc_stairs_top": Vector3(23, y, 7.0),
		# upper
		"stairs_top": Vector3(-1, y, 6.0), "gal_s": Vector3(-1, y, 4.6), "gal_c": Vector3(2, y, -4), "gal_n": Vector3(4, y, -9.0),
		"gal_rail": Vector3(4, y, 4), "gal_arch": Vector3(-5, y, 5), "gal_acc": Vector3(-4.8, y, -6),
		"gal_store": Vector3(6.8, y, -7.4), "vip_arch": Vector3(-7.4, y, 5), "vip_c": Vector3(-15, y, 6),
		"vip_1": Vector3(-20, y, 6.6), "vip_1b": Vector3(-19, y, 6.6), "vip_2": Vector3(-12, y, 6.6), "vip_3": Vector3(-16, y, 12.6),
		"vip_bar": Vector3(-22, y, 4), "vip_n": Vector3(-18.4, y, -0.6), "vip_w": Vector3(-21, y, 1),
		"off_door": Vector3(-18.4, y, -3.0), "off_c": Vector3(-18, y, -5), "off_desk": Vector3(-18, y, -7.9),
		"off_safe": Vector3(-21.8, y, -8.0), "off_desk_w": Vector3(-20.6, y, -6.4), "off_e": Vector3(-14.5, y, -5.0), "off_sofa": Vector3(-21, y, -3.8), "off_acc": Vector3(-13, y, -6),
		"off_balc": Vector3(-16.5, y, -9.0), "balc_door": Vector3(-16.5, y, -18.8), "balc_rail": Vector3(-16.5, y, -20.6),
		"balc_w": Vector3(-19, y, -20.0), "north_band": Vector3(-16.5, y, -14), "acc_c": Vector3(-9, y, -5.4),
		"acc_desk": Vector3(-9, y, -6.4), "acc_door": Vector3(-6.8, y, -6),
		"store_door": Vector3(9.2, y, -7.4), "store_c": Vector3(15, y, -3), "store_lockers": Vector3(22.6, y, 0),
		"store_s": Vector3(15, y, 6.6),
	}
	for n in pts.keys():
		graph.add_point(n, pts[n])
	var edges := [
		["taxi", "street_w"], ["street_w", "street_c"], ["street_c", "queue"], ["queue", "door_out"], ["street_c", "street_e"],
		["street_e", "lane_n"], ["lane_n", "lane_c"], ["lane_c", "lane_s"], ["lane_s", "alley_e"], ["alley_e", "back_out"],
		["alley_e", "alley_c"], ["alley_c", "alley_w"], ["alley_c", "pier"], ["pier", "boat"], ["street_c", "door_out"],
		["door_out", "door_in"], ["door_in", "foyer_c"], ["foyer_c", "foyer_desk"], ["foyer_c", "foyer_s"], ["foyer_c", "cloak_arch"],
		["cloak_arch", "cloak_c"], ["cloak_c", "cloak_counter"], ["cloak_c", "cash_door"], ["cash_door", "cash_c"],
		["cash_c", "cash_table"], ["cash_c", "cash_safe"], ["foyer_s", "cas_n"], ["cas_n", "cas_c"], ["cas_n", "cage"],
		["cas_c", "cas_w"], ["cas_w", "cas_t1"], ["cas_w", "cas_t2"], ["cas_c", "cas_t3"], ["cas_c", "cas_t4"],
		["cas_w", "aisle_n"], ["cas_w", "aisle_s"], ["aisle_n", "cas_n"], ["aisle_s", "bar_front"],
		["aisle_n", "dealer_1"], ["aisle_n", "dealer_3"], ["aisle_s", "dealer_2"], ["aisle_s", "dealer_4"],
		["cas_w", "slots_n"], ["cas_w", "slots_s"], ["cas_w", "bar_w"], ["bar_w", "bar_front"], ["cas_c", "bar_front"],
		["bar_end", "bar_back"], ["cas_c", "cas_s"], ["cas_s", "stairs_e"], ["stairs_e", "stairs_foot"],
		["stairs_foot", "stairs_bot"], ["stairs_bot", "stairs_top"], ["cas_c", "cas_arch_w"], ["cas_arch_w", "club_arch"],
		["cas_s", "cas_kit"], ["cas_kit", "kit_w"], ["bar_end", "cas_s"],
		["club_arch", "club_c"], ["club_c", "dance_1"], ["club_c", "dance_2"], ["club_c", "dance_3"], ["club_c", "dance_4"],
		["club_c", "booth_2"], ["booth_2", "booth_1"], ["booth_2", "booth_3"], ["club_c", "dj_step"], ["dj_step", "dj"],
		["booth_3", "club_kit"], ["club_kit", "kit_n"], ["kit_n", "kit_c"], ["kit_c", "kit_stove"], ["kit_c", "kit_w"],
		["kit_w", "kit_lockers"], ["kit_c", "kit_back"], ["kit_back", "back_out"], ["kit_c", "svc_stairs_front"],
		["svc_stairs_front", "svc_stairs_bot"], ["svc_stairs_bot", "svc_stairs_top"],
		["club_c", "staff_club"], ["staff_club", "staff_c"], ["staff_c", "staff_lockers"], ["staff_c", "staff_door"],
		["staff_door", "foyer_c"], ["club_c", "sec_club"], ["sec_club", "sec_c"], ["sec_c", "sec_desk"], ["sec_c", "sec_lockers"],
		["sec_c", "sec_door"], ["sec_door", "staff_c"],
		["stairs_top", "gal_s"], ["gal_s", "gal_rail"], ["gal_s", "gal_arch"], ["gal_rail", "gal_c"], ["gal_c", "gal_n"],
		["gal_c", "gal_acc"], ["gal_n", "gal_store"], ["gal_arch", "vip_arch"], ["vip_arch", "vip_c"], ["vip_c", "vip_1"],
		["vip_1", "vip_1b"], ["vip_c", "vip_2"], ["vip_c", "vip_3"], ["vip_n", "vip_w"], ["vip_w", "vip_bar"], ["vip_c", "vip_n"],
		["vip_n", "off_door"], ["off_door", "off_c"], ["off_c", "off_desk_w"], ["off_desk_w", "off_desk"], ["off_desk_w", "off_safe"], ["off_c", "off_sofa"],
		["off_c", "off_e"], ["off_e", "off_acc"], ["off_acc", "acc_c"], ["acc_c", "acc_desk"], ["acc_c", "acc_door"], ["acc_door", "gal_acc"],
		["off_e", "off_balc"], ["off_balc", "north_band"], ["north_band", "balc_door"], ["balc_door", "balc_rail"],
		["balc_rail", "balc_w"], ["gal_store", "store_door"], ["store_door", "store_c"], ["store_c", "store_lockers"],
		["store_c", "store_s"], ["store_s", "svc_stairs_top"],
	]
	for e in edges:
		graph.connect_points(e[0], e[1])


# ------------------------------------------------------------------ doors & interactables
func _c_doors() -> void:
	var y := CY
	_door("main", Vector3(0, 0, -18), 3.0, true, "", true, true, 3.0)
	_door("cash", Vector3(-14, 0, -12.2), 1.2, false, "cash")
	_door("staff", Vector3(6, 0, -12.2), 1.2, false)
	_door("sec", Vector3(14, 0, -12.2), 1.2, false)
	_door("staff_club", Vector3(9.6, 0, -10), 1.2, true)
	_door("sec_club", Vector3(18.6, 0, -10), 1.2, true)
	_door("cas_kit", Vector3(8, 0, 10.6), 1.2, false)
	_door("club_kit", Vector3(16.6, 0, 6), 1.2, true)
	_door("back", Vector3(16.6, 0, 14), 1.2, true)
	_door("office", Vector3(-18.4, y, -2), 1.2, true, "boss_office")
	_door("off_acc", Vector3(-12, y, -6), 1.2, false)
	_door("acc", Vector3(-6, y, -6), 1.2, false)
	_door("north_band", Vector3(-16.5, y, -10), 1.2, true)
	_door("balcony", Vector3(-16.5, y, -18), 1.2, true, "", true)
	_door("store", Vector3(8, y, -7.4), 1.2, false)


func _c_interactables() -> void:
	var y := CY
	_pickup("safe_code", Vector3(-9.2, y + 0.78, -7.3), "paper", true, "paper")
	_pickup("wrench", Vector3(20.5, 0.97, 13.5), "key", true)
	_pickup("lotus_key", Vector3(22.6, 0.78, -13.0), "key", true)
	for l in [["dealer", Vector3(8.2, 0, -16.8)], ["security", Vector3(16.2, 0, -16.8)],
			["waiter", Vector3(9.0, 0, 8.0)], ["mobster", Vector3(22.8, y, 0.0)]]:
		var lk := Locker.new()
		lk.name = "Locker_" + l[0]
		lk.position = l[1]
		lk.setup(l[0])
		root.add_child(lk)
		interactables.append(lk)
	var tm := Terminal.new()
	tm.name = "Terminal_cctv"
	tm.position = Vector3(22.4, 0, -14.5)
	tm.setup("cctv")
	root.add_child(tm)
	interactables.append(tm)


func _c_lights() -> void:
	var warm := Color(1.0, 0.75, 0.5)
	var y := CY
	_omni(Vector3(-14, 3.2, 0), 1.6, 12.0, warm)
	_omni(Vector3(-4, 3.3, 0), 1.0, 9.0, warm)
	_omni(Vector3(-14, 3.2, 11), 1.0, 8.0, Color(1.0, 0.6, 0.35))
	_omni(Vector3(-21, 2.0, -1), 0.9, 7.0, Color(0.9, 0.3, 0.8))
	_omni(Vector3(15, 3.0, -4), 2.0, 11.0, Color(0.95, 0.2, 0.7))
	_omni(Vector3(21, 2.6, -7), 1.2, 6.0, Color(0.2, 0.55, 1.0))
	_omni(Vector3(14, 3.2, 3), 0.8, 7.0, Color(0.6, 0.2, 0.9))
	_omni(Vector3(0, 3.2, -14), 1.2, 8.0, warm)
	_omni(Vector3(-10, 3.2, -14), 0.7, 6.0, warm)
	_omni(Vector3(-19, 3.2, -14), 0.8, 7.0, Color(0.8, 0.9, 1.0))
	_omni(Vector3(10, 3.2, -14), 0.7, 6.0, Color(0.85, 0.9, 1.0))
	_omni(Vector3(19, 3.2, -14), 0.8, 7.0, Color(0.85, 0.9, 1.0))
	_omni(Vector3(15, 3.4, 10), 1.0, 9.0, Color(0.9, 0.95, 1.0))
	_omni(Vector3(-15, y + 3.0, 6), 1.3, 11.0, Color(0.95, 0.35, 0.45))
	_omni(Vector3(-18, y + 3.0, -6), 1.0, 8.0, warm)
	_omni(Vector3(-9, y + 3.0, -6), 0.7, 6.0, warm)
	_omni(Vector3(2, y + 3.0, 0), 1.0, 10.0, warm)
	_omni(Vector3(16, y + 3.0, 0), 0.6, 10.0, Color(0.8, 0.85, 1.0))
	_omni(Vector3(0, 3.0, -21), 1.6, 9.0, Color(1.0, 0.2, 0.25))
	_omni(Vector3(-16, y + 2.6, -20), 0.6, 6.0, warm)
	_omni(Vector3(8, 3.5, 20), 1.0, 10.0, Color(1.0, 0.75, 0.45))


func _c_signs() -> void:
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
	add.call(Loc.t("sign_lotus"), Vector3(0, 6.2, -18.35), PI, 170, Color(1.0, 0.18, 0.3))
	add.call("CASINO · CLUB", Vector3(0, 5.2, -18.35), PI, 70, Color(1.0, 0.85, 0.5))
	add.call(Loc.t("sign_staff_only"), Vector3(6.12, 2.75, -12.2), PI * 0.5, 26, Color(0.9, 0.3, 0.25))
	add.call("VIP", Vector3(-6.12, CY + 3.0, 5.0), -PI * 0.5, 60, Color(1.0, 0.8, 0.4))
	add.call(Loc.t("sign_club_kassa"), Vector3(5, 2.9, -9.0), PI, 34, Color(1.0, 0.85, 0.5))
