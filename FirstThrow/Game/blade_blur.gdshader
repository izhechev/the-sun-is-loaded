shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// What the eye makes of a blade that spins too fast to see: a disc with three pale arms and a bright rim.
uniform float whirl = 0.;
uniform vec3 hot = vec3(2.2,1.25,.42);
uniform vec3 cool = vec3(1.1,.20,.05);
void fragment() {
	vec2 p = (UV-.5)*2.*.75/.64;
	float r = length(p), a = atan(p.y,p.x);
	float soft = fwidth(r)*1.5+.004;
	float disc = smoothstep(.36,.36+soft,r)*smoothstep(1.02,1.02-soft,r);
	float rim = smoothstep(.93,.93+soft,r);
	float arms = smoothstep(-.10,.10,sin(a*3.+r*6.));
	ALBEDO = mix(mix(cool,hot,arms*.55),vec3(1.4,1.2,.75),rim);
	ALPHA = whirl*disc*mix(.22+.20*arms,.92,rim);
	ALBEDO = to_screen(ALBEDO);
}
