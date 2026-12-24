shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
// Panes looking out over the roofs of a sleeping town.
varying vec3 world;
float hash(vec2 p) { return fract(sin(dot(p,vec2(41.3,289.1)))*4375.5); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
// Height of a row of gabled houses at x.
float roofs(float x, float wide, float seed, float low, float high) {
	float s = x/wide+seed;
	float id = floor(s), f = fract(s);
	float h = mix(low,high,hash(vec2(id,seed)));
	float gable = (.5-abs(f-.5))*wide*mix(.7,1.7,hash(vec2(id,seed+4.)));
	float stack = step(abs(f-.74),.045)*step(.4,hash(vec2(id,seed+8.)))*wide*.75;
	return h+max(gable,stack);
}
void fragment() {
	vec3 d = normalize(world-CAMERA_POSITION_WORLD);
	vec2 q = d.xy/max(.2,abs(d.z));
	vec3 tone = mix(vec3(.085,.075,.17),vec3(.010,.018,.070),smoothstep(-.05,.62,q.y));
	tone += vec3(.045,.05,.10)*smoothstep(.45,.75,noise(q*vec2(3.,9.)+4.))*smoothstep(.0,.3,q.y);
	vec2 st = q*46.;
	tone += vec3(.8,.85,1.)*step(.93,hash(floor(st)))*smoothstep(.13,.0,length(fract(st)-.5))*smoothstep(.12,.3,q.y);
	float moon = length(q-vec2(.46,.44));
	tone += vec3(.30,.32,.46)*exp(-9.*moon);
	tone = mix(tone,vec3(1.35,1.28,1.05)*(.86+.2*noise(q*40.)),1.-smoothstep(.052,.056,moon));
	for (int i=0;i<3;i++) {
		float k = float(i);
		float wide = .115+.055*k;
		float edge = roofs(q.x,wide,3.7*k+1.3,.075-.075*k,.165-.085*k);
		if (q.y < edge) {
			tone = mix(vec3(.034,.040,.098),vec3(.007,.009,.024),k*.5);
			// A few people are still up.
			vec2 c = vec2(q.x,q.y)*vec2(34.-8.*k,27.-6.*k);
			vec2 f = abs(fract(c)-.5);
			float pane = step(f.x,.20)*step(f.y,.27)*step(.035,f.x)*step(.03,f.y);
			float awake = step(.90-.02*k,hash(floor(c)+k*13.))*step(q.y,edge-.055);
			tone += mix(vec3(1.05,.50,.13),vec3(1.1,.72,.30),hash(floor(c)+2.))*pane*awake*.85;
		}
	}
	// The room's own lamps, faint in the glass.
	vec2 g = world.xy;
	tone += vec3(.075,.045,.020)*smoothstep(.5,.9,noise(g*vec2(1.2,2.2)+6.));
	ALBEDO = tone;
}
