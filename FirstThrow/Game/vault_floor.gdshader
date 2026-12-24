shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Inlaid stone: a sun of light and dark marble with brass between the slabs. At night the seams glow.
uniform vec2 centre = vec2(0.,2.42);
uniform float night = 0.;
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
float line(float d, float w) {
	float s = fwidth(d);
	return 1.-smoothstep(w-s,w+s,abs(d));
}
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }

void fragment() {
	vec2 p = world.xz-centre;
	float r = length(p);
	float a = atan(p.x,-p.y);
	vec3 ivory = vec3(.60,.47,.28);
	vec3 slate = vec3(.035,.055,.105);
	vec3 rust = vec3(.32,.085,.035);
	float veins = noise(world.xz*3.)*.5+noise(world.xz*8.+4.)*.3+noise(world.xz*23.)*.2;
	float vein = smoothstep(.04,.0,abs(veins-.5));
	vec3 tone = ivory;
	float brass = 0.;
	// Long and short rays.
	float n = 24.;
	float s = a/6.28318*n;
	float half_ray = abs(fract(s)-.5)*2.;
	float width = clamp((3.95-r)/2.2,0.,1.);
	float ray = 1.-smoothstep(width-.03-fwidth(half_ray),width+fwidth(half_ray),1.-half_ray);
	if (r > 1.62 && r < 3.95) {
		tone = mix(slate,mod(floor(s+.5),2.) < 1. ? ivory : ivory*vec3(.92,.62,.34),1.-ray);
		brass = max(brass,line((1.-half_ray)-width,.018)*step(r,3.9));
	}
	if (r >= 3.95 && r < 4.75) {
		float t = fract(a/6.28318*36.);
		float check = step(abs(t-.5)*2.,1.-abs((r-4.35)/.40));
		tone = mix(rust,ivory,check);
		brass = max(brass,line(abs(t-.5)*2.-(1.-abs((r-4.35)/.40)),.04));
	}
	if (r >= 4.75) {
		vec2 g = world.xz*.92;
		g = vec2(g.x+g.y,g.x-g.y);
		vec2 id = floor(g);
		vec2 f = abs(fract(g)-.5);
		tone = mod(id.x+id.y,2.) < 1. ? slate*1.25 : ivory*.72;
		tone *= .86+.28*hash(id);
		brass = max(brass,smoothstep(.470,.482,max(f.x,f.y))*.8);
	}
	for (int k=0;k<4;k++) {
		float ring = k==0 ? 1.66 : k==1 ? 3.95 : k==2 ? 4.75 : 6.6;
		brass = max(brass,line(r-ring,.030));
	}
	tone *= .80+.34*veins;
	tone = mix(tone,tone*1.5+.01,vein*.35);
	float wear = noise(world.xz*1.3+9.);
	vec3 gold = mix(vec3(.42,.17,.03),vec3(.95,.56,.14),wear);
	vec3 dark = vec3(dot(tone,vec3(.4,.5,.1)))*vec3(.34,.20,.52)*.7+vec3(.004,.002,.010);
	float crack = smoothstep(.035,.0,abs(noise(world.xz*1.15)-.5))*smoothstep(.35,.6,noise(world.xz*.7+3.));
	tone = mix(tone,dark,night);
	gold = mix(gold,vec3(.30,.06,.36),night);
	float pulse = .65+.35*sin(TIME*1.7-r*1.9);
	ALBEDO = mix(tone,gold,brass);
	METALLIC = brass*(1.-.6*night);
	ROUGHNESS = mix(mix(.16,.34,wear),.26,brass);
	SPECULAR = .55;
	float close = smoothstep(8.4,6.6,length(world.xz-vec2(0.,3.4)));
	ALBEDO *= mix(.45,1.,close);
	EMISSION = gold*brass*(.10+night*.9*pulse);
	EMISSION += night*crack*vec3(1.35,.10,.95)*pulse;
}
