class_name PortLevel
extends ComplexLevel
## Mission 5 "Last Contract" — North Mole port at a foggy dawn. ~120 x 90 m.
## Outside the fence: the road and the gate checkpoint (north). Inside: the harbour office,
## a warehouse with racks and forklifts, a container yard, the quay with a gantry crane and
## its control booth, the archive container waiting to be loaded, the cargo ship
## "Nordwind" (deck at y = 3, superstructure roof and bridge at y = 6.2) and an east pier
## with Compass's boat. The crane can drop its load on the archive spot (accident).

const DECK := 3.0
const TOP := 6.2


func build(parent: Node3D, q: int = 1) -> void:
	root = parent
	quality = q
	up_y = TOP
	b = LevelBuilder.new(parent, q)
	_p_ground()
	_p_fence_gate()
	_p_office()
	_p_warehouse()
	_p_yard()
	_p_quay_crane()
	_p_ship()
	_p_zones()
	_p_waypoints()
	_p_doors()
	_p_interactables()
	_p_lights()
	_p_signs()
	flee_points = ["gate_out", "office_w", "pier_n", "yard_w"]
	spawn = Vector3(-34, 0.05, -46)
	spawn_yaw = PI
	elevator_ground = Vector3.ZERO
	elevator_upper = Vector3.ZERO
	nav_points = [
		{"pos": Vector3(0, 0, 29.4), "kind": "stairs"}, {"pos": Vector3(0, DECK, 35), "kind": "stairs"},
		{"pos": Vector3(17, DECK, 44.6), "kind": "stairs"}, {"pos": Vector3(17, TOP, 37.4), "kind": "stairs"},
	]
	b.commit()


func atmosphere() -> Dictionary:
	return {
		"sky_top": Color(0.32, 0.38, 0.5), "sky_horizon": Color(0.95, 0.66, 0.46), "ground": Color(0.25, 0.26, 0.28),
		"sun_rot": Vector3(-8, 70, 0), "sun_color": Color(1.0, 0.7, 0.48), "sun_energy": 0.9, "sun_disc": 6.0,
		"ambient": Color(0.55, 0.58, 0.66), "ambient_energy": 0.6, "fog": Color(0.62, 0.62, 0.66), "fog_density": 0.018,
		"exposure": 1.05, "glow": 0.7, "outdoor_amb": "amb_port", "horn_interval": 55.0,
		"music": "music_menu", "music_zones": {},
	}


# ------------------------------------------------------------------ geometry
func _p_ground() -> void:
	b.block(Vector3(-70, -0.6, -60), Vector3(70, 0.0, 30), "concrete_wet", true)
	b.block(Vector3(-70, 0.0, -60), Vector3(70, 0.02, -38), "asphalt", false)
	b.block(Vector3(-60, 0.0, 22), Vector3(60, 0.03, 30), "concrete", false)
	for x in range(-58, 60, 4):
		b.block(Vector3(x, 0.03, 23.8), Vector3(x + 2.2, 0.04, 24.0), "hazard", false)
	# the sea
	b.block(Vector3(-90, -2.0, 30), Vector3(90, -1.6, 110), "water", true)
	b.block(Vector3(-70, -1.6, 29.6), Vector3(70, 0.0, 30), "concrete_dark", true)
	# quay edge: bollards and a chain fence, open at the gangway and the east pier
	for x in range(-56, 60, 8):
		b.cylinder(Vector3(x, 0.35, 29.4), 0.25, 0.7, "metal_dark", true)
	b.railing(true, 29.8, -60, -2.0, 0.0, 1.0)
	b.railing(true, 29.8, 2.0, 40.0, 0.0, 1.0)
	b.railing(true, 29.8, 48.0, 60.0, 0.0, 1.0)
	# east pier with Compass's boat
	b.block(Vector3(40, -0.3, 30), Vector3(48, 0.0, 46), "deck", true)
	b.railing(false, 40.1, 30, 46, 0.0)
	b.railing(true, 45.9, 40, 48, 0.0)
	b.block(Vector3(47.9, 0.0, 30), Vector3(48.0, 1.0, 38), "metal_dark", true)
	b.block(Vector3(47.9, 0.0, 42), Vector3(48.0, 1.0, 46), "metal_dark", true)
	b.block(Vector3(48.0, -0.3, 38), Vector3(49.2, 0.0, 42), "deck", true)
	b.block(Vector3(49.2, -1.2, 37.2), Vector3(55.5, -0.2, 43.0), "white", true)
	b.block(Vector3(51.5, -0.2, 38.0), Vector3(54.2, 1.1, 42.2), "black", false)
	b.block(Vector3(49.4, -0.25, 37.4), Vector3(55.3, -0.2, 42.8), "deck", false)


