shader_type sky;
render_mode use_half_res_pass;
#include "res://sky_pass.gdshaderinc"
// What you see of the sky from down here: a round piece of a summer day.
void sky() {
	if (DRAWS_SKY) {
		vec3 c = mix(vec3(.70,.95,1.25),vec3(.22,.62,1.20),smoothstep(.5,1.,EYEDIR.y));
		vec2 p = EYEDIR.xz/max(.2,EYEDIR.y);
		float puff = -9.;
		for (int i=0;i<5;i++) {
			float k = float(i);
			vec2 at = vec2(-.55+.27*k+.05*sin(TIME*.05+k),.10*sin(k*2.3)-.05);
			puff = max(puff,.20-.03*abs(k-2.)-length(p-at));
		}
		c = mix(c,vec3(1.35,1.35,1.4),smoothstep(0.,.02,puff));
		COLOR = c;
	} else {
		COLOR = HALF_RES_COLOR.rgb;
	}
	COLOR = to_screen(COLOR);
}
