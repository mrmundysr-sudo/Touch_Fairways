shader_type canvas_item;
render_mode unshaded;
uniform sampler2D skin_mask : filter_linear, repeat_disable;
uniform sampler2D opening : filter_linear, repeat_disable;
uniform sampler2D overlay : source_color, filter_linear, repeat_disable;
uniform sampler2D selfie : source_color, filter_linear, repeat_disable;
uniform vec4 face_bounds = vec4(0.32, 0.20, 0.38, 0.57);
uniform float reaction = 0.0;
uniform float head_lift = 0.0;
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
const vec3 LUMA = vec3(0.27,0.62,0.11);
float luma(vec3 c) {
	return dot(c,LUMA);
}
float selfie_luma(vec2 f) {
	return luma(texture(selfie,clamp(f,vec2(0.0),vec2(1.0))).rgb);
}
vec3 grade_face(vec3 c, vec2 f) {
	// Grade the broad lighting, then put back the original local detail.
	float original = luma(c);
	vec2 dx = vec2(0.013,0.0);
	vec2 dy = vec2(0.0,0.013);
	float broad = (2.0*original+selfie_luma(f-dx)+selfie_luma(f+dx)+selfie_luma(f-dy)+selfie_luma(f+dy))/6.0;
	float from = clamp(luma(face_pivot),0.045,0.94);
	float to = clamp(luma(face_target),0.055,0.94);
	float lift = (to*(1.0-from))/max(0.001,from*(1.0-to));
	float raised = (broad*lift)/max(0.001,1.0-broad+broad*lift);
	// Retain the cap's shadow and the darkest beard/ink rather than lifting them to skin.
	float midtone = smoothstep(0.025,max(0.075,from*0.72),broad);
	float under_cap = mix(0.70,1.0,smoothstep(0.10,0.37,f.y));
	float match_weight = mix(0.34,1.0,midtone)*under_cap;
	float adjusted = mix(broad,raised,match_weight) + (original-broad);
	vec3 chroma = c-vec3(original);
	vec3 palette_shift = (face_target-vec3(to)) - (face_pivot-vec3(from));
	vec3 matched = clamp(vec3(adjusted)+chroma+palette_shift*midtone*under_cap,0.0,1.0);
	return temperature(tone(matched,face_light),face_warmth);
}
float opening_at(vec2 uv) {
	return texture(opening,uv).r;
}
float cheek_feather(vec2 uv, vec2 f, float hard_mask) {
	// Only cheeks/jaw. Above cheek height, the supplied hair and cap edges are unchanged.
	float lower = smoothstep(0.29,0.47,f.y);
	if (lower <= 0.0 || hard_mask <= 0.0) {
		return hard_mask;
	}
	vec2 d = face_bounds.zw * vec2(0.047,0.038);
	float near_edge = (opening_at(uv+vec2(d.x,0.0))+opening_at(uv-vec2(d.x,0.0))+
		opening_at(uv+vec2(0.0,d.y))+opening_at(uv-vec2(0.0,d.y)))*0.25;
	return mix(hard_mask,hard_mask*smoothstep(0.22,0.85,near_edge),lower*0.55);
}
void fragment() {
	// A rigid shift across the face and cap, eased out only into the background
	// and collar. Photo pixels never use the illustrated expression warp.
	float head_zone = smoothstep(0.24,0.31,UV.x) * (1.0-smoothstep(0.70,0.78,UV.x))
		* (1.0-smoothstep(0.74,0.94,UV.y));
	vec2 portrait_uv = clamp(UV+vec2(0.0,head_lift*head_zone),vec2(0.0),vec2(1.0));
    vec2 f = (portrait_uv - face_bounds.xy) / face_bounds.zw;
    // Anchor the eyes and jaw and lift/lower the corners, not the whole mouth.
    float corners = smoothstep(0.06, 0.18, abs(f.x - 0.5)) * (1.0 - smoothstep(0.19, 0.31, abs(f.x - 0.5)));
    float around_mouth = 1.0 - smoothstep(0.015, 0.20, abs(f.y - 0.72));
    f.y += reaction * corners * around_mouth * 0.035;
    vec2 moved = face_bounds.xy + f * face_bounds.zw;
    float mask = texture(opening, portrait_uv).r;
    float skin = texture(skin_mask, portrait_uv).r;
    vec3 p = mix(texture(TEXTURE, portrait_uv).rgb, texture(TEXTURE, moved).rgb, mask);
    p = mix(p, temperature(tone(p, shade),warmth), skin);
    if (custom) {
        vec4 rim = texture(overlay, portrait_uv);
        vec2 photo_uv = clamp(f,vec2(0.0),vec2(1.0));
        vec3 face = grade_face(texture(selfie,photo_uv).rgb, photo_uv);
        vec3 tinted_rim = mix(rim.rgb, temperature(tone(rim.rgb,shade),warmth), skin);
        float hard_mask = mask * (1.0-rim.a);
        float feather = cheek_feather(portrait_uv,f,hard_mask);
        // Use opaque artwork where the overlay texture has cleared RGB.
        // Blend the tiny seam band toward skin midtones, not the dark cropped photo edge.
        vec3 opaque_art = texture(TEXTURE,portrait_uv).rgb;
        opaque_art = mix(opaque_art,temperature(tone(opaque_art,shade),warmth),skin);
        vec3 edge_skin = mix(opaque_art,temperature(tone(face_target,face_light),face_warmth),0.55);
        vec3 base = mix(tinted_rim,edge_skin,hard_mask);
        p = mix(base,face,feather);
    }
    COLOR = vec4(p, 1.0);
}