func _p_fence_gate() -> void:
	# perimeter fence (chain link look: dark mesh panels) with the gate gap
	b.block(Vector3(-60, 0, -36.2), Vector3(-40, 2.6, -36.0), "metal_dark", true)
	b.block(Vector3(-28, 0, -36.2), Vector3(60, 2.6, -36.0), "metal_dark", true)
	b.block(Vector3(-60.2, 0, -36), Vector3(-60, 2.6, 30), "metal_dark", true)
	b.block(Vector3(60, 0, -36), Vector3(60.2, 2.6, 30), "metal_dark", true)
	# checkpoint: booth and barrier
	b.block(Vector3(-40, 0, -40), Vector3(-36.5, 2.8, -37), "painted_metal", true)
	b.block(Vector3(-40.1, 1.2, -40.1), Vector3(-36.4, 2.2, -36.9), "glass_frosted", false)
	b.block(Vector3(-40.2, 2.8, -40.3), Vector3(-36.3, 3.0, -36.7), "metal_dark", true)
	b.block(Vector3(-36, 0.9, -36.15), Vector3(-29, 1.05, -36.0), "hazard", false)
	# trucks waiting outside
	car(Vector3(-20, 0, -48), true, "container_blue")
	car(Vector3(-8, 0, -48), true, "container_red")
	car(Vector3(-56, 0, -50), true, "black")
	for x in [-50.0, -30.0, -10.0, 10.0]:
		street_lamp(Vector3(x, 0, -39))


func _p_office() -> void:
	var H := 3.6
	b.block(Vector3(-46, 0, -14), Vector3(-30, 0.03, 2), "vinyl", false)
	b.wall_x(-14.0, -46, -30, 0, H, "bricks", [], 2.5, 0.3)
	b.wall_x(2.0, -46, -30, 0, H, "bricks", [[-36.0, -34.8]], 2.5, 0.3)
	b.wall_z(-46.0, -14, 2, 0, H, "bricks", [], 2.5, 0.3)
	b.wall_z(-30.0, -14, 2, 0, H, "bricks", [[-6.6, -5.4]], 2.5, 0.3)
	b.wall_x(-5.0, -46, -36, 0, H, "plaster", [[-41.0, -39.8]])
	b.wall_z(-36.0, -14, -5, 0, H, "plaster", [])
	b.block(Vector3(-46, H, -14), Vector3(-30, H + 0.3, 2), "metalplates")
	# harbour master's room (north-west) and the open office
	desk(Vector3(-41, 0, -10), true, Vector3(0, 0, 1))
	shelf(Vector3(-45.8, 0, -13.6), Vector3(-45.3, 2.2, -7))
	desk(Vector3(-34, 0, -10), true, Vector3(0, 0, 1))
	desk(Vector3(-34, 0, -1), true, Vector3(0, 0, -1))
	desk(Vector3(-41, 0, -1), true, Vector3(0, 0, -1))
	b.block(Vector3(-45.8, 0, -2), Vector3(-44.8, 1.9, 1.6), "metal_dark", true)
	b.block(Vector3(-37, 1.2, 1.85), Vector3(-31, 2.4, 1.9), "screen_dark", false)
	locker_bank(Vector3(-35.6, 0, -13.8), Vector3(-30.6, 2.0, -13.3), true, "metal_dark")
	light_panel(Vector3(-38, H - 0.02, -6), 3.0, 0.6)


