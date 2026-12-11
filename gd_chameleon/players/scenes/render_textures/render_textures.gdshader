shader_type spatial;
render_mode unshaded, cull_disabled;

uniform int render_type = 0;

varying vec3 original_position;

void vertex() {
	original_position = VERTEX;
	VERTEX = vec3(UV.x, -UV.y, 0.0);
}

void fragment() {
	if (render_type == 0)
		ALBEDO = vec3(0.5 + original_position) / vec3(8.0);
	else
		ALBEDO = (1.0 + normalize(NORMAL)) / 2.0;
}