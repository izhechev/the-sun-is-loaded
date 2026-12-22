shader_type spatial;
render_mode unshaded, fog_disabled;

void fragment() {
	vec3 n=normalize(NORMAL);
	float edge=1.-clamp(dot(n,VIEW),0.,1.);
	float up=clamp(.5+.5*n.y,0.,1.);
	float light=max(0.,dot(n,normalize(vec3(-.57,.79,.42))));
	float gloss=max(0.,dot(n,normalize(vec3(-.61,.64,.0)+VIEW)));
	vec3 gel=mix(vec3(.59,.015,.104),vec3(1.34,.22,.33),up);
	gel+=vec3(.39,.087,.15)*light;
	gel+=vec3(.65,.27,.12)*pow(1.-up,3.);
	gel+=vec3(.93,.43,.22)*edge*edge;
	gel+=vec3(1.9,1.69,1.26)*smoothstep(.93,.985,gloss);
	ALBEDO=gel;
}
