shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, blend_mix;
#include "res://space.gdshaderinc"
// The ribbon behind the sun: one fat stripe with a pale middle.
void fragment() {
	float edge = abs(UV.x*2.-1.);
	float middle = 1.-smoothstep(.36,.42,edge);
	ALBEDO = mix(clamp(COLOR.rgb,0.,1.)*1.25,vec3(1.5,1.35,.85),middle*.75);
	ALPHA = clamp(COLOR.a,0.,1.)*(1.-smoothstep(.88,.98,edge))*mix(.70,1.,middle);
	ALBEDO = to_screen(ALBEDO);
}
