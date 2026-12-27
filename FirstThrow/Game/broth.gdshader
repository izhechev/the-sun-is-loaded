shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// What fills the glass tanks: a clear green with bubbles on their way up.
varying vec3 world;
varying vec3 local;
float dice(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; local = VERTEX; }
void fragment() {
	vec3 paint = clamp(COLOR.rgb,0.,1.);
	vec3 tone = paint*paint;
	float rim = pow(clamp(1.-abs(dot(NORMAL,VIEW)),0.,1.),1.6);
	vec3 way = normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
	float around = atan(way.x,way.z+(abs(way.z)<.001 ? .001 : 0.))*2.2;
	float light = 0.;
	for (int i=0;i<3;i++) {
		float k = float(i);
		vec2 p = vec2(around*(1.6+k*.8),world.y*(2.6+k*1.1)-TIME*(.55+.22*k));
		vec2 id = floor(p);
		vec2 at = vec2(dice(id+k*7.),dice(id+k*7.+3.))*.6+.2;
		float r = length((fract(p)-at)*vec2(1.,1.15));
		float big = .06+.10*dice(id+11.);
		light += step(.45,dice(id+5.))*(smoothstep(big,big*.8,r)*smoothstep(big*.45,big*.85,r)+.8*smoothstep(big*.35,big*.1,length(fract(p)-at-vec2(-.3,.3)*big)));
	}
	ALBEDO = tone*(.72+.8*rim)+vec3(.75,1.,.45)*light*.9;
	ALPHA = clamp(.52+.36*rim+.45*light,0.,.95);
	ALBEDO = to_screen(ALBEDO);
}
