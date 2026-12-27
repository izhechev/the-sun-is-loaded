shader_type spatial;
render_mode cull_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// Fish follow one another round a slow loop. With `wings` on, the same path carries a ray that beats its fins.
uniform vec3 reach = vec3(5.,1.,3.);
uniform float size = 1.;
uniform float wings = 0.;
uniform float seed = 0.;
varying vec3 shade;
uniform mat3 dye = mat3(1.);
uniform float glow = .16;
float dice(float n) { return fract(sin(n*91.345)*47453.5453); }
vec3 lane(float a) {
	return vec3(cos(a)*reach.x,sin(a*2.+seed)*reach.y*.6,sin(a)*reach.z);
}
void vertex() {
	float id = float(INSTANCE_ID)+1.+floor(seed*7.);
	float slow = mix(.14,.10,wings);
	float a = TIME*slow+seed-dice(id)*1.7*(1.-wings);
	vec3 off = vec3(dice(id+.2)-.5,dice(id+.4)-.5,dice(id+.6)-.5)*vec3(2.6,1.9,2.6)*(1.-wings);
	off += vec3(sin(TIME*.6+id),sin(TIME*.8+id*2.),cos(TIME*.5+id))*.10*(1.-wings);
	vec3 at = lane(a)+off;
	vec3 way = normalize(lane(a+.05)-lane(a));
	vec3 side = normalize(cross(vec3(0.,1.,0.),way));
	vec3 up = cross(way,side);
	vec3 v = VERTEX;
	float t = TIME*5.+id*3.;
	v.x += sin(v.z*22.-t)*.012*smoothstep(-.06,.10,v.z)*(1.-wings);
	float beat = sin(TIME*1.15-abs(v.x)*.9);
	v.y += beat*.34*v.x*v.x*wings;
	// Fish models face -Z, the ray faces +Z.
	float ahead = mix(-1.,1.,wings);
	VERTEX = at+(side*v.x*ahead+up*v.y+way*v.z*ahead)*size*mix(.75+.5*dice(id+.8),1.,wings);
	NORMAL = normalize(side*NORMAL.x*ahead+up*NORMAL.y+way*NORMAL.z*ahead);
	shade = COLOR.rgb*COLOR.rgb;
	float kind = dice(floor(seed*7.)+2.);
	if (wings < .5 && kind > .5) { shade = shade.bgr*vec3(1.5,2.2,1.5)+vec3(.02,.06,.10); }
}
void fragment() {
	vec3 tone = max(dye*clamp(shade,0.,1.6),vec3(0.));
	ALBEDO = tone;
	ROUGHNESS = .42;
	EMISSION = tone*glow;
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
