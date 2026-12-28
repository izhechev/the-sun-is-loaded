shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// A ring of snow that runs over the ground: a fat rolling ridge made of balls. The mesh is a flat strip: UV.x goes around, UV.y across.
uniform float radius = 1.;
uniform float life = 1.;
varying float tall;
varying float lump;
varying float across;
void vertex() {
	float a = UV.x*6.2831853, v = UV.y;
	// Balls of different sizes, side by side. Around the circle they meet without a seam.
	float many = 26.;
	float k = UV.x*many;
	float id = floor(k);
	float pick = fract(sin(id*91.7)*4375.5);
	float in_ = fract(k)*2.-1.;
	lump = sqrt(max(0.,1.-in_*in_));
	float roll = sin(3.14159*clamp(v,0.,1.));
	float peak = mix(.40,.60,pick)*mix(1.45,.92,smoothstep(.8,4.6,radius))*(.45+.55*lump);
	float wide = .52*(.55+.45*lump);
	float out_way = radius-.30+(v-.62)*wide*1.6;
	tall = roll;
	across = v;
	float grown = life*(.94+.06*sin(TIME*18.+id*2.));
	VERTEX = vec3(sin(a)*out_way,.015+peak*pow(roll,.62)*grown,cos(a)*out_way);
}
void fragment() {
	vec3 low = vec3(.20,.26,.92);
	vec3 mid = vec3(.62,.74,1.12);
	vec3 top = vec3(1.18,1.20,1.24);
	float light = tall*.70+.30*lump+.18*(across-.5);
	vec3 c = mix(low,mid,smoothstep(.10,.50,light));
	c = mix(c,top,smoothstep(.52,.80,light));
	// A clear dark line at its foot, so you see how high it is.
	c = mix(vec3(.10,.10,.55),c,smoothstep(.05,.22,tall));
	ALBEDO = c;
	if (life < .02 || tall < .02) { discard; }
	ALBEDO = to_screen(ALBEDO);
}
