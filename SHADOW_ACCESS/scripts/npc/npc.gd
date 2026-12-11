class_name NPC
extends Node3D
## A character with an identity, a role, a daily routine over the waypoint graph, its own
## suspicion of the player and a small state machine:
## IDLE, WALKING, WORKING, TALKING, OBSERVING, SUSPICIOUS, INVESTIGATING,
## RETURNING_TO_ROUTE, ALERTED (guards chasing) and IN_DIALOG.
## Far NPCs think less often (perception and animation are throttled by distance).

enum S { IDLE, WALKING, WORKING, TALKING, OBSERVING, SUSPICIOUS, INVESTIGATING, RETURNING_TO_ROUTE, ALERTED, IN_DIALOG, SITTING }
const STATE_NAMES := ["IDLE", "WALKING", "WORKING", "TALKING", "OBSERVING", "SUSPICIOUS", "INVESTIGATING", "RETURNING_TO_ROUTE", "ALERTED", "IN_DIALOG", "SITTING"]

var def: Dictionary = {}
var npc_id := ""
var display_name := ""
var role_id := "guest"
var role: Dictionary = {}
var routine: Array = []
var step_i := 0
var state := S.IDLE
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
	var use_model := is_guard and RiggedCharacter.is_available() and str(def.get("model", "guard")) == "guard"
	body = RiggedCharacter.new() if use_model else Humanoid.new()
	body.name = "Body"
	add_child(body)
	var look: Dictionary = def.get("look", {}).duplicate(true)
	if is_guard:
		look["walk"] = "formal"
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
	step_i = (step_i + 1) % maxi(1, routine.size())
	_go_to_step()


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
				act = "phone" if task == "phone" else ""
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
		if Suspicion.in_cone(global_position, fwd, pl.global_position, vision, fov):
			seen = _line_of_sight(pl)
	sees_player = seen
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
	if not restricted_seen or not sees_player or world == null:
		return
	var zt: String = world.zones.type_at(world.player.global_position)
	if is_guard or role.get("watch_zones", []).has(zt):
		suspicion = minf(suspicion + Suspicion.SEEN_ACTION_BONUS, 2.4)
		reason = Suspicion.R_ACTION
		last_known = world.player.global_position
		_decay_hold = Suspicion.DECAY_DELAY
		_on_suspicion_changed()


func _on_suspicion_changed() -> void:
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
	if state == S.ALERTED:
		return
	state = S.INVESTIGATING
	task = "investigate"
	_invest_look = 0.0
	last_known = p
	_set_path(graph.path_between_positions(global_position, p, _space()))
	if susp_state < Suspicion.State.SUSPICIOUS:
		set_indicator("?", Color(1.0, 0.55, 0.2))


## Called by the world when a civilian reports the player or the alarm spreads.
func order_investigate(p: Vector3, level: float = 1.05) -> void:
	if state == S.ALERTED or state == S.IN_DIALOG:
		return
	suspicion = maxf(suspicion, level)
	susp_state = Suspicion.state_for(suspicion, is_guard)
	reason = "reason_reported"
	investigate(p)


func start_alert() -> void:
	if state == S.ALERTED:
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
	return enabled and dialog_id != "" and state in [S.IDLE, S.WORKING, S.TALKING, S.OBSERVING, S.WALKING, S.RETURNING_TO_ROUTE, S.SITTING] and susp_state < Suspicion.State.SUSPICIOUS


func get_prompt() -> String:
	return Loc.t("act_talk", [display_name])


func get_detail() -> String:
	return Loc.t("role_" + role_id)


func set_focused(f: bool) -> void:
	_focused = f


func interact(_player: Node) -> void:
	if not can_interact():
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
