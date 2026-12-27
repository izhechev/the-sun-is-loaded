// The sky over Moon Court. The sky draws it and the lake reflects it. Each look of the court brings its own colours.
uniform vec3 horizon = vec3(.94,.28,.31);
uniform vec3 horizon_back = vec3(.40,.12,.30);
uniform vec3 dusk = vec3(.118,.048,.29);
uniform vec3 zenith = vec3(.009,.015,.106);
uniform float starlight = 1.;
uniform vec3 orb = vec3(2.4,1.84,1.14);           // the moon, or the sun
uniform vec3 orb_face = vec3(.86,.24,38.);        // how bright its plains are, how bright its seas, and how fine
uniform float orb_size = 1.;
uniform float orb_slit = 0.;                      // an eye in it
uniform vec3 halo = vec3(.49,.37,.45);
uniform vec3 band = vec3(.38,.2736,.133);
uniform vec3 cloud = vec3(1.3,.52,.33);
uniform vec3 cloud_back = vec3(.42,.20,.42);
uniform vec3 peak = vec3(.27,.105,.23);
uniform vec3 peak_back = vec3(.13,.08,.24);
uniform vec3 foothill = vec3(.012,.018,.087);
uniform vec3 foothill_back = vec3(.010,.016,.075);
uniform vec3 crest = vec3(.19,.084,.11);
uniform vec3 valley = vec3(.46,.17,.27);
uniform vec3 valley_back = vec3(.17,.10,.27);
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
	vec3 c = mix(mix(horizon,horizon_back,back),dusk,smoothstep(-.05,.20,h));
	c = mix(c,zenith,smoothstep(.15,.43,h));
	if (stars && starlight > 0.) {
		// Round stars of different sizes, with a faint river of them across the top.
		float river = exp(-9.*pow(h-.75-.35*sin(p.x+.6),2.));
		c += vec3(.050,.040,.120)*starlight*river*(.5+mist(vec2(turn*60.,h*9.),60.));
		for (int i=0;i<2;i++) {
			vec2 st = vec2(turn*(i==0 ? 420. : 190.),h*(i==0 ? 66. : 30.));
			vec2 cell = floor(st);
			float pick = speck(cell+float(i)*31.);
			vec2 at = vec2(speck(cell+3.),speck(cell+7.))*.6+.2;
			float r = length((fract(st)-at)*vec2(max(.2,cos(h)),1.));
			float big = i==0 ? .07 : .055;
			c += mix(vec3(.62,.80,1.),vec3(1.,.85,.68),speck(cell+13.))*smoothstep(big,.0,r)*step(.80-.25*river,pick)*smoothstep(.08,.26,h)*(i==0 ? 1.1 : 2.2)*starlight;
		}
	}
	vec2 q = (p-vec2(.045,.201))/orb_size;
	float d = length(q);
	c += halo*exp(-10.*d);
	c += band*(1.-smoothstep(.0004,.0016,abs(d-.137)));
	vec3 face = orb*(orb_face.x+orb_face.y*mist(q*orb_face.z+40.*vec2(orb_size),512.));
	if (orb_slit > 0.) {
		// It opens slowly, looks at you for a while, and closes again.
		float wide = .021*smoothstep(-.35,.55,sin(TIME*.31));
		float slit = wide*sqrt(max(0.,1.-pow(q.y/.092,2.)))-abs(q.x);
		face *= 1.-.55*exp(-max(0.,-slit)*60.)*step(.0005,wide);
		face = mix(face,vec3(.004,.0,.0),smoothstep(-.0015,.0015,slit)*step(.0005,wide));
	}
	c = mix(c,face,1.-smoothstep(.106,.108,d));
	float wisps = mist(vec2(turn*30.+3.,h*40.+21.),30.);
	c = mix(c,mix(cloud,cloud_back,back),smoothstep(.56,.86,wisps)*.58*(1.-smoothstep(.10,.30,h)));
	for (int i=0;i<4;i++) {
		float t = float(i);
		float edge = mist(vec2(turn*44.+t*9.,t+29.),44.)*.29-.031*t-.035+.10*min(abs(p.x),.85)-.058*exp(-abs(p.x)*10.);
		vec3 rock = mix(peak,foothill,t/3.);
		rock = mix(rock,mix(peak_back,foothill_back,t/3.),back);
		rock += crest*exp(-max(0.,edge-h)*20.)*(1.-.6*back);
		// Mist lies in the valleys.
		rock = mix(rock,mix(valley,valley_back,back),.55*smoothstep(.09,-.02,h));
		c = mix(c,rock,1.-smoothstep(edge-.002,edge,h));
	}
	return c;
}
