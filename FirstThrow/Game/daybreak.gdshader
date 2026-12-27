shader_type sky;
render_mode use_half_res_pass;
#include "res://sky_pass.gdshaderinc"
// A picture-book sky: one clean blue, a round sun, and clouds made of balls. At night fat stars and two ribbons of light.
uniform mat3 dye = mat3(1.);
uniform float night = 0.;

float dice(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
// How deep a point lies in the nearest cloud, and how high up in it.
vec2 cloud(vec2 p) {
	float best = -1.; float high = 0.;
	for (int i=0;i<14;i++) {
		float k = float(i);
		float size = .115+.075*dice(vec2(k,3.));
		vec2 at = vec2(-PI+6.2831853*(k+.5*dice(vec2(k,1.)))/14.+TIME*.0022,mod(k,2.) < .5 ? .20+.12*dice(vec2(k,2.)) : .44+.26*dice(vec2(k,2.)));
		vec2 q = p-at;
		q.x = mod(q.x+PI,6.2831853)-PI;
		if (abs(q.x) > size*2.6 || abs(q.y) > size*1.6) { continue; }
		q /= size;
		float d = -9.;
		for (int j=0;j<6;j++) {
			float u = float(j);
			float r = .52-.17*abs(u-2.3)/2.3+.12*dice(vec2(k,u+9.));
			d = max(d,r-length(q-vec2((u-2.5)*.56,.24*sin(u*2.1+k)+r*.42)));
		}
		d = min(d,q.y+.16+.02*cos(q.x*3.));
		if (d > best) { best = d; high = q.y; }
	}
	return vec2(best,high);
}
vec3 midnight(vec3 d, vec2 st) {
	vec3 c = mix(vec3(.050,.20,.30),vec3(.020,.045,.17),smoothstep(-.05,.45,d.y));
	c = mix(c,vec3(.030,.018,.115),smoothstep(.35,.95,d.y));
	for (int k=0;k<2;k++) {
		float n = k==0 ? 15. : 7.;
		vec2 cell = st*n; vec2 id = floor(cell);
		vec2 at = vec2(dice(id+3.1),dice(id+7.7))*.6+.2;
		float r = length((fract(cell)-at)*vec2(max(.25,cos(d.y*1.3)),1.));
		float pick = dice(id+float(k)*31.);
		float big = (k==0 ? .050 : .052)*(.5+pick);
		c = mix(c,mix(vec3(.75,.95,1.3),vec3(1.4,1.15,.75),dice(id+13.)),smoothstep(big,big*.62,r)*step(.62,pick)*smoothstep(.04,.20,d.y));
	}
	for (int k=0;k<2;k++) {
		float u = float(k);
		float mid = .25+.16*u+.055*sin(st.x*2.+u*2.+TIME*.10)+.03*sin(st.x*5.-TIME*.13+u);
		float w = .055+.018*sin(st.x*3.+u*4.+TIME*.08);
		float a = abs(d.y-mid);
		c = mix(c,u < .5 ? vec3(.10,.95,.66) : vec3(.55,.30,1.05),.55*smoothstep(w,w*.35,a));
	}
	return c;
}
void sky() {
	if (DRAWS_SKY) {
		vec3 d = EYEDIR;
		vec2 st = vec2(atan(d.x,-d.z),d.y);
		vec3 c = mix(vec3(.66,.92,1.04),vec3(.16,.62,1.06),smoothstep(-.02,.22,d.y));
		c = mix(c,vec3(.030,.28,.92),smoothstep(.16,.75,d.y));
		vec3 at = normalize(vec3(-.382,.29,-1.));
		float away = acos(clamp(dot(d,at),-1.,1.));
		c += vec3(.34,.24,.02)*(.45*smoothstep(.42,.40,away)+.55*smoothstep(.25,.235,away));
		vec2 puff = cloud(st);
		vec3 white = mix(vec3(.80,.86,1.06),vec3(1.14,1.10,1.04),smoothstep(-.06,.30,puff.y));
		c = mix(c,white,smoothstep(.0,.035,puff.x));
		c = mix(c,vec3(2.2,1.9,1.25),smoothstep(.142,.134,away)*(1.-smoothstep(.0,.035,puff.x)));
		COLOR = max(dye*c,vec3(0.));
		if (night > 0.) { COLOR = mix(COLOR,midnight(d,st),night); }
	} else {
		COLOR = HALF_RES_COLOR.rgb;
	}
	COLOR = to_screen(COLOR);
}