func _p_warehouse() -> void:
	var H := 9.0
	b.block(Vector3(-10, 0, -26), Vector3(22, 0.03, -4), "concrete_dark", false)
	b.wall_x(-26.0, -10, 22, 0, H, "metalplates", [], 2.5, 0.3)
	b.wall_x(-4.0, -10, 22, 0, H, "metalplates", [[-4.0, 0.0], [14.0, 18.0]], 4.5, 0.3)
	b.wall_z(-10.0, -26, -4, 0, H, "metalplates", [[-12.0, -10.8]], 2.5, 0.3)
	b.wall_z(22.0, -26, -4, 0, H, "metalplates", [], 2.5, 0.3)
	b.block(Vector3(-10, H, -26), Vector3(22, H + 0.3, -4), "metalplates")
	# racks with pallets
	for x in [-6.0, 2.0, 10.0]:
		for z in [-23.0, -15.0]:
			b.block(Vector3(x - 0.1, 0, z), Vector3(x + 0.1, 5.0, z + 5.0), "hazard", true)
			b.block(Vector3(x + 2.9, 0, z), Vector3(x + 3.1, 5.0, z + 5.0), "hazard", true)
			for lv in [0.0, 1.8, 3.6]:
				b.block(Vector3(x, lv + 0.1, z), Vector3(x + 3.0, lv + 0.2, z + 5.0), "metal_dark", false)
				b.block(Vector3(x + 0.3, lv + 0.2, z + 0.4), Vector3(x + 2.7, lv + 1.2, z + 4.6), "wood_light", false)
	# forklift
	b.block(Vector3(16, 0, -12), Vector3(17.4, 1.4, -9.8), "hazard", true)
	b.block(Vector3(16.1, 1.4, -11.6), Vector3(17.3, 2.4, -10.0), "black", false)
	b.block(Vector3(16.3, 0, -13.4), Vector3(17.1, 0.1, -12.0), "metal_dark", false)
	# foreman's glass box
	b.glass_wall(true, -19.0, 16, 22, 0, 3.0, [[17.0, 18.2]], 2.4)
	b.glass_wall(false, 16.0, -26, -19, 0, 3.0, [], 2.4)
	b.block(Vector3(16, 3.0, -26), Vector3(22, 3.2, -19), "metal_dark", true)
	desk(Vector3(19, 0, -24), true, Vector3(0, 0, 1))
	for p in [Vector3(-4, 8.8, -15), Vector3(8, 8.8, -15)]:
		light_panel(p, 4.0, 0.6)


func _container(c: Vector3, along_x: bool, mat: String) -> void:
	var s := Vector3(6.0, 2.6, 2.4) if along_x else Vector3(2.4, 2.6, 6.0)
	b.box(c + Vector3(0, 1.3, 0), s, mat, true)
	# door end ribs
	var e := Vector3(s.x * 0.5 + 0.01, 0, 0) if along_x else Vector3(0, 0, s.z * 0.5 + 0.01)
	b.box(c + Vector3(0, 1.3, 0) + e, Vector3(0.04, 2.5, 2.2) if along_x else Vector3(2.2, 2.5, 0.04), "metal_dark", false)


func _p_yard() -> void:
	var mats := ["container_red", "container_blue", "container_green", "container_orange"]
	var i := 0
	# stacks between the warehouse and the quay, with aisles at x = -20, 0, 26 and z = 6
	for row in [[-36.0, 0.0], [-36.0, 12.0], [-28.0, 0.0], [-28.0, 12.0], [-12.0, 2.0], [-12.0, 14.0],
			[8.0, 2.0], [8.0, 14.0], [16.0, 2.0], [16.0, 14.0], [36.0, -2.0], [36.0, 10.0], [44.0, -2.0], [44.0, 10.0]]:
		var c := Vector3(row[0], 0, row[1])
		var h := 1 + (i % 3)
		for k in h:
			_container(c + Vector3(0, k * 2.6, 0), false, mats[(i + k) % 4])
		i += 1
	# loose ones lying along the warehouse
	_container(Vector3(30, 0, -14), true, "container_green")
	_container(Vector3(30, 2.6, -14), true, "container_red")
	# reach stacker
	b.block(Vector3(50, 0, 14), Vector3(52.6, 2.2, 19), "hazard", true)
	b.block(Vector3(50.4, 2.2, 17.5), Vector3(52.2, 3.6, 19.0), "glass_frosted", false)
	b.block(Vector3(50.8, 2.2, 13), Vector3(51.8, 6.5, 14), "metal_dark", false)


