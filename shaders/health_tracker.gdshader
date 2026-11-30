shader_type canvas_item;

uniform vec4 target_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec4 replacement_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float threshold : hint_range(0.0, 1.0) = 0.05;

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV);
	if (tex_color.a > 0.0 && distance(tex_color.rgb, target_color.rgb) <= threshold) {
		COLOR = vec4(replacement_color.rgb, tex_color.a);
	} else {
		COLOR = tex_color;
	}
}
