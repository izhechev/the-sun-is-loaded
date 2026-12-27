shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// The hills outside: flat, clear colours with a light top.
uniform mat3 dye = mat3(1.);
uniform float snow = 0.;
uniform vec3 dusk = vec3(1.);

void fragment() {
	vec3 tone = clamp(COLOR.rgb,0.,1.);
	tone *= tone;
	vec3 up = normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
	float top = smoothstep(-.3,.9,.75*up.y-.45*up.x);
	tone *= mix(.72,1.10,top);
	tone = max(dye*tone,vec3(0.));
	if (snow > 0.) { tone = mix(tone,mix(vec3(.50,.62,.92),vec3(.97,.98,1.05),smoothstep(.15,.75,top))*dusk,snow); }
	ALBEDO = tone;
	ALBEDO = to_screen(ALBEDO);
}
