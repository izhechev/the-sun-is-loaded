shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// A clean white eyeball. It turns black from the edge in when its owner is furious.
#include "res://bubble.gdshaderinc"
uniform float hollow = 0.;
uniform vec2 size = vec2(.200,.220);
uniform vec3 white = vec3(.93,.92,.90);
uniform vec3 shaded = vec3(.50,.52,.78);
varying vec3 place;

void vertex() { place = VERTEX; }
void fragment() {
	vec2 p = place.xy/size;
	float r = length(p);
	// The lid throws a soft blue shade over the top.
	vec3 tone = mix(white,shaded,.55*smoothstep(.05,1.05,p.y)+.35*smoothstep(.70,1.05,r));
	float dark = clamp(hollow*1.35-.35*(1.-r),0.,1.);
	ALBEDO = mix(tone,vec3(.012,.001,.008),dark);
	EMISSION = tone*.22*(1.-dark)+vec3(.55)*window_light(normalize(NORMAL),VIEW)*(1.-.6*dark);
	ROUGHNESS = .20;
	SPECULAR = .5;
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
