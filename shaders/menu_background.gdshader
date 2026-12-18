shader_type canvas_item;
// Fond des menus : dégradé très clair + halo jaune en haut à gauche
// + grand disque bleu pâle (repris de la maquette).

uniform vec4 top_color : source_color = vec4(0.973, 0.984, 1.0, 1.0);
uniform vec4 bottom_color : source_color = vec4(0.933, 0.969, 1.0, 1.0);
uniform vec4 glow_color : source_color = vec4(1.0, 0.89, 0.29, 1.0);
uniform vec4 disc_color : source_color = vec4(0.882, 0.961, 1.0, 1.0);
uniform vec2 rect_size = vec2(1920.0, 1080.0);
uniform float show_disc = 1.0;

void fragment() {
	vec2 px = UV * rect_size;
	vec3 c = mix(top_color.rgb, bottom_color.rgb, UV.y);
	float g = 1.0 - smoothstep(0.0, 560.0, distance(px, vec2(rect_size.x * 0.08, rect_size.y * 0.08)));
	c = mix(c, glow_color.rgb, g * 0.28);
	float r = rect_size.x * 0.3;
	float disc = 1.0 - smoothstep(r - 1.5, r + 1.5, distance(px, vec2(rect_size.x * 0.95, rect_size.y * 1.05)));
	c = mix(c, disc_color.rgb, disc * show_disc);
	COLOR = vec4(c, 1.0);
}
