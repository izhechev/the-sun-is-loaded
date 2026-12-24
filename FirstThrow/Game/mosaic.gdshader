shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Gold tesserae with spirals, eyes and falling triangles, laid around the rotunda wall.
uniform vec2 centre = vec2(0.,3.4);
uniform float night = 0.;
varying vec3 world;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }

void fragment() {
	vec2 d = world.xz-centre;
	float wall = atan(d.x,-d.y)*8.5;
	float bay = wall/4.4506;
	float number = floor(bay+.5);
	float x = (bay-number)*4.4506;
	float y = world.y;
	vec2 cell = vec2(x*13.,y*13.+floor(x*13.)*.37);
	vec2 id = floor(cell);
	vec2 f = fract(cell);
	float r1 = hash(id+number*7.);
	float r2 = hash(id*1.7+3.+number);
	vec3 gold = mix(vec3(.46,.19,.025),vec3(1.,.62,.15),r1);
	vec3 tone = gold;
	float dull = .0;
	// Each arch has its own large spiral, with a scatter of smaller ones.
	for (int k=0;k<4;k++) {
		float s = float(k)+number*3.1;
		vec2 c = k==0 ? vec2(0.,2.75) : vec2(.95*sin(s*2.7),1.15+.62*float(k)+.18*sin(s*5.1));
		float size = k==0 ? .78 : .26+.10*sin(s*3.3);
		vec2 p = vec2(x,y)-c;
		float r = length(p);
		float a = atan(p.y,p.x);
		if (r < size) {
			float turn = fract(a/6.28318*(k==0?1.:-1.)-r/(size*(k==0?.20:.34))+TIME*.008);
			float band = smoothstep(.36,.42,turn)*smoothstep(.98,.92,turn);
			vec3 inlay = k==0 ? vec3(.03,.05,.10) : (mod(s,2.)>1. ? vec3(.02,.20,.24) : vec3(.25,.02,.03));
			tone = mix(tone,mix(inlay,inlay*2.4+vec3(.02),r1),band);
			dull = max(dull,band);
			float eye = smoothstep(size*.17,size*.14,r);
			tone = mix(tone,vec3(.92,.80,.52),eye);
			dull = max(dull,eye*.6);
		}
	}
	// Columns of triangles down both edges.
	float edge = abs(x);
	if (edge > 1.12) {
		vec2 q = vec2((edge-1.12)/.24,fract(y*3.2));
		float tri = step(abs(q.x-.5)*2.,q.y);
		vec3 pick = hash(vec2(floor(y*3.2),number)) > .5 ? vec3(.70,.60,.40) : vec3(.02,.03,.07);
		tone = mix(tone,pick,tri*.9);
		dull = max(dull,tri*.8);
	}
	float seam = smoothstep(0.,.10,f.x)*smoothstep(1.,.90,f.x)*smoothstep(0.,.10,f.y)*smoothstep(1.,.90,f.y);
	tone *= mix(.24,1.,seam);
	float value = dot(tone,vec3(.4,.5,.1));
	tone = mix(tone,mix(vec3(.012,.006,.024),vec3(.30,.10,.42),value),night);
	// Tilt each tile a little so the wall shimmers as you walk past.
	vec3 bump = vec3((r1-.5)*.34,(r2-.5)*.34,0.);
	NORMAL = normalize(NORMAL+bump*seam);
	float shade = clamp(COLOR.a,0.,1.);
	ALBEDO = tone*mix(.45,1.,shade);
	METALLIC = mix(.95,.05,dull);
	ROUGHNESS = mix(.24,.42,r2);
	SPECULAR = .6;
	AO = shade;
	EMISSION = tone*(1.-dull)*(.10+.16*r1)*shade;
}
