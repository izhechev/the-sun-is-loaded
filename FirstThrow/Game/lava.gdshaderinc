// Slow lava: plates of black crust that crack open where the heat comes up.
vec2 hash2(vec2 p) { return fract(sin(vec2(dot(p,vec2(127.1,311.7)),dot(p,vec2(269.5,183.3))))*43758.5453); }
float grain(vec2 p) { return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
float smooth_noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(grain(i),grain(i+vec2(1,0)),f.x),mix(grain(i+vec2(0,1)),grain(i+vec2(1)),f.x),f.y);
}
// Distance to the edge of the nearest plate.
float plates(vec2 p, float t) {
	vec2 n = floor(p), f = fract(p);
	float a = 8., b = 8.;
	for (int j=-1;j<=1;j++) {
		for (int i=-1;i<=1;i++) {
			vec2 g = vec2(float(i),float(j));
			vec2 o = .5+.42*sin(t+6.2831*hash2(n+g));
			float d = length(g+o-f);
			if (d < a) { b = a; a = d; } else if (d < b) { b = d; }
		}
	}
	return b-a;
}
vec3 lava(vec2 p, float t) {
	vec2 flow = p+vec2(t*.06,t*.10);
	flow += .35*vec2(smooth_noise(p*.7+t*.05),smooth_noise(p*.7+9.-t*.05));
	float crack = plates(flow*.62,t*.10);
	float small = plates(flow*1.9+4.,t*.16);
	float heat = smooth_noise(flow*.33-t*.04)*.65+smooth_noise(flow*.9+t*.05)*.35;
	float open = smoothstep(.36,.04,crack+1.15*(1.-heat)-.38);
	float seam = .92*exp(-crack*15.)+.42*exp(-small*17.)*smoothstep(.40,.70,heat);
	float glow = clamp(max(open*.70,seam)+.06*heat,0.,1.);
	float grit = smooth_noise(p*9.)*.6+smooth_noise(p*23.)*.4;
	vec3 crust = mix(vec3(.020,.012,.020),vec3(.075,.036,.036),grit)*(.8+.5*heat);
	vec3 hot = mix(vec3(.26,.010,.004),vec3(.98,.105,.010),smoothstep(.12,.58,glow));
	hot = mix(hot,vec3(1.75,.46,.045),smoothstep(.58,.98,glow));
	hot *= .82+.25*smooth_noise(flow*5.-t*.4);
	return mix(crust,hot,smoothstep(.10,.42,glow));
}
