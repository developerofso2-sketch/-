class_name NPC
extends Node3D
## A character with an identity, a role, a daily routine over the waypoint graph, its own
## suspicion of the player and a small state machine:
## IDLE, WALKING, WORKING, TALKING, OBSERVING, SUSPICIOUS, INVESTIGATING,
## RETURNING_TO_ROUTE, ALERTED (guards chasing) and IN_DIALOG.
## Far NPCs think less often (perception and animation are throttled by distance).

enum S { IDLE, WALKING, WORKING, TALKING, OBSERVING, SUSPICIOUS, INVESTIGATING, RETURNING_TO_ROUTE, ALERTED, IN_DIALOG, SITTING, PANIC, DEAD, TAKEDOWN }
const STATE_NAMES := ["IDLE", "WALKING", "WORKING", "TALKING", "OBSERVING", "SUSPICIOUS", "INVESTIGATING", "RETURNING_TO_ROUTE", "ALERTED", "IN_DIALOG", "SITTING", "PANIC", "DEAD", "TAKEDOWN"]

var def: Dictionary = {}
var npc_id := ""
var display_name := ""
var role_id := "guest"
var role: Dictionary = {}
var routine: Array = []
var step_i := 0
var state := S.IDLE
var takedown_act := ""          # staged clip while held in a takedown
var accident := false           # died in an accident (trap)
var task := ""
var wait_timer := 0.0
var path := PackedVector3Array()
var path_i := 0
var walk_speed := 1.35
var run_speed := 4.1
var current_speed := 0.0
var body: Node3D                  # RiggedCharacter for guards (imported model), Humanoid otherwise
var collider: AnimatableBody3D
var dialog_id := ""
var radius := 2.0
var enabled := true
var is_guard := false

# suspicion
var suspicion := 0.0
var susp_state := 0
var reason := ""
var sees_player := false
var last_known := Vector3.ZERO
var last_seen_time := -100.0
var _decay_hold := 0.0
var _reported_at := -100.0
var _counted_spot := false
var _invest_look := 0.0
var _alert_lost := 0.0
var _repath := 0.0

# runtime
var world: Node = null
var graph: WaypointGraph
var _perc_timer := 0.0
var _anim_skip := 0
var _anim_acc := 0.0
var _seg_start := Vector3.ZERO
var _face_yaw := 0.0
var _has_face := false
var _block_wait := 0.0
var _npc_wait := 0.0
var _bark_timer := 0.0
var _focused := false
var indicator: Label3D
var bark_label: Label3D
var debug_label: Label3D
var _clock := 0.0
var health := 100.0
var looted := false
var _seen_bodies: Dictionary = {}
var _panic_timer := 0.0

const DISGUISE_BY_ROLE := {
	"security": "security", "security_chief": "security", "bodyguard": "security",
	"waiter": "waiter", "head_waiter": "waiter", "bartender": "waiter", "chef": "waiter",
	"technician": "technician", "chief_engineer": "technician",
	"manager": "administrator", "organizer": "administrator", "receptionist": "administrator", "concierge": "administrator",
	"housekeeper": "housekeeping", "head_housekeeper": "housekeeping",
	"dealer": "dealer", "pit_boss": "dealer", "mobster": "mobster", "enforcer_chief": "mobster", "bouncer": "security",
	"office": "office_worker", "office_manager": "office_worker", "tower_guard": "security", "maintenance": "technician",
	"dockworker": "dockworker", "foreman": "dockworker", "crew": "crew", "captain": "crew", "port_guard": "security",
}


func setup(d: Dictionary, w: Node, g: WaypointGraph) -> void:
	def = d
	world = w
	graph = g
	npc_id = str(d.get("id", "npc"))
	name = npc_id
	display_name = str(d.get("name", npc_id))
	role_id = str(d.get("role", "guest"))
	role = GameData.role(role_id).duplicate(true)
	# campaign consequences can sharpen an NPC ("campaign_mods": {"m1_choice=journalists": {"vision": 1.3}})
	var mods: Dictionary = d.get("campaign_mods", {})
	for cond in mods.keys():
		var kv := str(cond).split("=")
		if kv.size() == 2 and str(Campaign.flag(kv[0], "")) == kv[1]:
			for stat in mods[cond].keys():
				role[stat] = float(role.get(stat, 1.0)) * float(mods[cond][stat])
	is_guard = bool(role.get("guard", false))
	routine = d.get("routine", [])
	dialog_id = str(d.get("dialog", ""))
	walk_speed = float(d.get("speed", 1.3 + randf() * 0.15))
	add_to_group("npc")
	if dialog_id != "":
		add_to_group("interactable")


