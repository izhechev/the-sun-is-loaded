shader_type spatial;
render_mode unshaded, fog_disabled, cull_back, shadows_disabled, depth_draw_opaque;
#include "res://space.gdshaderinc"
// Water that falls in a fat, clear rope. `much` lets it start and stop. The mesh is a cylinder.
uniform float much = 1.;
uniform float reach = 1.;     // how far down it has come: 0 is the spout, 1 the ground
void vertex() {
	float down = 1.-UV.y;
	float fat = (.75+.55*UV.y)*(1.+.13*sin(VERTEX.y*3.1+TIME*7.)+.08*sin(VERTEX.y*7.7+TIME*11.));
	VERTEX.xz *= fat*sqrt(max(.0001,much));
	VERTEX.z += .30*sin(UV.y*1.6);
}
void fragment() {
	if (UV.y > reach || much < .02) { discard; }
	float core = abs(dot(NORMAL,VIEW));
	float band = sin(UV.x*12.566+1.3*sin(UV.y*9.-TIME*8.))+.8*sin(UV.y*26.-TIME*17.+UV.x*6.2831853);
	vec3 c = mix(vec3(.10,.55,.95),vec3(.30,.86,1.10),smoothstep(-.8,.9,band));
	c = mix(c,vec3(.92,1.12,1.18),smoothstep(1.05,1.35,band)+.8*smoothstep(.42,.18,core));
	ALBEDO = to_screen(c);
}
