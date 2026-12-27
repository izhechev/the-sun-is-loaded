shader_type spatial;
render_mode unshaded, fog_disabled;
#include "res://space.gdshaderinc"
// The sun you throw: a ball like a boiled sweet, and a fat golden ring with rays. On its way back the ring turns mint.
#include "res://bubble.gdshaderinc"
uniform float brass = 0.;
uniform float homebound = 0.;

void fragment() {
	vec3 n = normalize(NORMAL);
	float face = clamp(dot(n,VIEW),0.,1.);
	float day = smoothstep(-.5,.9,dot(n,normalize(vec3(-.5,.75,.45))));
	vec3 hot = mix(vec3(1.6,.42,.03),vec3(1.9,1.25,.24),smoothstep(.15,.95,face));
	vec3 gold = mix(vec3(1.05,.42,.04),vec3(1.5,.95,.16),day);
	gold = mix(gold,mix(vec3(.10,.72,.52),vec3(.45,1.45,1.05),day),homebound);
	ALBEDO = mix(hot,gold,brass)+vec3(1.)*window_light(n,VIEW);
	ALBEDO = to_screen(ALBEDO);
}
