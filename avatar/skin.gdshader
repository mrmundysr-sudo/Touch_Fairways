shader_type canvas_item;
render_mode unshaded;
uniform sampler2D skin_mask : filter_linear, repeat_disable;
uniform float shade = 0.0;
uniform float warmth = 0.0;
vec3 tone(vec3 c, float amount) {
    return clamp(amount < 0.0 ? c * (1.0 + amount) : c + (1.0 - c) * amount, 0.0, 1.0);
}
void fragment() {
    vec4 orig = texture(TEXTURE, UV);
    float strength = texture(skin_mask, UV).r;
    vec3 wanted = tone(orig.rgb, shade);
	wanted = clamp(wanted + vec3(0.16,0.036,-0.145) * warmth * (4.0 * wanted * (1.0-wanted)), 0.0, 1.0);
	COLOR = vec4(mix(orig.rgb, wanted, strength), orig.a);
}
