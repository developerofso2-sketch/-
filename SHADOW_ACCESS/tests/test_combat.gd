extends Node
## Weapon, hit markers, loot, disguise visuals, NPC reactions and camera-vs-walls tests.
## godot --headless --path . --fixed-fps 60 res://tests/test_combat.tscn

var passed := 0
var failed := 0
var failures: Array = []
var main: Node
var game: Game
var toasts: Array = []


func check(c: bool, label: String) -> void:
	if c:
		passed += 1
		print("  ok   ", label)
	else:
		failed += 1
		failures.append(label)
		print("  FAIL ", label)


func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _ready() -> void:
	Events.message.connect(func(t, _k): toasts.append(t))
	_run()


func _start(mission_id: String) -> void:
	var old := GameState.world
	main.start_mission(mission_id)
	var t := 0
	await frames(3)
	while (GameState.world == null or GameState.world == old or not GameState.world.built) and t < 1500:
		await frames(1)
		t += 1
	game = GameState.world
	await frames(10)
	game.overlays.close_all()


func _place(p: Vector3, yaw_deg: float = 0.0) -> void:
	game.player.global_position = p
	game.player.velocity = Vector3.ZERO
	game.cam.set_yaw_rad(deg_to_rad(yaw_deg))
	game.cam.snap_to_target()


func _npcs_active(on: bool) -> void:
	for n in game.npcs:
		(n as NPC).set_physics_process(on)


func _body_albedo() -> Color:
	var b: RiggedCharacter = game.player.body
	for mi in b.meshes:
		for si in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(si)
			if m is StandardMaterial3D:
				return (m as StandardMaterial3D).albedo_color
	return Color.WHITE


