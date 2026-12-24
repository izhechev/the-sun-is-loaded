shader_type sky;
// Seen through the laurel dome, and reflected in all the gold: a high sun, or its eclipse.
uniform float night = 0.;
float hash(vec2 p) { return fract(sin(dot(p,vec2(12.98,78.23)))*43758.5); }
void sky() {
	vec3 d = EYEDIR;
	float y = clamp(d.y,-1.,1.);
	vec3 day = mix(vec3(1.35,.62,.20),vec3(.09,.27,.60),smoothstep(.05,.72,y));
	day = mix(vec3(.22,.10,.05),day,smoothstep(-.35,.12,y));
	float top = acos(clamp(dot(d,normalize(vec3(.12,1.,-.22))),-1.,1.));
	day += vec3(3.0,2.1,1.1)*smoothstep(.16,.05,top)+vec3(.80,.46,.16)*exp(-6.5*top);
	// Two broad windows of light at eye level give the metal something to reflect.
	float side = pow(abs(d.x),6.)*smoothstep(.55,.0,abs(y-.18));
	day += vec3(1.5,.95,.42)*side;
	vec3 dark = mix(vec3(.10,.012,.13),vec3(.012,.006,.045),smoothstep(-.1,.8,y));
	float halo = abs(top-.20);
	dark += vec3(2.6,.32,1.5)*exp(-34.*halo)*step(.17,top)+vec3(.55,.05,.42)*exp(-4.*top)*step(.19,top);
	dark *= step(.185,top)+.0;
	// Small round stars of different sizes.
	for (int i=0;i<2;i++) {
		vec2 st = d.xz/(abs(d.y)+.3)*(i==0 ? 74. : 31.);
		vec2 cell = floor(st);
		vec2 at = vec2(hash(cell+2.),hash(cell+5.))*.6+.2;
		dark += mix(vec3(.75,.62,1.),vec3(1.,.70,.86),hash(cell+9.))*smoothstep(.11,.0,length(fract(st)-at))*step(.72,hash(cell+float(i)*17.))*smoothstep(.15,.6,y)*step(.24,top);
	}
	dark += vec3(.75,.10,.62)*side*.7;
	COLOR = mix(day,dark,night);
}
