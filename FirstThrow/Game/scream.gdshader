shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// A ring of noise that runs over the floor, with round crests like the edge of a pie. The mesh is a flat strip: UV.x goes around, UV.y across.
uniform float radius = 1.;
uniform float life = 1.;
uniform float high = .46;
uniform vec3 inside : source_color = vec3(.42,.80,.05);
uniform vec3 outside : source_color = vec3(1.,.96,.45);
varying float tall;
varying float crest;
void vertex() {
	float a = UV.x*6.2831853, v = UV.y;
	// As many crests as fit, so that they keep their size while it grows.
	float many = floor(clamp(radius*7.,14.,44.));
	crest = abs(sin(a*many*.5+TIME*3.));
	float rise = pow(sin(3.14159*clamp(v,0.,1.)),.8);
	float out_way = radius-.42+.50*v;
	tall = rise;
	VERTEX = vec3(sin(a)*out_way,.05+high*rise*(.62+.38*crest)*life,cos(a)*out_way);
}
void fragment() {
	float band = smoothstep(.55,.60,UV.y+.16*crest);
	vec3 c = mix(inside*.9,outside*1.25,band);
	c = mix(c,vec3(1.5,1.45,1.1),smoothstep(.90,.95,tall*(.72+.28*crest)));
	ALBEDO = to_screen(c);
	ALPHA = life*smoothstep(0.,.18,tall)*.94;
}
