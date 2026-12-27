shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
// A tongue of fire on a camera-facing card.
uniform vec3 hot = vec3(2.6,1.7,.55);
uniform vec3 cool = vec3(1.7,.28,.03);
uniform float seed = 0.;
uniform float thin = 0.;   // 1: fades right in front of your eyes, where it would fill the whole view
varying float away;
float hash(vec2 p) { return fract(sin(dot(p,vec2(41.3,289.1)))*4375.5); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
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
void fragment() {
	vec2 p = vec2((UV.x-.5)*2.,1.-UV.y);
	float t = TIME*1.5+seed*7.;
	float lick = (noise(vec2(p.x*2.2+seed,p.y*2.6-t*1.9))-.5)*.9*p.y;
	p.x += lick;
	float body = .62*pow(max(0.,1.-p.y),.62)*smoothstep(-.02,.16,p.y);
	float edge = body-abs(p.x)+.16*(noise(vec2(p.x*4.,p.y*4.6-t*2.7))-.5);
	float fire = smoothstep(0.,.30,edge);
	float core = smoothstep(.16,.52,edge)*(1.-p.y*.7);
	fire *= mix(1.,smoothstep(.35,2.0,away),thin);
	ALBEDO = mix(cool,hot,core)*fire;
	ALPHA = fire;
}
