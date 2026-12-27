shader_type spatial;
render_mode specular_schlick_ggx, shadows_disabled;
// The coloured half of a capsule: shiny gelatine.
#include "res://bubble.gdshaderinc"
uniform vec3 hue : source_color = vec3(1.,.4,.7);
void fragment() {
	vec3 n = normalize(NORMAL);
	float rim = pow(1.-clamp(dot(n,VIEW),0.,1.),2.2);
	ALBEDO = hue;
	ROUGHNESS = .22;
	SPECULAR = .5;
	EMISSION = hue*(.22+.45*rim)+vec3(.8)*window_light(n,VIEW);
}
#include "res://soft_light.gdshaderinc"
