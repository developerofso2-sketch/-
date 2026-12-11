class_name Weapon
extends Node3D
## Silenced USP-style pistol (model: Quaternius "FPS Pack" Pistol, CC0, + a suppressor).
## States: holstered (hidden), drawing, drawn, reloading. Fires a ray from the camera
## centre (what the crosshair shows) against world, glass and people. Headshots kill,
## body shots deal 55 damage. 12-round magazine, 36 in reserve, 1.6 s reload.
## A shot is quiet but not silent: people within NOISE_RADIUS hear it.

signal fired(hit_npc: Node, killed: bool)

const MODEL := "res://assets/models/weapons/pistol.fbx"
const MAG_SIZE := 12
const FIRE_INTERVAL := 0.32
const RELOAD_TIME := 1.6
const DRAW_TIME := 0.35
const RANGE := 60.0
const BODY_DAMAGE := 55.0
const NOISE_RADIUS := 6.0

static var _scene: PackedScene

var owner_player: Node3D
var drawn := false
var busy := 0.0          # draw / reload timer
var reloading := false
var _cooldown := 0.0
var visual: Node3D
var _flash: MeshInstance3D
var _flash_t := 0.0
var _muzzle_point := Vector3(0, 0.028, -0.095)   # front of the barrel, set by _fit_model


func _ready() -> void:
	visual = Node3D.new()
	add_child(visual)
	if _scene == null and ResourceLoader.exists(MODEL):
		_scene = load(MODEL)
	if _scene:
		var m: Node3D = _scene.instantiate()
		# a pistol is rigid: render its meshes statically (no skeleton updates every frame)
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).skin = null
			(mi as MeshInstance3D).skeleton = NodePath()
		for ap in m.find_children("*", "AnimationPlayer", true, false):
			ap.queue_free()
		visual.add_child(m)
		_paint(m)
		_fit_model(m)
	# suppressor: a tube on the muzzle (the base model has none)
	var sup := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.014
	cm.bottom_radius = 0.014
	cm.height = 0.13
	cm.radial_segments = 12
	sup.mesh = cm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.08, 0.08, 0.09)
	sm.metallic = 0.7
	sm.roughness = 0.35
	sup.material_override = sm
	sup.rotation_degrees = Vector3(90, 0, 0)
	sup.position = _muzzle_point + Vector3(0, 0, -0.06)
	visual.add_child(sup)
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
	_flash.position = _muzzle_point + Vector3(0, 0, -0.15)
	_flash.visible = false
	visual.add_child(_flash)
	visible = false


## The FBX colours do not survive the import (every surface comes in light grey):
## give each part a believable finish by its material name.
func _paint(m: Node3D) -> void:
	var finishes := {
		"metal": [Color(0.13, 0.135, 0.15), 0.75, 0.38],
		"darkermetal": [Color(0.05, 0.05, 0.055), 0.6, 0.45],
		"wood": [Color(0.07, 0.065, 0.06), 0.0, 0.8],      # polymer grip
		"magazine": [Color(0.06, 0.06, 0.065), 0.5, 0.5],
		"muzzle": [Color(0.04, 0.04, 0.045), 0.6, 0.4],
	}
	var cache := {}
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (mi as MeshInstance3D).mesh
		if mesh == null:
			continue
		for si in mesh.get_surface_count():
			var src := mesh.surface_get_material(si)
			var key := (src.resource_name if src else "").to_lower()
			var f: Array = finishes.get(key, [Color(0.1, 0.1, 0.11), 0.6, 0.5])
			if not cache.has(key):
				var sm := StandardMaterial3D.new()
				sm.albedo_color = f[0]
				sm.metallic = f[1]
				sm.roughness = f[2]
				cache[key] = sm
			(mi as MeshInstance3D).set_surface_override_material(si, cache[key])


