shader_type canvas_item;
render_mode unshaded;
uniform sampler2D skin_mask : filter_linear, repeat_disable;
uniform sampler2D opening : filter_linear, repeat_disable;
uniform sampler2D overlay : source_color, filter_linear, repeat_disable;
uniform sampler2D selfie : source_color, filter_linear, repeat_disable;
uniform vec4 face_bounds = vec4(0.32, 0.20, 0.38, 0.57);
uniform float reaction = 0.0;
uniform float shade = 0.0;
uniform float warmth = 0.0;
uniform float face_light = 0.0;
uniform float face_warmth = 0.0;
uniform vec3 face_pivot = vec3(0.48, 0.38, 0.31);
uniform vec3 face_target = vec3(0.68, 0.54, 0.40);
uniform bool custom = false;

vec3 tone(vec3 c, float amount) {
    return clamp(amount < 0.0 ? c * (1.0 + amount) : c + (1.0 - c) * amount, 0.0, 1.0);
}
vec3 temperature(vec3 c, float bias) {
	return clamp(c + vec3(0.16,0.036,-0.145) * bias * (4.0 * c * (1.0-c)), 0.0, 1.0);
}
vec3 grade_face(vec3 c) {
	vec3 low = c / face_pivot * face_target;
	vec3 high = face_target + (c - face_pivot) / (1.0-face_pivot) * (1.0-face_target);
	vec3 matched = mix(low, high, step(face_pivot,c));
	return temperature(tone(clamp(matched,0.0,1.0),face_light),face_warmth);
}
void fragment() {
    vec2 f = (UV - face_bounds.xy) / face_bounds.zw;
    // Anchor the eyes and jaw and lift/lower the corners, not the whole mouth.
    float corners = smoothstep(0.06, 0.18, abs(f.x - 0.5)) * (1.0 - smoothstep(0.19, 0.31, abs(f.x - 0.5)));
    float around_mouth = 1.0 - smoothstep(0.015, 0.20, abs(f.y - 0.72));
    f.y += reaction * corners * around_mouth * 0.035;
    vec2 moved = face_bounds.xy + f * face_bounds.zw;
    float mask = texture(opening, UV).r;
    float skin = texture(skin_mask, UV).r;
    vec3 p = mix(texture(TEXTURE, UV).rgb, texture(TEXTURE, moved).rgb, mask);
    p = mix(p, temperature(tone(p, shade),warmth), skin);
    if (custom) {
        vec4 rim = texture(overlay, UV);
        vec3 face = grade_face(texture(selfie, clamp(f,vec2(0.0),vec2(1.0))).rgb);
        vec3 tinted_rim = mix(rim.rgb, temperature(tone(rim.rgb,shade),warmth), skin);
        // Keep cap and hair in front; feather only the narrow inside edge.
        p = mix(tinted_rim, face, smoothstep(0.0, 0.86, mask) * (1.0-rim.a));
    }
    COLOR = vec4(p, 1.0);
}
