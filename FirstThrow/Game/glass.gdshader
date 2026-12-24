shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled, specular_schlick_ggx;
// Jars and domes: clear in the middle, bright at the edge.
uniform vec3 tint = vec3(.55,.92,.80);
void fragment() {
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.6);
	ALBEDO = tint*.35;
	METALLIC = 0.;
	ROUGHNESS = .06;
	SPECULAR = .8;
	EMISSION = tint*rim*.30;
	ALPHA = .05+.42*rim;
}
