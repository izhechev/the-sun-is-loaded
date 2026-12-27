shader_type sky;
render_mode use_half_res_pass;
#include "res://sky_pass.gdshaderinc"
// What hangs over the forge: warm below, violet above, and round puffs of smoke in between.
uniform mat3 dye = mat3(1.);
float dice(float n) { return fract(sin(n*91.345)*47453.5453); }
void sky() {
	if (DRAWS_SKY) {
		vec3 d = EYEDIR;
		vec3 c = mix(vec3(.62,.12,.10),vec3(.13,.045,.34),smoothstep(-.05,.42,d.y));
		c = mix(c,vec3(.045,.018,.16),smoothstep(.40,.95,d.y));
		vec2 p = vec2(atan(d.x,-d.z),d.y);
		for (int i=0;i<16;i++) {
			float k = float(i);
			vec2 q = p-vec2(-3.1415927+6.2831853*(k+dice(k))/16.,.30+.45*dice(k+7.)+.03*sin(TIME*.2+k));
			q.x = mod(q.x+3.1415927,6.2831853)-3.1415927;
			float r = .09+.09*dice(k+3.);
			float puff = max(r-length(q),max(r*.75-length(q-vec2(r*.9,-r*.2)),r*.7-length(q+vec2(r*.85,r*.25))));
			c = mix(c,mix(vec3(.10,.035,.26),vec3(.26,.10,.52),smoothstep(-r,r,q.y)),smoothstep(0.,.02,puff));
		}
		COLOR = max(dye*c,vec3(0.));
	} else {
		COLOR = HALF_RES_COLOR.rgb;
	}
	COLOR = to_screen(COLOR);
}
