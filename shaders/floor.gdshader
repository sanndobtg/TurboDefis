shader_type spatial;
// Sol de l'arène « Îles Pop » : mosaïque colorée en anneaux sur le dessus,
// pierres claires sur le côté. Le paramètre « ice » donne un effet patinoire.

uniform vec4 col_center : source_color = vec4(1.0, 0.82, 0.24, 1.0);
uniform vec4 col_a : source_color = vec4(0.16, 0.76, 0.80, 1.0);
uniform vec4 col_b : source_color = vec4(0.22, 0.58, 0.95, 1.0);
uniform vec4 col_c : source_color = vec4(1.0, 0.78, 0.25, 1.0);
uniform vec4 col_d : source_color = vec4(0.98, 0.45, 0.52, 1.0);
uniform vec4 col_rim : source_color = vec4(0.20, 0.78, 0.84, 1.0);
uniform vec4 col_side : source_color = vec4(0.93, 0.86, 0.74, 1.0);
uniform float radius = 13.0;
uniform float ice : hint_range(0.0, 1.0) = 0.0;

varying vec3 world_pos;
varying float is_top;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	is_top = step(0.5, NORMAL.y);
}

void fragment() {
	vec2 p = world_pos.xz;
	float r = length(p);
	float a = atan(p.y, p.x);
	vec3 c = col_side.rgb;
	float rough = 0.85;

	if (is_top > 0.5) {
		float grout = 0.0;
		float inner = 3.2;
		float outer = radius - 1.5;
		if (r < inner) {
			vec2 cell = floor(p / 0.8);
			float checker = mod(cell.x + cell.y, 2.0);
			c = mix(col_center.rgb, vec3(1.0, 0.96, 0.85), checker * 0.35);
			vec2 f = fract(p / 0.8);
			float edge = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)) * 0.8;
			grout = 1.0 - smoothstep(0.015, 0.04, edge);
			// liseré blanc autour du centre
			grout = max(grout, 1.0 - smoothstep(0.04, 0.09, abs(r - inner)));
		} else if (r < outer) {
			float rings = 3.0;
			float width = (outer - inner) / rings;
			float band = floor((r - inner) / width);
			float segments = 12.0 + band * 6.0;
			float u = (a / 6.28318 + 0.5) * segments + band * 0.5;
			float seg = floor(u);
			float h = hash(vec2(seg, band + 3.0));
			if (h < 0.3) {
				c = col_a.rgb;
			} else if (h < 0.55) {
				c = col_b.rgb;
			} else if (h < 0.8) {
				c = col_c.rgb;
			} else {
				c = col_d.rgb;
			}
			float fu = fract(u);
			float fr = fract((r - inner) / width);
			float arc = min(fu, 1.0 - fu) * (r * 6.28318 / segments);
			float rad = min(fr, 1.0 - fr) * width;
			grout = 1.0 - smoothstep(0.03, 0.08, min(arc, rad));
			// petits motifs (chevrons) dans certaines tuiles
			if (h > 0.9) {
				float stripe = step(0.5, fract((r - inner) * 2.0 + fu * 2.0));
				c = mix(c, vec3(1.0), stripe * 0.25);
			}
		} else {
			c = col_rim.rgb;
			// pointillés blancs au bord : « attention, chute ! »
			float dash = step(0.5, fract(a * radius * 0.5));
			float edge_band = smoothstep(radius - 0.55, radius - 0.45, r) * (1.0 - smoothstep(radius - 0.2, radius - 0.1, r));
			c = mix(c, vec3(1.0), edge_band * dash);
			grout = 1.0 - smoothstep(0.03, 0.08, abs(r - outer));
		}
		c = mix(c, c * 0.68, grout);
		c *= 0.94 + 0.06 * hash(floor(p * 5.0));
		c = mix(c, vec3(0.78, 0.93, 1.0), ice * 0.7);
		rough = mix(0.5, 0.06, ice);
	} else {
		// Côté : rangées de pierres
		float rows = floor(world_pos.y * 3.0);
		float u = a * radius * 1.1 + rows * 0.5;
		float h = hash(vec2(floor(u), rows));
		c = col_side.rgb * (0.86 + 0.14 * h);
		float fy = fract(world_pos.y * 3.0);
		float fx = fract(u);
		float mortar = max(1.0 - smoothstep(0.03, 0.07, fy), 1.0 - smoothstep(0.02, 0.05, fx));
		c = mix(c, c * 0.72, mortar);
	}
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = 0.45;
}
