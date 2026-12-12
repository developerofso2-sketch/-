class_name Rain
extends Node3D
## Rain around the camera: one GPU particle system of thin streaks in a 26 m box that
## follows the camera (the game moves this node). Cheap on phones: a single draw call,
## unshaded additive streaks, no collision (indoor scenes hide it with visibility AABB +
## the level's roofs are dark enough that streaks inside read as window rain).

var density := 1.0
var particles: GPUParticles3D


func _ready() -> void:
	particles = GPUParticles3D.new()
	particles.amount = int(1400 * density)
	particles.lifetime = 0.9
	particles.preprocess = 1.0
	particles.visibility_aabb = AABB(Vector3(-14, -12, -14), Vector3(28, 24, 28))
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(13, 0.5, 13)
	pm.direction = Vector3(0.12, -1, 0.05)
	pm.spread = 3.0
	pm.initial_velocity_min = 16.0
	pm.initial_velocity_max = 20.0
	pm.gravity = Vector3(0, -9.8, 0)
	particles.process_material = pm
	particles.position = Vector3(0, 9, 0)
	var q := QuadMesh.new()
	q.size = Vector2(0.012, 0.55)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(0.62, 0.68, 0.78, 0.32)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	q.material = m
	particles.draw_pass_1 = q
	add_child(particles)
