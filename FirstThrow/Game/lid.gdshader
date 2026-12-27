shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// Eyelids: fat, smooth and shiny like the rest of the skin. evil_face.gd colours them by vertex.
#include "res://bubble.gdshaderinc"
uniform vec3 tint = vec3(1.);

void fragment() {
	vec3 n = normalize(NORMAL);
	NORMAL = normalize(n+VIEW*max(0.,.10-dot(n,VIEW)));
	float edge = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
	vec3 tone = pow(clamp(COLOR.rgb,0.,1.),vec3(2.2))*tint; // at an edge the colour can dip below zero
	ALBEDO = tone;
	EMISSION = tone*(.14+.5*edge*edge)+mix(tone,vec3(1.),.6)*window_light(NORMAL,VIEW)*.55;
	ROUGHNESS = .30;
	SPECULAR = .45;
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
