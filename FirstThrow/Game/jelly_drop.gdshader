shader_type spatial;
render_mode unshaded, fog_disabled;
#include "res://space.gdshaderinc"
// What a jelly leaves behind: fat drops in the colours it had.
#include "res://bubble.gdshaderinc"
uniform vec3 dark = vec3(.07,.003,.02);
uniform vec3 middle = vec3(.68,.03,.09);
uniform vec3 light = vec3(1.,.45,.40);
uniform float molten = 0.;
void fragment() {
	vec3 n = normalize(NORMAL);
	float edge = 1.-clamp(dot(n,VIEW),0.,1.);
	vec3 gel = mix(mix(dark,middle,.55),mix(middle,light,.45),smoothstep(-.7,.9,n.y))+light*.45*edge*edge;
	gel = mix(gel,vec3(1.5,.62,.08),molten*(1.-edge)*.8);
	ALBEDO = gel+vec3(1.)*window_light(n,VIEW);
	ALBEDO = to_screen(ALBEDO);
}
