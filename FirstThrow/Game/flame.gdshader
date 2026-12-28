shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// A fat drop of fire on a card that faces you.
uniform vec3 hot = vec3(2.6,1.7,.55);
uniform vec3 cool = vec3(1.7,.28,.03);
uniform float seed = 0.;
uniform float wild = 0.;   // 1: a big fire with three tongues. Near you it fades, or you would only see its tips and nothing behind them
varying float away;
void vertex() {
	// Turn on the vertical axis only, so flames stay upright when you look down on them.
	vec3 at = (MODEL_MATRIX*vec4(0,0,0,1)).xyz;
	vec3 to = normalize(vec3(CAMERA_POSITION_WORLD.x-at.x,0.,CAMERA_POSITION_WORLD.z-at.z));
	vec3 side = normalize(cross(vec3(0,1,0),to));
	float w = length(MODEL_MATRIX[0].xyz), h = length(MODEL_MATRIX[1].xyz);
	vec3 p = at+side*VERTEX.x*w+vec3(0,1,0)*VERTEX.y*h;
	away = length(CAMERA_POSITION_WORLD.xz-at.xz);
	POSITION = PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
// Half the width of a drop of fire: round at the foot, pointed at the tip.
float drop(float y) { return y <= 0. || y >= 1. ? -1. : 1.33*pow(y,.42)*pow(1.-y,.78); }
// A big fire is made of fat tongues with round tips.
float fat(float y) { return y <= 0. || y >= 1. ? -1. : 1.72*pow(y,.62)*pow(1.-y,.62); }
float tongue(vec2 p, float at, float tall, float wide, float t) {
	float y = p.y/(tall*(.92+.08*sin(t*2.3+at*6.)));
	float bend = at-at*.30*y+(.10*sin(t*2.1+at*5.)+.13*sin(t*1.3+y*4.+at*9.))*y*y;
	return fat(y)*wide-abs(p.x-bend);
}
float join(float a, float b) {
	float h = clamp(.5+.5*(a-b)/.06,0.,1.);
	return mix(b,a,h)+.06*h*(1.-h);
}
float blaze(vec2 p, float much, float t) {
	return join(tongue(p,0.,.98*much,.62*much,t),join(tongue(p,-.45,.72*much,.50*much,t+1.7),tongue(p,.47,.62*much,.48*much,t+3.1)));
}
void fragment() {
	vec2 p = vec2((UV.x-.5)*2.,1.-UV.y);
	float t = TIME*2.+seed*7.;
	float edge, inner, heart;
	if (wild > .5) {
		edge = blaze(p,1.,t);
		inner = blaze(p-vec2(0.,.01),.76,t);
		heart = blaze(p-vec2(0.,.02),.50,t);
	} else {
		float y = p.y/(.90+.10*sin(t*2.3));
		p.x -= .20*sin(t*1.7+y*2.6)*y*y;
		edge = drop(y)*(.96+.05*sin(t*3.1))-abs(p.x);
		inner = drop((y-.03)/.66)*.62-abs(p.x);
		heart = drop((y-.06)/.38)*.32-abs(p.x);
	}
	vec3 c = mix(cool,mix(cool,hot,.55),smoothstep(.0,.05,inner));
	c = mix(c,hot*1.15,smoothstep(.0,.05,heart));
	ALBEDO = c;
	ALPHA = smoothstep(.0,.05,edge)*mix(1.,smoothstep(1.2,3.2,away),wild);
	ALBEDO = to_screen(ALBEDO);
}