func _ready() -> void:
	var use_model := RiggedCharacter.is_available()
	body = RiggedCharacter.new() if use_model else Humanoid.new()
	body.name = "Body"
	add_child(body)
	var look: Dictionary = def.get("look", {}).duplicate(true)
	if is_guard:
		look["walk"] = "formal"
	else:
		_assign_kenney_body(look)
	body.build(look, float(GameState.settings["view_distance"]), hash(npc_id))
	collider = AnimatableBody3D.new()
	collider.sync_to_physics = false
	collider.collision_layer = 8
	collider.collision_mask = 0
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28
	cap.height = 1.7
	cs.shape = cap
	cs.position = Vector3(0, 0.85, 0)
	collider.add_child(cs)
	add_child(collider)
	indicator = _label(Vector3(0, 2.15, 0), 64, Color(1, 0.85, 0.3))
	bark_label = _label(Vector3(0, 2.45, 0), 26, Color(1, 1, 1))
	bark_label.fixed_size = false
	bark_label.pixel_size = 0.006
	debug_label = _label(Vector3(0, 2.7, 0), 22, Color(0.6, 1, 0.8))
	debug_label.fixed_size = false
	debug_label.pixel_size = 0.005
	_apply_debug()
	Events.settings_changed.connect(_apply_debug)
	Events.player_interacted.connect(_on_player_interacted)
	# place at the starting routine point and begin there
	if def.has("start_step"):
		step_i = int(def["start_step"]) % maxi(1, routine.size())
	var st := current_step()
	if not st.is_empty() and graph.has(str(st.get("at", ""))):
		global_position = graph.pos(str(st["at"]))
		_arrive_at_step()
		wait_timer *= randf_range(0.2, 1.0)   # desynchronise routines


func _label(pos: Vector3, size: int, col: Color) -> Label3D:
	var l := Label3D.new()
	l.position = pos
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.fixed_size = true
	l.pixel_size = 0.0018
	l.font_size = size
	l.outline_size = 8
	l.modulate = col
	l.outline_modulate = Color(0, 0, 0, 0.8)
	l.visible = false
	l.text = ""
	add_child(l)
	return l


func _apply_debug() -> void:
	if debug_label:
		debug_label.visible = bool(GameState.settings.get("debug_npc", false))


# ------------------------------------------------------------------ routine
func current_step() -> Dictionary:
	if routine.is_empty():
		return {}
	return routine[step_i % routine.size()]


func _go_to_step() -> void:
	var st := current_step()
	if st.is_empty():
		state = S.IDLE
		return
	var target := str(st.get("at", ""))
	var p := graph.path_from_pos(global_position, target, _space())
	_set_path(p)
	state = S.WALKING
	task = "walk"


func _arrive_at_step() -> void:
	var st := current_step()
	task = str(st.get("do", "idle"))
	wait_timer = float(st.get("wait", 5.0)) * randf_range(0.85, 1.15)
	_has_face = false
	if st.has("face"):
		var f: Variant = st["face"]
		if f is String and graph.has(f):
			var fp := graph.pos(f)
			_face_yaw = atan2(-(fp.x - global_position.x), -(fp.z - global_position.z))
			_has_face = true
		elif f is Array and f.size() >= 2:
			_face_yaw = atan2(-(float(f[0]) - global_position.x), -(float(f[1]) - global_position.z))
			_has_face = true
		elif f is float or f is int:
			_face_yaw = deg_to_rad(float(f))
			_has_face = true
	_spread_from_others()
	match task:
		"sit", "sit_talk":
			state = S.SITTING
		"work":
			state = S.WORKING
		"talk", "speech":
			state = S.TALKING
		"observe":
			state = S.OBSERVING
		_:
			state = S.IDLE
	if task == "speech" and world and world.has_method("set_speech_active"):
		world.set_speech_active(true, self)


const MALE_SKINS := ["humanMaleA", "survivorMaleB", "criminal-masculine", "skater-masculine", "adventurer"]
const FEMALE_SKINS := ["humanFemaleA", "survivorFemaleA", "skater-feminine"]


