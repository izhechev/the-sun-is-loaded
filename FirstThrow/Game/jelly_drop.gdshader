shader_type spatial;
render_mode unshaded, fog_disabled;
// What a jelly leaves behind, in the colours it had.
uniform vec3 dark = vec3(.07,.003,.02);
uniform vec3 middle = vec3(.68,.03,.09);
uniform vec3 light = vec3(1.,.45,.40);
uniform float molten = 0.;
void fragment() {
	vec3 n = normalize(NORMAL);
	float edge = 1.-clamp(dot(n,VIEW),0.,1.);
	float up = clamp(.5+.5*n.y,0.,1.);
	float high = max(0.,dot(n,normalize(vec3(-.57,.79,.42))));
	float gloss = max(0.,dot(n,normalize(vec3(-.61,.64,0.)+VIEW)));
	vec3 gel = mix(dark*1.6+middle*.35,middle*1.5,up)+light*.40*high+light*.75*edge*edge;
	gel += vec3(1.9,1.7,1.35)*smoothstep(.93,.985,gloss)*(1.-molten);
	gel += molten*vec3(2.2,.62,.06)*(1.-edge);
	ALBEDO = gel;
}
