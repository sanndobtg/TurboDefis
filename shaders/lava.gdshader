shader_type spatial;
render_mode cull_disabled;
// Dalle de lave bouillonnante (épreuve « Sol en fusion »).
// warn = 1 : la dalle clignote (avertissement), warn = 0 : lave active.

uniform float warn : hint_range(0.0, 1.0) = 1.0;
uniform vec4 hot : source_color = vec4(1.0, 0.36, 0.08, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.86, 0.25, 1.0);
uniform vec4 alarm : source_color = vec4(1.0, 0.6, 0.1, 1.0);

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float wave(vec2 p, float t) {
	return sin(p.x * 3.1 + t) * sin(p.y * 2.7 - t * 1.3) + sin((p.x + p.y) * 4.3 + t * 0.7) * 0.5;
}

void fragment() {
	float t = TIME * 1.8;
	float n = wave(world_pos.xz, t) * 0.5 + 0.5;
	vec3 lava = mix(hot.rgb, core.rgb, smoothstep(0.55, 0.95, n));
	float blink = 0.5 + 0.5 * sin(TIME * 18.0);
	vec3 warning = mix(alarm.rgb * 0.6, alarm.rgb, blink);
	vec3 c = mix(lava, warning, warn);
	ALBEDO = c * 0.4;
	EMISSION = c * mix(2.4, 1.2 + blink, warn);
	ROUGHNESS = 0.6;
	ALPHA = mix(1.0, 0.75, warn);
}