## Civilians and staff use the CC0 Kenney bodies (4 builds) with different faces/skins;
## the clothing colours come from the NPC's look (role uniform or personal outfit).
func _assign_kenney_body(look: Dictionary) -> void:
	var female := bool(look.get("female", false))
	var build := float(look.get("build", 1.0))
	var body_file := "character-feminine.glb" if female else ("character-large.glb" if build > 1.12 else "character-medium.glb")
	look["model"] = RiggedCharacter.KENNEY_DIR + body_file
	var pool: Array = FEMALE_SKINS if female else MALE_SKINS
	look["skin"] = pool[abs(hash(npc_id)) % pool.size()]
	if str(look.get("style", "")) == "dress":
		var c: Dictionary = look.get("colors", {})
		c["pants"] = c.get("jacket", "#333333")
		look["colors"] = c


## If another NPC already stands on this spot, step aside so people never stack up.
func _spread_from_others() -> void:
	if world == null:
		return
	for o in world.npcs:
		if o == self:
			continue
		var on: Node3D = o
		var d := on.global_position - global_position
		if absf(d.y) < 1.0 and Vector2(d.x, d.z).length() < 0.55:
			var ang := float(hash(npc_id) % 628) / 100.0
			global_position += Vector3(cos(ang), 0, sin(ang)) * 0.75
			return


func _leave_step() -> void:
	if task == "speech" and world and world.has_method("set_speech_active"):
		world.set_speech_active(false, self)
		Sfx.play_at("applause", global_position + Vector3.UP, -4.0)
	if bool(current_step().get("lure", false)):
		# a one-off detour ends: drop it and go on with the normal routine
		routine.remove_at(step_i % routine.size())
		step_i = step_i % maxi(1, routine.size())
		_go_to_step()
		return
	step_i = (step_i + 1) % maxi(1, routine.size())
	_go_to_step()


## Sends this person somewhere once (a phone call, a broken machine, a message), then back
## to the routine. Returns false if they are busy reacting to something.
func lure(at: String, wait: float, do_task: String = "work") -> bool:
	if state in [S.DEAD, S.TAKEDOWN, S.ALERTED, S.PANIC, S.IN_DIALOG, S.INVESTIGATING] or not graph.has(at):
		return false
	if routine.is_empty():
		routine = [{"at": at, "do": do_task, "wait": wait, "lure": true}]
		step_i = 0
		_go_to_step()
		return true
	# replace any earlier detour, then make this the next step
	for i in range(routine.size() - 1, -1, -1):
		if bool(routine[i].get("lure", false)) and i != step_i % routine.size():
			routine.remove_at(i)
			if i < step_i:
				step_i -= 1
	var at_i := (step_i % routine.size()) + 1
	routine.insert(at_i, {"at": at, "do": do_task, "wait": wait, "lure": true})
	if bool(current_step().get("lure", false)):
		routine.remove_at(step_i % routine.size())
		at_i -= 1
	step_i = at_i
	_go_to_step()
	return true


## Dies in a staged accident (trap): not a weapon kill, counted separately.
func die_accident() -> void:
	if state == S.DEAD:
		return
	accident = true
	_die()


func _set_path(p: PackedVector3Array) -> void:
	path = p
	path_i = 0
	_seg_start = global_position
	# skip a first point we're already standing on
	if path.size() > 1 and Vector2(path[0].x - global_position.x, path[0].z - global_position.z).length() < 0.3:
		path_i = 1


func _space() -> PhysicsDirectSpaceState3D:
	return get_world_3d().direct_space_state if is_inside_tree() else null


