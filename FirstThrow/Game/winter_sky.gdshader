shader_type sky;
render_mode use_half_res_pass;
#include "res://sky_pass.gdshaderinc"
// The sky over the village: a frosty night with a fat moon and green curtains of light. `spring` turns it into a bright morning.
uniform float spring = 0.;
const vec2 MOON_AT = vec2(0.,.215);     // over the pass, behind his horns
const float FAT = 1.62;

float dice(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
vec2 cloudbank(vec2 p) {
	float best = -1.; float high = 0.;
	for (int i=0;i<12;i++) {
		float k = float(i);
		float size = .095+.075*dice(vec2(k,3.));
		vec2 at = vec2(-3.1415927+6.2831853*(k+.6*dice(vec2(k,1.)))/12.+TIME*.0034,mod(k,2.) < .5 ? .20+.09*dice(vec2(k,2.)) : .50+.24*dice(vec2(k,2.)));
		float gap = at.x-MOON_AT.x;
		at.x += sign(gap)*.42*exp(-abs(gap)*2.4)*(1.-spring);
		vec2 q = p-at;
		q.x = mod(q.x+3.1415927,6.2831853)-3.1415927;
		if (abs(q.x) > size*2.8 || abs(q.y) > size*1.6) { continue; }
		q /= size;
		float d = -9.;
		for (int j=0;j<6;j++) {
			float u = float(j);
			float r = .52-.17*abs(u-2.3)/2.3+.12*dice(vec2(k,u+9.));
			d = max(d,r-length(q-vec2((u-2.5)*.60,.22*sin(u*2.1+k)+r*.40)));
		}
		d = min(d,q.y+.14+.02*cos(q.x*3.));
		if (d > best) { best = d; high = q.y; }
	}
	return vec2(best,high);
}
void sky() {
	if (DRAWS_SKY) {
		vec2 p = vec2(atan(EYEDIR.x,-EYEDIR.z),asin(clamp(EYEDIR.y,-1.,1.)));
		float h = p.y;
		vec3 night = mix(vec3(.24,.20,.92),vec3(.055,.045,.46),smoothstep(-.05,.34,h));
		night = mix(night,vec3(.018,.018,.19),smoothstep(.28,.95,h));
		vec3 day = mix(vec3(1.10,.70,.86),vec3(.36,.66,1.15),smoothstep(-.02,.30,h));
		day = mix(day,vec3(.08,.34,.98),smoothstep(.28,1.,h));
		vec3 c = mix(night,day,spring);
		float dark = 1.-smoothstep(.10,.75,spring);
		// Stars, fat and few.
		for (int i=0;i<2;i++) {
			vec2 cell = vec2(p.x/6.2831853*(i==0 ? 90. : 40.),h*(i==0 ? 14. : 6.3));
			vec2 id = floor(cell);
			vec2 at = vec2(dice(id+3.1),dice(id+7.7))*.6+.2;
			float r = length((fract(cell)-at)*vec2(max(.25,cos(h)),1.));
			float pick = dice(id+float(i)*31.);
			float big = .055*(.5+pick);
			c = mix(c,mix(vec3(.80,.90,1.3),vec3(1.35,1.1,.72),dice(id+13.)),smoothstep(big,big*.62,r)*step(.55,pick)*smoothstep(.08,.26,h)*dark);
		}
		// Curtains of light: two bands that fold slowly, bright at the foot and fading upward.
		for (int i=0;i<2;i++) {
			float k = float(i);
			float foot = .50+.18*k+.075*sin(p.x*2.1+k*2.+TIME*.10)+.030*sin(p.x*5.3-TIME*.16+k);
			float up = (h-foot)/(.26-.05*k);
			float folds = .62+.38*sin(p.x*(17.+6.*k)+3.*sin(p.x*3.+TIME*.12)+TIME*.35);
			float band = smoothstep(0.,.05,up)*pow(max(0.,1.-up),2.2)*step(0.,up);
			c += mix(vec3(.05,.95,.50),vec3(.62,.16,1.05),smoothstep(0.,.75,up)+.35*k)*band*folds*dark*.62;
		}
		// The moon goes down as the sun comes up on the other side.
		vec2 q = (p-MOON_AT+vec2(0.,.62)*smoothstep(.0,.62,spring))/FAT; q.x *= cos(MOON_AT.y);
		float d = length(q);
		c += vec3(.16,.18,.40)*(.5*smoothstep(.265,.255,d)+.5*smoothstep(.195,.187,d))*dark;
		vec3 face = vec3(1.18,1.22,1.42)*mix(.86,1.05,smoothstep(-.13,.13,q.y-q.x*.4));
		const vec3 HOLES[5] = {vec3(-.050,.042,.030),vec3(.044,-.050,.037),vec3(.056,.052,.018),vec3(-.036,-.068,.020),vec3(.004,.090,.013)};
		for (int i=0;i<5;i++) { face = mix(face,vec3(.74,.80,1.20),smoothstep(HOLES[i].z,HOLES[i].z-.005,length(q-HOLES[i].xy))); }
		c = mix(c,face,smoothstep(.132,.129,d));
		vec2 s = p-vec2(.46,mix(-.32,.50,smoothstep(.15,1.,spring))); s.x *= cos(s.y);
		float e = length(s);
		c += vec3(.36,.22,.06)*(.5*smoothstep(.30,.29,e)+.6*smoothstep(.215,.207,e))*spring;
		c = mix(c,mix(vec3(1.9,1.05,.34),vec3(1.95,1.45,.62),smoothstep(-.1,.1,s.y)),smoothstep(.140,.136,e)*smoothstep(.10,.35,spring));
		vec2 puff = cloudbank(p);
		vec3 foot_tone = mix(vec3(.17,.14,.72),vec3(.80,.78,1.18),spring);
		vec3 top_tone = mix(vec3(.46,.48,1.18),vec3(1.22,1.16,1.18),spring);
		c = mix(c,mix(foot_tone,top_tone,smoothstep(-.06,.34,puff.y)),smoothstep(.0,.035,puff.x));
		COLOR = c;
	} else {
		COLOR = HALF_RES_COLOR.rgb;
	}
	COLOR = to_screen(COLOR);
}
