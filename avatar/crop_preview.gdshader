shader_type canvas_item;
render_mode unshaded;
uniform vec4 crop_uv = vec4(0.0, 0.0, 1.0, 1.0);

void fragment() {
	vec2 at = crop_uv.xy + UV * crop_uv.zw;
	if (any(lessThan(at, vec2(0.0))) || any(greaterThan(at, vec2(1.0)))) {
		COLOR = vec4(0.14, 0.15, 0.13, 1.0);
	} else {
		COLOR = texture(TEXTURE, at);
	}
}
