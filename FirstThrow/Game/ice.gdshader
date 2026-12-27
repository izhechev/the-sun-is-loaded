shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// The block of ice around a frozen monster: clear enough to see its face, pale at the edges, with a mirrored window on each side.
#include "res://bubble.gdshaderinc"
uniform float grown = 1.;   // 0: only a breath of frost, 1: solid
void fragment() {
	vec3 n = normalize(NORMAL);
	if (!FRONT_FACING) { n = -n; }
	float rim = pow(1.-clamp(dot(n,VIEW),0.,1.),1.8);
	float shine = FRONT_FACING ? window_light(n,VIEW) : 0.;
	vec3 up = (INV_VIEW_MATRIX*vec4(n,0.)).xyz;
	ALBEDO = mix(mix(vec3(.24,.66,.98),vec3(.80,.96,1.),clamp(.5+.5*up.y+rim,0.,1.)),vec3(1.),clamp(shine,0.,1.));
	ALPHA = clamp((FRONT_FACING ? .20+.62*rim : .10)+.8*shine,0.,.95)*grown;
	ALBEDO = to_screen(ALBEDO);
}
