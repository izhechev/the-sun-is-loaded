shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// Anything that gives light: coals, lamps, the painted sun.
uniform float power = 2.4;
uniform float flicker = 0.;
uniform vec3 tint = vec3(1.);
uniform mat3 dye = mat3(1.);
varying vec3 world;
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment() {
	float live = 1.+flicker*(.6*sin(TIME*9.+world.x*13.+world.z*7.)+.4*sin(TIME*17.+world.x*31.));
	vec3 paint = clamp(COLOR.rgb,0.,1.);
	ALBEDO = max(dye*(paint*paint),vec3(0.))*tint*power*live*mix(.72,1.12,clamp(dot(NORMAL,VIEW),0.,1.));
	ALBEDO = to_screen(ALBEDO);
}
