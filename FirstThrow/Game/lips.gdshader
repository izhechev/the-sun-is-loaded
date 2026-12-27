shader_type spatial;
render_mode specular_schlick_ggx, depth_draw_never;
#include "res://space.gdshaderinc"
#include "res://bubble.gdshaderinc"
#include "res://lips.gdshaderinc"
void vertex() {
	float a = UV.x;
	float b = UV.y;
	VERTEX = lip_at(a,b);
	vec3 u = lip_at(a+.004,b)-lip_at(a-.004,b);
	vec3 v = lip_at(a,min(1.,b+.03))-lip_at(a,max(0.,b-.03));
	NORMAL = normalize(cross(u,v)+vec3(0.,0.,1e-7));
}
void fragment() {
	float b = UV.y;
	vec3 n = normalize(NORMAL);
	float edge = 1.-clamp(dot(n,VIEW),0.,1.);
	vec3 tone = mix(inner,skin,smoothstep(.06,.42,b));
	ALBEDO = mix(tone,vec3(1.,.8,.6),flash*.5);
	EMISSION = tone*(.12+.4*edge*edge)+mix(tone,vec3(1.),.55)*window_light(n,VIEW)*.42*smoothstep(.12,.30,b);
	ROUGHNESS = .30;
	SPECULAR = .42*smoothstep(.02,.20,b);
	ALPHA = 1.-smoothstep(.62,1.,b);
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
