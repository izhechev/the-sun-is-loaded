shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// A ring of light on the floor under something worth taking.
uniform vec3 hue = vec3(1.,.8,.3);
void fragment() {
	vec2 p = UV*2.-1.;
	float r = length(p);
	float a = atan(p.y,p.x)+TIME*.35;
	float ring = exp(-pow((r-.62)*13.,2.));
	float rays = pow(max(0.,cos(a*4.)),10.)*exp(-pow((r-.76)*7.,2.));
	float pool = .34*smoothstep(.95,.0,r);
	ALBEDO = hue*(ring*1.25+rays*.8+pool);
	ALPHA = smoothstep(1.,.86,r);
}