## Moves along `path`; returns true when the end is reached.
func _follow_path(delta: float, spd: float) -> bool:
	if path_i >= path.size():
		current_speed = 0.0
		return true
	var target := path[path_i]
	var to := target - global_position
	var flat := Vector2(to.x, to.z)
	var dist := flat.length()
	if dist < 0.1:
		global_position = Vector3(target.x, target.y, target.z)
		path_i += 1
		_seg_start = global_position
		return path_i >= path.size()
	# don't walk through the player
	var pl: Node3D = world.get("player") if world else null
	var dir := Vector3(to.x, 0, to.z) / dist
	if pl != null and state != S.ALERTED:
		var rel := pl.global_position - global_position
		if absf(rel.y) < 1.2 and Vector2(rel.x, rel.z).length() < 0.85 and dir.dot(Vector3(rel.x, 0, rel.z).normalized()) > 0.4:
			_block_wait += delta
			current_speed = 0.0
			if _block_wait < 2.5:
				return false
			# step around
			var side := Vector3(-dir.z, 0, dir.x) * 0.6
			global_position += side * delta * 2.0
			return false
	# give way to another NPC directly ahead (the one with the higher id waits)
	if state != S.ALERTED and world:
		for o in world.npcs:
			if o == self:
				continue
			var on: Node3D = o
			var rel2 := on.global_position - global_position
			if absf(rel2.y) < 1.0 and Vector2(rel2.x, rel2.z).length() < 0.7 and dir.dot(Vector3(rel2.x, 0, rel2.z).normalized()) > 0.5 and npc_id > str(o.get("npc_id")):
				_npc_wait += delta
				if _npc_wait < 1.2:
					current_speed = 0.0
					return false
				# sidestep and carry on
				global_position += Vector3(-dir.z, 0, dir.x) * 0.5 * delta * 2.0
	_npc_wait = 0.0
	_block_wait = 0.0
	var step := minf(spd * delta, dist)
	var seg := Vector2(target.x - _seg_start.x, target.z - _seg_start.z).length()
	var np := global_position + dir * step
	if seg > 0.01:
		var f := 1.0 - (dist - step) / seg
		np.y = lerpf(_seg_start.y, target.y, clampf(f, 0.0, 1.0))
	global_position = np
	current_speed = spd
	_turn_toward(atan2(-dir.x, -dir.z), delta, 9.0)
	return false


func _turn_toward(yaw: float, delta: float, rate: float) -> void:
	rotation.y = lerp_angle(rotation.y, yaw, clampf(delta * rate, 0.0, 1.0))


# ------------------------------------------------------------------ main loop
func _physics_process(delta: float) -> void:
	if world == null:
		return
	if state == S.DEAD:
		body.animate(delta, 0.0, false, "")
		return
	if state == S.TAKEDOWN:
		# driven by TakedownScene: no movement, no perception, staged animation only
		current_speed = 0.0
		body.animate(delta, 0.0, false, takedown_act)
		return
	_clock += delta
	var pl: Node3D = world.get("player")
	var dcam := 0.0
	if pl:
		dcam = global_position.distance_to(pl.global_position)
	# perception, throttled by distance
	_perc_timer -= delta
	if _perc_timer <= 0.0:
		var interval := 0.1 if dcam < 18.0 else (0.25 if dcam < 35.0 else 0.6)
		_perceive(interval if _perc_timer < -1.0 else maxf(interval, -_perc_timer + interval), pl, dcam)
		_perc_timer = interval
	_update_state(delta, pl)
	# animation, throttled when far
	_anim_acc += delta
	_anim_skip += 1
	var every := 1 if dcam < 25.0 else (2 if dcam < 45.0 else 4)
	if _anim_skip >= every:
		_anim_skip = 0
		var act := ""
		match state:
			S.WORKING:
				act = "work"
			S.TALKING:
				act = "speech" if task == "speech" else "talk"
			S.OBSERVING:
				act = "observe"
			S.IDLE:
				act = task if task in ["phone", "dance"] else ""
			S.IN_DIALOG:
				act = "talk"
			S.SITTING:
				act = task
		body.animate(_anim_acc, current_speed, false, act)
		_anim_acc = 0.0
		if (susp_state >= Suspicion.State.NOTICED or state == S.IN_DIALOG) and pl:
			body.look_at_point(pl.global_position + Vector3.UP * 1.5, 1.0)
	if _bark_timer > 0.0:
		_bark_timer -= delta
		if _bark_timer <= 0.0:
			bark_label.visible = false
	if debug_label.visible:
		debug_label.text = "%s\n%s · %s\n%.2f %s" % [display_name, STATE_NAMES[state], task, suspicion, Loc.t(reason) if reason != "" else ""]


