shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// Something is about to come down here: a round curtain with arrows that run down it. Standing inside, you see it in front of you.
// While it still follows you it is violet, and red once it stands still. It fills most of the screen then, so only two arrows a second pass any
// spot, and nothing else pulses: more than three flashes a second are dangerous for some people.
uniform float locked = 0.;
uniform float progress = 0.;
uniform float reach = .8;
uniform float high = 2.5;
uniform float shown = 1.;
varying vec3 at;
void vertex() { at = VERTEX*vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz)); }
float line(vec2 p, vec2 a, vec2 b) {
	vec2 d = b-a;
	return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.));
}
void fragment() {
	float y = at.y+high*.5;
	// A narrow curtain is close to your eyes, so its arrows are smaller.
	float s = reach/.8;
	float count = 24.;
	float u = (atan(at.x,at.z)/6.2831853+.5)*count;
	vec2 p = vec2((fract(u)-.5)*6.2831853*.8/count,y/s+TIME*mix(.30,.44,locked));
	float gap = .22;
	p.y = (fract(p.y/gap)-.5)*gap;
	float soft = clamp((fwidth(at.x)+fwidth(at.y)+fwidth(at.z))/s,.004,.05);
	float arrow = 1.-smoothstep(.0145-soft,.0145+soft,line(vec2(abs(p.x),p.y),vec2(0.,-.030),vec2(.048,.022)));
	// From inside you see it between your knees and your eyes, so that is where it is thick.
	float low = 1.-smoothstep(1.30,high*.93,y);
	vec3 calm = mix(vec3(.36,.05,1.15),vec3(1.0,.62,1.9),arrow);
	vec3 loud = mix(vec3(1.45,.0,.05),vec3(2.0,1.55,.85),arrow);
	ALBEDO = mix(calm,loud,locked);
	float foot = 1.-smoothstep(.05,.10,y);
	ALPHA = shown*clamp(low*(.44+.28*locked+.55*arrow)+.75*foot+.06*locked*progress*low,0.,.95);
	ALBEDO = to_screen(ALBEDO);
}