func _p_quay_crane() -> void:
	# gantry crane straddling the archive spot, boom over the ship
	for p in [Vector3(-10, 0, 22.5), Vector3(-10, 0, 29), Vector3(10, 0, 22.5), Vector3(10, 0, 29)]:
		b.block(p - Vector3(0.6, 0, 0.6), p + Vector3(0.6, 20, 0.6), "container_orange", true)
	b.block(Vector3(-11, 20, 21.6), Vector3(11, 21.4, 29.9), "container_orange", false)
	b.block(Vector3(-1.2, 20.2, 21.6), Vector3(1.2, 21.2, 46), "container_orange", false)
	b.block(Vector3(-1.4, 17.4, 25.2), Vector3(1.4, 20.0, 27.4), "glass_frosted", false)   # cabin
	b.block(Vector3(-0.04, 4.0, 25.96), Vector3(0.04, 20.0, 26.04), "black", false)       # cable
	b.block(Vector3(-1.4, 3.6, 25.0), Vector3(1.4, 4.0, 27.0), "hazard", false)            # spreader
	# rails
	for z in [22.5, 29.0]:
		b.block(Vector3(-60, 0.02, z - 0.1), Vector3(60, 0.06, z + 0.1), "steel", false)
	# control booth
	b.wall_z(12.0, 22.6, 25.2, 0, 2.6, "painted_metal", [[23.4, 24.4]], 2.2, 0.12)
	b.wall_z(14.6, 22.6, 25.2, 0, 2.6, "painted_metal", [], 2.2, 0.12)
	b.wall_x(22.6, 12.0, 14.6, 0, 2.6, "painted_metal", [], 2.2, 0.12)
	b.wall_x(25.2, 12.0, 14.6, 0, 2.6, "painted_metal", [], 2.2, 0.12)
	b.block(Vector3(11.9, 2.6, 22.5), Vector3(14.7, 2.8, 25.3), "painted_metal", true)
	b.block(Vector3(13.6, 0, 22.8), Vector3(14.4, 1.0, 25.0), "metal_dark", true)
	# the archive container on the quay, under the crane
	_container(Vector3(0, 0, 25.0), true, "container_orange")
	b.box(Vector3(0, 2.75, 25.0), Vector3(1.2, 0.1, 0.8), "warning_red", false)


