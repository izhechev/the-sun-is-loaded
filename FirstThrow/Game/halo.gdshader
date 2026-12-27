shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// A ring of round lights on the floor under something worth taking.
uniform vec3 hue = vec3(1.,.8,.3);
void fragment() {
	vec2 p = UV*2.-1.;
	float r = length(p);
	float a = atan(p.y,p.x)+TIME*.35;
	float part = 6.2831853/10.;
	float s = (fract(a/part)-.5)*part;
	float soft = fwidth(r)*1.5+.004;
	float bead = .085-length(vec2(r*cos(s)-.72,r*sin(s)));
	ALBEDO = hue*(.95*smoothstep(-soft,soft,bead)+.42*smoothstep(.56,.56-soft*2.,r)*smoothstep(-.1,.56,r));
	ALPHA = 1.;
}
