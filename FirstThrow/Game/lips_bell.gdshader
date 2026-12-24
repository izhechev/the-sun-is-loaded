shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never;
// The same lips with the jellies' own painted lighting from rose.gdshader, so the skin matches.
#include "res://lips.gdshaderinc"
uniform float charge = 0.;
uniform float moon = 0.;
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
	vec3 light = normalize(vec3(-.62,.72,.44));
	float diffuse = smoothstep(-.8,.89,dot(n,light));
	float high = max(0.,dot(n,normalize(light+VIEW)));
	vec3 tone = mix(inner,skin,smoothstep(.10,.62,b));
	tone *= mix(.30,1.,smoothstep(.0,.16,b));
	tone *= .92+.16*noise(vec2(UV.x*190.,b*5.));
	vec3 result = tone*mix(vec3(.50,.225,.59),vec3(1.20,.95,.94),diffuse);
	result += (.10*pow(high,18.)+.55*pow(high,120.))*vec3(1.,.88,.8)*(1.-smoothstep(.5,.9,b))*smoothstep(.05,.24,b);
	result = mix(result,vec3(.024,.20,.46)*result.r+vec3(.04,.77,.94)*result.rrr+result.ggb*.48,moon);
	result = mix(result,result*mix(vec3(1.42,.39,.2),vec3(1.12,.13,.34),moon),charge);
	ALBEDO = mix(result,vec3(1.75,1.08,.72)+result*.32,flash*.9);
	ALPHA = 1.-smoothstep(.56,1.,b);
}
