shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Wallpaper: gold ginkgo fans on deep green, laid like fish scales.
varying vec3 world;
varying vec3 facing;
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	facing = normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
}
void fragment() {
	float u = abs(facing.x) > .5 ? world.z : world.x;
	vec2 p = vec2(u,world.y)*1.72;
	vec3 tone = vec3(.010,.052,.036);
	float gold = 0.;
	float best = -1.;
	// Three overlapping rows can cover any point; the lowest row is on top.
	for (int k=0;k<3;k++) {
		float row = floor(p.y*2.)-float(k)+1.;
		float shift = mod(row,2.)*.5;
		float cell = floor(p.x+shift);
		vec2 c = vec2(cell+.5-shift,row*.5);
		vec2 d = p-c;
		float r = length(d);
		if (d.y < -.02 || r > .56 || best >= 0.) { continue; }
		float a = atan(d.x,d.y);
		float edge = .56-.030*abs(sin(a*9.))-.07*smoothstep(.10,.0,abs(a));
		if (r > edge) { continue; }
		best = 1.;
		float w = fwidth(r)*1.2;
		float rib = abs(fract(a/3.14159*17.)-.5)*2.;
		float ribs = smoothstep(.86,.98,rib)*smoothstep(.06,.2,r)*smoothstep(edge,edge-.05,r);
		float line = 1.-smoothstep(.010,.010+w,abs(r-edge+.012));
		float stalk = (1.-smoothstep(.007,.007+w,abs(d.x)))*step(r,.16);
		gold = max(line,max(ribs*.62,stalk));
		tone = mix(vec3(.012,.066,.045),vec3(.022,.118,.076),smoothstep(0.,edge,r)*(.7+.5*hash(c)));
	}
	float worn = .75+.35*hash(floor(p*5.));
	vec3 foil = vec3(.80,.47,.13)*worn;
	ALBEDO = mix(tone,foil,gold)*mix(.5,1.,clamp(COLOR.a,0.,1.));
	METALLIC = gold*.85;
	ROUGHNESS = mix(.78,.34,gold);
	SPECULAR = .3;
	AO = clamp(COLOR.a,0.,1.);
	EMISSION = foil*gold*.07;
}
