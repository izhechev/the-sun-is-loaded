shader_type sky;
// Under the sea: bright and broken overhead, indigo below, with slow shafts of light.
uniform mat3 dye = mat3(1.);
uniform float depth = 0.;   // 1 is so far down that no sun gets there
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void sky() {
	vec3 d = EYEDIR;
	float up = d.y;
	vec3 water = mix(vec3(.006,.030,.120),vec3(.010,.170,.310),smoothstep(-.25,.20,up));
	water = mix(water,vec3(.035,.52,.58),smoothstep(.12,.85,up));
	// Everything glows a little around the drowned sun.
	vec3 sun = normalize(vec3(-.30,.82,-.55));
	float near = max(0.,dot(d,sun));
	water += vec3(.36,.62,.46)*pow(near,5.)*.55+vec3(1.1,1.2,.8)*pow(near,60.);
	// Shafts fan out from it.
	vec3 side = normalize(cross(sun,vec3(0.,0.,1.)));
	vec3 other = cross(sun,side);
	float a = atan(dot(d,other),dot(d,side));
	float shaft = noise(vec2(a*7.+TIME*.05,3.))*.6+noise(vec2(a*17.-TIME*.07,8.))*.4;
	water += vec3(.16,.42,.36)*smoothstep(.48,.82,shaft)*smoothstep(-.25,.6,up)*(.35+.65*near);
	// The surface, seen from below.
	vec2 uv = d.xz/max(up,.05);
	float w = noise(uv*2.2+TIME*.12)+noise(uv*4.7-TIME*.17)*.5;
	water += vec3(.40,.85,.72)*pow(1.-abs(sin(w*6.)),4.)*smoothstep(.38,.98,up)*.7;
	water = max(dye*water,vec3(0.));
	if (depth > 0.) {
		vec3 dark = mix(vec3(.0006,.0016,.0070),vec3(.0030,.0130,.0400),smoothstep(-.3,.9,up));
		dark += vec3(.004,.020,.050)*noise(d.xz*3.+d.y*2.+TIME*.03)*smoothstep(-.4,.5,up);
		water = mix(water,dark,depth);
	}
	COLOR = water;
}
