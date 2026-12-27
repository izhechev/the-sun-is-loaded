shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// Molten metal on its way down: a fat stream with lumps in it.
uniform mat3 dye = mat3(1.);
void vertex() { VERTEX.xz *= 1.+.17*sin(VERTEX.y*3.4+TIME*5.)+.10*sin(VERTEX.y*7.3+TIME*7.); }
void fragment() {
	float core = abs(dot(NORMAL,VIEW))+.10*sin(UV.y*17.-TIME*5.+sin(UV.x*6.2831853)*1.3);
	vec3 c = mix(vec3(.92,.13,.016),vec3(1.30,.44,.040),smoothstep(.30,.52,core));
	c = mix(c,vec3(1.8,1.10,.24),smoothstep(.76,.92,core));
	ALBEDO = max(dye*c,vec3(0.));
	ALBEDO = to_screen(ALBEDO);
}
