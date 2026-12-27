shader_type spatial;
render_mode unshaded, fog_disabled, blend_add, cull_disabled, depth_draw_never;
// A soft round glow around the sun, in two steps.
uniform float homebound = 0.;

void fragment() {
	float r = length((UV-.5)*2.);
	vec3 halo = mix(vec3(1.,.46,.08),vec3(.16,.90,.62),homebound);
	ALBEDO = halo*(.30*smoothstep(.74,.70,r)+.34*smoothstep(.56,.50,r)+.25*smoothstep(.74,.2,r));
	ALPHA = 1.;
}