func _update_state(delta: float, pl: Node3D) -> void:
	match state:
		S.WALKING, S.RETURNING_TO_ROUTE:
			if _follow_path(delta, walk_speed):
				_arrive_at_step()
		S.IDLE, S.WORKING, S.TALKING, S.OBSERVING, S.SITTING:
			current_speed = 0.0
			if _has_face:
				_turn_toward(_face_yaw, delta, 4.0)
			wait_timer -= delta
			if wait_timer <= 0.0:
				_leave_step()
		S.SUSPICIOUS:
			current_speed = 0.0
			if pl and sees_player:
				var d := pl.global_position - global_position
				_turn_toward(atan2(-d.x, -d.z), delta, 5.0)
			if suspicion < Suspicion.T_NOTICED:
				_resume_route()
		S.INVESTIGATING:
			if path_i < path.size():
				_follow_path(delta, walk_speed * 1.25)
			else:
				current_speed = 0.0
				_invest_look += delta
				rotation.y += sin(_invest_look * 1.3) * delta * 1.2
				if _invest_look > 5.0 and suspicion < Suspicion.T_INVESTIGATE:
					_resume_route()
		S.ALERTED:
			_chase(delta, pl)
		S.PANIC:
			if path_i < path.size():
				_follow_path(delta, run_speed * 0.85)
			else:
				current_speed = 0.0
				_panic_timer -= delta
				if _panic_timer <= 0.0 and not GameState.alarm_active:
					suspicion = 0.0
					susp_state = Suspicion.State.NORMAL
					_resume_route()
		S.IN_DIALOG:
			current_speed = 0.0
			if pl:
				var d2 := pl.global_position - global_position
				_turn_toward(atan2(-d2.x, -d2.z), delta, 6.0)


func _resume_route() -> void:
	set_indicator("")
	state = S.RETURNING_TO_ROUTE
	var st := current_step()
	var p := graph.path_from_pos(global_position, str(st.get("at", "")), _space())
	_set_path(p)
	task = "return"
	if p.is_empty():
		_arrive_at_step()


# ------------------------------------------------------------------ perception
func _perceive(dt: float, pl: Node3D, dist: float) -> void:
	if pl == null:
		return
	var vision := float(role.get("vision", 9.0))
	var fov := float(role.get("fov", 100.0))
	if state == S.ALERTED:
		vision *= 1.35
		fov = 220.0
	elif state == S.INVESTIGATING:
		fov = 160.0
	var seen := false
	if dist <= vision + 0.5 and state != S.IN_DIALOG:
		var fwd := -global_transform.basis.z
		# someone walking quietly or sneaking up from behind is only felt when touching;
		# running footsteps are noticed from any side
		var close_any := 1.2 if (pl.call("is_running") or state == S.ALERTED) else 0.55
		if Suspicion.in_cone(global_position, fwd, pl.global_position, vision, fov, close_any):
			seen = _line_of_sight(pl)
	sees_player = seen
	if seen and world.get("takedown_active") and state != S.TAKEDOWN:
		last_known = pl.global_position
		if is_guard:
			start_alert()
		elif state != S.PANIC:
			# report once, when the panic starts
			start_panic(pl.global_position)
			report_to_guard_if_possible()
		return
	var gained := 0.0
	if seen:
		var p_crouch: bool = pl.call("is_crouching")
		var zone_type: String = world.zones.type_at(pl.global_position)
		var ctx := {
			"zone_type": zone_type,
			"allowed": Access.zone_allowed(GameState.outfit, GameState.items, zone_type),
			"enforcer": GameData.outfit(GameState.outfit).get("enforced_by", []).has(role_id),
			"dist": dist, "vision": vision,
			"running": pl.call("is_running"), "crouching": p_crouch,
			"compromised": GameState.is_compromised(), "alarm": GameState.alarm_active,
		}
		var g := Suspicion.gain(role, ctx)
		if GameState.weapon_drawn and dist < vision:
			# a drawn gun is the most suspicious thing there is
			g = {"rate": float(g["rate"]) + 2.2 * float(role.get("sensitivity", 1.0)) + (1.0 if is_guard else 0.0), "reason": "reason_weapon"}
			if not is_guard and dist < 9.0:
				start_panic(pl.global_position)
		gained = float(g["rate"]) * dt
		if gained > 0.0:
			reason = str(g["reason"])
			last_known = pl.global_position
			last_seen_time = _clock
			_decay_hold = Suspicion.DECAY_DELAY
		elif state == S.ALERTED:
			last_known = pl.global_position
			last_seen_time = _clock
	if gained > 0.0:
		suspicion = minf(suspicion + gained, 2.4)
	else:
		_decay_hold -= dt
		if _decay_hold <= 0.0 and state != S.ALERTED:
			var rate := Suspicion.DECAY * (0.6 if state == S.INVESTIGATING else 1.0)
			suspicion = maxf(0.0, suspicion - rate * dt)
		if suspicion < Suspicion.T_NOTICED:
			reason = ""
	_on_suspicion_changed()
	_look_for_bodies(vision, fov)


