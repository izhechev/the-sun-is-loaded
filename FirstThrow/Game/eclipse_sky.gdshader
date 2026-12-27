shader_type sky;
render_mode use_half_res_pass;
#include "res://sky_pass.gdshaderinc"
// Above the clouds. By day a low golden sun; in totality a dark violet sky with sunset all the way around.
uniform float dawn = 1.;
const vec3 SUN = vec3(0.,.0604,-.99817);
float dice(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void sky() {
	if (DRAWS_SKY) {
		vec3 d = EYEDIR;
		float y = d.y;
		float turn = atan(d.x,-d.z);
		float near = acos(clamp(dot(d,SUN),-1.,1.));
		vec3 dark = mix(vec3(.78,.27,.24),vec3(.17,.075,.30),smoothstep(-.02,.16,y));
		dark = mix(dark,vec3(.022,.016,.080),smoothstep(.12,.70,y));
		for (int i=0;i<2;i++) {
			vec2 st = vec2(turn*(i==0 ? 15. : 7.),y*(i==0 ? 15. : 7.)); vec2 id = floor(st);
			vec2 at = vec2(dice(id+3.1),dice(id+7.7))*.6+.2;
			float r = length((fract(st)-at)*vec2(max(.25,cos(y*1.3)),1.)), much = dice(id+float(i)*31.);
			dark = mix(dark,mix(vec3(.62,.72,1.1),vec3(1.1,.85,.62),dice(id+13.)),smoothstep(.055*(.5+much),.035*(.5+much),r)*step(.62,much)*smoothstep(.10,.26,y));
		}
		vec3 day = mix(vec3(1.05,.55,.30),vec3(.36,.50,.86),smoothstep(-.02,.30,y));
		day = mix(day,vec3(.070,.22,.66),smoothstep(.24,.85,y));
		day += vec3(.42,.24,.06)*(.5*smoothstep(.62,.60,near)+.5*smoothstep(.40,.385,near));
		// The sea of clouds under the rock: rows of round backs, each nearer and lower than the one behind it.
		for (int i=0;i<5;i++) {
			float k = float(i);
			float wide = .16+.13*k*k*.35+.05*k;
			float s = turn/6.2831853*floor(6.2831853/wide)+.37*k+TIME*.004*(1.+k);
			float back = -9., n = floor(s);
			for (int j=-1;j<=1;j++) {
				float x = s-n-float(j)-.5;
				float r = .62+.22*dice(vec2(mod(n+float(j),floor(6.2831853/wide)),k));
				back = max(back,sqrt(max(0.,r*r-x*x))*wide*.62);
			}
			float top = .020-.055*k-.030*k*k+back;
			float soft = .004+.004*k;
			float up = clamp((y-(top-back*1.1))/max(back,.02),0.,1.);
			vec3 night_ = mix(vec3(.13,.085,.30),mix(vec3(.62,.30,.42),vec3(.30,.20,.52),k/4.),up);
			vec3 light_ = mix(vec3(.62,.38,.52),mix(vec3(1.20,.82,.58),vec3(1.05,.80,.86),k/4.),up);
			dark = mix(dark,night_,smoothstep(top+soft,top,y));
			day = mix(day,light_,smoothstep(top+soft,top,y));
		}
		vec3 c = mix(dark,day,dawn);
		c = mix(c,vec3(2.3,1.55,.62),smoothstep(.192,.184,near)*smoothstep(0.,.25,dawn)*step(.012,y));
		COLOR = c;
	} else {
		COLOR = HALF_RES_COLOR.rgb;
	}
	COLOR = to_screen(COLOR);
}
