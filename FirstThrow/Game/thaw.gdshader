shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
#include "res://space.gdshaderinc"
// Snow on roofs and trees and in heaps. With `melt` it gets thinner, breaks into patches and is gone.
#include "res://bubble.gdshaderinc"
uniform float melt = 0.;
uniform mat3 dye = mat3(1.);
varying vec3 world;
float dice(vec3 p) { return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453); }
float soft_noise(vec3 x) {
	vec3 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(mix(dice(i),dice(i+vec3(1,0,0)),f.x),mix(dice(i+vec3(0,1,0)),dice(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(dice(i+vec3(0,0,1)),dice(i+vec3(1,0,1)),f.x),mix(dice(i+vec3(0,1,1)),dice(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void vertex() {
	VERTEX -= NORMAL*.13*melt;
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	float left = soft_noise(world*vec3(1.3,1.9,1.3))*.75+soft_noise(world*3.1)*.25-melt*1.25+.22;
	if (melt > .02 && left < 0.) { discard; }
	vec4 paint = clamp(COLOR,0.,1.);
	vec3 tone = max(dye*(paint.rgb*paint.rgb),vec3(0.));
	float open = .34+.66*paint.a;
	vec3 n = normalize(NORMAL);
	float edge = 1.-clamp(dot(n,VIEW),0.,1.);
	ALBEDO = tone;
	ROUGHNESS = .85;
	SPECULAR = .14;
	AO = open;
	AO_LIGHT_AFFECT = .30;
	EMISSION = tone*open*(.13+.45*edge*edge*edge);
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
