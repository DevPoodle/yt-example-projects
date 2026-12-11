shader_type texture_blit;
render_mode blend_mix;

uniform vec3 brush_center;
uniform float brush_radius;
uniform vec3 camera_normal;

uniform sampler2D position_texture: hint_blit_source0, filter_linear;
uniform sampler2D normal_texture: filter_linear;

void blit() {
	vec3 position = texture(position_texture, UV).xyz * vec3(8.0) - vec3(0.5);
	vec3 normal = 2.0 * texture(normal_texture, UV).xyz - 1.0;
	COLOR0.rgb = MODULATE.rgb;
	COLOR0.a = float(
		distance(position, brush_center) < brush_radius &&
		dot(normalize(normal), normalize(camera_normal)) < 0.8
	);
}