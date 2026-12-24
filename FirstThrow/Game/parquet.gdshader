shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Oak herringbone with a round rug in front of the counter.
varying vec3 world;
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
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment() {
	// Herringbone from 1x4 planks on a turned grid.
	vec2 g = mat2(vec2(.7071,.7071),vec2(-.7071,.7071))*world.xz*6.4;
	vec2 i = floor(g);
	float k = mod(i.x-i.y,8.);
	bool flat_way = k < 4.;
	float along = flat_way ? g.x-(i.x-k) : g.y-(i.y-(7.-k));
	float across = flat_way ? fract(g.y) : fract(g.x);
	vec2 id = flat_way ? vec2(i.x-k,i.y) : vec2(i.x,i.y-(7.-k)+100.);
	float r = hash(id);
	float grain = noise(vec2(along*1.1+r*40.,across*9.+r*17.))*.6+noise(vec2(along*4.+r*9.,across*26.))*.4;
	vec3 oak = mix(vec3(.115,.045,.015),vec3(.36,.165,.055),r*.65+grain*.42);
	float seam = smoothstep(0.,.06,across)*smoothstep(1.,.94,across)*smoothstep(0.,.05,along)*smoothstep(4.,3.95,along);
	vec3 tone = oak*mix(.28,1.,seam);
	float gloss = mix(.55,.30,seam);
	// The rug.
	vec2 p = world.xz-vec2(.1,4.35);
	float d = length(p*vec2(1.,1.08));
	float a = atan(p.x,p.y);
	if (d < 2.32) {
		vec3 wine = vec3(.20,.018,.042), cream = vec3(.62,.46,.26), pine = vec3(.018,.095,.065), gold = vec3(.62,.32,.07);
		vec3 rug = wine;
		float petals = .5+.5*cos(a*16.);
		rug = mix(rug,gold,smoothstep(.05,.0,abs(d-(1.42+.17*petals))-.018));
		rug = mix(rug,pine,step(d,1.16));
		float star = .62+.34*pow(abs(cos(a*6.)),1.6);
		rug = mix(rug,cream,step(d,star));
		rug = mix(rug,wine,step(d,star-.12));
		rug = mix(rug,gold,smoothstep(.03,.0,abs(d-1.16)-.012));
		rug = mix(rug,pine,step(1.80,d));
		float tooth = abs(fract(a/6.28318*44.)-.5)*2.;
		rug = mix(rug,cream,step(1.86,d)*step(d,2.12)*step(tooth,1.-abs(d-1.99)/.13));
		rug = mix(rug,gold,smoothstep(.02,.0,abs(d-2.16)-.012)+smoothstep(.02,.0,abs(d-1.81)-.012));
		float fringe = step(2.22,d);
		rug = mix(rug,cream*.9,fringe);
		float cover = fringe > .5 ? step(.32,abs(fract(a/6.28318*210.)-.5)*2.) : 1.;
		float pile = .74+.5*noise(world.xz*52.)+.10*sin(world.x*160.)*sin(world.z*160.);
		tone = mix(tone,rug*pile,cover);
		gloss = mix(gloss,.95,cover);
	}
	float room = smoothstep(5.9,4.6,abs(world.x))*smoothstep(-2.6,-1.2,world.z)*smoothstep(10.1,8.6,world.z);
	ALBEDO = tone*mix(.35,1.,room);
	ROUGHNESS = gloss;
	SPECULAR = .42;
}
