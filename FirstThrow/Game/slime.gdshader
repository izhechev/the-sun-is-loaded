shader_type spatial;
render_mode specular_schlick_ggx, shadows_disabled;
#include "res://space.gdshaderinc"
// Thick, shiny and glowing a little.
#include "res://bubble.gdshaderinc"
uniform float power = 1.;
varying vec3 world;
void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	VERTEX += NORMAL*.012*sin(world.y*9.+world.x*5.+TIME*1.7);
}
void fragment() {
	vec3 paint = clamp(COLOR.rgb,0.,1.);
	vec3 tone = paint*paint;
	vec3 n = normalize(NORMAL);
	float edge = clamp(1.-dot(n,VIEW),0.,1.);
	ALBEDO = tone;
	ROUGHNESS = .22;
	SPECULAR = .5;
	EMISSION = tone*power*(.30+.55*edge*edge)+vec3(.9,1.,.7)*.55*window_light(n,VIEW);
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
