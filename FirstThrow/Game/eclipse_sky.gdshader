shader_type sky;
// Above the clouds. By day a low golden sun; in totality a black sky with sunset all the way around.
uniform float dawn = 1.;
const vec3 SUN = vec3(0.,.0604,-.99817);
float hash(vec2 p) { return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
float cloud(vec2 p) { return noise(p)*.52+noise(p*2.1+7.)*.27+noise(p*4.3+3.)*.14+noise(p*9.1)*.07; }
void sky() {
	vec3 d = EYEDIR;
	float y = d.y;
	float near = acos(clamp(dot(d,SUN),-1.,1.));
	// Night in the middle of the day.
	vec3 dark = mix(vec3(.040,.046,.086),vec3(.004,.005,.014),smoothstep(.0,.55,y));
	dark += vec3(1.25,.36,.10)*.66*exp(-abs(y-.004)*27.)+vec3(.50,.17,.13)*.24*exp(-abs(y-.03)*9.);
	dark += vec3(.30,.34,.46)*.40*exp(-near*2.6);
	for (int i=0;i<2;i++) {
		vec2 st = vec2(atan(d.x,-d.z)*(i==0 ? 66. : 31.),asin(clamp(y,-1.,1.))*(i==0 ? 66. : 31.));
		vec2 cell = floor(st);
		vec2 at = vec2(hash(cell+3.),hash(cell+7.))*.6+.2;
		float r = length((fract(st)-at)*vec2(max(.2,cos(asin(clamp(y,-1.,1.)))),1.));
		dark += mix(vec3(.7,.82,1.),vec3(1.,.82,.7),hash(cell+13.))*smoothstep(i==0 ? .08 : .06,0.,r)*step(.80,hash(cell+float(i)*31.))*smoothstep(.10,.32,y)*(i==0 ? .9 : 1.9);
	}
	vec3 day = mix(vec3(.92,.50,.24),vec3(.30,.42,.62),smoothstep(.0,.34,y));
	day = mix(day,vec3(.060,.16,.44),smoothstep(.24,.85,y));
	day += vec3(1.1,.52,.16)*exp(-near*3.6)*.62+vec3(1.1,.66,.24)*exp(-max(0.,near-.18)*13.)*.55;
	// Thin streaks high up.
	vec2 high = d.xz/max(y,.06);
	float wisp = smoothstep(.50,.82,cloud(high*vec2(.55,1.6)+4.))*smoothstep(.03,.22,y);
	day = mix(day,vec3(1.05,.70,.50),wisp*.55);
	dark = mix(dark,vec3(.10,.085,.17),wisp*.5);
	// The sea of clouds under the rock.
	if (y < .035) {
		float far = max(.012,.035-y);
		vec2 p = d.xz/far*.34;
		float c = cloud(p*1.1);
		float lit = clamp((c-cloud(p*1.1+vec2(0.,.30)))*3.+.5,0.,1.);
		float puff = smoothstep(.22,.72,c);
		float haze = smoothstep(.0,.30,far);
		vec3 sea = mix(vec3(.30,.20,.29),vec3(1.02,.66,.44),puff*.55+lit*.5);
		day = mix(day,mix(sea,sea*vec3(.62,.60,.82),haze),smoothstep(.012,.05,far));
		vec3 deep = mix(vec3(.020,.022,.050),vec3(.26,.25,.36),puff*.45+lit*.45);
		deep += vec3(.34,.13,.09)*lit*exp(-far*9.);
		dark = mix(dark,deep,smoothstep(.012,.05,far));
	}
	vec3 c = mix(dark,day,dawn);
	// The sun itself, a little smaller than the head that covers it.
	float disc = 1.-smoothstep(.186,.190,near);
	c = mix(c,mix(vec3(2.1,1.12,.36),vec3(2.9,2.1,1.0),smoothstep(.186,.03,near)),disc*smoothstep(0.,.25,dawn));
	COLOR = c;
}
