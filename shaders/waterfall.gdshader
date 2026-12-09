shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Cascade animée pour les îles du décor.

uniform vec4 water : source_color = vec4(0.45, 0.82, 1.0, 1.0);
uniform vec4 foam : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float speed = 1.6;

void fragment() {
	float x = UV.x;
	float flow = fract(UV.y * 3.0 - TIME * speed + sin(x * 18.0) * 0.08);
	float streak = smoothstep(0.75, 1.0, flow) * (0.6 + 0.4 * sin(x * 40.0));
	vec3 c = mix(water.rgb, foam.rgb, clamp(streak, 0.0, 1.0));
	float edges = smoothstep(0.0, 0.12, x) * smoothstep(1.0, 0.88, x);
	float fade = smoothstep(1.0, 0.75, UV.y);
	ALBEDO = c;
	ALPHA = 0.85 * edges * fade;
}
