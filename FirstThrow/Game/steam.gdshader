shader_type spatial;
render_mode unshaded, cull_back, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// A jet of steam made of fat white balls that shoot from the spout and swell on their way. Every ball is one instance; it finds its own place from its number.
uniform vec3 muzzle;
uniform vec3 goal;
uniform float many = 48.;
uniform float age = 0.;
uniform float grown = 1.;     // how far the first of them has come
uniform float drained = 0.;   // and how far the last
uniform vec3 below = vec3(.36,.24,.86);
varying float up;
varying float fresh;
float dice(float n) { return fract(sin(n*91.345)*47453.5453); }
void vertex() {
	float id = float(INSTANCE_ID);
	float t = fract(id/many+age*1.05);
	fresh = 1.-t;
	float there = step(t,grown)*step(drained,t);
	float wide = mix(.055,.38,pow(t,.85))*(.55+.85*dice(id));
	wide *= smoothstep(0.,.05,t)*(1.-smoothstep(.84,1.,t))*there;
	vec3 way = goal-muzzle;
	vec3 side = normalize(cross(way,vec3(0.,1.,0.)));
	vec3 high = normalize(cross(side,way));
	float a = id*2.4+age*2.4;
	vec3 at = muzzle+way*t+(side*cos(a)+high*sin(a))*(.03+.40*t)*sqrt(dice(id+7.));
	up = NORMAL.y;
	VERTEX = at+VERTEX*wide;
}
void fragment() {
	float edge = clamp(dot(NORMAL,VIEW),0.,1.);
	vec3 c = mix(below,vec3(1.04,1.02,1.08),smoothstep(-.95,.45,up));
	c = mix(c*vec3(.50,.44,.86),c,smoothstep(.10,.60,edge));
	c = mix(c,vec3(1.35,1.05,.70),.35*smoothstep(.75,1.,fresh));
	ALBEDO = to_screen(c);
}
