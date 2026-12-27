shader_type sky;
render_mode use_half_res_pass;
#include "res://sky_pass.gdshaderinc"
// The sky over the roofs in the last minutes of the night. The morning comes in with `dawn`: first a glow behind the hills,
// then a sun as big as the boss who holds it back, right behind him.
uniform float dawn = 0.;
const float SUN_SIZE = .315;

float dice(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
// How deep a point lies in the nearest cloud, and how high up in it.
vec2 cloudbank(vec2 p) {
	float best = -1.; float high = 0.;
	for (int i=0;i<14;i++) {
		float k = float(i);
		float size = .085+.075*dice(vec2(k,3.));
		vec2 at = vec2(-3.1415927+6.2831853*(k+.6*dice(vec2(k,1.)))/14.+TIME*.0030,mod(k,2.) < .5 ? .11+.08*dice(vec2(k,2.)) : .40+.24*dice(vec2(k,2.)));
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
		// Before the morning: indigo above, wine red over the hills in front of you.
		float ahead = exp(-p.x*p.x*.55);
		vec3 dark = mix(mix(vec3(.30,.085,.46),vec3(.92,.13,.30),ahead),vec3(.115,.050,.40),smoothstep(-.06,.26,h));
		dark = mix(dark,vec3(.026,.018,.17),smoothstep(.18,.80,h));
		vec3 day = mix(mix(vec3(1.02,.56,.62),vec3(1.30,.66,.24),ahead),vec3(.52,.50,1.02),smoothstep(-.04,.34,h));
		day = mix(day,vec3(.10,.30,.88),smoothstep(.26,.95,h));
		vec3 c = mix(dark,day,dawn);
		for (int i=0;i<2;i++) {
			vec2 cell = vec2(p.x/6.2831853*(i==0 ? 90. : 40.),h*(i==0 ? 14. : 6.3));
			vec2 id = floor(cell);
			vec2 at = vec2(dice(id+3.1),dice(id+7.7))*.6+.2;
			float r = length((fract(cell)-at)*vec2(max(.25,cos(h)),1.));
			float pick = dice(id+float(i)*31.);
			float big = .055*(.5+pick);
			c = mix(c,mix(vec3(.80,.90,1.3),vec3(1.35,1.1,.72),dice(id+13.)),smoothstep(big,big*.62,r)*step(.58,pick)*smoothstep(.08,.26,h)*(1.-smoothstep(.15,.75,dawn)));
		}
		// The sun: a flat disc with two rings of light around it.
		vec2 q = p-vec2(0.,mix(-.36,.115,smoothstep(0.,1.,dawn)));
		q.x *= cos(h);
		float d = length(q);
		float glow = mix(.35,1.,dawn);
		vec3 warm = mix(vec3(.34,.045,.06),vec3(.34,.17,.03),dawn);
		c += warm*glow*(.55*smoothstep(SUN_SIZE*1.92,SUN_SIZE*1.88,d)+.60*smoothstep(SUN_SIZE*1.42,SUN_SIZE*1.38,d));
		vec3 disc = mix(vec3(1.55,.24,.12),vec3(1.95,1.05,.34),smoothstep(.15,.85,dawn));
		disc = mix(disc,disc*vec3(1.05,1.25,1.5),smoothstep(-SUN_SIZE,SUN_SIZE,q.y));
		c = mix(c,disc,smoothstep(SUN_SIZE,SUN_SIZE-.006,d));
		vec2 puff = cloudbank(p);
		vec3 foot = mix(mix(vec3(.62,.10,.30),vec3(.30,.10,.46),smoothstep(.1,.5,h)),mix(vec3(1.25,.62,.42),vec3(.98,.66,.86),smoothstep(.1,.5,h)),dawn);
		vec3 top = mix(mix(vec3(.30,.10,.46),vec3(.14,.075,.42),smoothstep(.1,.5,h)),vec3(1.20,1.02,1.06),dawn);
		c = mix(c,mix(foot,top,smoothstep(-.06,.34,puff.y)),smoothstep(.0,.035,puff.x));
		COLOR = c;
	} else {
		COLOR = HALF_RES_COLOR.rgb;
	}
	COLOR = to_screen(COLOR);
}
