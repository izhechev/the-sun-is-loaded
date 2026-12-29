shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// A wall of noise that comes at you. It has one hole, as tall as you are, and there you had better be.
uniform vec2 hole = vec2(0.,1.35);     // its middle, in meters from the foot of the wall
uniform vec2 room = vec2(.64,1.16);    // half its width and half its height
uniform float life = 1.;
uniform float high = 4.2;
varying vec2 at;
varying float away;
void vertex() {
	at = vec2(VERTEX.x,VERTEX.y+high*.5);
	away = length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
}
void fragment() {
	vec2 q = (at-hole)/room;
	float r = length(q);
	float soft = clamp(fwidth(r)*1.2,.004,.2);
	if (r < .94) { discard; }
	// A few fat rings around the hole. The wall comes at you fast, so from where you stand they already run outward by themselves. They go the other way
	// a little, or they would flicker all over the screen (see curtain.gdshader).
	float wave = .5+.5*sin(r*3.4+TIME*4.);
	float band = smoothstep(.40,.62,wave);
	vec3 c = mix(vec3(.62,.010,.20),vec3(1.65,.16,.13),band);
	float rim = 1.-smoothstep(.085-soft,.085+soft,abs(r-1.05));
	c = mix(c,vec3(2.3,1.70,.50),rim);
	float edge = (1.-smoothstep(2.7,3.6,abs(at.x)))*(1.-smoothstep(3.1,4.15,at.y))*smoothstep(0.,.30,at.y);
	ALBEDO = c;
	ALPHA = life*max(rim*.97,mix(.40,.66,band)*edge*smoothstep(.0,.5,away));
	ALBEDO = to_screen(ALBEDO);
}
