shader_type spatial;
render_mode unshaded, cull_back;

uniform float res = 640.0;
uniform sampler2D screen: hint_screen_texture, filter_nearest;

vec3 find_adj_color(sampler2D tex, vec2 uv) {
	vec3 nearest = vec3(0.0);
	float dist = 100.0;
	for (float x = -4.0; x <= 4.0; x++) {
		for (float y = -4.0; y <= 4.0; y++) {
			vec3 adj = texture(tex, uv + vec2(x, y) / res).rgb;
			if (length(adj) > 0.001 && length(vec2(x, y)) < dist) {
				nearest = adj;
				dist = length(vec2(x, y));
			}
		}
	}
	return nearest;
}

void fragment() {
	vec3 color = texture(screen, SCREEN_UV).rgb;
	if (length(color) < 0.001) {
		color = find_adj_color(screen, SCREEN_UV);
	}
	ALBEDO = color;
}
