shader_type canvas_item;
render_mode unshaded;
uniform sampler2D skin_mask : filter_linear, repeat_disable;
uniform sampler2D opening : filter_linear, repeat_disable;
uniform sampler2D overlay : filter_linear, repeat_disable;
uniform sampler2D selfie : filter_linear, repeat_disable;
uniform vec4 face_bounds = vec4(0.32, 0.20, 0.38, 0.57);
uniform float reaction = 0.0;
uniform float shade = 0.0;
uniform bool custom = false;

vec3 tone(vec3 c, float amount) {
    return clamp(amount < 0.0 ? c * (1.0 + amount) : c + (1.0 - c) * amount, 0.0, 1.0);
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
    p = mix(p, tone(p, shade), skin);
    if (custom) {
        vec4 rim = texture(overlay, UV);
        vec3 face = texture(selfie, clamp(f,vec2(0.0),vec2(1.0))).rgb;
        face = tone(face, shade * 0.34);
        vec3 rim_skin = tone(rim.rgb, shade);
        float value = dot(rim_skin, vec3(0.27, 0.62, 0.11));
        rim_skin = mix(rim_skin, vec3(value * 1.12, value * .96, value * .83), 0.38);
        vec3 tinted_rim = mix(rim.rgb, rim_skin, skin);
        p = mix(tinted_rim, face, mask * (1.0 - rim.a));
    }
    COLOR = vec4(p, 1.0);
}
