shader_type sky;
render_mode use_half_res_pass;
#include "res://sky_pass.gdshaderinc"
// Seen through the ribs of the dome: a clear morning with round clouds, or a violet night around a sun that has gone out.
uniform float night = 0.;
float dice(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void sky() {
	if (DRAWS_SKY) {
		vec3 d = EYEDIR;
		float top = acos(clamp(dot(d,normalize(vec3(.12,1.,-.22))),-1.,1.));
		vec3 day = mix(vec3(1.0,.72,.42),vec3(.20,.60,1.08),smoothstep(-.05,.35,d.y));
		day = mix(day,vec3(.05,.32,.95),smoothstep(.35,.95,d.y));
		vec2 p = d.xz/(abs(d.y)+.45);
		for (int i=0;i<9;i++) {
			float k = float(i);
			vec2 q = p-vec2(cos(k*2.4+TIME*.004),sin(k*2.4+TIME*.004))*(.45+.10*k);
			float r = .13+.05*dice(vec2(k,3.));
			float puff = max(r-length(q),max(r*.8-length(q-vec2(r*.95,r*.1)),r*.75-length(q+vec2(r*.9,-r*.15))));
			day = mix(day,vec3(1.08,1.06,1.05),smoothstep(0.,.02,puff));
		}
		day = mix(day,vec3(1.9,1.6,.85),smoothstep(.17,.155,top));
		vec3 dark = mix(vec3(.24,.035,.30),vec3(.055,.018,.20),smoothstep(-.1,.7,d.y));
		vec2 st = p*7.; vec2 id = floor(st);
		float much = dice(id);
		dark = mix(dark,mix(vec3(.95,.75,1.3),vec3(1.3,.70,1.0),dice(id+13.)),smoothstep(.11*much,.075*much,length(fract(st)-.2-.6*vec2(dice(id+3.),dice(id+7.))))*step(.55,much));
		dark = mix(dark,vec3(1.7,.28,1.05),smoothstep(.245,.23,top));
		dark = mix(dark,vec3(.012,.0,.030),smoothstep(.185,.17,top));
		COLOR = mix(day,dark,night);
	} else {
		COLOR = HALF_RES_COLOR.rgb;
	}
	COLOR = to_screen(COLOR);
}
