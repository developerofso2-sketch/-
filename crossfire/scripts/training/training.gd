class_name Training
extends Node3D
## TRAINING mode controller: builds the session (map, player, dummies, HUD, controls),
## keeps score and handles restart / completion / pause.

signal session_started
signal session_completed

const MAP_SCENE := preload("res://scenes/training/training_polygon.tscn")
const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const DUMMY_SCENE := preload("res://scenes/targets/target_dummy.tscn")

var map: TrainingPolygon
var player: Player
var hud: HUD
var controls: MobileControls
var dummies: Array[TargetDummy] = []

var side := "CT"
var enemy_team := "T"
var elapsed := 0.0
var running := false
var hits := 0
var shots := 0
var headshots := 0
var eliminations := 0

func _ready() -> void:
	var cfg := GameManager.config
	side = GameManager.player_side()
	enemy_team = GameManager.enemy_team_of(side)
	map = MAP_SCENE.instantiate()
	add_child(map)
	player = PLAYER_SCENE.instantiate()
	add_child(player)
	player.respawn_at(map.player_spawn().global_transform)
	_spawn_dummies(GameManager.target_count(), bool(Settings.get_value("moving_targets")))
	hud = HUD.new()
	add_child(hud)
	var cl := CanvasLayer.new(); cl.layer = 4; cl.name = "Controls"
	add_child(cl)
	controls = MobileControls.new()
	controls.player = player
	cl.add_child(controls)
	_update_blockers.call_deferred()
	# wiring
	player.hit_registered.connect(_on_hit)
	player.shot_fired.connect(func(): shots += 1; _refresh())
	player.ammo_changed.connect(hud.set_ammo)
	player.health_changed.connect(hud.set_health)
	player.reload_started.connect(func(_d): hud.set_reloading(true))
	player.reload_finished.connect(func(): hud.set_reloading(false))
	player.aim_changed.connect(hud.set_aiming)
	hud.restart_requested.connect(restart)
	hud.menu_requested.connect(func(): get_tree().paused = false; GameManager.go_to_menu())
	hud.pause_toggled.connect(func(p): controls.release_all(); controls.enabled = not p)
	get_viewport().size_changed.connect(_update_blockers.call_deferred)
	hud.set_side(side)
	player.weapon_changed.connect(hud.set_weapon)
	hud.set_weapon(player.weapon)
	hud.set_ammo(player.ammo, player.weapon.magazine_size)
	hud.set_health(player.health, cfg.player_max_health)
	_start()

func _update_blockers() -> void:
	await get_tree().process_frame  # let containers lay out first
	if is_instance_valid(hud):
		controls.blockers = hud.touch_blockers()

func _spawn_dummies(count: int, allow_moving: bool) -> void:
	var cfg := GameManager.config
	var spawns := map.dummy_spawns()
	count = clampi(count, 1, spawns.size())
	var look_target := map.player_spawn().global_position
	for i in count:
		var m: Marker3D = spawns[i]
		var d: TargetDummy = DUMMY_SCENE.instantiate()
		d.team = enemy_team
		d.max_health = cfg.dummy_max_health
		d.name = "Dummy_%s" % m.name
		var mv: bool = allow_moving and bool(m.get_meta("moving", false))
		d.moving = mv
		d.rail_travel = cfg.moving_target_travel
		d.rail_speed = cfg.moving_target_speed
		d.position = m.global_position
		add_child(d)
		# face the player spawn (yaw only); rails run sideways to the player's view
		var to := look_target - d.global_position
		d.rotation.y = atan2(-to.x, -to.z)
		d.rail_axis = d.global_transform.basis.x
		d.eliminated.connect(_on_eliminated)
		dummies.append(d)

func _start() -> void:
	elapsed = 0.0
	hits = 0; shots = 0; headshots = 0; eliminations = 0
	running = true
	hud.hide_complete()
	_refresh()
	hud.set_time(0)
	hud.show_toast("GO!  %d TARGETS · %s" % [dummies.size(), GameManager.TEAM_NAMES[enemy_team]], UITheme.HIGHLIGHT)
	AudioManager.play("spawn")
	session_started.emit()

func restart() -> void:
	get_tree().paused = false
	controls.release_all()
	controls.enabled = true
	for d in dummies:
		d.reset_state()
	player.respawn_at(map.player_spawn().global_transform)
	_start()

func targets_left() -> int:
	var n := 0
	for d in dummies:
		if d.alive: n += 1
	return n

func _process(delta: float) -> void:
	if running:
		elapsed += delta
		hud.set_time(elapsed)
	if Input.is_action_just_pressed("pause"):
		hud.set_paused(not get_tree().paused)

func _on_hit(info: HitInfo) -> void:
	hits += 1
	if info.zone == "head": headshots += 1
	hud.show_hit(info)
	if not info.eliminated:
		AudioManager.play("head_hit" if info.zone == "head" else "hit", -2.0)
	_refresh()

func _on_eliminated(_d: TargetDummy, _info: HitInfo) -> void:
	eliminations += 1
	AudioManager.play("kill", -1.0)
	_refresh()
	if targets_left() == 0 and running:
		running = false
		await get_tree().create_timer(0.8).timeout
		if targets_left() == 0:
			controls.release_all()
			AudioManager.play("complete")
			hud.show_complete(elapsed, hits, shots, headshots, dummies.size())
			session_completed.emit()

func _refresh() -> void:
	hud.set_stats(hits, shots, targets_left(), dummies.size())