func _look_for_bodies(vision: float, fov: float) -> void:
	if world == null or state in [S.ALERTED, S.PANIC]:
		return
	for b in world.npcs:
		var other: NPC = b
		if other == self or other.state != S.DEAD or _seen_bodies.has(other.npc_id):
			continue
		var d := global_position.distance_to(other.global_position)
		if d > vision or absf(other.global_position.y - global_position.y) > 2.0:
			continue
		if not Suspicion.in_cone(global_position, -global_transform.basis.z, other.global_position, vision, fov):
			continue
		var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 1.6, 0), other.global_position + Vector3(0, 0.4, 0), 1)
		if not _space().intersect_ray(q).is_empty():
			continue
		_seen_bodies[other.npc_id] = true
		world.on_body_found(other, self)
		bark("bark_body")
		if is_guard:
			order_investigate(other.global_position, 1.2)
		else:
			start_panic(other.global_position)
			if world.has_method("report_to_guard"):
				world.report_to_guard(other.global_position, self)
		return


## Civilians flee from danger to a public exit, then cower until things calm down.
func start_panic(danger: Vector3) -> void:
	if is_guard or state in [S.DEAD, S.PANIC, S.IN_DIALOG]:
		return
	state = S.PANIC
	task = "panic"
	_panic_timer = 18.0
	set_indicator("!", Color(1.0, 0.6, 0.2))
	bark("bark_panic")
	var best := ""
	var bd := -1.0
	for n in world.level.flee_points:
		if graph.has(n):
			var d := graph.pos(n).distance_to(danger)
			if d > bd:
				bd = d
				best = n
	if best != "":
		_set_path(graph.path_from_pos(global_position, best, _space()))


func hear_noise(pos: Vector3) -> void:
	if state in [S.DEAD, S.ALERTED, S.IN_DIALOG]:
		return
	if is_guard:
		order_investigate(pos, 1.1)
	elif global_position.distance_to(pos) < 3.5:
		start_panic(pos)
	else:
		suspicion = maxf(suspicion, Suspicion.T_SUSPICIOUS)
		last_known = pos
		_on_suspicion_changed()


func report_to_guard_if_possible() -> void:
	if world and world.has_method("report_to_guard"):
		world.report_to_guard(world.player.global_position, self)


## A takedown can start only on someone standing, unaware and not busy with the player.
func can_be_taken_down() -> bool:
	if state in [S.DEAD, S.TAKEDOWN, S.ALERTED, S.PANIC, S.IN_DIALOG, S.SITTING, S.SUSPICIOUS, S.INVESTIGATING]:
		return false
	if sees_player or susp_state >= Suspicion.State.SUSPICIOUS:
		return false
	return true


func begin_takedown() -> void:
	state = S.TAKEDOWN
	task = "takedown"
	path = PackedVector3Array()
	path_i = 0
	current_speed = 0.0
	set_indicator("")
	bark_label.visible = false


## The takedown was broken off before the end: the target fights free and raises the alarm.
func escape_takedown(from: Vector3) -> void:
	if state != S.TAKEDOWN:
		return
	takedown_act = ""
	state = S.IDLE
	last_known = from
	if is_guard:
		start_alert()
	else:
		start_panic(from)
		report_to_guard_if_possible()


## The takedown finished: the target goes limp (counts as an elimination, leaves a body).
func finish_takedown() -> void:
	if state != S.TAKEDOWN:
		return
	takedown_act = ""
	state = S.IDLE
	_die()


func is_dead() -> bool:
	return state == S.DEAD


## Returns true if this hit killed the NPC.
func take_hit(damage: float, _by: Node) -> bool:
	if state == S.DEAD:
		return false
	health -= damage
	if health > 0.0:
		if is_guard:
			last_known = world.player.global_position
			start_alert()
		else:
			start_panic(world.player.global_position)
		return false
	_die()
	return true


