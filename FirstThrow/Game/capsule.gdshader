shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, shadows_disabled;
// The coloured half of a capsule: glossy gelatine with light passing through it.
uniform vec3 hue : source_color = vec3(1.,.4,.7);
void fragment() {
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.2);
	ALBEDO = hue;
	ROUGHNESS = .10;
	SPECULAR = .7;
	EMISSION = hue*(.22+.45*rim);
}