func _p_ship() -> void:
	var y := DECK
	# hull and deck
	b.block(Vector3(-30, -3.0, 34), Vector3(30, y, 46), "container_blue", true)
	b.block(Vector3(-30, -3.0, 33.8), Vector3(30, -0.4, 34), "warning_red", false)
	b.block(Vector3(-30, y, 34), Vector3(30, y + 0.02, 46), "diamond", false)
	b.block(Vector3(30, -3.0, 36), Vector3(34, y, 44), "container_blue", true)        # bow
	b.block(Vector3(-32, -3.0, 35), Vector3(-30, y, 45), "container_blue", true)      # stern
	# bulwarks
	b.railing(true, 34.1, -30, -1.6, y)
	b.railing(true, 34.1, 1.6, 30, y)
	b.railing(true, 45.9, -30, 30, y)
	b.railing(false, -29.9, 34, 46, y)
	b.railing(false, 33.9, 36, 44, y)
	# gangway from the quay
	b.stairs_z(-1.4, 1.4, 30.0, 34.0, 0.0, y, 12, "diamond")
	b.railing(false, -1.45, 30.0, 34.0, 0.0)
	b.railing(false, 1.45, 30.0, 34.0, 0.0)
	# hatch covers and deck containers
	for x in [-24.0, -14.0]:
		b.block(Vector3(x, y, 36.5), Vector3(x + 8, y + 0.6, 43.5), "painted_metal", true)
	_container(Vector3(6, y, 37.5), true, "container_red")
	_container(Vector3(6, y, 42.5), true, "container_green")
	_container(Vector3(6, y + 2.6, 42.5), true, "container_blue")
	# superstructure (aft, east) with the bridge on top
	b.block(Vector3(18, y, 36), Vector3(28, TOP, 44), "white", true)
	for z in [37.0, 39.4, 41.8]:
		b.block(Vector3(17.98, y + 1.4, z), Vector3(18.0, y + 2.2, z + 1.4), "glass", false)
	# outside stair up to the bridge deck (goes north) and its landing
	b.stairs_z(16.0, 18.0, 44.0, 38.0, y, TOP - y, 16, "diamond")
	b.railing(false, 15.95, 38.0, 44.0, y)
	b.block(Vector3(16, TOP - 0.2, 35.6), Vector3(18, TOP, 38), "diamond", true)
	b.block(Vector3(18, TOP, 36), Vector3(28, TOP + 0.02, 44), "deck", false)
	b.railing(true, 35.7, 16, 28, TOP)
	b.railing(true, 44.0, 18, 28, TOP)
	b.railing(false, 27.9, 36, 44, TOP)
	b.railing(false, 16.05, 35.6, 37.6, TOP)
	# the bridge: glass box
	b.glass_wall(false, 20.0, 37, 43, TOP, 2.8, [[39.0, 40.2]], 2.3, 2.0)
	b.glass_wall(false, 27.0, 37, 43, TOP, 2.8, [], 2.3, 2.0)
	b.glass_wall(true, 37.0, 20, 27, TOP, 2.8, [], 2.3, 2.0)
	b.glass_wall(true, 43.0, 20, 27, TOP, 2.8, [], 2.3, 2.0)
	b.block(Vector3(19.8, TOP + 2.8, 36.8), Vector3(27.2, TOP + 3.0, 43.2), "white", true)
	b.block(Vector3(25.8, TOP, 37.6), Vector3(26.6, TOP + 1.1, 42.4), "metal_dark", true)   # console
	b.block(Vector3(25.8, TOP + 1.1, 38.0), Vector3(26.6, TOP + 1.12, 42.0), "screen_green", false)
	b.block(Vector3(21.0, TOP, 41.6), Vector3(22.6, TOP + 0.76, 42.6), "wood", true)          # chart table
	# funnel and mast
	b.block(Vector3(22, TOP + 3.0, 39), Vector3(25, TOP + 7.0, 41), "container_red", false)
	b.block(Vector3(-27.2, y, 39.8), Vector3(-26.8, y + 12.0, 40.2), "metal_dark", false)


# ------------------------------------------------------------------ zones
func _p_zones() -> void:
	var z := zones
	z.add("outside_gate", "PUBLIC", Vector3(-70, -1, -60), Vector3(70, 10, -36), "amb_city", true)
	z.add("checkpoint", "SERVICE", Vector3(-41, -1, -40.5), Vector3(-36, 5, -36.5), "amb_room")
	z.add("yard", "TECH", Vector3(-60, -1, -36), Vector3(60, 10, 22), "amb_city", true)
	z.add("quay", "TECH", Vector3(-60, -1, 22), Vector3(60, 10, 30), "amb_city", true)
	z.add("pier", "TECH", Vector3(40, -2, 30), Vector3(49.2, 6, 46), "amb_city", true)
	z.add("office", "OFFICE", Vector3(-46, -1, -14), Vector3(-30, 3.6, 2), "amb_room")
	z.add("master_room", "SECURE", Vector3(-46, -1, -14), Vector3(-36, 3.6, -5), "amb_room")
	z.add("warehouse", "SERVICE", Vector3(-10, -1, -26), Vector3(22, 9, -4), "amb_hum")
	z.add("foreman_box", "SERVICE", Vector3(16, -1, -26), Vector3(22, 3, -19), "amb_room")
	z.add("crane_booth", "TECH", Vector3(12, -1, 22.6), Vector3(14.6, 3, 25.2), "amb_hum")
	z.add("ship_deck", "SECURE", Vector3(-32, DECK - 1.0, 33.9), Vector3(34, DECK + 3.0, 46), "amb_city", true)
	z.add("gangway", "SECURE", Vector3(-1.6, -1, 30), Vector3(1.6, DECK + 2.0, 34), "amb_city", true)
	z.add("bridge_deck", "SECURE", Vector3(16, TOP - 1.0, 35.6), Vector3(28, TOP + 3.0, 44), "amb_city", true)
	z.add("ship_bridge", "SECURE", Vector3(20, TOP - 0.5, 37), Vector3(27, TOP + 3.0, 43), "amb_room")
	z.add("exit_gate", "PUBLIC", Vector3(-48, -1, -60), Vector3(-36, 6, -52), "amb_city", true)
	z.add("exit_boat", "PUBLIC", Vector3(49.2, -2, 37.2), Vector3(55.5, 4, 43), "amb_city", true)


