shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// The floor under the curtain: the shadow of whatever is coming, and a bright ring that closes until it is here.
uniform float locked = 0.;
uniform float progress = 0.;
uniform float shown = 1.;
void fragment() {
	vec2 p = UV*2.-1.;
	float r = length(p);
	float soft = fwidth(r)*1.4+.004;
	float shadow = 1.-smoothstep(.30+.5*progress,.42+.55*progress,r);
	float rim = 1.-smoothstep(.040-soft,.040+soft,abs(r-.93));
	float ring = 1.-smoothstep(.034-soft,.034+soft,abs(r-mix(.93,.10,progress)));
	vec3 tone = mix(vec3(.42,.10,1.1),vec3(1.35,.05,.07),locked);
	tone = mix(tone,vec3(.05,.01,.09),shadow*.85);
	tone = mix(tone,mix(vec3(1.2,.9,1.9),vec3(1.9,1.45,.7),locked),max(rim,ring));
	ALBEDO = tone;
	ALPHA = shown*(1.-smoothstep(.97-soft,.97+soft,r))*max(max(rim,ring)*.95,mix(.34,.72,shadow));
	ALBEDO = to_screen(ALBEDO);
}