func _run() -> void:
	print("== combat / loot / disguise / camera tests ==")
	SaveSystem.delete()
	main = load("res://scenes/main/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await frames(5)
	await _start("closed_reception")
	_npcs_active(false)
	await _test_models()
	await _test_weapon()
	await _test_disguise()
	await _test_reactions()
	await _test_arsenal()
	await _test_garrote()
	await _test_coin()
	if OS.get_environment("COMBAT_QUICK") != "":
		print("== Combat: %d passed, %d failed ==" % [passed, failed])
		for f in failures:
			print("   failed: ", f)
		get_tree().quit(1 if failed > 0 else 0)
		return
	await _test_camera("closed_reception", [Vector3(-9.6, 0.1, 0), Vector3(0, 4.3, 0.5), Vector3(11, 0.1, -5), Vector3(-29, 0.1, 12), Vector3(5, 4.3, -3)])
	await _start("north_star")
	await _test_camera("north_star", [Vector3(-10, 4.3, 1.5), Vector3(24, 4.3, 1.5), Vector3(-10, 0.1, -10), Vector3(1.8, 0.1, -7.6), Vector3(14, 4.3, 5.6)])
	print("== Combat: %d passed, %d failed ==" % [passed, failed])
	for f in failures:
		print("   failed: ", f)
	SaveSystem.delete()
	Campaign.reset()
	get_tree().quit(1 if failed > 0 else 0)


func _test_models() -> void:
	print("-- models")
	var kenney := 0
	var guards := 0
	var prims := 0
	for n in game.npcs:
		var npc: NPC = n
		if npc.body is RiggedCharacter:
			if (npc.body as RiggedCharacter).kenney:
				kenney += 1
			else:
				guards += 1
		else:
			prims += 1
	check(prims == 0, "no NPC built from primitives (%d)" % prims)
	check(kenney >= 20 and guards >= 6, "imported models: %d Kenney bodies, %d guard models" % [kenney, guards])
	var skins := {}
	for n in game.npcs:
		var npc: NPC = n
		if npc.body is RiggedCharacter and (npc.body as RiggedCharacter).kenney:
			skins[str(npc.body.look.get("model")) + str(npc.body.look.get("skin"))] = true
	check(skins.size() >= 6, "NPCs differ in build and face (%d combinations)" % skins.size())
	var anim_ok := true
	for n in game.npcs:
		var rc: RiggedCharacter = (n as NPC).body
		if rc.player == null or rc.player.get_animation_list().size() < 10:
			anim_ok = false
	check(anim_ok, "every NPC has an animation library (UAL retarget)")


func _test_weapon() -> void:
	print("-- weapon")
	var p: Player = game.player
	check(GameState.has_item("pistol_usp"), "pistol in the starting inventory")
	_place(Vector3(0, 0.1, 13.5), 0)
	await frames(5)
	p.toggle_weapon()
	await frames(40)
	check(p.weapon.drawn and p.weapon.visible, "pistol drawn and visible")
	check(p.weapon.global_position.distance_to((p.body as RiggedCharacter).hand.global_position) < 0.05, "pistol sits in the right hand")
	var mesh_count := p.weapon.find_children("*", "MeshInstance3D", true, false).size()
	check(mesh_count >= 2, "pistol uses the imported model + suppressor (%d meshes)" % mesh_count)
	check(GameState.ammo_mag == 12 and GameState.ammo_reserve == 36, "12 / 36 rounds")
	var aim := game.hud.aim
	# headshot = kill
	var g: NPC = game.get_node("guard_event")
	g.global_position = Vector3(0, 0, 8)
	await frames(2)
	var head := g.global_position + Vector3(0, 1.6, 0)
	var r: Dictionary = p.weapon.fire(head + Vector3(0, 0, 4), head)
	if r.get("npc") != null:
		Events.hit_marker.emit(bool(r["killed"]))
	await frames(2)
	check(r.get("npc") == g and r.get("killed") == true, "headshot kills")
	check(aim.last_marker == "kill", "red KILL marker shown")
	check(GameState.ammo_mag == 11, "ammo decreases")
	await frames(30)
	check(g.is_dead() and g.collider.collision_layer == 0, "target down, collider off")
	check(int(GameState.stats.get("kills", 0)) == 1, "kill counted")
	# body shot = hit
	var w: NPC = game.get_node("waiter_ksenia")
	w.global_position = Vector3(3, 0, 8)
	await frames(2)
	await get_tree().create_timer(0.4).timeout
	var chest := w.global_position + Vector3(0, 1.1, 0)
	var r2: Dictionary = p.weapon.fire(chest + Vector3(0, 0, 4), chest)
	if r2.get("npc") != null:
		Events.hit_marker.emit(bool(r2["killed"]))
	check(r2.get("npc") == w and r2.get("killed") == false, "body shot wounds")
	check(aim.last_marker == "hit", "grey HIT marker shown")
	check(w.state == NPC.S.PANIC, "wounded civilian panics")
	# reload
	GameState.ammo_mag = 5
	p.reload_weapon()
	await get_tree().create_timer(float(p.weapon.def.get("reload", 1.6)) + 0.2).timeout
	check(GameState.ammo_mag == 12 and GameState.ammo_reserve == 29, "reload refills the magazine from reserve")
	p.toggle_weapon()
	await frames(20)
	check(not p.weapon.visible and not GameState.weapon_drawn, "pistol holstered")
	# loot the body
	_place(g.global_position + Vector3(0, 0.1, 1.0), 180)
	await frames(10)
	p._scan_interactables()
	check(p.focused == g, "body is interactable")
	p.try_interact()
	await frames(5)
	check(GameState.has_item("clothes_security") and GameState.has_item("staff_keycard"), "loot: guard uniform + staff keycard")
	check(not g.can_interact(), "a body is searched once")
	check(Access.can_open("elevator"), "looted keycard grants access")


func _test_disguise() -> void:
	print("-- disguise")
	var p: Player = game.player
	GameState.outfit = "civilian"
	p._on_outfit_changed("civilian")
	var before := _body_albedo()
	toasts.clear()
	p.wear_outfit("security")
	await get_tree().create_timer(0.5).timeout
	var early := false
	for t in toasts:
		if str(t).contains(Loc.t("outfit_security")):
			early = true
	check(GameState.outfit == "civilian" and not early, "no success message before the change finishes")
	await get_tree().create_timer(1.0).timeout
	check(GameState.outfit == "security", "wearing the looted uniform")
	check(not toasts.is_empty(), "message after the change")
	check(_body_albedo() != before, "player model looks different after changing")
	# administrator locker in mission 1 (records room upstairs)
	var lk: Locker = game.get_node("Locker_administrator")
	_place(lk.global_position + Vector3(0, 0.1, 0.9), 180)
	await frames(10)
	p._scan_interactables()
	check(p.focused == lk, "administrator locker focused")
	var c_sec := _body_albedo()
	p.try_interact()
	await get_tree().create_timer(1.5).timeout
	check(GameState.outfit == "administrator", "changed into administrator")
	check(_body_albedo() != c_sec and _body_albedo() != Color.WHITE, "administrator uniform visibly applied (%s)" % str(_body_albedo()))
	check(GameState.has_item("clothes_administrator"), "administrator clothes kept in inventory")
	check(Access.zone_allowed("administrator", GameState.items, "OFFICE"), "administrator may enter the office floor")
	var hud_txt: String = game.hud.disguise_label.text
	check(hud_txt == Loc.t("outfit_administrator").to_upper(), "HUD shows the new disguise (%s)" % hud_txt)


func _test_reactions() -> void:
	print("-- reactions")
	_npcs_active(true)
	var dead: NPC = game.get_node("guard_event")
	# a guest facing the body panics
	var guest: NPC = game.get_node("guest_ruslan")
	guest.global_position = dead.global_position + Vector3(0, 0, -3)
	guest.rotation.y = PI          # face +Z (the body)
	guest.state = NPC.S.OBSERVING
	guest.wait_timer = 30.0
	guest._has_face = false
	guest._seen_bodies.clear()
	_place(Vector3(-20, 0.1, 30), 0)
	await frames(60)
	if guest.state != NPC.S.PANIC:
		print("     guest dbg: dead=", dead.is_dead(), " dpos=", dead.global_position, " gpos=", guest.global_position, " fwd=", -guest.global_transform.basis.z, " seen=", guest._seen_bodies, " phys=", guest.is_physics_processing())
	check(guest.state == NPC.S.PANIC, "guest who finds a body panics (%s)" % guest.state_name())
	check(int(GameState.stats.get("bodies_found", 0)) >= 1, "body discovery counted")
	# a guard who sees the player shoot goes on alert
	var gc: NPC = game.get_node("guard_chief")
	gc.global_position = Vector3(0, 0, 4.5)
	gc.rotation.y = PI
	gc.state = NPC.S.OBSERVING
	gc.wait_timer = 30.0
	gc._has_face = false
	_place(Vector3(0, 0.1, 8.5), 180)
	GameState.outfit = "civilian"
	await frames(20)
	game.player.toggle_weapon()
	await frames(40)
	game.player.fire_weapon()
	await frames(10)
	check(gc.state == NPC.S.ALERTED or gc.suspicion >= Suspicion.T_INVESTIGATE, "guard reacts to a visible weapon / shot (%s)" % gc.state_name())
	game.player.weapon.holster()
	_npcs_active(false)


## Undo whatever an earlier section left: caught screen, pause, alarm, alerted NPCs.
func _reset_world() -> void:
	game.overlays.close_all()
	get_tree().paused = false
	GameState.clear_alarm()
	game._caught = false
	game.player.controls_locked = false
	game.player.action_anim = ""
	game.player.trigger_held = false
	if game.player.weapon.drawn:
		game.player.weapon.holster()
	for n in game.npcs:
		var c: NPC = n
		if not c.is_dead():
			_calm(c)
			c.set_physics_process(false)
	await frames(2)


func _calm(n: NPC) -> void:
	n.state = NPC.S.OBSERVING
	n.wait_timer = 60.0
	n._has_face = false
	n.suspicion = 0.0
	n.susp_state = Suspicion.State.NORMAL
	n.sees_player = false
	n.path = PackedVector3Array()
	n.current_speed = 0.0


func _fresh_civilian(skip: Array = []) -> NPC:
	for n in game.npcs:
		var c: NPC = n
		if not c.is_guard and not c.is_dead() and not skip.has(c) and not bool(c.def.get("important", false)) and c.npc_id != "speaker":
			return c
	return null


func _test_arsenal() -> void:
	await _reset_world()
	print("-- arsenal")
	GameState.clear_alarm()
	var p: Player = game.player
	var ids := ["pistol_usp", "revolver", "smg_p90", "rifle_ar", "shotgun", "sniper"]
	check(GameData.weapons.size() >= 6, "6 weapons in data (%d)" % GameData.weapons.size())
	var meshes := {}
	for id in ids:
		GameState.add_item(id)
		p.weapon.set_weapon(id)
		var v: Node3D = p.weapon.visual.get_node("Model")
		var mi: Array = v.find_children("*", "MeshInstance3D", true, false)
		var m: Mesh = (mi[0] as MeshInstance3D).mesh if not mi.is_empty() else null
		meshes[id] = m
		var aabb := AABB()
		for x in mi:
			aabb = aabb.merge((x as MeshInstance3D).transform * (x as MeshInstance3D).get_aabb()) if aabb.size != Vector3.ZERO else (x as MeshInstance3D).transform * (x as MeshInstance3D).get_aabb()
		var want := float(GameData.weapon(id).get("length", 0.2))
		check(m != null and absf(aabb.size.z - want) < want * 0.2 + 0.01 and aabb.size.z > aabb.size.y, "%s: own model, barrel along -Z, %.2f m" % [id, aabb.size.z])
	var distinct := {}
	for id in meshes.keys():
		distinct[meshes[id]] = true
	check(distinct.size() == ids.size(), "every weapon has a different 3D model (%d)" % distinct.size())
	# switching while drawn: holster half, swap, draw half
	p.weapon.set_weapon("pistol_usp")
	GameState.equipped = "pistol_usp"
	_place(Vector3(0, 0.1, 13.5), 180)
	await frames(5)
	p.toggle_weapon()
	await frames(30)
	p.select_weapon("shotgun")
	await frames(5)
	check(p.weapon.switching, "switch animation runs")
	await get_tree().create_timer(0.6).timeout
	check(p.weapon.wid == "shotgun" and not p.weapon.switching and GameState.equipped == "shotgun", "shotgun in hands after the switch")
	check(p.weapon.global_position.distance_to((p.body as RiggedCharacter).hand.global_position) < 0.4, "two-handed weapon held at the hand (grip)")
	# shotgun pellets and its own ammo
	var tgt := _fresh_civilian()
	_calm(tgt)
	tgt.health = 100.0
	tgt.global_position = Vector3(-5, 0, 10.5)
	_place(Vector3(-5, 0.1, 13.5), 180)
	await frames(3)
	var before := GameState.ammo_mag
	var r: Dictionary = p.weapon.fire(tgt.global_position + Vector3(0, 1.1, 3), tgt.global_position + Vector3(0, 1.1, 0))
	check(GameState.ammo_mag == before - 1 and before == 6, "shotgun uses its own 6-shell magazine")
	if r.get("npc") != tgt:
		print("     dbg shotgun: ", r, " tgt=", tgt.npc_id, " dead=", tgt.is_dead(), " layer=", tgt.collider.collision_layer, " pos=", tgt.global_position)
	check(r.get("npc") == tgt, "shotgun pellets hit at close range")
	# automatic fire
	p.select_weapon("smg_p90")
	await get_tree().create_timer(0.6).timeout
	var m0 := GameState.ammo_mag
	p.trigger_held = true
	await get_tree().create_timer(0.5).timeout
	p.trigger_held = false
	check(m0 - GameState.ammo_mag >= 3, "SMG keeps firing while held (%d shots in 0.5 s)" % (m0 - GameState.ammo_mag))
	# sniper: zoom + scope overlay
	p.select_weapon("sniper")
	await get_tree().create_timer(0.8).timeout
	check(game.cam.cam.fov < 20.0, "sniper scope zooms (fov %.0f)" % game.cam.cam.fov)
	game.hud.aim.queue_redraw()
	await frames(2)
	check(game.hud.aim.scoped, "scope overlay drawn")
	check(int(GameData.weapon("sniper").get("range", 0)) >= 200, "sniper range")
	p.toggle_weapon()
	await frames(20)
	p.weapon.set_weapon("pistol_usp")
	GameState.equipped = "pistol_usp"
	check(not GameState.weapon_drawn, "holstered after the arsenal checks")


func _test_garrote() -> void:
	await _reset_world()
	print("-- fiber wire")
	GameState.clear_alarm()
	var p: Player = game.player
	check(GameState.has_item("fiber_wire"), "fiber wire in the starting inventory")
	var t := _fresh_civilian()
	t.health = 100.0
	t.global_position = Vector3(2, 0, 9)
	t.rotation.y = PI            # faces +Z
	_calm(t)
	t.set_physics_process(true)
	# in front of the target: no button
	_place(Vector3(2, 0.1, 10.0), 180)
	p.body.rotation.y = PI
	await frames(12)
	check(p.garrote_target == null, "no wire button when the target can see you")
	check(not game.touch.button_visible("garrote"), "wire button hidden in front")
	# behind the target, looking at it
	_place(Vector3(2, 0.1, 8.0), 0)
	p.body.rotation.y = PI       # faces +Z too: back of the target
	_calm(t)
	await frames(12)
	if p.garrote_target != t:
		var nf := -t.global_transform.basis.z
		print("     dbg wire: t=", t.npc_id, " st=", t.state_name(), " can=", t.can_be_taken_down(), " tpos=", t.global_position, " ppos=", p.global_position, " nf=", nf, " pf=", -p.body.global_transform.basis.z, " locked=", p.controls_locked, " alarm=", GameState.alarm_active, " sees=", t.sees_player, " susp=", t.susp_state)
	check(p.garrote_target == t, "wire button appears behind an unaware target")
	check(game.touch.button_visible("garrote"), "touch button visible")
	# gun drawn: not allowed (no accidental start from the fire button)
	t.set_physics_process(false)     # (a visible gun would make the target panic and run)
	p.toggle_weapon()
	await frames(25)
	p._scan_timer = 0.0
	await frames(3)
	check(p.garrote_target == null, "no takedown with a gun drawn")
	p.toggle_weapon()
	await frames(25)
	_calm(t)
	t.global_position = Vector3(2, 0, 9)
	t.rotation.y = PI
	t.set_physics_process(true)
	p.body.rotation.y = PI       # holstering left the body facing the camera
	p._scan_timer = 0.0
	await frames(3)
	var ok := p.start_garrote()
	if not ok:
		print("     dbg start: target=", p.garrote_target, " can=", t.can_be_taken_down(), " st=", t.state_name(), " sees=", t.sees_player)
	check(ok and p.controls_locked and t.state == NPC.S.TAKEDOWN, "takedown starts, controls locked, target held")
	check(game.get_viewport().get_camera_3d().name == "TakedownCamera", "cinematic camera")
	await get_tree().create_timer(1.5).timeout
	check((t.body as RiggedCharacter).current_clip() == "Spell_Simple_Idle" and (p.body as RiggedCharacter).current_clip() == "Push", "synchronised clips: player pulls, target struggles")
	await get_tree().create_timer(2.6).timeout
	check(t.is_dead(), "target goes down after the scene")
	check(not p.controls_locked and game.get_viewport().get_camera_3d() == game.cam.cam, "controls and camera restored")
	check(not game.takedown_active, "takedown flag cleared")
	# interruption: a guard sees it -> broken, target escapes, controls back
	var t2 := _fresh_civilian([t])
	t2.health = 100.0
	t2.global_position = Vector3(-2, 0, 9)
	t2.rotation.y = PI
	_calm(t2)
	t2.set_physics_process(true)
	_place(Vector3(-2, 0.1, 8.0), 0)
	p.body.rotation.y = PI
	await frames(12)
	var g: NPC = game.get_node("guard_chief")
	g.global_position = Vector3(-2, 0, 13)
	g.rotation.y = 0.0           # faces -Z, toward the scene
	_calm(g)
	g.set_physics_process(true)
	if p.garrote_target != t2:
		p._scan_timer = 0.0
		await frames(3)
	var ok2 := p.start_garrote()
	var locked_after_break := true
	for i in 90:
		await frames(1)
		if t2.state != NPC.S.TAKEDOWN:
			locked_after_break = p.controls_locked and not game._caught
			break
	check(ok2 and not t2.is_dead() and t2.state != NPC.S.TAKEDOWN, "a guard who sees it breaks the takedown (%s)" % t2.state_name())
	check(not locked_after_break, "controls restored after the interruption")
	check(game.get_viewport().get_camera_3d() == game.cam.cam, "camera restored after the interruption")
	g.set_physics_process(false)
	t2.set_physics_process(false)
	GameState.clear_alarm()


func _test_coin() -> void:
	await _reset_world()
	print("-- coin")
	var p: Player = game.player
	GameState.clear_alarm()
	check(GameState.has_item("coin") and GameState.coins == 5, "5 coins at the start")
	var n := _fresh_civilian()
	_calm(n)
	n.global_position = Vector3(6, 0, 5)
	n.set_physics_process(true)
	_place(Vector3(6, 0.1, 12), 0)
	game.cam.pitch = -20.0
	await frames(5)
	GameState.active_tool = "coin"
	check(game.touch.button_visible("tool"), "throw button when the coin is active")
	var ok: bool = await p.use_tool()
	await frames(5)
	check(ok and GameState.coins == 4, "a coin is thrown")
	if n.state != NPC.S.INVESTIGATING:
		print("     dbg coin: ", n.npc_id, " st=", n.state_name(), " sees=", n.sees_player, " reason=", n.reason, " alarm=", GameState.alarm_active)
	check(n.state == NPC.S.INVESTIGATING or n.task == "investigate", "someone near the landing spot goes to look (%s)" % n.state_name())
	n.set_physics_process(false)


func _test_camera(mission: String, spots: Array) -> void:
	print("-- camera in walls: ", mission)
	game.overlays.close_all()
	GameState.clear_alarm()
	game._caught = false
	game.player.controls_locked = false
	_npcs_active(false)
	var space := game.get_world_3d().direct_space_state
	var bad := 0
	var total := 0
	for sp in spots:
		_place(sp, 0)
		await frames(8)
		for k in 12:
			game.cam.yaw = k * 30.0
			game.cam.pitch = -10.0 if k % 2 == 0 else -40.0
			await frames(12)
			var pivot: Vector3 = game.player.global_position + Vector3(0, game.cam.height, 0)
			var cp: Vector3 = game.cam.cam.global_position
			var q := PhysicsRayQueryParameters3D.create(pivot, cp, 1 | 4)
			total += 1
			var hit := space.intersect_ray(q)
			if not hit.is_empty():
				bad += 1
				if bad <= 6:
					print("     behind wall at ", sp, " yaw ", k * 30, " cam ", cp, " hit ", hit["position"], " dist ", game.cam._cur_dist, " sh ", game.cam._cur_shoulder, " pivot_node ", game.cam.global_position)
	check(bad == 0, "%s: camera never ends up behind a wall (%d/%d views)" % [mission, total - bad, total])
