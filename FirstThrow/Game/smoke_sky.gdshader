shader_type sky;
// Smoke over the forge. Metal reflects a furnace and a cool gap in the roof that you never see directly.
uniform mat3 dye = mat3(1.);
float hash(vec2 p) { return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void sky() {
	vec3 d = EYEDIR;
	float y = max(0.,d.y);
	vec3 c = mix(vec3(.30,.050,.022),vec3(.022,.014,.034),smoothstep(0.,.55,y));
	vec2 p = d.xz/(y+.35);
	float smoke = noise(p*1.8+TIME*.03)*.55+noise(p*4.1-TIME*.05)*.30+noise(p*9.)*.15;
	c = mix(c,mix(vec3(.16,.036,.026),vec3(.050,.028,.050),smoothstep(.1,.8,y)),smoothstep(.40,.80,smoke)*.9);
	if (AT_CUBEMAP_PASS) {
		c += vec3(2.6,.72,.12)*smoothstep(.45,.0,length(d-normalize(vec3(0.,.18,-1.))));
		c += vec3(1.1,.26,.04)*smoothstep(.0,-.8,d.y);
		c += vec3(.38,.44,.80)*smoothstep(.80,.97,d.y);
		c += vec3(.9,.34,.10)*smoothstep(.90,.99,abs(d.x))*smoothstep(.5,.0,abs(d.y-.1));
	}
	COLOR = max(dye*c,vec3(0.));
}
