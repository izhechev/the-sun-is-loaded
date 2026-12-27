shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// A fat drop of fire on a card that faces you.
uniform vec3 hot = vec3(2.6,1.7,.55);
uniform vec3 cool = vec3(1.7,.28,.03);
uniform float seed = 0.;
uniform float thin = 0.;   // 1: fades right in front of your eyes, where it would fill the whole view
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
void fragment() {
	vec2 p = vec2((UV.x-.5)*2.,1.-UV.y);
	float t = TIME*2.+seed*7.;
	float y = p.y/(.90+.10*sin(t*2.3));
	p.x -= .20*sin(t*1.7+y*2.6)*y*y;
	float edge = drop(y)*(.96+.05*sin(t*3.1))-abs(p.x);
	float inner = drop((y-.03)/.66)*.62-abs(p.x);
	float heart = drop((y-.06)/.38)*.32-abs(p.x);
	vec3 c = mix(cool,mix(cool,hot,.55),smoothstep(.0,.05,inner));
	c = mix(c,hot*1.15,smoothstep(.0,.05,heart));
	ALBEDO = c;
	ALPHA = smoothstep(.0,.05,edge)*mix(1.,smoothstep(.35,2.0,away),thin);
	ALBEDO = to_screen(ALBEDO);
}