## Scales the imported mesh to ~19 cm, centres it and turns the barrel (the side the
## "Muzzle" part is on) to -Z, which is where look_at points the weapon.
func _fit_model(m: Node3D) -> void:
	var aabb := AABB()
	var first := true
	var muzzle := Vector3.ZERO
	var has_muzzle := false
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var a: AABB = _rel_xf(m, mi) * (mi as MeshInstance3D).get_aabb()
		aabb = a if first else aabb.merge(a)
		first = false
		if str(mi.name).to_lower().contains("muzzle"):
			muzzle = a.get_center()
			has_muzzle = true
	if first:
		return
	var longest := aabb.get_longest_axis_index()
	var s := 0.19 / maxf(aabb.size[longest], 0.001)
	var centre := aabb.get_center()
	var dir := Vector3.ZERO
	dir[longest] = 1.0
	if has_muzzle and muzzle[longest] < centre[longest]:
		dir = -dir
	# rotation about Y that takes the barrel direction to -Z (the pistol model is upright)
	var basis := Basis.IDENTITY
	if longest != Vector3.AXIS_Y:
		basis = Basis(Vector3.UP, Vector2(dir.x, dir.z).angle_to(Vector2(0, -1)) * -1.0)
		if (basis * dir).dot(Vector3.FORWARD) < 0.9:
			basis = Basis(Vector3.UP, -Vector2(dir.x, dir.z).angle_to(Vector2(0, -1)) * -1.0)
	m.transform = Transform3D(basis.scaled(Vector3.ONE * s), Vector3.ZERO)
	m.position = -(m.transform.basis * centre) + Vector3(0, 0.02, 0)
	if has_muzzle:
		var mp := m.transform * muzzle
		_muzzle_point = Vector3(mp.x, mp.y, -0.095)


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
	return drawn and busy <= 0.0 and _cooldown <= 0.0 and not reloading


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
	if not drawn or reloading or GameState.ammo_mag >= MAG_SIZE or GameState.ammo_reserve <= 0:
		return
	reloading = true
	busy = RELOAD_TIME
	Sfx.play_ui("weapon_reload", -4.0)


func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if busy > 0.0:
		busy -= delta
		if busy <= 0.0 and reloading:
			reloading = false
			var need := MAG_SIZE - GameState.ammo_mag
			var take := mini(need, GameState.ammo_reserve)
			GameState.ammo_mag += take
			GameState.ammo_reserve -= take
	if _flash_t > 0.0:
		_flash_t -= delta
		_flash.visible = _flash_t > 0.0


## Fires along the given ray. Returns {hit: bool, npc: NPC or null, killed: bool, point}.
func fire(from: Vector3, to: Vector3) -> Dictionary:
	var res := {"hit": false, "npc": null, "killed": false, "point": to}
	if not can_fire():
		return res
	if GameState.ammo_mag <= 0:
		Sfx.play_ui("weapon_empty", -4.0)
		_cooldown = FIRE_INTERVAL
		return res
	GameState.ammo_mag -= 1
	_cooldown = FIRE_INTERVAL
	_flash_t = 0.05
	_flash.visible = true
	Sfx.play_at("weapon_shot", global_position, -2.0, randf_range(0.95, 1.05), 18.0)
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from, to, 1 | 4 | 8)
	if owner_player:
		q.exclude = [(owner_player as CollisionObject3D).get_rid()]
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		res["hit"] = true
		res["point"] = hit["position"]
		var col: Object = hit["collider"]
		var npc: Node = (col as Node).get_parent() if col is Node else null
		if npc is NPC:
			var head := (hit["position"] as Vector3).y > (npc as NPC).global_position.y + 1.45
			var killed: bool = (npc as NPC).take_hit(999.0 if head else BODY_DAMAGE, owner_player)
			res["npc"] = npc
			res["killed"] = killed
		else:
			Sfx.play_at("bullet_impact", hit["position"], -6.0, randf_range(0.9, 1.1), 14.0)
	_make_noise()
	fired.emit(res["npc"], res["killed"])
	return res


func _make_noise() -> void:
	var w := GameState.world
	if w == null:
		return
	for n in w.npcs:
		var npc: NPC = n
		if npc.is_dead():
			continue
		if npc.global_position.distance_to(global_position) < NOISE_RADIUS:
			npc.hear_noise(global_position)
