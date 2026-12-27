shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;
// Molten metal falling from the crucible.
#include "res://lava.gdshaderinc"
uniform mat3 dye = mat3(1.);
void vertex() {
	VERTEX.xz *= .82+.24*sin(VERTEX.y*5.+TIME*7.)*.25+.18*smoothstep(0.,1.8,VERTEX.y);
}
void fragment() {
	float t = TIME*2.2;
	float s = smooth_noise(vec2(UV.x*9.,UV.y*5.-t))*.6+smooth_noise(vec2(UV.x*23.,UV.y*13.-t*1.7))*.4;
	float core = max(0.,dot(NORMAL,VIEW));
	ALBEDO = mix(vec3(.55,.035,.006),mix(vec3(1.02,.115,.010),vec3(1.75,.46,.055),smoothstep(.60,1.,s*.65+core*.45)),smoothstep(.15,.60,s*.6+core*.5));
	ALBEDO = max(dye*ALBEDO,vec3(0.));
}