# ------------------------------------------------------------------ waypoints
func _p_waypoints() -> void:
	var y := DECK
	var t := TOP
	var pts := {
		# outside and the gate
		"road_w": Vector3(-50, 0, -44), "road_c": Vector3(-30, 0, -44), "road_e": Vector3(0, 0, -44),
		"gate_out": Vector3(-34, 0, -38.5), "booth": Vector3(-35.8, 0, -38.6), "gate_in": Vector3(-34, 0, -33),
		"exit_road": Vector3(-42, 0, -55),
		# office
		"office_door_out": Vector3(-28.6, 0, -6), "office_door_in": Vector3(-31.4, 0, -6), "office_c": Vector3(-33, 0, -6),
		"office_desk_1": Vector3(-34, 0, -9.0), "office_desk_2": Vector3(-34, 0, -2.0), "office_desk_3": Vector3(-41, 0, -2.0),
		"office_lockers": Vector3(-33, 0, -12.6), "master_door": Vector3(-40.4, 0, -4.2), "master_c": Vector3(-41, 0, -7.6),
		"master_desk": Vector3(-41, 0, -9.0), "master_shelf": Vector3(-44.6, 0, -11), "office_screens": Vector3(-34, 0, 0.8),
		"office_w": Vector3(-35.4, 0, 1.2), "office_s_out": Vector3(-35.4, 0, 3.4),
		# yard paths
		"yard_nw": Vector3(-34, 0, -28), "yard_n": Vector3(-20, 0, -30), "yard_w": Vector3(-20, 0, -10), "yard_c": Vector3(-20, 0, 6),
		"yard_s": Vector3(-20, 0, 20), "aisle_c_n": Vector3(0, 0, 0), "aisle_c": Vector3(0, 0, 8), "aisle_c_s": Vector3(0, 0, 20),
		"yard_e_n": Vector3(26, 0, -4), "yard_e": Vector3(26, 0, 12), "yard_e_s": Vector3(26, 0, 20), "yard_far_e": Vector3(52, 0, 4),
		"stacker": Vector3(49.0, 0, 16.5), "wh_s_door": Vector3(-2, 0, -2.6), "wh_s_door2": Vector3(16, 0, -2.6),
		# warehouse
		"wh_c": Vector3(6, 0, -9), "wh_w": Vector3(-6, 0, -9), "wh_rack_1": Vector3(0, 0, -17), "wh_rack_2": Vector3(8, 0, -17),
		"wh_rack_3": Vector3(0, 0, -21), "wh_fork": Vector3(14.8, 0, -11), "wh_side_in": Vector3(-8.8, 0, -11.4),
		"wh_side_out": Vector3(-11.4, 0, -11.4), "foreman_door": Vector3(17.6, 0, -18.2), "foreman_c": Vector3(19, 0, -21.6),
		"foreman_desk": Vector3(19, 0, -23.0),
		# quay and crane
		"quay_w": Vector3(-30, 0, 26), "quay_c": Vector3(-6, 0, 27.6), "archive_n": Vector3(0, 0, 23.4), "archive_spot": Vector3(-3.8, 0, 25),
		"quay_e": Vector3(20, 0, 26), "booth_in": Vector3(13.3, 0, 23.9), "booth_door": Vector3(11.2, 0, 23.9), "quay_far_e": Vector3(36, 0, 26),
		"gangway_bot": Vector3(0, 0, 29.4), "gangway_top": Vector3(0, y, 34.6), "pier_n": Vector3(44, 0, 28), "pier_c": Vector3(44, 0, 38),
		"boat": Vector3(51.5, 0, 40),
		# ship deck
		"deck_c": Vector3(0, y, 35.4), "deck_w": Vector3(-12, y, 35.4), "deck_aft_w": Vector3(-28, y, 40), "deck_s": Vector3(-6, y, 45),
		"hatch_view": Vector3(-18, y, 44.9), "deck_e": Vector3(13, y, 35.4), "deck_cont": Vector3(12, y, 40),
		"stair_bot": Vector3(17, y, 44.8), "stair_top": Vector3(17, t, 37.2), "bridge_landing": Vector3(17, t, 36.4),
		"bdeck_n": Vector3(19, t, 39.6), "bridge_in": Vector3(21, t, 39.6), "bridge_c": Vector3(23.5, t, 40), "helm": Vector3(25.3, t, 40),
		"chart": Vector3(21.8, t, 41.2), "bdeck_e": Vector3(19, t, 43.4), "bow": Vector3(31, y, 40),
		"deck_sw": Vector3(-26, y, 45), "deck_se": Vector3(14.5, y, 45), "deck_ne": Vector3(29, y, 35.2),
		"quay_s": Vector3(4, 0, 28.2), "booth_w": Vector3(11.2, 0, 26.4), "wh_aisle": Vector3(0, 0, -9), "yard_e_mid": Vector3(26, 0, 4),
	}
	for n in pts.keys():
		graph.add_point(n, pts[n])
	var edges := [
		["exit_road", "road_w"], ["road_w", "road_c"], ["road_c", "road_e"], ["road_c", "gate_out"], ["gate_out", "booth"],
		["gate_out", "gate_in"], ["gate_in", "yard_nw"], ["yard_nw", "yard_n"], ["yard_n", "yard_w"], ["yard_nw", "office_door_out"],
		["office_door_out", "office_door_in"], ["office_door_in", "office_c"], ["office_c", "office_desk_1"], ["office_c", "office_desk_2"],
		["office_desk_2", "office_desk_3"], ["office_c", "office_lockers"], ["office_desk_3", "master_door"], ["master_door", "master_c"],
		["master_c", "master_desk"], ["master_c", "master_shelf"], ["office_desk_2", "office_screens"], ["office_screens", "office_w"],
		["office_w", "office_s_out"], ["office_s_out", "yard_c"], ["office_door_out", "yard_w"],
		["yard_w", "wh_side_out"], ["wh_side_out", "wh_side_in"], ["wh_side_in", "wh_w"], ["yard_w", "yard_c"], ["yard_c", "yard_s"],
		["yard_n", "aisle_c_n"], ["aisle_c_n", "wh_s_door"], ["wh_s_door", "wh_aisle"], ["wh_aisle", "wh_w"], ["wh_aisle", "wh_c"], ["wh_aisle", "wh_rack_1"],
		["wh_c", "wh_rack_2"], ["wh_rack_1", "wh_rack_3"], ["wh_c", "wh_fork"], ["wh_fork", "foreman_door"], ["foreman_door", "foreman_c"],
		["foreman_c", "foreman_desk"], ["wh_c", "wh_s_door2"], ["wh_s_door2", "yard_e_n"], ["aisle_c_n", "aisle_c"], ["aisle_c", "aisle_c_s"],
		["yard_c", "aisle_c"], ["aisle_c", "yard_e"], ["yard_e_n", "yard_e_mid"], ["yard_e_mid", "yard_e"], ["yard_e", "yard_e_s"],
		["yard_e_mid", "yard_far_e"], ["yard_far_e", "stacker"], ["yard_far_e", "pier_n"],
		["yard_s", "quay_w"], ["aisle_c_s", "archive_n"], ["quay_w", "quay_c"], ["quay_c", "archive_spot"], ["archive_n", "archive_spot"],
		["quay_c", "quay_s"], ["quay_s", "gangway_bot"], ["quay_s", "quay_e"], ["yard_e_s", "quay_e"], ["quay_e", "booth_w"], ["booth_w", "booth_door"], ["booth_door", "booth_in"],
		["quay_e", "quay_far_e"], ["quay_far_e", "pier_n"], ["pier_n", "pier_c"], ["pier_c", "boat"], ["gangway_bot", "gangway_top"],
		["gangway_top", "deck_c"], ["deck_c", "deck_w"], ["deck_w", "deck_aft_w"], ["deck_aft_w", "deck_sw"], ["deck_sw", "hatch_view"], ["hatch_view", "deck_s"],
		["deck_c", "deck_e"], ["deck_e", "deck_cont"], ["deck_cont", "deck_se"], ["deck_se", "stair_bot"], ["stair_bot", "stair_top"],
		["stair_top", "bridge_landing"], ["bridge_landing", "bdeck_n"], ["bdeck_n", "bridge_in"], ["bridge_in", "bridge_c"],
		["bridge_c", "helm"], ["bridge_c", "chart"], ["bdeck_n", "bdeck_e"], ["deck_e", "deck_ne"], ["deck_ne", "bow"], ["deck_s", "deck_se"],
	]
	for e in edges:
		graph.connect_points(e[0], e[1])


