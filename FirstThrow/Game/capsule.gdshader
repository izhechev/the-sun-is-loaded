shader_type spatial;
render_mode specular_schlick_ggx, shadows_disabled;
#include "res://space.gdshaderinc"
// The coloured half of a capsule: shiny gelatine.
#include "res://bubble.gdshaderinc"
uniform vec3 hue : source_color = vec3(1.,.4,.7);
void fragment() {
	vec3 n = normalize(NORMAL);
	float rim = pow(1.-clamp(dot(n,VIEW),0.,1.),2.2);
	vec3 tone = to_light(hue);
	ALBEDO = tone;
	ROUGHNESS = .22;
	SPECULAR = .5;
	EMISSION = tone*(.22+.45*rim)+vec3(.8)*window_light(n,VIEW);
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
