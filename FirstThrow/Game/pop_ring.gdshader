shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// The bang of a popcorn on the floor: a fat scalloped ring that runs outward and thins.
uniform float t = 0.;
void fragment() {
	vec2 p = UV*2.-1.;
	float a = atan(p.y,p.x);
	float r = length(p);
	float out_ = 1.-pow(1.-clamp(t,0.,1.),2.6);
	float edge = out_*(.90+.05*cos(a*13.));
	float wide = mix(.30,.05,t);
	float soft = fwidth(r)*1.5+.004;
	float ring = smoothstep(edge+soft,edge-soft,r)*smoothstep(edge-wide-soft,edge-wide+soft,r);
	vec3 c = mix(vec3(1.25,1.15,.86),vec3(1.25,.70,.16),smoothstep(edge,edge-wide,r));
	ALBEDO = to_screen(c);
	ALPHA = ring*(1.-smoothstep(.55,1.,t));
}
