shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
// What the eye makes of a blade that spins too fast to see: a disc of streaks with a burning rim.
uniform float whirl = 0.;
uniform vec3 hot = vec3(2.2,1.25,.42);
uniform vec3 cool = vec3(1.1,.20,.05);
void fragment() {
	vec2 p = (UV-.5)*2.*.75/.64;
	float r = length(p), a = atan(p.y,p.x);
	float disc = smoothstep(.34,.60,r)*(1.-smoothstep(.98,1.02,r));
	float near = (r-.99)/.030, far = (r-1.02)/.09;
	float rim = exp(-near*near)+.35*exp(-far*far);
	float streak = .55+.45*sin(a*3.+r*9.);
	streak *= .7+.3*sin(a*11.-r*23.);
	vec3 light = cool*disc*streak*.42+hot*rim*(.55+.45*sin(a*2.+1.));
	ALBEDO = light*whirl;
	ALPHA = 1.;
}
