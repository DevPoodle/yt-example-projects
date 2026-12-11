shader_type spatial;
render_mode cull_back;

uniform sampler2D col_texture: source_color;
uniform sampler2D mat_texture;

void fragment() {
	vec3 col = texture(col_texture, UV).rgb;
	vec3 mat = texture(mat_texture, UV).rgb;
	
	ALBEDO = col;
	ROUGHNESS = mat.r;
	METALLIC = mat.g;
	EMISSION = ALBEDO * mat.b;
	SPECULAR = 0.5;
}