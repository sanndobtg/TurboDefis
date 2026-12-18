shader_type canvas_item;
// Découpe une image en forme de « blob » aux bords arrondis qui ondulent,
// avec une bordure blanche (image d'accueil du menu).

uniform vec2 rect_size = vec2(800.0, 600.0);
uniform float wobble = 0.03;
uniform float roundness = 3.2;
uniform float border_px = 10.0;
uniform vec4 border_color : source_color = vec4(1.0);

varying vec2 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	vec2 p = (local_pos / max(rect_size, vec2(1.0)) - 0.5) * 2.0;
	float a = atan(p.y, p.x);
	float t = TIME * 0.35;
	float edge = 0.95 + wobble * sin(a * 3.0 + t) + wobble * 0.6 * sin(a * 5.0 - t * 1.3);
	float d = pow(pow(abs(p.x), roundness) + pow(abs(p.y), roundness), 1.0 / roundness);
	float px = 2.0 / min(rect_size.x, rect_size.y);
	float border = border_px * px;
	float inside = 1.0 - smoothstep(edge - px, edge + px, d);
	float inner = 1.0 - smoothstep(edge - border - px, edge - border + px, d);
	vec4 tex = texture(TEXTURE, UV);
	vec4 col = mix(border_color, tex, inner);
	col.a *= inside;
	COLOR = col;
}
