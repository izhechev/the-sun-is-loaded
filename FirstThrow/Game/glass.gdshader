shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// Jars and domes: clear in the middle, with a light outline and a fat highlight, like a soap bubble.
#include "res://bubble.gdshaderinc"
uniform vec3 tint = vec3(.62,.96,.88);
void fragment() {
	vec3 n = normalize(NORMAL);
	if (!FRONT_FACING) { n = -n; }
	float rim = pow(1.-clamp(dot(n,VIEW),0.,1.),2.4);
	float bow_light = FRONT_FACING ? window_light(n,VIEW) : 0.;
	ALBEDO = mix(tint,vec3(1.),clamp(bow_light,0.,1.));
	ALPHA = clamp((FRONT_FACING ? .04+.50*rim : .03)+.75*bow_light,0.,.95);
	ALBEDO = to_screen(ALBEDO);
}
