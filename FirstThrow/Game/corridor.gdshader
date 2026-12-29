shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// Something is about to fly across the room here: a wall of light on each side of its way, with arrows that run where it flies.
// While it still follows you it is violet, and red once it stands still. Only two arrows a second pass any spot (see curtain.gdshader).
uniform float locked = 0.;
uniform float progress = 0.;
uniform float shown = 1.;
uniform float way = 1.;
uniform float wide = 9.;
uniform float high = 2.9;
float line(vec2 p, vec2 a, vec2 b) {
	vec2 d = b-a;
	return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.));
}
void fragment() {
	vec2 at = vec2((UV.x-.5)*wide*way,(1.-UV.y)*high);
	vec2 gap = vec2(.27,.19);
	vec2 p = vec2(at.x-TIME*mix(.36,.54,locked),at.y);
	p = (fract(p/gap)-.5)*gap;
	float soft = clamp(fwidth(at.x)+fwidth(at.y),.004,.05);
	float arrow = 1.-smoothstep(.0125-soft,.0125+soft,line(vec2(p.x,abs(p.y)),vec2(.034,0.),vec2(-.026,.046)));
	float low = 1.-smoothstep(1.75,high*.97,at.y);
	vec3 calm = mix(vec3(.36,.05,1.15),vec3(1.0,.62,1.9),arrow);
	vec3 loud = mix(vec3(1.45,.0,.05),vec3(2.0,1.55,.85),arrow);
	ALBEDO = mix(calm,loud,locked);
	float foot = 1.-smoothstep(.05,.10,at.y);
	float ends = 1.-smoothstep(.40,.50,abs(UV.x-.5));
	ALPHA = shown*ends*clamp(low*(.34+.12*locked+.55*arrow)+.75*foot+.06*locked*progress*low,0.,.92);
	ALBEDO = to_screen(ALBEDO);
}
