shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// Soft rays that turn slowly behind a treasure.
uniform vec3 hue = vec3(1.,.8,.3);
uniform float power = 0.;
void fragment() {
	vec2 p = UV*2.-1.;
	float r = length(p);
	float a = atan(p.y,p.x);
	float wide = .5+.5*cos(a*9.+TIME*.7);
	float thin = .5+.5*cos(a*14.-TIME*.45);
	float ray = smoothstep(.35,.95,wide)*.75+smoothstep(.55,1.,thin)*.45;
	ALBEDO = mix(hue,vec3(1.),.25)*power*(ray*smoothstep(1.,.18,r)*.42+.50*pow(max(0.,1.-r),2.4));
	ALPHA = 1.;
}
