// The sky over Moon Court, like a picture book: three colours, one big moon with round craters, fat stars and clouds made of balls.
// The sky draws it and the lake reflects it. Each look of the court brings its own colours.
uniform vec3 horizon = vec3(.62,.20,.62);
uniform vec3 dusk = vec3(.17,.085,.52);
uniform vec3 zenith = vec3(.035,.028,.22);
uniform float starlight = 1.;
uniform vec3 orb = vec3(1.55,1.22,.72);           // the moon, or the sun
uniform vec3 crater = vec3(1.12,.76,.42);
uniform float orb_size = 1.;
uniform float orb_slit = 0.;                      // an eye in it
uniform float orb_swirl = 0.;                     // or a lollipop
uniform vec3 halo = vec3(.26,.16,.30);
uniform vec3 cloud_top = vec3(.66,.42,.98);
uniform vec3 cloud_foot = vec3(.24,.13,.56);
const vec2 MOON_AT = vec2(.0446,.205);

float speck(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
// How deep a point lies in the nearest cloud, and how high up in it.
vec2 cloudbank(vec2 p) {
	float best = -1.; float high = 0.;
	for (int i=0;i<12;i++) {
		float k = float(i);
		float size = .10+.07*speck(vec2(k,3.));
		vec2 at = vec2(-3.1415927+6.2831853*(k+.5*speck(vec2(k,1.)))/12.+TIME*.0022,mod(k,2.) < .5 ? .13+.10*speck(vec2(k,2.)) : .42+.26*speck(vec2(k,2.)));
		// They make room for the moon.
		float gap = at.x-MOON_AT.x;
		at.x += sign(gap)*.55*exp(-abs(gap)*2.2);
		vec2 q = p-at;
		q.x = mod(q.x+3.1415927,6.2831853)-3.1415927;
		if (abs(q.x) > size*2.6 || abs(q.y) > size*1.6) { continue; }
		q /= size;
		float d = -9.;
		for (int j=0;j<6;j++) {
			float u = float(j);
			float r = .52-.17*abs(u-2.3)/2.3+.12*speck(vec2(k,u+9.));
			d = max(d,r-length(q-vec2((u-2.5)*.56,.24*sin(u*2.1+k)+r*.42)));
		}
		d = min(d,q.y+.16+.02*cos(q.x*3.));
		if (d > best) { best = d; high = q.y; }
	}
	return vec2(best,high);
}
vec3 backdrop(float h) {
	return mix(mix(horizon,dusk,smoothstep(-.04,.24,h)),zenith,smoothstep(.18,.80,h));
}
// With `all` it also has its stars and clouds.
vec3 heavens(vec3 ray, bool all) {
	vec2 p = vec2(atan(ray.x,-ray.z),asin(clamp(ray.y,-1.,1.)));
	float h = p.y;
	vec3 c = backdrop(h);
	if (all && starlight > 0.) {
		for (int i=0;i<2;i++) {
			vec2 cell = vec2(p.x/6.2831853*(i==0 ? 90. : 40.),h*(i==0 ? 14. : 6.3));
			vec2 id = floor(cell);
			vec2 at = vec2(speck(id+3.1),speck(id+7.7))*.6+.2;
			float r = length((fract(cell)-at)*vec2(max(.25,cos(h)),1.));
			float pick = speck(id+float(i)*31.);
			float big = .055*(.5+pick);
			c = mix(c,mix(vec3(.80,.90,1.3),vec3(1.35,1.1,.72),speck(id+13.)),smoothstep(big,big*.62,r)*step(.60,pick)*smoothstep(.06,.24,h)*starlight);
		}
	}
	vec2 q = (p-MOON_AT)/orb_size;
	q.x *= cos(MOON_AT.y);
	float d = length(q);
	c += halo*(.5*smoothstep(.302,.290,d)+.5*smoothstep(.224,.214,d));
	vec3 face = orb*mix(.86,1.06,smoothstep(-.16,.16,q.y-q.x*.4));
	const vec3 HOLES[7] = {vec3(-.062,.050,.036),vec3(.050,-.060,.044),vec3(.066,.062,.022),vec3(-.040,-.082,.024),vec3(-.106,-.018,.018),vec3(.004,.108,.016),vec3(.118,.006,.017)};
	if (orb_swirl > .5) {
		float turn = atan(q.x,q.y)*1.2732395+d*26.-TIME*.05;
		face = mix(face,crater,smoothstep(-.10,.10,sin(turn*3.14159265)))*mix(.88,1.06,smoothstep(.155,.05,d));
	} else if (orb_slit < .5) {
		for (int i=0;i<7 && starlight>.1;i++) {
			vec2 e = q-HOLES[i].xy; float s = HOLES[i].z;
			face = mix(face,crater,smoothstep(s,s-.006,length(e)));
			face = mix(face,crater*.84,smoothstep(s*.9,s*.9-.006,length(e))*smoothstep(s*.80-.006,s*.80,length(e+vec2(-.18,.26)*s)));
		}
	} else {
		// It opens slowly, looks at you for a while, and closes again.
		float wide = .030*smoothstep(-.35,.55,sin(TIME*.31));
		float slit = wide*sqrt(max(0.,1.-pow(q.y/.118,2.)))-abs(q.x);
		face = mix(face,crater,smoothstep(.108,.102,d)*step(.0005,wide));
		face = mix(face,vec3(.020,.0,.012),smoothstep(-.0015,.0025,slit)*step(.0005,wide));
		face = mix(face,vec3(1.6,1.3,1.1),smoothstep(.020,.016,length(q-vec2(.046,.058)))*step(.0005,wide));
	}
	c = mix(c,face,smoothstep(.156,.151,d));
	if (all) {
		vec2 puff = cloudbank(p);
		c = mix(c,mix(cloud_foot,cloud_top,smoothstep(-.06,.32,puff.y)),smoothstep(.0,.035,puff.x));
	}
	return c;
}