# ------------------------------------------------------------------ doors & interactables
func _p_doors() -> void:
	_door("office", Vector3(-30, 0, -6), 1.2, false)
	_door("office_s", Vector3(-35.4, 0, 2), 1.2, true)
	_door("master", Vector3(-40.4, 0, -5), 1.2, true, "harbour")
	_door("wh_side", Vector3(-10, 0, -11.4), 1.2, false)
	_door("wh_s1", Vector3(-2, 0, -4), 4.0, true, "", false, true, 4.5)
	_door("wh_s2", Vector3(16, 0, -4), 4.0, true, "", false, true, 4.5)
	_door("foreman", Vector3(17.6, 0, -19), 1.2, true, "", true)
	_door("booth", Vector3(12, 0, 23.9), 1.0, false, "crane")
	_door("bridge", Vector3(20, TOP, 39.6), 1.2, false, "", true)


func _p_interactables() -> void:
	_pickup("harbour_key", Vector3(19.0, 0.77, -24.2), "key", true)
	_pickup("crane_key", Vector3(-41.2, 0.77, -10.2), "card", true)
	_pickup("horn_phone", Vector3(-34.4, 0.77, -1.2), "card", true)
	_pickup("fuel_can", Vector3(14.6, 0.05, -13.6), "folder", true)
	for l in [["dockworker", Vector3(-33.0, 0, -13.0)], ["security", Vector3(-35.6, 0, -39.6)], ["crew", Vector3(28.6, DECK, 38.0)]]:
		var lk := Locker.new()
		lk.name = "Locker_" + l[0]
		lk.position = l[1]
		lk.setup(l[0])
		root.add_child(lk)
		interactables.append(lk)
	var tm := Terminal.new()
	tm.name = "Terminal_cctv"
	tm.position = Vector3(-33.0, 0, 0.8)
	tm.setup("cctv")
	root.add_child(tm)
	interactables.append(tm)


