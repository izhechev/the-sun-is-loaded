shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// A ring of black fire that runs over the floor. The mesh is a flat strip: UV.x goes around, UV.y across.
uniform float radius = 1.;
uniform float life = 1.;
varying float tall;
varying vec3 world;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
// Noise around the ring. Walking on a circle, it meets itself without a seam.
float around(float a, float many, float t) {
	return noise(vec2(sin(a),cos(a))*many+vec2(t,-t*.7));
}
void vertex() {
	float a = UV.x*6.2831853, v = UV.y;
	float tongue = around(a,8.,TIME*2.2)*.62+around(a,21.,TIME*3.6)*.38;
	// Tall where the fists came down, and lower by the time it gets to you.
	float peak = (.30+.62*tongue)*mix(1.7,.86,smoothstep(.8,4.6,radius));
	float rise = pow(sin(3.14159*clamp(v,0.,1.)),1.3);
	float out_way = radius-.86+.92*v-.16*rise*tongue;
	tall = rise;
	VERTEX = vec3(sin(a)*out_way,.04+peak*rise*life,cos(a)*out_way);
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	// It runs over the floor of the hall and stops at the edge.
	if (length(world.xz-vec2(0.,4.8)) > 5.55) { discard; }
	float a = UV.x*6.2831853, v = UV.y;
	float lick = around(a,15.,TIME*2.6)*.55+around(a,38.,-TIME*4.)*.45;
	float heat = tall+.55*(lick-.5);
	// Black at the foot, embers in the middle, white-hot tips.
	vec3 c = mix(vec3(.012,.006,.016),vec3(.50,.016,.026),smoothstep(.12,.55,heat));
	c = mix(c,vec3(1.75,.20,.12),smoothstep(.52,.80,heat));
	c = mix(c,vec3(2.1,1.75,1.85),smoothstep(.86,1.06,heat));
	ALBEDO = c;
	ALPHA = smoothstep(0.,.16,tall)*mix(.80,1.,lick)*life*(1.-.35*smoothstep(.9,1.15,heat));
	ALBEDO = to_screen(ALBEDO);
}
