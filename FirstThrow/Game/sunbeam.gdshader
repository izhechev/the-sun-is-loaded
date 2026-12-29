shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// A ray of sun as wide as you are, in the middle of a snowstorm. Standing in it, you see it all around you: golden streaks and motes that rise.
uniform float shown = 0.;
uniform vec3 gold = vec3(1.25,.70,.10);
varying vec2 at;
void vertex() { at = vec2(UV.x,VERTEX.y/5.2+.5); }
void fragment() {
	float a = at.x*6.2831853;
	float streak = smoothstep(-.2,.9,sin(a*7.+sin(a*3.+TIME*.6)*1.4));
	float lane = floor(a*12./6.2831853*3.);
	float run = fract(at.y*7.-TIME*.9+sin(lane*91.7)*3.);
	float mote = smoothstep(.10,.02,abs(run-.5))*step(.62,fract(sin(lane*47.3)*917.))*smoothstep(.5,.2,abs(fract(a*36./6.2831853)-.5)*1.6);
	float foot = smoothstep(.05,.0,at.y);
	float fade = smoothstep(1.,.35,at.y);
	vec3 c = mix(gold,vec3(1.4,1.15,.55),clamp(.5*streak+mote+foot,0.,1.));
	ALBEDO = to_screen(c);
	ALPHA = clamp(shown*fade*(.13+.17*streak+.55*mote+.6*foot),0.,.9);
}
