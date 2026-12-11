class_name ModelFix
## Fixes common Sketchfab-export problems on imported models at runtime (the file is untouched):
## metallic = 1 without reflections renders black; stray alpha blending makes guns see-through.

static func fix(root: Node, keep_alpha := false) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(s)
			if src is StandardMaterial3D:
				var m: StandardMaterial3D = src.duplicate()
				m.metallic = minf(m.metallic, 0.35)
				m.roughness = maxf(m.roughness, 0.45)
				if not keep_alpha:
					m.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
				mi.set_surface_override_material(s, m)
