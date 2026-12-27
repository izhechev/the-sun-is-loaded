shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://space.gdshaderinc"
// A round puff of smoke.
uniform float fade = .2;
uniform float seed = 0.;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*length(MODEL_MATRIX[0]),INV_VIEW_MATRIX[1]*length(MODEL_MATRIX[1]),INV_VIEW_MATRIX[2]*length(MODEL_MATRIX[2]),MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = (UV-.5)*2.;
	float a = seed*2.1+TIME*.25;
	float puff = max(.60-length(p),max(.42-length(p-.42*vec2(cos(a),sin(a))),.40-length(p+.44*vec2(cos(a+.7),sin(a+.7)))));
	ALBEDO = mix(vec3(.72,.80,.92),vec3(1.),smoothstep(-.5,.5,-p.y));
	ALPHA = clamp(fade*1.6*smoothstep(0.,.07,puff),0.,1.);
	ALBEDO = to_screen(ALBEDO);
}
