// Floors of fat, soft tiles. A floor says what colour each spot has and how far it is to the nearest groove; LAY does the rest.
#include "res://soft_light.gdshaderinc"
uniform mat3 dye = mat3(1.);
uniform float snow = 0.;
uniform float frost_ = 0.;
varying vec3 world;

void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }

float rbox(vec2 p, vec2 b, float r) {
	vec2 q = abs(p)-b+r;
	return length(max(q,0.))+min(max(q.x,q.y),0.)-r;
}
float blob(float a, float b, float k) {
	float h = max(k-abs(a-b),0.)/k;
	return min(a,b)-h*h*k*.25;
}
// The same thing n times around a circle: angle within one part, and its number.
vec2 round_table(vec2 p, float n) {
	float part = 6.2831853/n;
	float a = atan(p.x,-p.y);
	float id = floor(a/part+.5);
	return vec2(a-id*part,id);
}
float dice(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
// Round at the rim, flat in the middle. `d` is the distance to the groove, `wide` how much of it is round.
#define LAY(tone_,d_,wide_,rough_,groove_) { \
	vec2 u_ = dFdx(world.xz), v_ = dFdy(world.xz); \
	float du_ = dFdx(d_), dv_ = dFdy(d_); \
	float det_ = u_.x*v_.y-u_.y*v_.x; \
	vec2 slope_ = vec2(du_*v_.y-dv_*u_.y,dv_*u_.x-du_*v_.x)/(abs(det_) < 1e-9 ? 1e-9 : det_); \
	slope_ *= min(1.,1.6/max(length(slope_),.001)); \
	float bend_ = 1.-clamp(d_/(wide_),0.,1.); \
	float far_ = smoothstep(.055,.012,length(fwidth(world.xz))); \
	vec3 n_ = normalize(vec3(-slope_.x*bend_*bend_*.95*far_,1.,-slope_.y*bend_*bend_*.95*far_)); \
	float soft_ = fwidth(d_)*1.2+.008; \
	float in_ = smoothstep(0.,.020+soft_,d_); \
	vec3 c_ = max(dye*mix(groove_,tone_,in_),vec3(0.)); \
	c_ = mix(c_,vec3(.80,.89,1.)*mix(.86,1.,in_),clamp(snow,0.,1.)*.80); \
	NORMAL = normalize((VIEW_MATRIX*vec4(n_,0.)).xyz); \
	ALBEDO = c_; \
	ROUGHNESS = rough_; \
	SPECULAR = .40; \
	EMISSION = c_*.07; \
}