func _die() -> void:
	if task == "speech" and world and world.has_method("set_speech_active"):
		world.set_speech_active(false, self)
	state = S.DEAD
	task = "dead"
	current_speed = 0.0
	set_indicator("")
	bark_label.visible = false
	collider.collision_layer = 0
	if body.has_method("die"):
		body.die()
	else:
		body.rotation.x = -PI * 0.5
		body.position.y = 0.15
	add_to_group("interactable")
	if accident:
		GameState.stats["accidents"] = int(GameState.stats.get("accidents", 0)) + 1
	else:
		GameState.stats["kills"] = int(GameState.stats.get("kills", 0)) + 1
	Events.npc_killed.emit(npc_id)


func disguise_id() -> String:
	return str(def.get("disguise", DISGUISE_BY_ROLE.get(role_id, "")))


func loot_items() -> Array:
	var out: Array = []
	var d := disguise_id()
	if d != "" and GameData.items.has("clothes_" + d):
		out.append("clothes_" + d)
	for it in def.get("carries", []):
		out.append(str(it))
	return out


func _line_of_sight(pl: Node3D) -> bool:
	var space := _space()
	if space == null:
		return false
	var eye := global_position + Vector3(0, 1.62, 0)
	var crouch: bool = pl.call("is_crouching")
	var tgt := pl.global_position + Vector3(0, 0.75 if crouch else 1.3, 0)
	var q := PhysicsRayQueryParameters3D.create(eye, tgt, 1)
	return space.intersect_ray(q).is_empty()


func _on_player_interacted(_id: String, restricted_seen: bool) -> void:
	if state == S.DEAD or not restricted_seen or not sees_player or world == null:
		return
	var zt: String = world.zones.type_at(world.player.global_position)
	if is_guard or role.get("watch_zones", []).has(zt):
		suspicion = minf(suspicion + Suspicion.SEEN_ACTION_BONUS, 2.4)
		reason = Suspicion.R_ACTION
		last_known = world.player.global_position
		_decay_hold = Suspicion.DECAY_DELAY
		_on_suspicion_changed()


func _on_suspicion_changed() -> void:
	if state == S.DEAD:
		return
	var ns := Suspicion.state_for(suspicion, is_guard)
	if state == S.ALERTED:
		return
	if ns == susp_state and not (ns >= Suspicion.State.SUSPICIOUS and state < S.SUSPICIOUS):
		return
	var prev := susp_state
	susp_state = ns
	match ns:
		Suspicion.State.NORMAL:
			set_indicator("")
			_counted_spot = false
		Suspicion.State.NOTICED:
			set_indicator("")
		Suspicion.State.SUSPICIOUS:
			set_indicator("?")
			if prev < Suspicion.State.SUSPICIOUS:
				bark()
				Sfx.play_at("suspicious", global_position + Vector3.UP * 1.7, -6.0)
				if not _counted_spot:
					_counted_spot = true
					GameState.stats["spotted"] = int(GameState.stats.get("spotted", 0)) + 1
			if state != S.INVESTIGATING and state != S.IN_DIALOG:
				if state in [S.TALKING, S.WORKING, S.IDLE, S.OBSERVING, S.WALKING, S.RETURNING_TO_ROUTE, S.SITTING]:
					state = S.SUSPICIOUS
			if suspicion >= Suspicion.T_INVESTIGATE and not is_guard and _clock - _reported_at > 15.0:
				_reported_at = _clock
				bark("bark_report")
				if world.has_method("report_to_guard"):
					world.report_to_guard(last_known, self)
		Suspicion.State.INVESTIGATING:
			set_indicator("?", Color(1.0, 0.55, 0.2))
			investigate(last_known)
		Suspicion.State.ALERT:
			start_alert()


func investigate(p: Vector3) -> void:
	if state == S.ALERTED or state == S.DEAD:
		return
	state = S.INVESTIGATING
	task = "investigate"
	_invest_look = 0.0
	last_known = p
	_set_path(graph.path_between_positions(global_position, p, _space()))
	if susp_state < Suspicion.State.SUSPICIOUS:
		set_indicator("?", Color(1.0, 0.55, 0.2))


## A thrown coin or a dropped object: walk over and look (not suspicious of the player).
func hear_distraction(p: Vector3) -> void:
	if state in [S.DEAD, S.ALERTED, S.IN_DIALOG, S.PANIC, S.TAKEDOWN, S.SITTING]:
		return
	reason = "reason_noise"
	investigate(p)
	set_indicator("?", Color(0.9, 0.85, 0.5))
	if randf() < 0.6:
		bark("bark_noise")


