shader_type sky;
render_mode use_half_res_pass;
#include "res://sky_pass.gdshaderinc"
// Under the sea: clear blue that gets lighter toward a round sun, fat shafts of light, and glints on the surface above you.
uniform mat3 dye = mat3(1.);
uniform float depth = 0.;   // 1 is so far down that no sun gets there
float dice(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void sky() {
	if (DRAWS_SKY) {
		vec3 d = EYEDIR;
		vec3 c = mix(vec3(.018,.14,.42),vec3(.030,.44,.68),smoothstep(-.10,.30,d.y));
		c = mix(c,vec3(.16,.82,.86),smoothstep(.22,.85,d.y));
		vec3 sun = normalize(vec3(-.30,.82,-.55));
		float away = acos(clamp(dot(d,sun),-1.,1.));
		vec3 side = normalize(cross(sun,vec3(0.,0.,1.)));
		float a = atan(dot(d,cross(sun,side)),dot(d,side));
		float ray = max(smoothstep(.55,.72,sin(a*7.+TIME*.05)),.6*smoothstep(.60,.75,sin(a*11.-TIME*.07+1.)));
		c += vec3(.05,.20,.18)*ray*smoothstep(1.7,.4,away);
		c += vec3(.10,.30,.24)*(.5*smoothstep(.62,.60,away)+.5*smoothstep(.40,.385,away));
		c = mix(c,vec3(1.3,1.45,1.1),smoothstep(.215,.205,away));
		// Glints on the surface.
		vec2 g = d.xz/max(d.y,.05)*vec2(1.6,3.2)+vec2(.4*sin(TIME*.3),TIME*.12);
		vec2 id = floor(g); vec2 f = fract(g)-.5;
		float pick = dice(id);
		float bar = length(vec2(max(0.,abs(f.x)-.22*pick),f.y))-.06-.05*pick;
		c = mix(c,vec3(.55,1.15,1.05),smoothstep(.03,-.01,bar)*step(.45,pick)*smoothstep(.45,.75,d.y)*.7);
		c = max(dye*c,vec3(0.));
		if (depth > 0.) {
			vec3 dark = mix(vec3(.006,.010,.060),vec3(.022,.034,.17),smoothstep(-.2,.8,d.y));
			// Round specks of light, near and far.
			vec2 st = vec2(atan(d.x,-d.z),d.y);
			for (int k=0;k<2;k++) {
				vec2 cell = st*(k==0 ? 11. : 5.); vec2 i = floor(cell);
				vec2 at = vec2(dice(i+3.1),dice(i+7.7))*.6+.2;
				float r = length((fract(cell)-at)*vec2(max(.25,cos(d.y*1.3)),1.));
				float much = dice(i+float(k)*31.);
				dark = mix(dark,mix(vec3(.05,.34,.62),vec3(.42,.10,.62),dice(i+13.)),smoothstep(.06*much,.04*much,r)*step(.62,much));
			}
			c = mix(c,dark,depth);
		}
		COLOR = c;
	} else {
		COLOR = HALF_RES_COLOR.rgb;
	}
	COLOR = to_screen(COLOR);
}
