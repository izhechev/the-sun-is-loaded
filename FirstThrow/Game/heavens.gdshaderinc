// The night over the Moon Court. The sky draws it and the lake reflects it.
float speck(vec2 p) { return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
// Noise that closes on itself every `wrap` cells, so the mountains have no seam behind you.
float haze(vec2 p, float wrap) {
	vec2 i = floor(p), u = fract(p);
	u = u*u*(3.-2.*u);
	float a = mod(i.x,wrap), b = mod(i.x+1.,wrap);
	return mix(mix(speck(vec2(a,i.y)),speck(vec2(b,i.y)),u.x),mix(speck(vec2(a,i.y+1.)),speck(vec2(b,i.y+1.)),u.x),u.y);
}
float mist(vec2 p, float wrap) {
	return .58*haze(p,wrap)+.27*haze(p*2.,wrap*2.)+.11*haze(p*4.,wrap*4.)+.04*haze(p*8.,wrap*8.);
}
const vec3 MOON_DIR = vec3(.0441,.1997,-.9789);

vec3 heavens(vec3 ray, bool stars) {
	vec2 p = vec2(atan(ray.x,-ray.z),asin(clamp(ray.y,-1.,1.)));
	float h = p.y;
	float turn = p.x/6.2831853;
	float back = smoothstep(.5,2.6,abs(p.x));
	vec3 c = mix(mix(vec3(.94,.28,.31),vec3(.40,.12,.30),back),vec3(.118,.048,.29),smoothstep(-.05,.20,h));
	c = mix(c,vec3(.009,.015,.106),smoothstep(.15,.43,h));
	if (stars) {
		// Round stars of different sizes, with a faint river of them across the top.
		float river = exp(-9.*pow(h-.75-.35*sin(p.x+.6),2.));
		c += vec3(.050,.040,.120)*river*(.5+mist(vec2(turn*60.,h*9.),60.));
		for (int i=0;i<2;i++) {
			vec2 st = vec2(turn*(i==0 ? 420. : 190.),h*(i==0 ? 66. : 30.));
			vec2 cell = floor(st);
			float pick = speck(cell+float(i)*31.);
			vec2 at = vec2(speck(cell+3.),speck(cell+7.))*.6+.2;
			float r = length((fract(st)-at)*vec2(max(.2,cos(h)),1.));
			float big = i==0 ? .07 : .055;
			c += mix(vec3(.62,.80,1.),vec3(1.,.85,.68),speck(cell+13.))*smoothstep(big,.0,r)*step(.80-.25*river,pick)*smoothstep(.08,.26,h)*(i==0 ? 1.1 : 2.2);
		}
	}
	float d = length(p-vec2(.045,.201));
	c += vec3(.49,.37,.45)*exp(-10.*d);
	c += vec3(1.,.72,.35)*.38*(1.-smoothstep(.0004,.0016,abs(d-.137)));
	c = mix(c,vec3(2.4,1.84,1.14)*(.86+.24*mist(p*38.,512.)),1.-smoothstep(.106,.108,d));
	float wisps = mist(vec2(turn*30.+3.,h*40.+21.),30.);
	c = mix(c,mix(vec3(1.3,.52,.33),vec3(.42,.20,.42),back),smoothstep(.56,.86,wisps)*.58*(1.-smoothstep(.10,.30,h)));
	for (int i=0;i<4;i++) {
		float t = float(i);
		float edge = mist(vec2(turn*44.+t*9.,t+29.),44.)*.29-.031*t-.035+.10*min(abs(p.x),.85)-.058*exp(-abs(p.x)*10.);
		vec3 rock = mix(vec3(.27,.105,.23),vec3(.012,.018,.087),t/3.);
		rock = mix(rock,mix(vec3(.13,.08,.24),vec3(.010,.016,.075),t/3.),back);
		rock += vec3(.19,.084,.11)*exp(-max(0.,edge-h)*20.)*(1.-.6*back);
		// Mist lies in the valleys.
		rock = mix(rock,mix(vec3(.46,.17,.27),vec3(.17,.10,.27),back),.55*smoothstep(.09,-.02,h));
		c = mix(c,rock,1.-smoothstep(edge-.002,edge,h));
	}
	return c;
}