func _p_lights() -> void:
	var sodium := Color(1.0, 0.72, 0.4)
	var cold := Color(0.85, 0.9, 1.0)
	_omni(Vector3(-38, 3.2, -6), 1.0, 9.0, cold)
	_omni(Vector3(-41, 3.2, -10), 0.7, 6.0, Color(1.0, 0.85, 0.6))
	_omni(Vector3(6, 8.0, -15), 1.4, 16.0, cold)
	_omni(Vector3(19, 2.8, -22), 0.6, 5.0, cold)
	_omni(Vector3(0, 12.0, 25), 1.6, 18.0, sodium)
	_omni(Vector3(-24, 8.0, 10), 1.2, 16.0, sodium)
	_omni(Vector3(24, 8.0, 8), 1.2, 16.0, sodium)
	_omni(Vector3(-38, 4.0, -38), 1.0, 9.0, sodium)
	_omni(Vector3(23.5, TOP + 2.4, 40), 0.8, 7.0, Color(0.6, 1.0, 0.7))
	_omni(Vector3(0, DECK + 4.0, 40), 1.0, 14.0, sodium)
	_omni(Vector3(44, 3.0, 36), 0.8, 9.0, sodium)



func _p_signs() -> void:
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
	add.call("NORDWIND", Vector3(-8, 1.2, 33.75), PI, 260, Color(0.95, 0.95, 0.95))
	add.call(Loc.t("sign_lc_port"), Vector3(-34, 4.2, -36.3), PI, 70, Color(1.0, 0.85, 0.3))
	add.call(Loc.t("sign_lc_office"), Vector3(-29.8, 3.0, -6), PI * 0.5, 40, Color(0.95, 0.95, 0.95))
	add.call("B-7", Vector3(6, 7.5, -3.8), 0.0, 120, Color(1.0, 0.8, 0.2))
