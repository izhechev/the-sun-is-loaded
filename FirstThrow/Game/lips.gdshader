shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, depth_draw_never;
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
	vec3 tone = mix(inner,skin,smoothstep(.10,.62,b));
	tone *= mix(.30,1.,smoothstep(.0,.16,b));
	tone *= .90+.20*noise(vec2(UV.x*190.,b*5.));
	ALBEDO = mix(tone,vec3(1.,.8,.6),flash*.5);
	ROUGHNESS = mix(.42,.62,smoothstep(.1,.6,b));
	SPECULAR = .30*smoothstep(.02,.20,b);
	ALPHA = 1.-smoothstep(.56,1.,b);
}
