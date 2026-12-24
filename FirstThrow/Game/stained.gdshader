shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
// Leaded glass lit from behind: the sun coming up through leaves.
varying vec3 world;
float hash(vec2 p) { return fract(sin(dot(p,vec2(41.3,289.1)))*4375.5); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float lead(float d, float w) { float s = fwidth(d); return 1.-smoothstep(w,w+s*1.4,abs(d)); }
void fragment() {
	vec2 p = world.xy-vec2(.64,2.42);
	float r = length(p);
	float a = atan(p.x,p.y);
	float line = 0.;
	vec3 tone;
	float n = 18.;
	float s = a/6.28318*n;
	float id = floor(s+.5);
	float f = abs(s-id);
	if (r < .62) {
		tone = mix(vec3(2.4,1.30,.28),vec3(2.5,.78,.10),smoothstep(.1,.62,r));
		line = max(lead(r-.62,.018),lead(r-.36,.012));
	} else {
		float ray = smoothstep(.0,1.,1.-abs(fract(s*.5)*2.-1.));
		float band = floor((r-.62)/.36);
		float h = hash(vec2(id,band));
		vec3 warm = mix(vec3(1.7,.78,.12),vec3(1.5,.34,.06),h);
		vec3 cool = mix(vec3(.10,.62,.34),vec3(.05,.36,.42),h);
		tone = mod(id,2.) < 1. ? warm*mix(1.,.62,smoothstep(.6,2.2,r)) : cool;
		line = max(lead((.5-f)*r*.35,.011),lead(fract((r-.62)/.36)*.36,.010));
	}
	// Leaves climbing from the sill.
	for (int k=0;k<9;k++) {
		float t = float(k);
		vec2 c = p-vec2((t-4.)*.40,-.92+.16*sin(t*2.3));
		float lean = (t-4.)*.13;
		c = mat2(vec2(cos(lean),sin(lean)),vec2(-sin(lean),cos(lean)))*c;
		float h = 1.02+.30*sin(t*1.9);
		float v = c.y/h;
		if (v > 0. && v < 1.) {
			float w = .20*pow(sin(3.14159*pow(v,.72)),.9);
			float e = abs(c.x)-w;
			if (e < 0.) {
				tone = mix(vec3(.05,.50,.17),vec3(.42,.95,.14),v)*(.72+.5*hash(vec2(t,step(0.,c.x))));
				line = lead(c.x,.008);
			}
			line = max(line,lead(e,.013));
		}
	}
	float wave = .72+.55*noise(p*7.)+.20*noise(p*23.);
	tone *= wave*(.92+.08*sin(TIME*.7+p.x*3.));
	ALBEDO = mix(tone*.92,vec3(.012,.010,.010),clamp(line,0.,1.));
}
