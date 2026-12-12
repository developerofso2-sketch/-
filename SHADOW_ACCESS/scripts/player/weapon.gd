class_name Weapon
extends Node3D
## The player's firearm. Every weapon is a record in data/items/weapons.json: its own model
## (Quaternius "FPS Pack", CC0: pistol, revolver, P90, rifle, shotgun, sniper rifle), damage,
## rate of fire, magazine, spread, pellets, range, noise radius, aim zoom and sounds.
## States: holstered (hidden), drawing, drawn, reloading, switching. Fires from the camera
## centre (what the crosshair shows) against world, glass and people. Head hits use the
## weapon's "head" damage. Shots are heard within the weapon's noise radius.

signal fired(hit_npc: Node, killed: bool)
signal switched(id: String)

const MODEL := "res://assets/models/weapons/pistol.fbx"
# kept for older callers; the real values come from the weapon record
const MAG_SIZE := 12
const RANGE := 60.0
const BODY_DAMAGE := 55.0
const DRAW_TIME := 0.35
const SWITCH_TIME := 0.45

static var _scenes: Dictionary = {}
static var _mat_cache: Dictionary = {}

var owner_player: Node3D
var wid := ""
var def: Dictionary = {}
var drawn := false
var busy := 0.0          # draw / reload / switch timer
var reloading := false
var switching := false
var _cooldown := 0.0
var visual: Node3D        # the visual of the current weapon
var _visuals: Dictionary = {}      # id -> Node3D
var _muzzles: Dictionary = {}      # id -> muzzle point in weapon space
var _flash: MeshInstance3D
var _flash_t := 0.0
var _muzzle_point := Vector3(0, 0.028, -0.095)
var _bore_height := 0.02


func _ready() -> void:
	_flash = MeshInstance3D.new()
	var fm := SphereMesh.new()
	fm.radius = 0.035
	fm.height = 0.07
	_flash.mesh = fm
	var fmat := StandardMaterial3D.new()
	fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fmat.albedo_color = Color(1.0, 0.8, 0.45)
	fmat.emission_enabled = true
	fmat.emission = Color(1.0, 0.7, 0.3)
	fmat.emission_energy_multiplier = 4.0
	_flash.material_override = fmat
	_flash.visible = false
	add_child(_flash)
	visible = false
	var start := GameState.equipped if GameData.weapons.has(GameState.equipped) else "pistol_usp"
	set_weapon(start)


# ------------------------------------------------------------------ data
func mag_size() -> int:
	return int(def.get("mag", MAG_SIZE))


func fire_range() -> float:
	return float(def.get("range", RANGE))


func noise_radius() -> float:
	return float(def.get("noise", 6.0))


func is_auto() -> bool:
	return bool(def.get("auto", false))


func is_two_handed() -> bool:
	return str(def.get("hold", "pistol")) == "rifle"


func aim_fov() -> float:
	return float(def.get("zoom", 50.0))


func has_scope() -> bool:
	return bool(def.get("scope", false))


func is_loud() -> bool:
	return noise_radius() > 12.0


## Shows weapon `id` (builds its visual the first time). Does not change drawn state.
func set_weapon(id: String) -> void:
	if not GameData.weapons.has(id):
		return
	wid = id
	def = GameData.weapon(id)
	if not _visuals.has(id):
		_build_visual(id)
	for k in _visuals.keys():
		(_visuals[k] as Node3D).visible = k == id
	visual = _visuals[id]
	_muzzle_point = _muzzles.get(id, Vector3(0, 0.03, -0.1))
	_flash.position = _muzzle_point + Vector3(0, 0, -0.05)
	switched.emit(id)


## Changes the active weapon: holster half, swap, draw half (only animated when drawn).
func switch_to(id: String) -> void:
	if id == wid or not GameData.weapons.has(id) or reloading or switching:
		return
	GameState.equipped = id
	if not drawn:
		set_weapon(id)
		return
	switching = true
	busy = SWITCH_TIME
	Sfx.play_ui("weapon_holster", -8.0)
	await get_tree().create_timer(SWITCH_TIME * 0.5).timeout
	set_weapon(id)
	Sfx.play_ui("weapon_draw", -6.0)
	await get_tree().create_timer(SWITCH_TIME * 0.5).timeout
	switching = false


