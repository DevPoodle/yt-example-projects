shader_type texture_blit;
render_mode blend_mix;

uniform sampler2D source_texture: hint_blit_source0;

void blit() {
	COLOR0 = texture(source_texture, UV) * vec4(MODULATE.rgb, 1.0);
}