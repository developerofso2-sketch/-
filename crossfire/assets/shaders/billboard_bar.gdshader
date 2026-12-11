shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, shadows_disabled;
// Camera-facing health bar: one quad, fill drawn in the fragment shader.
uniform float fill : hint_range(0.0, 1.0) = 1.0;
uniform vec4 fill_color : source_color = vec4(0.2, 1.0, 0.5, 1.0);
uniform vec4 back_color : source_color = vec4(0.05, 0.06, 0.12, 0.75);
uniform float opacity = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	float border = step(UV.x, 0.02) + step(0.98, UV.x) + step(UV.y, 0.12) + step(0.88, UV.y);
	vec4 c = UV.x < fill ? fill_color : back_color;
	c = mix(c, vec4(1.0), clamp(border, 0.0, 1.0) * 0.9);
	ALBEDO = c.rgb;
	ALPHA = c.a * opacity;
}