func _build_visual(id: String) -> void:
	var d: Dictionary = GameData.weapon(id)
	var root := Node3D.new()
	root.name = "W_" + id
	add_child(root)
	_visuals[id] = root
	var path := str(d.get("model", MODEL))
	if not _scenes.has(path) and ResourceLoader.exists(path):
		_scenes[path] = load(path)
	var length := float(d.get("length", 0.2))
	_bore_height = 0.02
	if _scenes.has(path):
		var m: Node3D = (_scenes[path] as PackedScene).instantiate()
		var holder := Node3D.new()
		holder.name = "Model"
		root.add_child(holder)
		# the files are skinned meshes under rotated armatures: take the raw meshes only,
		# render them statically and orient them from the record (no skeleton per frame)
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			var copy := MeshInstance3D.new()
			copy.mesh = (mi as MeshInstance3D).mesh
			holder.add_child(copy)
		m.free()
		_paint(holder)
		_fit_model(holder, length, int(d.get("muzzle_sign", 1)), int(d.get("up_sign", 1)), float(d.get("bore", 0.25)))
	var muzzle := Vector3(0, _bore_height, -length * 0.5)
	if bool(d.get("suppressor", false)):
		var sup := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		var r := 0.014 if length < 0.4 else 0.019
		var sl := 0.13 if length < 0.4 else 0.2
		cm.top_radius = r
		cm.bottom_radius = r
		cm.height = sl
		cm.radial_segments = 12
		sup.mesh = cm
		sup.material_override = _finish(Color(0.07, 0.07, 0.08), 0.7, 0.35)
		sup.rotation_degrees = Vector3(90, 0, 0)
		sup.position = muzzle + Vector3(0, 0, -sl * 0.5 + 0.01)
		root.add_child(sup)
		muzzle.z -= sl
	_muzzles[id] = muzzle


static func _finish(col: Color, metal: float, rough: float) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f" % [col.to_html(), metal, rough]
	if not _mat_cache.has(key):
		var sm := StandardMaterial3D.new()
		sm.albedo_color = col
		sm.metallic = metal
		sm.roughness = rough
		_mat_cache[key] = sm
	return _mat_cache[key]


## The FBX colours do not survive the import (every surface comes in light grey):
## give each part a believable finish by its material name.
func _paint(m: Node3D) -> void:
	var finishes := {
		"metal": [Color(0.13, 0.135, 0.15), 0.75, 0.38],
		"darkermetal": [Color(0.05, 0.05, 0.055), 0.6, 0.45],
		"darkmetal": [Color(0.06, 0.06, 0.065), 0.6, 0.45],
		"black": [Color(0.035, 0.035, 0.04), 0.3, 0.55],
		"barrels": [Color(0.09, 0.09, 0.1), 0.8, 0.35],
		"barrel": [Color(0.09, 0.09, 0.1), 0.8, 0.35],
		"wood": [Color(0.07, 0.065, 0.06), 0.0, 0.8],      # polymer grip on the pistol, revolver grip
		"darkwood": [Color(0.22, 0.12, 0.07), 0.0, 0.6],
		"lightwood": [Color(0.42, 0.27, 0.15), 0.0, 0.55],
		"magazine": [Color(0.06, 0.06, 0.065), 0.5, 0.5],
		"muzzle": [Color(0.04, 0.04, 0.045), 0.6, 0.4],
		"trigger": [Color(0.1, 0.1, 0.11), 0.7, 0.4],
		"green": [Color(0.16, 0.2, 0.13), 0.1, 0.7],
		"bulletyellow": [Color(0.72, 0.55, 0.22), 0.9, 0.3],
		"bulletorange": [Color(0.6, 0.35, 0.18), 0.9, 0.3],
		"bulletred": [Color(0.5, 0.1, 0.08), 0.2, 0.5],
		"bullettip": [Color(0.55, 0.38, 0.25), 0.9, 0.3],
		"material.001": [Color(0.09, 0.1, 0.09), 0.2, 0.6],
		"material.003": [Color(0.04, 0.04, 0.045), 0.4, 0.5],
		"material.004": [Color(0.18, 0.19, 0.17), 0.3, 0.6],
	}
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (mi as MeshInstance3D).mesh
		if mesh == null:
			continue
		for si in mesh.get_surface_count():
			var src := mesh.surface_get_material(si)
			var key := (src.resource_name if src else "").to_lower()
			var f: Array = finishes.get(key, [Color(0.1, 0.1, 0.11), 0.6, 0.5])
			(mi as MeshInstance3D).set_surface_override_material(si, _finish(f[0], f[1], f[2]))


