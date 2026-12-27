shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// Where a thorn is going to fly: a beam through the air at the height of your chest, with dashes that run toward you.
// The ones that point at you are red.
uniform float hot = 0.;
uniform float progress = 0.;
uniform float span = 6.;     // how long it is
varying float along;
varying float away;
void vertex() {
	along = (.5-VERTEX.y)*span;
	away = length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
}
void fragment() {
	float d = abs(fract(along*1.7-TIME*2.6)-.5);
	float soft = clamp(fwidth(along)*1.7,.01,.2);
	float dash = 1.-smoothstep(.24-soft,.24+soft,d);
	float core = smoothstep(.15,.95,abs(dot(normalize(NORMAL),VIEW)));
	vec3 calm = mix(vec3(.30,.10,.95),vec3(1.05,.75,1.9),dash*core);
	vec3 loud = mix(vec3(1.35,.0,.05),vec3(2.2,1.35,.75),dash*core);
	ALBEDO = mix(calm,loud,hot);
	float fill = smoothstep(progress*1.4*span+.3,progress*1.4*span-.3,along);
	ALPHA = fill*mix(.50,.85,max(dash*core,hot*.6))*smoothstep(.35,1.3,away)*smoothstep(0.,.35,along);
	ALBEDO = to_screen(ALBEDO);
}