## Called by the world when a civilian reports the player or the alarm spreads.
func order_investigate(p: Vector3, level: float = 1.05) -> void:
	if state == S.ALERTED or state == S.IN_DIALOG or state == S.DEAD:
		return
	suspicion = maxf(suspicion, level)
	susp_state = Suspicion.state_for(suspicion, is_guard)
	reason = "reason_reported"
	investigate(p)


func start_alert() -> void:
	if state == S.ALERTED or state == S.DEAD:
		return
	state = S.ALERTED
	task = "chase"
	susp_state = Suspicion.State.ALERT
	suspicion = maxf(suspicion, Suspicion.T_ALERT)
	_alert_lost = 0.0
	_repath = 0.0
	set_indicator("!", Color(1.0, 0.25, 0.2))
	bark("bark_alert")
	Sfx.play_at("alert", global_position + Vector3.UP * 1.7, -2.0)
	GameState.raise_alarm(display_name)
	if world.has_method("broadcast_alarm"):
		world.broadcast_alarm(last_known, self)


func _chase(delta: float, pl: Node3D) -> void:
	if pl == null:
		return
	_repath -= delta
	var d := pl.global_position - global_position
	var flat := Vector2(d.x, d.z).length()
	if sees_player:
		_alert_lost = 0.0
		if flat < 1.3 and absf(d.y) < 1.2:
			current_speed = 0.0
			if world.has_method("on_player_caught"):
				world.on_player_caught(self)
			return
	else:
		_alert_lost += delta
		if _alert_lost > 9.0:
			# lost the target: search mode, then back to routine
			suspicion = Suspicion.T_INVESTIGATE + 0.1
			susp_state = Suspicion.State.INVESTIGATING
			investigate(last_known)
			return
	if _repath <= 0.0:
		_repath = 0.5
		if sees_player and flat < 12.0:
			_set_path(PackedVector3Array([pl.global_position]))
		else:
			_set_path(graph.path_between_positions(global_position, last_known, _space()))
	_follow_path(delta, run_speed)


# ------------------------------------------------------------------ dialog & UI
func set_indicator(t: String, col: Color = Color(1, 0.85, 0.3)) -> void:
	indicator.text = t
	indicator.modulate = col
	indicator.visible = t != ""


func bark(key: String = "") -> void:
	var k := key if key != "" else str(role.get("bark_key", "bark_guest"))
	bark_label.text = Loc.t("%s_%d" % [k, randi() % 3])
	bark_label.visible = true
	_bark_timer = 2.8


func focus_point() -> Vector3:
	return global_position


func can_interact() -> bool:
	if state == S.DEAD:
		return not looted
	return enabled and dialog_id != "" and state in [S.IDLE, S.WORKING, S.TALKING, S.OBSERVING, S.WALKING, S.RETURNING_TO_ROUTE, S.SITTING] and susp_state < Suspicion.State.SUSPICIOUS


func get_prompt() -> String:
	if state == S.DEAD:
		return Loc.t("act_search_body", [display_name])
	return Loc.t("act_talk", [display_name])


func get_detail() -> String:
	return Loc.t("role_" + role_id)


func set_focused(f: bool) -> void:
	_focused = f


func interact(_player: Node) -> void:
	if not can_interact():
		return
	if state == S.DEAD:
		looted = true
		var got: Array = []
		for it in loot_items():
			if not GameState.has_item(it):
				GameState.add_item(it)
				got.append(Loc.t(GameData.item(it).get("name_key", it)))
		Events.player_interacted.emit("search_body", true)
		Sfx.play_ui("pickup")
		Events.toast(Loc.t("msg_searched", [", ".join(got) if not got.is_empty() else Loc.t("msg_nothing")]), "item")
		return
	_saved_state = state
	state = S.IN_DIALOG
	current_speed = 0.0
	Events.dialogue_requested.emit(self, dialog_id)


var _saved_state := S.IDLE


func end_dialog() -> void:
	if state != S.IN_DIALOG:
		return
	if _saved_state == S.WALKING or _saved_state == S.RETURNING_TO_ROUTE:
		_resume_route()
	else:
		state = _saved_state


## Marker / radar category: important (mission-critical person), guard, informant
## (someone you can talk to), civilian.
func category() -> String:
	if bool(def.get("important", false)):
		return "important"
	if is_guard:
		return "guard"
	if dialog_id != "":
		return "informant"
	return "civilian"


func state_name() -> String:
	return STATE_NAMES[state]
