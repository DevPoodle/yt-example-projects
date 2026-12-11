shader_type spatial;
render_mode unshaded, cull_back;

uniform sampler2D screen_texture: hint_screen_texture;

void fragment() {
	ALBEDO = texture(screen_texture, SCREEN_UV).rgb;
}
