shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// A window of coloured glass, lit from behind: a round sun, fat rays and hills like leaves.
varying vec3 world;
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment() {
	vec2 p = world.xy-vec2(.64,2.42);
	float r = length(p), a = atan(p.x,p.y);
	float soft = fwidth(p.x)*1.5+.003;
	float part = a/6.2831853*18.;
	float id = floor(part+.5), f = abs(part-id);
	vec3 tone = mod(id,2.) < .5 ? vec3(1.25,.62,.13) : vec3(1.35,.95,.38);
	float lead = (.5-f)*r*.349-.022;
	float away = r-.64;
	tone = away < 0. ? mix(vec3(1.9,1.25,.42),vec3(1.7,.78,.14),smoothstep(.1,.62,r)) : tone;
	lead = min(away < 0. ? 1. : lead,abs(away)-.028);
	// Hills.
	for (int k=0;k<5;k++) {
		float t = float(k);
		vec2 c = p-vec2((t-2.)*.72+.12*sin(t*2.),-1.02);
		float hill = .54+.12*sin(t*2.4)-length(c*vec2(1.05,.92));
		if (hill > 0.) {
			tone = mod(t,2.) < .5 ? vec3(.10,.78,.30) : vec3(.34,.98,.26);
			tone *= mix(.80,1.12,smoothstep(-.9,-.4,p.y));
			lead = hill-.026;
		} else { lead = min(lead,-hill-.026); }
	}
	ALBEDO = mix(vec3(.10,.045,.05),tone*(.96+.04*sin(TIME*.7+p.x*3.)),smoothstep(-soft,soft,lead));
	ALBEDO = to_screen(ALBEDO);
}
