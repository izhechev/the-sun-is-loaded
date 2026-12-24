// Where the lips are. The teeth use it to stay behind them, and the lips use it to follow the smile.
// Distances are in half mouth widths until the last step.
uniform vec3 shell = vec3(.70,.857,.75);
uniform vec3 core = vec3(0.,-.235,.009);
uniform vec2 spot = vec2(0.,-.115);
uniform float size = .30;
uniform float stand = .022;
uniform float grin = 0.;
uniform float jaw = 0.;
uniform float gape = 1.;
uniform float curve = .46;
uniform float rest = .62;
uniform float flash = 0.;
uniform vec3 chin = vec3(-9.,-10.,0.); // where the face juts forward: from height, to height, how far

float half_width() {
	return mix(rest,1.,grin)*(1.-.08*jaw);
}
// Upper and lower edge of the opening at x.
vec2 edges(float x) {
	float u = clamp(x/half_width(),-1.,1.);
	float body = pow(max(0.,1.-u*u),.8);
	float line = curve*x*x*mix(-.35,1.,grin);
	return vec2(line+body*(.17*grin+.16*jaw),line-body*(.26*grin+.90*jaw*gape));
}
float face_z(vec2 p) {
	vec2 q = (p-core.xy)/shell.xy;
	return core.z+shell.z*sqrt(max(.03,1.-dot(q,q)))+chin.z*smoothstep(chin.x,chin.y,p.y);
}
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
