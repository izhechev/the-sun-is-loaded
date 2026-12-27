shader_type spatial;
render_mode unshaded;
// The sanctuary floor: marble mosaic with a sun of fishes, running out into rippled sand. Light nets drift over all of it.
varying vec3 world;
uniform mat3 dye = mat3(1.);
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float line(float d, float w) { float a = max(fwidth(d),.001); return 1.-smoothstep(w,w+a,abs(d)); }
float web(vec2 p, float t) {
	float a = 0.;
	for (int i=0;i<3;i++) {
		float k = float(i);
		p += vec2(sin(p.y*1.7+t+k*2.),cos(p.x*1.6-t*.8+k))*.42;
		a += 1./(.02+abs(sin(p.x*1.4+k)+cos(p.y*1.3-t*.5)));
	}
	return a/3.;
}
void fragment() {
	vec2 p = world.xz-vec2(0.,3.8);
	float r = length(p), a = atan(p.x,-p.y);
	float t = TIME*.55;
	float grime = noise(p*1.4)*.55+noise(p*5.)*.3+noise(p*19.)*.15;
	// Sand: long ripples that bend around the floor.
	float bend = noise(p*.35)*3.;
	float ripple = sin(p.x*3.1+p.y*7.2+bend*3.+.6*sin(p.x*1.3));
	vec3 sand = mix(vec3(.115,.225,.225),vec3(.42,.47,.37),.5+.32*ripple+.35*(grime-.5));
	sand *= .82+.3*noise(p*31.);
	vec3 tone = sand;
	float edge = 4.20+.30*noise(vec2(a*3.,2.))+.12*noise(vec2(a*11.,5.));
	if (r < 4.62) {
		// Small tiles laid in rings.
		float ring = floor(r/.115);
		float n = max(6.,floor(6.2831853*(ring+.5)*.115/.125));
		vec2 tile = vec2(a/6.2831853*n+.37*ring,r/.115);
		vec2 f = abs(fract(tile)-.5);
		float id = hash(vec2(mod(floor(tile.x),n),ring));
		vec3 stone = mix(vec3(.045,.165,.200),vec3(.095,.295,.305),id);
		// Pale marble rays between deep blue ones.
		float ray = cos(a*12.);
		float star = smoothstep(.0,.05,(2.55+.55*pow(max(0.,ray),1.4))-r)*step(1.18,r);
		stone = mix(stone,mix(vec3(.40,.52,.47),vec3(.58,.66,.56),id),star*step(.0,ray));
		stone = mix(stone,mix(vec3(.030,.080,.190),vec3(.045,.120,.260),id),star*step(ray,0.));
		// A ring of fishes, nose to tail.
		float k = a/6.2831853*12.;
		vec2 c = vec2((fract(k)-.5)*1.62,(r-3.42)*2.4);
		float body = length(vec2(c.x-.04,c.y)*vec2(1.65,1.9))-.55;
		float tail = max(abs(c.y)-(-.30-c.x)*1.05,max(c.x+.26,-.62-c.x));
		float swim = min(body,tail);
		bool even = mod(floor(k),2.) < .5;
		if (swim < 0.) {
			stone = mix(even ? vec3(.72,.20,.085) : vec3(.70,.42,.105),even ? vec3(.92,.36,.15) : vec3(.92,.62,.22),id);
			stone = mix(stone,vec3(.85,.80,.62),step(.55,sin(c.x*15.))*step(-.28,c.x)*.55);
			stone = mix(stone,vec3(.01),1.-smoothstep(.045,.055,length(c-vec2(.24,.07))));
		}
		// The sun in the middle.
		if (r < 1.10) {
			stone = mix(vec3(.66,.36,.075),vec3(.95,.66,.24),id);
			if (r > .62) { stone = mix(stone,vec3(.72,.18,.075),step(.0,cos(a*16.))*.85); }
		}
		stone *= .70+.55*grime;
		float grout = smoothstep(.40,.47,max(f.x,f.y));
		stone = mix(stone,vec3(.012,.045,.055),grout*.75);
		float gold = max(max(line(r-1.13,.020),line(r-2.95,.012)),max(line(r-3.95,.022),line(r-4.08,.008)));
		stone = mix(stone,vec3(.86,.52,.16)*(.6+.6*grime),gold);
		tone = mix(stone,sand,smoothstep(edge-.10,edge+.25,r+.35*(grime-.5)));
		// Sand has blown into the joints near the rim.
		tone = mix(tone,sand,.55*smoothstep(3.1,4.3,r)*smoothstep(.45,.70,grime));
	}
	// Light nets from the surface.
	float net = web(p*1.15,t);
	tone *= .62+.34*smoothstep(.2,1.6,net);
	tone += vec3(.30,.72,.60)*.17*smoothstep(1.1,4.5,net)*(1.-smoothstep(7.,16.,r));
	tone *= vec3(.80,1.02,1.06);
	ALBEDO = max(dye*mix(tone,vec3(.012,.115,.205),smoothstep(6.5,19.,r)),vec3(0.));
}
