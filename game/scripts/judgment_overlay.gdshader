shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

// Socket space keeps a single wave continuous across separate moving parts.
uniform mat4 socket_inverse;
uniform float span;
uniform float charge;
uniform float clock;
uniform float wave;
uniform float critical;
varying vec3 offset;

void vertex() {
	offset = (socket_inverse * MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float reach = clamp(abs(offset.x) / span, 0.0, 1.0);
	float crest = max(0.0, 1.0 - abs(wave - reach) * 4.0);
	float rim = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 2.8);
	float seam = sin(offset.y * 22.0 + reach * 9.0 + sin(reach * 41.0 + offset.z * 13.0));
	float veins = 1.0 - smoothstep(0.0, 0.09, abs(seam));
	float tip = smoothstep(0.65, 1.0, reach);
	float heat = charge * (rim + 0.4 * veins + tip * (0.25 + 0.12 * sin(clock * 5.0)));
	ALBEDO = vec3(1.0, 0.06, 0.008) * (heat + 0.45 * crest)
		+ vec3(1.0, 0.49, 0.06) * (critical * tip + crest * (rim + veins));
	ALPHA = 0.86;
}
