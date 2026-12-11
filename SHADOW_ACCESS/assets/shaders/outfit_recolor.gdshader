shader_type spatial;
// Recolours the clothing areas of a Kenney skin while keeping its shading and folds.
// mask: R = torso, G = shirt strip (1.0) / tie (0.5), B = trousers, A = 0 on shoes.
uniform sampler2D base_tex : source_color, filter_linear_mipmap;
uniform sampler2D mask_tex : filter_nearest;
uniform vec3 jacket_col : source_color = vec3(0.16, 0.17, 0.2);
uniform vec3 shirt_col : source_color = vec3(0.9, 0.88, 0.84);
uniform vec3 tie_col : source_color = vec3(0.4, 0.1, 0.12);
uniform vec3 pants_col : source_color = vec3(0.13, 0.14, 0.16);
uniform vec3 shoes_col : source_color = vec3(0.06, 0.06, 0.07);
uniform float strip = 1.0;   // 0: torso all one colour (dresses, uniforms)
uniform float roughness_v = 0.75;

void fragment() {
	vec4 b = texture(base_tex, UV);
	vec4 m = texture(mask_tex, UV);
	float lum = dot(b.rgb, vec3(0.299, 0.587, 0.114));
	float shade = clamp(0.55 + lum * 0.6, 0.45, 1.15);
	vec3 c = b.rgb;
	if (m.r > 0.5) {
		c = jacket_col * shade;
		if (strip > 0.5 && m.g > 0.75) c = shirt_col * shade;
		else if (strip > 0.5 && m.g > 0.25) c = tie_col * shade;
	}
	if (m.b > 0.5) c = pants_col * shade;
	if (m.a < 0.5) c = shoes_col * (0.6 + lum * 0.5);
	ALBEDO = c;
	ROUGHNESS = roughness_v;
}