## Scales the raw mesh to `length` and orients it: the longest axis of the vertex data is
## the barrel (muzzle_sign says which end is the muzzle), the shortest is the width and the
## remaining one is up (up_sign). The barrel ends up along -Z, where look_at points.
func _fit_model(m: Node3D, length: float = 0.19, muzzle_sign: int = 1, up_sign: int = 1, bore: float = 0.25) -> void:
	var mn := Vector3.INF
	var mx := -Vector3.INF
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var a: AABB = (mi as MeshInstance3D).get_aabb()
		mn = mn.min(a.position)
		mx = mx.max(a.end)
	if mn == Vector3.INF:
		return
	var size := mx - mn
	var centre := (mn + mx) * 0.5
	var L := size.max_axis_index()
	var W := size.min_axis_index()
	var H := 3 - L - W
	var cols := [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
	cols[L] = Vector3(0, 0, -1) * float(muzzle_sign)
	cols[H] = Vector3(0, 1, 0) * float(up_sign)
	cols[W] = Vector3(1, 0, 0)
	var basis := Basis(cols[0], cols[1], cols[2])
	if basis.determinant() < 0.0:
		cols[W] = Vector3(-1, 0, 0)
		basis = Basis(cols[0], cols[1], cols[2])
	var s := length / maxf(size[L], 0.0001)
	for mi in m.get_children():
		(mi as Node3D).transform = Transform3D(basis.scaled(Vector3.ONE * s), -(basis * centre) * s)
	m.position = Vector3(0, 0.02, 0)
	# the bore sits in the upper part of the gun
	_bore_height = 0.02 + size[H] * s * bore


static func _rel_xf(root: Node, n: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != root:
		if cur is Node3D:
			t = (cur as Node3D).transform * t
		cur = cur.get_parent()
	return t


func ammo_text() -> String:
	return "%d / %d" % [GameState.ammo_mag, GameState.ammo_reserve]


func can_fire() -> bool:
	return drawn and busy <= 0.0 and _cooldown <= 0.0 and not reloading and not switching


func toggle() -> void:
	if busy > 0.0:
		return
	drawn = not drawn
	visible = drawn
	busy = DRAW_TIME if drawn else 0.15
	Sfx.play_ui("weapon_draw" if drawn else "weapon_holster", -6.0)
	GameState.weapon_drawn = drawn


func holster() -> void:
	if drawn:
		drawn = false
		visible = false
		GameState.weapon_drawn = false


func reload() -> void:
	if not drawn or reloading or GameState.ammo_mag >= mag_size() or GameState.ammo_reserve <= 0:
		return
	reloading = true
	busy = float(def.get("reload", 1.6))
	Sfx.play_ui(str(def.get("reload_sound", "weapon_reload")), -4.0)


func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if busy > 0.0:
		busy -= delta
		if busy <= 0.0 and reloading:
			reloading = false
			var need := mag_size() - GameState.ammo_mag
			var take := mini(need, GameState.ammo_reserve)
			GameState.ammo_mag += take
			GameState.ammo_reserve -= take
	if _flash_t > 0.0:
		_flash_t -= delta
		_flash.visible = _flash_t > 0.0


## Fires along the given ray. Returns {hit: bool, npc: NPC or null, killed: bool, point}.
## Shotguns fire several pellets; the result reports the most serious hit.
func fire(from: Vector3, to: Vector3) -> Dictionary:
	var res := {"hit": false, "npc": null, "killed": false, "point": to}
	if not can_fire():
		return res
	var interval := float(def.get("interval", 0.32))
	if GameState.ammo_mag <= 0:
		Sfx.play_ui("weapon_empty", -4.0)
		_cooldown = interval
		return res
	GameState.ammo_mag -= 1
	GameState.stats["shots"] = int(GameState.stats.get("shots", 0)) + 1
	_cooldown = interval
	_flash_t = 0.05
	_flash.visible = true
	Sfx.play_at(str(def.get("sound", "weapon_shot")), global_position, -2.0, randf_range(0.95, 1.05), maxf(18.0, noise_radius() * 1.5))
	var space := get_world_3d().direct_space_state
	var dir := (to - from).normalized()
	var dist := from.distance_to(to)
	var pellets := int(def.get("pellets", 1))
	var spread := deg_to_rad(float(def.get("spread", 0.5)))
	var damage := float(def.get("damage", BODY_DAMAGE))
	var head_dmg := float(def.get("head", 999.0))
	var per_npc: Dictionary = {}       # npc -> [damage, head]
	var impact_played := false
	for i in pellets:
		var d := dir
		# a single bullet goes where the crosshair is; spread shows on later shots / pellets
		if spread > 0.0 and (pellets > 1 or _streak > 0):
			var r := spread * sqrt(randf())
			var a := randf() * TAU
			var side := d.cross(Vector3.UP).normalized()
			if side.length() < 0.1:
				side = Vector3.RIGHT
			var up := side.cross(d).normalized()
			d = (d + (side * cos(a) + up * sin(a)) * tan(r)).normalized()
		# heavy rounds go through window glass (and break it); others stop at it
		var pierce := bool(def.get("pierce_glass", false))
		var q := PhysicsRayQueryParameters3D.create(from, from + d * dist, (1 | 8) if pierce else (1 | 4 | 8))
		if owner_player:
			q.exclude = [(owner_player as CollisionObject3D).get_rid()]
		var hit := space.intersect_ray(q)
		if pierce and i == 0:
			var qg := PhysicsRayQueryParameters3D.create(from, (hit["position"] as Vector3) if not hit.is_empty() else from + d * dist, 4)
			var gh := space.intersect_ray(qg)
			if not gh.is_empty():
				Sfx.play_at("glass_break", gh["position"], -2.0, 1.0, 30.0)
				res["glass"] = true
		if hit.is_empty():
			continue
		res["hit"] = true
		res["point"] = hit["position"]
		var col: Object = hit["collider"]
		var npc: Node = (col as Node).get_parent() if col is Node else null
		if npc is NPC:
			var head := (hit["position"] as Vector3).y > (npc as NPC).global_position.y + 1.45
			var acc: Array = per_npc.get(npc, [0.0, false])
			acc[0] = float(acc[0]) + (head_dmg if head else damage)
			acc[1] = bool(acc[1]) or head
			per_npc[npc] = acc
		elif not impact_played:
			impact_played = true
			Sfx.play_at("bullet_impact", hit["position"], -6.0, randf_range(0.9, 1.1), 14.0)
	for npc in per_npc.keys():
		var killed: bool = (npc as NPC).take_hit(float(per_npc[npc][0]), owner_player)
		if killed:
			GameState.set_flag("kill_by_%s_%s" % [wid, (npc as NPC).npc_id])
			var shot_dist := (npc as Node3D).global_position.distance_to(from)
			if shot_dist >= 20.0:
				GameState.set_flag("long_shot_" + (npc as NPC).npc_id)
			GameState.stats["longest_kill"] = maxi(int(GameState.stats.get("longest_kill", 0)), int(shot_dist))
			if bool(per_npc[npc][1]):
				GameState.stats["headshots"] = int(GameState.stats.get("headshots", 0)) + 1
		if res["npc"] == null or killed:
			res["npc"] = npc
			res["killed"] = killed or bool(res["killed"])
	_streak = 3 if is_auto() else 1
	_streak_t = interval + 0.25
	_make_noise()
	fired.emit(res["npc"], res["killed"])
	return res


var _streak := 0
var _streak_t := 0.0


func _physics_process(delta: float) -> void:
	if _streak_t > 0.0:
		_streak_t -= delta
		if _streak_t <= 0.0:
			_streak = 0


## Everyone within the weapon's noise radius hears the shot.
func _make_noise() -> void:
	var w := GameState.world
	if w == null:
		return
	var r := noise_radius()
	for n in w.npcs:
		var npc: NPC = n
		if npc.is_dead():
			continue
		if npc.global_position.distance_to(global_position) < r:
			npc.hear_noise(global_position)
